---
version: 1
slug: "sources-vigil-app-vigilapp-swift"
primary_target: "Sources/Vigil/App/VigilApp.swift"
related_targets: []
---

Scope: Vigil menu bar extra (native menu) and Settings window. Mode: Operate.
Audience/job: one-second toggle many times a day; occasional rule editing.
Constraints: Apple HIG (menu bar extras show a menu, not a popover; Liquid Glass only on controls/navigation, never on content), macOS 26+, system accent, SF Symbols, title-case menu items.

## Direction contract

THESIS: Vigil is indistinguishable from a first-party macOS menu extra. Refuses the custom glass popover dashboard (rejected by the owner as generic AI UI and against HIG).

OWN-WORLD: System NSMenu rendered in Liquid Glass by macOS; SF Symbol eye family in the menu bar (eye.slash off, eye.fill awake, eye.circle.fill awake + presence). System accent only; no custom palette.

STORY: Status line says whether the Mac is held awake and for how long; Turn On/Off with ⌃⌥⌘V; Keep Awake For submenu; Chat Status and Automatically Stay Awake sections with checkmark toggles; Settings… and Quit Vigil.

FIRST VIEWPORT: Menu order: status line (disabled), Turn On/Off, Keep Awake For ▸, divider, Chat Status section, Automatically Stay Awake section, divider, Settings… ⌘, , Quit Vigil ⌘Q.

FORM: Native macOS menu bar extra; seed: none (pinned) — "hazlo con apple guidelines".

Signature interaction: the menu bar symbol changes state; the status line counts down live.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
