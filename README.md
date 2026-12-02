# PencilPilot

PencilPilot is our own Flutter trace-drawing app. Pick a picture, place it over
the live camera view of a sheet of paper, and trace it by hand with a pencil.
The picture on the screen is a guide; the drawing stays on the paper.

Android first. Everything runs on the device: no account, no backend, and no
photo leaves the phone.

## Built so far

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
Real template content arrives with the image work.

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
