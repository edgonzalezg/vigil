# Product

<!-- impeccable:product-schema 1 -->

## Platform

macos

## Stack

Swift 6 + SwiftUI, Swift Package Manager, macOS 26+ (Liquid Glass APIs). Hexagonal layout: Domain, Application, Infrastructure, App targets. Bundled into a `.app` by a script; no Xcode project.

## Users

Mac users, developers first, who step away from the keyboard during long builds, reading or calls, and need the Mac awake and their chat presence (Microsoft Teams, Slack) green while they are still working.

## Product Purpose

A menu bar utility that keeps the Mac and the display awake on demand, and keeps chat apps from flipping the user to "Away". Success: one click turns it on, presence never goes yellow while it runs, and it never runs when the user did not ask for it.

## Positioning

Sleep-prevention apps stop at power assertions; presence tools only jiggle the mouse. Vigil combines both in one open-source app, with rules (running apps, work hours) that turn it on by themselves.

## Operating Context

Lives in the menu bar; opened many times a day for a one-second toggle, rarely for settings. Runs from login. Dark mode first.

## Capabilities and Constraints

Modules confirmed for v1:
- Awake: prevent system and display sleep, with durations (indefinite, 30 min, 1 h, 2 h, 4 h).
- Presence: simulated input when idle so Teams, Slack and similar apps stay Available. Needs Accessibility permission to post input events.
- Launch at login.
- App rules (auto-on while chosen apps run), work-hours schedule, global hotkey.

Distribution: open source. Notarized Developer ID builds need an Apple Developer account, which is undecided; until then builds are ad-hoc signed.

## Brand Commitments

Name: Vigil. Visual language: Apple Liquid Glass, explicitly requested by the owner. Must not copy Caffeinated's name, icon or look.

## Evidence on Hand

None. No users, metrics or testimonials exist; do not invent them.

## Product Principles

- Off unless asked: every active state is visible in the menu bar icon.
- One click for the common case; settings never block the toggle.
- Honest permissions: say exactly why Accessibility is needed and what breaks without it.
- Native first: system controls, system type, system materials.
