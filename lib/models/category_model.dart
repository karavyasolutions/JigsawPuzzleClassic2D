import 'package:material_ui/material_ui.dart';

/// A picture that can be turned into a puzzle.
///
/// Bundled pictures are original artwork drawn in code ([art] names the
/// painter in the art library). "My Photos" pictures point to an image file
/// that stays on the device ([filePath]).
class PictureInfo {
  const PictureInfo({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.index,
    this.art,
    this.filePath,
    this.source = 'Original artwork (Jigsaw Puzzle team)',
    this.license = 'Owned by the developer',
  });

  final String id;
  final String categoryId;
  final String title;

  /// Position inside its category (used for unlocking).
  final int index;
  final String? art;
  final String? filePath;

  /// Source and licence record for every picture (graphics guide, section 10).
  final String source;
  final String license;

  bool get isUserPhoto => filePath != null;

  factory PictureInfo.fromJson(Map<String, dynamic> j, String categoryId, int index) => PictureInfo(
    id: j['id'] as String,
    categoryId: categoryId,
    title: j['title'] as String,
    index: index,
    art: j['art'] as String?,
    source: j['source'] as String? ?? 'Original artwork (Jigsaw Puzzle team)',
    license: j['license'] as String? ?? 'Owned by the developer',
  );
}

class CategoryInfo {
  const CategoryInfo({
    required this.id,
    required this.name,
    required this.color,
    required this.pictures,
    this.licensedOnly = false,
    this.userPhotos = false,
    this.note,
  });

  final String id;
  final String name;
  final Color color;
  final List<PictureInfo> pictures;

  /// Celebrities: shown only when licensed pictures exist (plan, screen 3).
  final bool licensedOnly;

  /// My Photos: pictures come from the phone gallery and stay on the device.
  final bool userPhotos;
  final String? note;

  /// Whether the category tile should be shown at all.
  bool get visible => userPhotos || pictures.isNotEmpty;

  factory CategoryInfo.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final pics = (j['pictures'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .asMap()
        .entries
        .map((e) => PictureInfo.fromJson(e.value, id, e.key))
        .toList();
    return CategoryInfo(
      id: id,
      name: j['name'] as String,
      color: Color(int.parse((j['color'] as String).replaceFirst('#', 'FF'), radix: 16)),
      pictures: pics,
      licensedOnly: j['licensedOnly'] as bool? ?? false,
      userPhotos: j['userPhotos'] as bool? ?? false,
      note: j['note'] as String?,
    );
  }
}
