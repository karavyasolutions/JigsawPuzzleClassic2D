import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/features/settings/privacy_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('privacy screen shows the full disclaimer and policy', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyScreen()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Disclaimer & Privacy Policy'), findsOneWidget);
    expect(find.text(PrivacyScreen.intro), findsOneWidget);
    for (final s in PrivacyScreen.sections) {
      await tester.scrollUntilVisible(find.text(s.$2), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(s.$1), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.text('© All Rights Reserved'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Thank you for playing! Enjoy responsibly.'), findsOneWidget);
  });
}
