# PencilPilot

PencilPilot is our own Flutter trace-drawing app. Pick a picture, place it over
the live camera view of a sheet of paper, and trace it by hand with a pencil.
The picture on the screen is a guide; the drawing stays on the paper.

Android first. Everything runs on the device: no account, no backend, and no
photo leaves the phone.

Start as a guest: draw, trace and save without an account. Sign-in is asked for only at
cloud backup or a subscription, and the profile tab shows either your account or the guest
placeholder. Drawings stay on the device either way.

The brand is the chosen logo: a pencil mascot on a paper plane over sunny
yellow, and that yellow is the app's one accent. The launcher icon, the web
icons and the in-app mascot are all generated from the same artwork by
`tool/make_icons.py`, so they cannot drift apart.

## Built so far

Paper mode traces the same outline through thin paper laid on the screen: full brightness, screen awake,
no accidental exit.

- **Home.** The start action, the two ways to make a guide, the plan screen, and
  the drawings saved most recently.
- **Outline studio.** Choose a photo, set how much detail to keep and how thick
  the ink is, convert it to lines on the device, then trace over it. The preview
  follows both sliders.
- **Lessons.** Three step-by-step packs, each ending in a trace session with its
  own guide loaded.
- **Library.** Every saved drawing, searchable, reopenable, and deletable with
  an undo.
- **Gallery.** Saved drawings shown as pages you can swipe through.
- **Settings.** Grid and default opacity for new sessions, clearing drawings,
  the plan screen and the restore entry point.
- **Paywall.** What Pro will include, read only until the store and the server
  check exist.
- **Start tracing.** Needs an outline: with none loaded it opens the studio to
  pick one, and the stage itself asks for one instead of showing a blank sheet.
- **Trace stage.** The template is composited over the stage, panned, scaled and
  turned about its center, and mirrored horizontally, with the transform owned
  by one controller.
- **Live camera preview.** The rear camera is the stage's backdrop once camera
  access is granted, explained in one sentence before the system asks.
- **Lock.** Freezes the outline where it was placed, so it cannot shift while a
  finger rests on the phone. Opacity and the grid stay adjustable while locked.
- **Thirds grid.** A dim guide over the template for judging proportions.
- **Opacity slider.** Fades the guide from 5% to 100% so the drawing beneath it
  stays visible, with the current value shown in the bar.

Where the camera cannot start (the web build, an emulator, a device with no
camera, or a denied permission) the stage falls back to a flat surface and a
paper stand-in, with the failure named by its code, so the screen still works.

Drawings and settings are held in memory for now: the storage library is chosen
in its own spike, and every screen reads one data layer, so that choice swaps an
implementation rather than the screens. Nothing is uploaded.

## Running it

The toolchain is pinned in `pubspec.yaml` (Flutter 3.47.7, Dart 3.13.5) and the
lockfile is committed, so a matching SDK resolves the same packages.

```
flutter pub get
flutter run
```

Android is the shipping target. The web build is a development preview only.

## Tests

```
flutter analyze
flutter test
```

## Quality bar

Every commit in this repository is made with `flutter analyze` clean and the full
`flutter test` suite passing. A run skipped for a commit means no commit.

## Project docs

- `BUILD_REPORT.md`: what each session built, checked and left open.
- `DECISIONS.md`: recorded decisions with their reasons.
- `rules.md`: the durable rule set for this repository.
- `AGENTS.md`: what this app is and how to work on it.
