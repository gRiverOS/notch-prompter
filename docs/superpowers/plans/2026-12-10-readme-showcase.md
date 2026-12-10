# README Showcase Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the repository show what the app does in seconds, and show the engineering behind it to anyone who looks closer.

**Architecture:** No application code changes. A looping demo GIF recorded over the notch strip goes at the top of the README, a technical section goes below the existing content, and GitHub topics make the repository findable. One test pins the README's image reference to a file that exists, so the demo cannot silently rot.

**Tech Stack:** `screencapture` for the recording, `ffmpeg` for the GIF, `gh` for topics, XCTest for the link check.

**Spec:** `docs/superpowers/specs/2026-12-10-readme-showcase-design.md`

## Global Constraints

- English throughout the repository.
- The recording covers the panel's strip only, never the full screen.
- The demo uses a script written for the demo, never the author's own saved script.
- The GIF loops, runs roughly six to ten seconds, and must load quickly on a GitHub page. If it is too heavy, reduce scale before duration.
- No change to any file under `NotchPrompter/`.

## Review Focus

- **The GIF is too heavy**, so GitHub serves it slowly or not at all. Task 1 asserts a size ceiling.
- **The recording captures something private.** Task 1 crops to the panel strip and ends with a human looking at the result before anything is committed.
- **The README points at a path that does not exist**, which renders as a broken image on GitHub. Task 2's test pins the reference to a real file.
- **The author's own script is still loaded** when the recording starts, putting personal text in a public asset. Task 1 sets the demo script explicitly and restores afterwards.
- **The GIF reads poorly on GitHub's light and dark themes.** The panel is black with white text, so it carries its own background; Task 1's visual check covers it.

---

### Task 1: Record the demo GIF

**Files:**
- Create: `docs/demo.gif`

**Interfaces:**
- Produces: `docs/demo.gif`, a looping GIF of the panel scrolling, under 2 MB.

- [ ] **Step 1: Save the author's current script so it can be restored**

```bash
defaults read cl.gustavo.NotchPrompter script.text > /tmp/script-backup.txt
defaults read cl.gustavo.NotchPrompter prompter.speed
```

- [ ] **Step 2: Load the demo script and a readable speed**

Set `script.text` to copy written for the demo, in English, that reads naturally as a few scrolling lines and says nothing personal. Set `prompter.speed` to `45`, slow enough to read in a short loop.

- [ ] **Step 3: Find the panel's screen rectangle**

The panel is 560x130 points, centred on the notch and pinned to the top of the screen. Query it rather than assuming, since this machine has more than one display:

```bash
swift -e 'import AppKit; let l = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String:Any]]; for w in l where (w[kCGWindowOwnerName as String] as? String) == "Notch Prompter" { print(w[kCGWindowBounds as String] ?? "") }'
```

- [ ] **Step 4: Start playback and record that rectangle only**

Restart the app so the script reloads, start scrolling with ⌃⌥Space, then record about 10 seconds with `screencapture -v -V 10 -x -R <x,y,w,h>`. Never record without `-R`.

- [ ] **Step 5: Convert to a looping GIF**

Use `ffmpeg` with a generated palette, which keeps white text on black legible at a small file size. Target width 720, 12 to 15 frames per second, infinite loop.

- [ ] **Step 6: Verify size and content**

Run: `ls -l docs/demo.gif` and extract a few frames to look at.
Expected: under 2 MB, the text visibly scrolls, nothing but the panel is in frame, and no personal text appears.

- [ ] **Step 7: Restore the author's script and speed**

Write back the values captured in Step 1 and confirm with `defaults read cl.gustavo.NotchPrompter script.text`.

- [ ] **Step 8: Show the GIF to the human partner before committing**

The design makes this a gate: the author reviews the file, since it is about to become public. Do not commit until they approve it.

- [ ] **Step 9: Commit**

```bash
git add docs/demo.gif
git commit -m "docs: add a demo recording of the panel"
```

---

### Task 2: Put the demo, the technical section and the topics in place

**Files:**
- Modify: `README.md`
- Create: `NotchPrompterTests/ReadmeAssetsTests.swift`

**Interfaces:**
- Consumes: `docs/demo.gif` from Task 1.

- [ ] **Step 1: Write the failing test**

In `NotchPrompterTests/ReadmeAssetsTests.swift`, a test named `testEveryImageTheReadmeReferencesExists` that reads `README.md` from the repository root (derive it from `#filePath`, as `AppIconTests` does), extracts every Markdown image target that is a relative path, skipping `http` ones, and asserts each resolves to a file that exists. A second test, `testTheReadmeShowsTheDemo`, asserts the README references `docs/demo.gif`.

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodegen generate && xcodebuild test -project NotchPrompter.xcodeproj -scheme NotchPrompter -destination 'platform=macOS' 2>&1 | grep -E "ReadmeAssets|Executed [0-9]+ tests"`
Expected: `testTheReadmeShowsTheDemo` fails because the README has no such reference.

- [ ] **Step 3: Put the demo at the top of the README**

Place the image immediately after the one-line description, before the Install section, so it is the first thing a reader sees. Use a relative path so it renders both on GitHub and in a local preview.

- [ ] **Step 4: Add the technical section**

A section near the end, before License, covering in a line or two each: the non-activating `NSPanel` above full-screen apps, Carbon `RegisterEventHotKey` for global shortcuts with no Accessibility permission, the scroll engine behind an injectable clock which is what makes it testable, the test count, and the signed and notarized release pipeline. Write for a reader deciding whether the code is worth their time.

- [ ] **Step 5: Run the tests to verify they pass**

Run: the command from Step 2.
Expected: both tests pass and the suite total rises by two.

- [ ] **Step 6: Set the repository topics**

```bash
gh repo edit gRiverOS/notch-prompter --add-topic macos,swift,swiftui,teleprompter,notch,menubar,open-source
```

- [ ] **Step 7: Commit**

```bash
git add README.md NotchPrompterTests/ReadmeAssetsTests.swift
git commit -m "docs: lead the README with a demo and document the design"
```
