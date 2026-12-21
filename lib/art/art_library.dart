import 'dart:ui' as ui;
import 'dart:ui';

import 'art_kit.dart';
import 'scenes_animals.dart';
import 'scenes_art.dart';
import 'scenes_cities.dart';
import 'scenes_fruits.dart';
import 'scenes_nature.dart';
import 'scenes_vehicles.dart';

typedef ScenePainter = void Function(Canvas c);

/// Registry of the bundled, original artwork. Pictures in
/// `assets/data/categories.json` refer to these by key.
class ArtLibrary {
  ArtLibrary._();

  static const Map<String, ScenePainter> scenes = {
    // Animals
    'cat': sceneCat,
    'dog': sceneDog,
    'elephant': sceneElephant,
    'parrot': sceneParrot,
    'tiger': sceneTiger,
    'fox': sceneFox,
    'owl': sceneOwl,
    'penguin': scenePenguin,
    // Fruits
    'apples': sceneApples,
    'mangoes': sceneMangoes,
    'grapes': sceneGrapes,
    'bananas': sceneBananas,
    'watermelon': sceneWatermelon,
    'strawberries': sceneStrawberries,
    'citrus': sceneCitrus,
    'fruit_party': sceneFruitParty,
    // Vehicles
    'car': sceneCar,
    'train': sceneTrain,
    'plane': scenePlane,
    'bicycle': sceneBicycle,
    'ship': sceneShip,
    'rickshaw': sceneRickshaw,
    'truck': sceneTruck,
    'balloons': sceneBalloons,
    // Nature
    'mountains': sceneMountains,
    'river': sceneRiver,
    'tulips': sceneTulips,
    'beach': sceneBeach,
    'forest': sceneForest,
    'waterfall': sceneWaterfall,
    'desert': sceneDesert,
    'aurora': sceneAurora,
    // Cities and landmarks
    'night_city': sceneNightCity,
    'river_city': sceneRiverCity,
    'palace': scenePalace,
    'clock_tower': sceneClockTower,
    'pagoda': scenePagoda,
    'windmills': sceneWindmills,
    'harbour': sceneHarbour,
    'hill_town': sceneHillTown,
    // Art and festivals
    'rangoli': sceneRangoli,
    'lanterns': sceneLanterns,
    'diyas': sceneDiyas,
    'fireworks': sceneFireworks,
    'kites': sceneKites,
    'mandala': sceneMandala,
    'holi': sceneHoli,
    'shapes': sceneShapes,
  };

  /// Records the scene into a picture scaled to [size].
  static ui.Picture record(String key, Size size) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / kW, size.height / kH);
    final painter = scenes[key];
    if (painter != null) {
      painter(canvas);
    } else {
      canvas.drawRect(const Rect.fromLTWH(0, 0, kW, kH), fill(const Color(0xFF6A45D6)));
    }
    return recorder.endRecording();
  }

  static Future<ui.Image> render(String key, Size size) async {
    final pic = record(key, size);
    final img = await pic.toImage(size.width.round(), size.height.round());
    pic.dispose();
    return img;
  }
}
