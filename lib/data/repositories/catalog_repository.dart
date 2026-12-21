import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/utils/seeded_random.dart';
import '../../models/category_model.dart';
import '../local/local_store.dart';

/// Picture categories, loaded from `assets/data/categories.json`, plus the
/// player's own photos (My Photos), which are copied into the app's private
/// folder and never leave the device.
class CatalogRepository extends ChangeNotifier {
  CatalogRepository(this._store);

  final LocalStore _store;
  final List<CategoryInfo> _categories = [];
  final List<PictureInfo> _photos = [];
  final Map<String, PictureInfo> _byId = {};

  static const _photosKey = 'my_photos';
  static const myPhotosId = 'my_photos';

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/categories.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    _categories
      ..clear()
      ..addAll((json['categories'] as List).cast<Map<String, dynamic>>().map(CategoryInfo.fromJson));
    _loadPhotos();
    _reindex();
  }

  void _loadPhotos() {
    _photos.clear();
    final list = _store.readList(_photosKey) ?? const [];
    for (final e in list.cast<Map>()) {
      final path = e['path'] as String;
      if (!File(path).existsSync()) continue;
      _photos.add(
        PictureInfo(
          id: e['id'] as String,
          categoryId: myPhotosId,
          title: e['title'] as String? ?? 'My photo',
          index: _photos.length,
          filePath: path,
          source: 'Player photo (on device)',
          license: 'Player owned',
        ),
      );
    }
  }

  void _reindex() {
    _byId.clear();
    for (final c in _categories) {
      for (final p in c.pictures) {
        _byId[p.id] = p;
      }
    }
    for (final p in _photos) {
      _byId[p.id] = p;
    }
  }

  /// Categories to show. Celebrities stays hidden until licensed pictures
  /// are added to the JSON file.
  List<CategoryInfo> get visibleCategories => _categories.where((c) => c.visible).toList();

  /// Categories with bundled pictures (no My Photos).
  List<CategoryInfo> get pictureCategories => _categories.where((c) => !c.userPhotos && c.pictures.isNotEmpty).toList();

  List<CategoryInfo> get allCategories => List.unmodifiable(_categories);

  CategoryInfo? category(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<PictureInfo> picturesOf(String categoryId) =>
      categoryId == myPhotosId ? List.unmodifiable(_photos) : (category(categoryId)?.pictures ?? const []);

  PictureInfo? picture(String id) => _byId[id];

  List<PictureInfo> get allBundledPictures => [for (final c in pictureCategories) ...c.pictures];

  /// Picture of the day: chosen from the date so every player gets the same
  /// one, with no internet needed.
  PictureInfo dailyPicture(DateTime day) {
    final all = allBundledPictures;
    return all[stableHash('daily-${dateKey(day)}') % all.length];
  }

  // ---- My Photos --------------------------------------------------------------
  List<PictureInfo> get photos => List.unmodifiable(_photos);

  Future<PictureInfo> addPhoto(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/my_photos');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final id = 'photo_${DateTime.now().millisecondsSinceEpoch}';
    final ext = sourcePath.contains('.') ? sourcePath.substring(sourcePath.lastIndexOf('.')) : '.jpg';
    final dest = await File(sourcePath).copy('${folder.path}/$id$ext');
    final pic = PictureInfo(
      id: id,
      categoryId: myPhotosId,
      title: 'My photo ${_photos.length + 1}',
      index: _photos.length,
      filePath: dest.path,
      source: 'Player photo (on device)',
      license: 'Player owned',
    );
    _photos.add(pic);
    await _savePhotos();
    _reindex();
    notifyListeners();
    return pic;
  }

  Future<void> deletePhoto(String id) async {
    final idx = _photos.indexWhere((p) => p.id == id);
    if (idx < 0) return;
    final p = _photos.removeAt(idx);
    try {
      File(p.filePath!).deleteSync();
    } catch (_) {}
    await _savePhotos();
    _reindex();
    notifyListeners();
  }

  Future<void> _savePhotos() => _store.writeJson(_photosKey, [
    for (final p in _photos) {'id': p.id, 'title': p.title, 'path': p.filePath},
  ]);
}
