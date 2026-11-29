import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hands back a live ref so a test can drive providers through the real scope
/// instead of constructing containers by hand.
class RefProbe extends ConsumerWidget {
  const RefProbe({super.key, required this.onRef});

  final void Function(WidgetRef ref) onRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    onRef(ref);
    return const SizedBox.shrink();
  }
}
