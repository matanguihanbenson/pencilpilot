import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/theme/app_colors.dart';
import 'package:pencilpilot/app/theme/app_theme.dart';

void main() {
  testWidgets('cards inherit the paper card style from the theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.charcoal(),
        home: const Scaffold(
          body: Card(child: SizedBox(width: 40, height: 40)),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(of: find.byType(Card), matching: find.byType(Material)).first,
    );

    expect(material.color, AppColors.paper);
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppRadii.card));
    expect(shape.side, const BorderSide(color: AppColors.line));
  });
}
