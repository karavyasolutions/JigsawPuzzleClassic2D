import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase (android/app/google-services.json). The game never depends on it:
  // if it cannot start, the app still runs normally.
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0B0826),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  // Bundled fonts are under the SIL Open Font License.
  LicenseRegistry.addLicense(() async* {
    for (final f in ['OFL-LilitaOne.txt', 'OFL-Fredoka.txt']) {
      final text = await rootBundle.loadString('assets/fonts/$f');
      yield LicenseEntryWithLineBreaks([f.replaceAll('.txt', '').replaceAll('OFL-', '')], text);
    }
  });
  runApp(const JigsawApp());
}
