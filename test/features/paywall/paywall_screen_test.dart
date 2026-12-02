import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/paywall/paywall_screen.dart';
import 'package:pencilpilot/shared/account/sign_in_sheet.dart';

import '../../support/account_fakes.dart';
import '../../support/screen_harness.dart';

void main() {
  testWidgets('the plans are listed with a free column and a Pro column', (tester) async {
    await pumpScreen(tester, const PaywallScreen());

    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Pro'), findsOneWidget);
    for (final label in <String>[
      'Lessons',
      'Photo to sketch',
      'Saved drawings',
      'Template packs',
      'Ad free',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('a guest is asked to sign in before any purchase', (tester) async {
    await pumpScreen(tester, const PaywallScreen());

    final cta = tester.widget<FilledButton>(find.byKey(paywallCtaKey));
    expect(cta.onPressed, isNotNull);
    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(find.text('Purchases open in a later update'), findsNothing);

    await tester.tap(find.byKey(paywallCtaKey));
    await tester.pumpAndSettle();

    expect(find.byKey(signInSheetKey), findsOneWidget);
  });

  testWidgets('a signed-in user is told the purchase comes later, not sold', (tester) async {
    await pumpScreen(
      tester,
      const PaywallScreen(),
      overrides: [signedInOverride()],
    );

    final cta = tester.widget<FilledButton>(find.byKey(paywallCtaKey));
    expect(cta.onPressed, isNull);
    expect(find.text('Purchases open in a later update'), findsOneWidget);
    expect(find.text('Sign in to continue'), findsNothing);

    final restore = tester.widget<TextButton>(find.byKey(paywallRestoreKey));
    expect(restore.onPressed, isNull);
  });
}
