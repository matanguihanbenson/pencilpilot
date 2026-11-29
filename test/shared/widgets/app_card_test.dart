import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/theme/app_colors.dart';
import 'package:pencilpilot/app/theme/app_theme.dart';
import 'package:pencilpilot/shared/widgets/app_card.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: AppTheme.charcoal(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('inherits the themed card colour, radius and border', (tester) async {
    await tester.pumpWidget(_host(const AppCard(child: SizedBox(width: 40, height: 40))));

    final material = tester.widget<Material>(
      find.descendant(of: find.byType(AppCard), matching: find.byType(Material)).first,
    );

    expect(material.color, AppColors.paper);
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppRadii.card));
    expect(shape.side, const BorderSide(color: AppColors.line));
  });

  testWidgets('applies the shared card padding around its child', (tester) async {
    await tester.pumpWidget(_host(const AppCard(child: SizedBox(width: 40, height: 40))));

    final padding = find.byWidgetPredicate(
      (widget) => widget is Padding && widget.padding == const EdgeInsets.all(AppSpacing.cardPadding),
    );

    expect(padding, findsOneWidget);
    expect(
      find.descendant(of: padding, matching: find.byType(SizedBox)),
      findsOneWidget,
      reason: 'the child sits inside the padding, not outside it',
    );
  });

  testWidgets('is not tappable until given a tap handler', (tester) async {
    await tester.pumpWidget(_host(const AppCard(child: SizedBox(width: 40, height: 40))));
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('reports taps through the ink layer', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(AppCard(onTap: () => taps++, child: const SizedBox(width: 40, height: 40))));

    await tester.tap(find.byType(AppCard));
    await tester.pump();

    expect(taps, 1);
  });
}
