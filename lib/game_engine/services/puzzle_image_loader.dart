import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../art/art_library.dart';
import '../../models/category_model.dart';

/// Loads puzzle pictures as GPU images.
///
/// Bundled pictures are rendered from the art library; "My Photos" pictures
/// are decoded from the device file and centre-cropped to the 4:3 board
/// shape. Images are kept at most 2048 px wide (graphics guide, section 10).
/// A small LRU cache keeps recent images so menus scroll smoothly.
class PuzzleImageLoader {
  PuzzleImageLoader._();

  static const Size fullSize = Size(2048, 1536);
  static const Size thumbSize = Size(400, 300);

  static final LinkedHashMap<String, Future<ui.Image>> _cache = LinkedHashMap();
  static const int _maxThumbs = 60;
  static const int _maxFull = 2;

  static Future<ui.Image> full(PictureInfo p) => _get(p, fullSize, 'full', _maxFull);
  static Future<ui.Image> thumb(PictureInfo p) => _get(p, thumbSize, 'thumb', _maxThumbs);

  static Future<ui.Image> _get(PictureInfo p, Size size, String kind, int max) {
    final key = '$kind:${p.id}';
    final hit = _cache.remove(key);
    if (hit != null) {
      _cache[key] = hit;
      return hit;
    }
    final future = _load(p, size);
    _cache[key] = future;
    final sameKind = _cache.keys.where((k) => k.startsWith('$kind:')).toList();
    if (sameKind.length > max) {
      final oldest = sameKind.first;
      // Do not dispose: a widget may still be showing it; GC releases it.
      _cache.remove(oldest);
    }
    future.then<void>(
      (_) {},
      onError: (Object e) {
        _cache.remove(key);
      },
    );
    return future;
  }

  static void evict(String pictureId) {
    _cache.removeWhere((k, _) => k.endsWith(':$pictureId'));
  }

  static Future<ui.Image> _load(PictureInfo p, Size size) async {
    if (p.filePath != null) return _loadFile(p.filePath!, size);
    return ArtLibrary.render(p.art ?? '', size);
  }

  static Future<ui.Image> _loadFile(String path, Size size) async {
    final bytes = await File(path).readAsBytes();
    // Decode already reduced to roughly the target size to save memory.
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (w, h) {
        const maxSide = 3000;
        if (w <= maxSide && h <= maxSide) return ui.TargetImageSize(width: w, height: h);
        final k = maxSide / math.max(w, h);
        return ui.TargetImageSize(width: (w * k).round(), height: (h * k).round());
      },
    );
    final frame = await codec.getNextFrame();
    final src = frame.image;
    final targetAspect = size.width / size.height;
    final w = src.width.toDouble();
    final h = src.height.toDouble();
    Rect crop;
    if (w / h > targetAspect) {
      final cw = h * targetAspect;
      crop = Rect.fromLTWH((w - cw) / 2, 0, cw, h);
    } else {
      final ch = w / targetAspect;
      crop = Rect.fromLTWH(0, (h - ch) / 2, w, ch);
    }
    final outW = math.min(size.width, crop.width).roundToDouble();
    final outH = (outW / targetAspect).roundToDouble();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(src, crop, Rect.fromLTWH(0, 0, outW, outH), Paint()..filterQuality = FilterQuality.high);
    final pic = recorder.endRecording();
    final img = await pic.toImage(outW.toInt(), outH.toInt());
    pic.dispose();
    src.dispose();
    return img;
  }
}
