import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/core/ads/ad_config.dart';
import 'package:jigsaw_puzzle/widgets/ads/ad_dialogs.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('full-screen ad is announced with a plain "Advertisement" notice, then closes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => showAdBreakNotice(context), child: const Text('next')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('next'));
    await tester.pump();
    expect(find.text('ADVERTISEMENT'), findsOneWidget);
    expect(find.text('Ad'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
    expect(find.text('ADVERTISEMENT'), findsNothing);
  });

  test('live AdMob units of Jigsaw Puzzle Classic 2D; tests use Google test units', () {
    expect(AdConfig.liveBannerId, 'ca-app-pub-7687233197856980/1041011975');
    expect(AdConfig.liveInterstitialId, 'ca-app-pub-7687233197856980/7810113653');
    expect(AdConfig.liveRewardedId, 'ca-app-pub-7687233197856980/1701513642');
    // Tests and `flutter run` are debug builds: never live ads.
    expect(AdConfig.live, isFalse);
    expect(AdConfig.bannerId, AdConfig.testBannerId);
    expect(AdConfig.childDirected, isTrue);
  });
}
