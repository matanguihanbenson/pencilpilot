import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/shared/toast/toast_host.dart';

class RefProbe extends ConsumerWidget {
  const RefProbe({super.key, required this.onRef});

  final void Function(WidgetRef ref) onRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    onRef(ref);
    return const SizedBox.shrink();
  }
}

/// Boots the toast host over an empty app and hands back a ref to drive it.
Future<WidgetRef> pumpToastHarness(WidgetTester tester) async {
  WidgetRef? captured;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        builder: (context, child) => ToastHost(child: child ?? const SizedBox.shrink()),
        home: RefProbe(onRef: (ref) => captured = ref),
      ),
    ),
  );
  return captured!;
}
