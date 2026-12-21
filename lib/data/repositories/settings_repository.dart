import 'package:material_ui/material_ui.dart';

import '../../models/progress_model.dart';
import '../local/local_store.dart';

/// Player preferences. Every change is saved immediately (plan, screen 17).
class SettingsRepository extends ChangeNotifier {
  SettingsRepository(this._store) : settings = GameSettings.fromJson(_store.readMap(_key) ?? const {});

  final LocalStore _store;
  final GameSettings settings;
  static const _key = 'settings';
  static const _tutorialKey = 'seen_tutorial';

  bool get music => settings.music;
  bool get sound => settings.sound;
  bool get vibration => settings.vibration;
  bool get outlines => settings.outlines;

  Future<void> update(void Function(GameSettings s) change) async {
    change(settings);
    notifyListeners();
    await _store.writeJson(_key, settings.toJson());
  }

  bool get seenTutorial => _store.getBool(_tutorialKey);
  Future<void> markTutorialSeen() => _store.setBool(_tutorialKey, true);
}
