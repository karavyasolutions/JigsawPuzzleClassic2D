import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/data/app_state.dart';
import 'package:jigsaw_puzzle/data/local/local_store.dart';
import 'package:jigsaw_puzzle/data/repositories/coin_manager.dart';
import 'package:jigsaw_puzzle/widgets/ads/ad_dialogs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<PreviewChoice?> open(WidgetTester tester, String button) async {
    PreviewChoice? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async => result = await showPreviewUnlockDialog(context),
              child: const Text('PREVIEW'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('PREVIEW'));
    await tester.pumpAndSettle();
    expect(find.text('Unlock Puzzle Preview'), findsWidgets);
    expect(
      find.text(
        'Would you like to watch a short video advertisement to view the full puzzle image for free, or use 10 coins?',
      ),
      findsOneWidget,
    );
    expect(find.text('WATCH AD'), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text('USE 10 COINS'), findsOneWidget);
    expect(find.text('CANCEL'), findsOneWidget);
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    expect(find.text('Unlock Puzzle Preview'), findsNothing);
    return result;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    app.coins = CoinManager(await LocalStore.open());
  });

  testWidgets('preview popup: three choices, cancel changes nothing', (tester) async {
    expect(await open(tester, 'CANCEL'), PreviewChoice.cancel);
    expect(app.coins.balance, CoinManager.startBalance);
  });

  testWidgets('preview popup: use coins', (tester) async {
    expect(await open(tester, 'USE 10 COINS'), PreviewChoice.useCoins);
  });

  testWidgets('preview popup: watch ad', (tester) async {
    expect(await open(tester, 'WATCH AD'), PreviewChoice.watchAd);
  });
}
