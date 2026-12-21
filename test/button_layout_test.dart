import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/core/theme/app_theme.dart';
import 'package:jigsaw_puzzle/widgets/buttons/button_3d.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('3D buttons lay out in a horizontal scroll row (game tool bar)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Button3D(
                  label: 'HINT (3)',
                  icon: Icons.lightbulb_rounded,
                  color: AppColors.blue,
                  height: 44,
                  onTap: () {},
                ),
                Button3D(label: 'PREVIEW', color: AppColors.purple, height: 44, onTap: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(Button3D).first);
    expect(size.height, 44);
    expect(size.width, inInclusiveRange(60, 300));
  });

  testWidgets('3D buttons still fill a bounded width', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: Button3D(label: 'PLAY', color: AppColors.green, onTap: () {}),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Button3D)).width, 320);
  });
}
