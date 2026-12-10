# First run — Design

Date: 2026-12-10

## Intent

Someone who installs Notch Prompter today opens it and sees a black rectangle
reading "Write your script from the menu". Nothing tells them where that menu
is, that global shortcuts exist, or that the app is even running. Worst case
they are stuck: the panel is 560 points wide and can cover the very menu bar
icon they need, and without knowing the shortcuts there is no other way in.

This change makes the first launch hand the user the controls.

## Goals

- After the first launch, the user knows the app is running, where its icon is,
  and what the four shortcuts do.
- A user whose menu bar icon is hidden behind the panel can still work the app.
- The first time they press play, something scrolls.

## Non-goals

- An installer. Homebrew and dragging the app already solve installation, and a
  package installer would ask for an admin password and fight the cask.
- A tour, a tooltip system, or anything shown more than once.
- Changing the panel's size or position. That was settled earlier and stands.

## Anti-goals

- Blocking the app behind a window the user must dismiss. The shortcuts work
  from the first second whether or not the window is ever read.
- Showing the welcome to someone who has been using the app for months. An
  existing script is proof they do not need it.

## Constraints

- English and Spanish, through `Localizable.xcstrings`, like every other string.
- The flag lives in `SettingsStore` beside the existing keys, so it is
  injectable and testable rather than reaching for `UserDefaults` directly.
- macOS 14, SwiftUI, no new dependencies.

## Approaches

1. **A welcome window on first launch.** The standard pattern for menu bar
   apps. It is the only option that covers the stuck case, since it can say
   both where the icon is and that the shortcuts work regardless. **Chosen.**
2. **Teach from the empty panel.** No new interface and no stored state, but
   the panel is 560x130 with 34pt text: two lines fit. Not enough to carry four
   shortcuts and the icon's location, and it never reaches a user whose panel
   is hidden.
3. **Preload an example script that explains the shortcuts.** Elegant, and the
   app demonstrates itself on first play. But it depends on the user knowing
   how to press play, which is exactly what they do not know. **Kept as a
   complement to 1, not as a replacement.**

## The parts

**A welcome window**, opened once on first launch. Not modal, closable, ordinary.
It states that the app is running, shows the menu bar icon so it can be
recognised, says plainly that the panel may be covering it and that the
shortcuts work either way, lists the four shortcuts, and ends with a button
that opens the script editor.

**An example script**, written so that reading it teaches the shortcuts. It is
loaded only when the user has no script at all, so it never overwrites anyone's
work. The welcome window's button opens the editor with it already there, which
means the first play scrolls real text.

**A `hasSeenWelcome` flag** in `SettingsStore`. The window shows when the flag
is false. It is treated as already seen when a script exists, so people
upgrading from an earlier version are not shown a welcome for an app they have
been using.

## Left to the builder

- The wording of the welcome copy and of the example script, within the
  constraint that the example teaches the shortcuts by being read.
- The window's exact size, within something that fits the four shortcuts
  without scrolling.
