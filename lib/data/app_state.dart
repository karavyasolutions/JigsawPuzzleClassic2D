import '../core/ads/ad_manager.dart';
import '../game_engine/services/audio_service.dart';
import 'local/local_store.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/coin_manager.dart';
import 'repositories/progress_repository.dart';
import 'repositories/swap_repository.dart';
import 'repositories/settings_repository.dart';

/// App-wide services, created once by the splash screen.
class AppState {
  AppState._();
  static final AppState instance = AppState._();

  late LocalStore store;
  late CatalogRepository catalog;
  late ProgressRepository progress;
  late SettingsRepository settings;
  late AudioService audio;
  late SwapRepository swap;
  late CoinManager coins;
  final AdManager ads = AdManager();
  bool _ready = false;
  bool get ready => _ready;

  Future<void> init() async {
    if (_ready) return;
    store = await LocalStore.open();
    ads.attachStore(store);
    settings = SettingsRepository(store);
    progress = ProgressRepository(store);
    swap = SwapRepository(store);
    coins = CoinManager(store);
    progress.isBought = coins.isPictureBought;
    catalog = CatalogRepository(store);
    await catalog.load();
    audio = AudioService(settings);
    _ready = true;
    // Sound generation runs in the background; the game is usable meanwhile.
    audio.init();
    // Consent + ad SDK set-up, also in the background. Ads never block play.
    ads.init();
  }
}

AppState get app => AppState.instance;
