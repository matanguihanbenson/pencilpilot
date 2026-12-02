import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/app/app_shell.dart';
import 'package:pencilpilot/core/state/account_state.dart';
import 'package:pencilpilot/core/state/catalog_state.dart';
import 'package:pencilpilot/features/account/profile_screen.dart';
import 'package:pencilpilot/features/gallery/gallery_screen.dart';
import 'package:pencilpilot/features/library/library_screen.dart';
import 'package:pencilpilot/shared/account/sign_in_sheet.dart';
import 'package:pencilpilot/shared/toast/toast_queue.dart';

import '../../support/account_fakes.dart';
import '../../support/screen_harness.dart';

void main() {
  testWidgets('a guest sees a login placeholder, not an account', (tester) async {
    await pumpScreen(tester, const ProfileScreen());
    await tester.pumpAndSettle();

    expect(find.text('You are tracing as a guest'), findsOneWidget);
    expect(find.byKey(profileSignInKey), findsOneWidget);
    expect(find.byKey(profileSignOutKey), findsNothing);
    expect(find.text('riv.draws@example.com'), findsNothing);
  });

  testWidgets('signing in with an email fills the profile with the account', (tester) async {
    await pumpScreen(tester, const ProfileScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(profileSignInKey));
    await tester.pumpAndSettle();

    expect(find.byKey(signInSheetKey), findsOneWidget);
    // Google needs the account service, so it is explained and disabled, not a
    // button that fails.
    expect(tester.widget<FilledButton>(find.byKey(signInGoogleKey)).onPressed, isNull);

    await tester.enterText(find.byKey(signInEmailKey), 'Riv.Draws@Example.com');
    await tester.tap(find.byKey(signInContinueKey));
    await tester.pumpAndSettle();

    expect(find.byKey(signInSheetKey), findsNothing);
    expect(find.text('Riv Draws'), findsOneWidget);
    expect(find.text('riv.draws@example.com'), findsOneWidget);
    expect(find.text('Email account'), findsOneWidget);
    expect(find.byKey(profileSignOutKey), findsOneWidget);
    expect(find.text('You are tracing as a guest'), findsNothing);
  });

  testWidgets('an address that cannot be one is explained in the sheet', (tester) async {
    await pumpScreen(tester, const ProfileScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(profileSignInKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(signInEmailKey), 'not-an-address');
    await tester.tap(find.byKey(signInContinueKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter an email address like name@example.com.'), findsOneWidget);
    expect(find.byKey(signInSheetKey), findsOneWidget);
  });

  testWidgets('signing out returns the placeholder and keeps the drawings', (tester) async {
    final ref = await pumpScreen(tester, const ProfileScreen());
    await tester.pumpAndSettle();
    ref.read(drawingsProvider.notifier).save(title: 'House plant');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(profileSignInKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(signInEmailKey), 'riv@example.com');
    await tester.tap(find.byKey(signInContinueKey));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(profileSignOutKey));
    await tester.pumpAndSettle();

    expect(find.text('You are tracing as a guest'), findsOneWidget);
    expect(ref.read(drawingsProvider).where((drawing) => !drawing.isDeleted), hasLength(1));
    expect(ref.read(accountProvider).isSignedIn, isFalse);
  });

  testWidgets('cloud backup asks a guest to sign in before it continues', (tester) async {
    final ref = await pumpScreen(tester, const ProfileScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(profileBackupKey));
    await tester.pumpAndSettle();

    expect(find.byKey(signInSheetKey), findsOneWidget);
    expect(ref.read(toastQueueProvider), isEmpty);

    await tester.enterText(find.byKey(signInEmailKey), 'riv@example.com');
    await tester.tap(find.byKey(signInContinueKey));
    await tester.pumpAndSettle();

    expect(ref.read(accountProvider).isSignedIn, isTrue);
    expect(
      ref.read(toastQueueProvider).map((toast) => toast.message),
      contains('You are signed in. Cloud backup opens when the account service is connected.'),
    );
  });

  testWidgets('the library carries the cloud gate', (tester) async {
    await pumpScreen(tester, const LibraryScreen());

    await tester.tap(find.byKey(libraryBackupKey));
    await tester.pumpAndSettle();

    expect(find.byKey(signInSheetKey), findsOneWidget);
  });

  testWidgets('the gallery carries the cloud gate', (tester) async {
    await pumpScreen(tester, const GalleryScreen());

    await tester.tap(find.byKey(galleryBackupKey));
    await tester.pumpAndSettle();

    expect(find.byKey(signInSheetKey), findsOneWidget);
  });

  testWidgets('a signed-in profile shows the account it was given', (tester) async {
    await pumpScreen(
      tester,
      const ProfileScreen(),
      overrides: [signedInOverride()],
    );
    await tester.pumpAndSettle();

    expect(find.text('Riv Draws'), findsOneWidget);
    expect(find.text('riv.draws@example.com'), findsOneWidget);
    expect(find.byKey(profileSignOutKey), findsOneWidget);
    expect(find.text('You are tracing as a guest'), findsNothing);
  });

  testWidgets('the profile is its own destination in the shell', (tester) async {
    await pumpScreen(tester, const AppShell());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
