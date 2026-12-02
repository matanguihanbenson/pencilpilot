import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/theme/app_colors.dart';
import 'package:pencilpilot/app/theme/app_theme.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:pencilpilot/features/home/home_screen.dart';
import 'package:pencilpilot/features/library/library_screen.dart';
import 'package:pencilpilot/shared/widgets/brand_header.dart';
import 'package:pencilpilot/shared/widgets/empty_state.dart';

import '../../support/screen_harness.dart';

void main() {
  testWidgets('home carries the mascot beside the tagline', (tester) async {
    await pumpScreen(tester, const HomeScreen());

    expect(find.byType(BrandHeader), findsOneWidget);
    expect(find.byKey(brandMascotKey), findsOneWidget);
    expect(find.text('Pick a picture, trace it, hold a real drawing.'), findsOneWidget);
  });

  testWidgets('the mascot is decoded at its drawn size, not the asset size', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byKey(brandMascotKey));
    final provider = image.image as ResizeImage;

    expect(provider.width, lessThan(640));
  });

  test('the logo yellow is the app accent', () {
    final theme = AppTheme.charcoal();

    expect(theme.colorScheme.primary, AppColors.sunny);
    expect(theme.colorScheme.onPrimary, AppColors.charcoal);
    expect(AppColors.sunny, const Color(0xFFFCD515));
  });

  testWidgets('an empty library shows the mascot', (tester) async {
    await pumpScreen(tester, const LibraryScreen());

    expect(find.text('Library is empty'), findsOneWidget);
    expect(find.byKey(emptyStateMascotKey), findsOneWidget);
  });

  testWidgets('a search with no matches keeps its own icon instead of the mascot', (tester) async {
    final ref = await pumpScreen(tester, const LibraryScreen());
    ref.read(drawingsProvider.notifier).save(title: 'House plant');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zebra');
    await tester.pumpAndSettle();

    expect(find.text('No matches'), findsOneWidget);
    expect(find.byKey(emptyStateMascotKey), findsNothing);
  });
}
