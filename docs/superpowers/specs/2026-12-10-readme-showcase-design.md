# README as a showcase — Design

Date: 2026-12-10

## Intent

The repository is the project's shop window. Someone who opens it today reads
that the app hangs from the notch and has to imagine the rest: there is no
image, no demo, and no sign of what is behind the code. This change makes the
README show the app in two seconds and show the engineering to anyone who looks
closer.

## Goals

- A reader understands what the app does within seconds of opening the README.
- The repository is findable through GitHub search.
- A reader evaluating the code finds the decisions behind it without reading
  every file.

## Non-goals

- A project website. It duplicates the README and suits a project that already
  has traction.
- Promotion. Where and when to post is the author's call.
- Any change to the application itself. This is presentation only.

## Anti-goal

The demo must not leak anything private. A full-screen recording captures the
author's other windows, including session and project names.

## Constraints

- English throughout, consistent with the rest of the repository.
- The demo is recorded over the panel's strip only, never the full screen, and
  with a script written for the demo rather than the author's own saved script.
- The GIF has to load quickly on a GitHub page.

## Approaches

Three ways of spending the effort were considered:

1. **The README alone.** A demo, topics, and a technical section. Cheapest, and
   it covers where almost every visit lands. **Chosen.**
2. **README plus a GitHub Pages site.** Looks more finished and gives a URL that
   is not a repository, but duplicates the README and fits a project with
   traction.
3. **README plus ready-made promotion material.** Useful, but it depends on the
   author deciding where to post; it can follow later.

## The parts

- **Demo GIF at the top of the README**, recorded over the notch strip, looping,
  roughly six to ten seconds.
- **Repository topics**: macos, swift, swiftui, teleprompter, notch, menubar,
  open-source.
- **A short technical section**: the non-activating panel that floats above
  full-screen apps, global hotkeys through Carbon with no Accessibility prompt,
  the scroll engine decoupled behind an injectable clock so it is testable, the
  34 tests, and the signing and notarization chain.

## Left to the builder

- The wording of the demo script.
- The exact crop, duration and scale of the GIF. If it is too heavy, reduce
  scale before duration: seeing the text scroll is the point.
