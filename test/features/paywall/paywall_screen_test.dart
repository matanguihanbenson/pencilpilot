import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/features/paywall/paywall_screen.dart';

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

  testWidgets('there is no way to buy yet, and it says why', (tester) async {
    await pumpScreen(tester, const PaywallScreen());

    final cta = tester.widget<FilledButton>(find.byKey(paywallCtaKey));
    expect(cta.onPressed, isNull);
    expect(find.text('Purchases open in a later update'), findsOneWidget);

    final restore = tester.widget<TextButton>(find.byKey(paywallRestoreKey));
    expect(restore.onPressed, isNull);
  });
}
