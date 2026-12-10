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
  and what the shortcuts do. The window shows five rows, one per
  `HotKeyCenter.Action`, derived from `Action.allCases` rather than grouped by
  hand (the README's table folds speed up and down into one row). Deriving means
  the window cannot drift from the real bindings or omit a new action.
  `⌃⌥T` is the one that matters most and is never omitted: it is the only way
  out for a user whose menu bar icon is behind the panel.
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

## Decisions settled after review

These came out of a read-through by someone who would have had to guess.

- **The flag is written when the window is shown**, not when its button is
  clicked. Closing it with the red button is a choice, and showing it again on
  every launch would contradict "nothing shown more than once". The cost is
  that a crash before reading it loses the welcome; that is the better trade.
- **Existing users are settled once.** On first launch, if a script is already
  stored, the flag is written true immediately and nothing is shown. Otherwise
  someone who later clears their script would be welcomed to an app they have
  used for months.
- **"No script" means empty after trimming whitespace.** `UserDefaultsStore`
  returns `""` for a key that was never set, so never-set and set-to-empty are
  the same thing and are treated the same.
- **The example script is written to the store at first launch**, not merely
  pre-filled in the editor. The goal is that the first play scrolls something;
  pre-filling only works if the user presses the button, which is precisely
  what they may not do. The panel does not show the example from the first
  moment: the script is padded by the viewport height, so at offset 0 nothing is
  visible and the panel is black until the first play. That is acceptable
  because the example's first paragraph gives the two shortcuts that matter
  (start and stop, and hide the panel if it covers the menu bar icon), so the
  first play reads out the way back in. The welcome window also has a menu item
  to reopen it. The user can replace the example like any other script.
- **The example comes from the String Catalog** like every other string,
  resolved at the moment it is stored. A Spanish system gets the Spanish
  example, and it stays in that language afterwards because it is now the
  user's content, not UI. `LocalizationTests` covers it like the rest.
- **The welcome window activates the app**, the way the editor does. It sits at
  a normal window level and the panel is not moved or hidden. A window that
  does not come forward is a window nobody reads, which defeats the point.
- **The icon is shown as the `MenuBarIcon` template asset**, tinted for the
  current appearance. No new artwork.
- **The first-run decision is a pure function**, separate from the AppKit
  window code, and `hasSeenWelcome` joins `SettingsStore`'s protocol so every
  test double conforms. That is what makes the upgrade and empty-script cases
  testable without launching an app.

## Left to the builder

- The wording of the welcome copy and of the example script, within the
  constraint that the example teaches the shortcuts by being read.
- The window's exact size, within something that fits the four shortcuts
  without scrolling.
