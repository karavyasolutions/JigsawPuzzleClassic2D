import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/widgets/ads/ad_dialogs.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (feature, cost) in [('Preview', 30), ('Hint', 10)]) {
    testWidgets('$feature: "not enough coins" popup text and earn option', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showGameMessage(
                  context,
                  title: 'Not enough coins!',
                  message: 'Not enough coins! You need $cost coins to use $feature.',
                  okLabel: 'LATER',
                  actionLabel: 'WATCH AD & EARN 10',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Not enough coins! You need $cost coins to use $feature.'), findsOneWidget);
      expect(find.text('WATCH AD & EARN 10'), findsOneWidget);
      await tester.tap(find.text('LATER'));
      await tester.pumpAndSettle();
      expect(find.text('Not enough coins!'), findsNothing);
    });
  }

  group('confirmation popup before Preview / Hint', () {
    Future<PaidHelpChoice?> pick(WidgetTester tester, String button, {int cost = 10}) async {
      PaidHelpChoice? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await showPaidHelpDialog(
                  context,
                  title: 'Need a Hint?',
                  question: 'Use $cost coins for a hint?',
                  icon: Icons.lightbulb_rounded,
                  color: Colors.orange,
                  cost: cost,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Need a Hint?'), findsWidgets);
      expect(find.text('Use $cost coins for a hint?'), findsOneWidget);
      expect(find.text('-$cost'), findsOneWidget);
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('YES pays with coins', (t) async => expect(await pick(t, 'YES, USE 10'), PaidHelpChoice.useCoins));
    testWidgets('WATCH AD INSTEAD', (t) async => expect(await pick(t, 'WATCH AD INSTEAD'), PaidHelpChoice.watchAd));
    testWidgets('NO changes nothing', (t) async => expect(await pick(t, 'NO'), PaidHelpChoice.no));
    testWidgets(
      'preview price 30',
      (t) async => expect(await pick(t, 'YES, USE 30', cost: 30), PaidHelpChoice.useCoins),
    );
  });
}
