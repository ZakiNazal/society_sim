# Society Simulation Engine — Flutter UI

A production-grade Flutter UI system for a societal simulation platform, featuring
four interconnected panels with deep data visualization, state management,
and an operative terminal aesthetic.

---

## Screens

### 1. Gatekeeper — Policy Input Terminal
**File:** `lib/screens/gatekeeper_screen.dart`

The policy entry interface with real-time validation state machine:

| State | Meaning | Visual |
|-------|---------|--------|
| `idle` | Awaiting input | Gray pulse dot |
| `typing` | Text being entered | Blue glow border |
| `validating` | Analyzing (1.2s) | Amber spinner |
| `vague` | Input too ambiguous | Amber + refinement cards |
| `refined` | Refinement selected | Green ready panel |
| `ready` | Policy validated | Green proceed panel |

**Refinement Engine:** If text < 30 chars or contains vague keywords
("what if", "test", "try"), the system surfaces 4 typed refinement
suggestions (ECONOMIC / GOVERNANCE / CRISIS / EXPERIMENTAL).

---

### 2. Control Panel — 8 Simulation Knobs
**File:** `lib/screens/control_panel_screen.dart`

Manual override panel for all 8 simulation parameters:

| Knob | Range | Default | Accent |
|------|-------|---------|--------|
| Tax Rate | 0–100% | 35 | Cyan |
| Welfare Index | 0–100pts | 60 | Green |
| Surveillance | 0–100% | 25 | Red |
| Media Control | 0–100% | 40 | Amber |
| Innovation Rate | 0–100x | 70 | Blue |
| Migration Flow | -100–100k/yr | 15 | Purple |
| Resource Scarcity | 0–100% | 30 | Amber |
| Institutional Trust | 0–100pts | 55 | Green |

**Preset scenarios:** EQUILIBRIUM / AUTHORITARIAN / LIBERTARIAN / COLLAPSE

**Override Mode:** Sliders are locked until Override toggle is activated,
preventing accidental parameter changes. The system stress indicator
updates in real time from: `(Surveillance + (100-Trust) + Scarcity) / 300`.

**Radar Chart:** Custom-painted octagon showing relative knob positions.

---

### 3. Macro Analytics
**File:** `lib/screens/macro_analytics_screen.dart`

Three-tab analytics panel:

**Tab 1 — Sentiment Heatmap**
- 7 sectors × 5 metrics grid
- Color-coded cells: Red = bad, Green = good (inverted for Unrest)
- Sector risk row: computed from Unrest×0.6 + (1-Loyalty)×0.4

**Tab 2 — Inequality Deltas**
- Before/After dual-bar chart for 6 socioeconomic metrics
- Degradation/improvement badges with directional arrows
- Summary panel with worst-affected sector callout

**Tab 3 — Behavior Flows (Sankey)**
- Custom-painted Sankey diagram
- Bezier path flows from population state → outcome state
- Node boxes with flow thickness proportional to percentage

---

### 4. Micro Insights — Anomaly Hunter
**File:** `lib/screens/micro_insights_screen.dart`

Three-column citizen investigation interface:

**Column 1 — Citizen List**
- Filterable list (ALL / CRITICAL / WATCH)
- Per-citizen: mini stress/loyalty/wealth sparkbars
- Color-coded anomaly flag badges

**Column 2 — Citizen Detail**
- Header card with archetype badge
- Metric sliders (stress, loyalty, wealth)
- Circular threat gauge (custom arc painter)
- Internal Monologue panel (collapsible, italic quotes)
- Behavior vector mini bar chart [Stress, Loyalty, Risk, Compliance]

**Column 3 — JSON Output**
- Formatted JSON tree with syntax-colored tokens:
  - Keys → Cyan
  - Strings → Green
  - Numbers → Amber
  - Booleans → Red/Green
  - Arrays → Purple
- Flagged keywords chip list at bottom

---

## Architecture

```
lib/
├── main.dart                    # AppShell + navigation
├── theme/
│   └── app_theme.dart           # Colors, TextTheme, GlassPanel, SectionLabel
├── models/
│   └── sim_models.dart          # SimKnob, Citizen, HeatCell, SankeyFlow + mock data
└── screens/
    ├── gatekeeper_screen.dart   # Policy input + validation state machine
    ├── control_panel_screen.dart # 8 knobs + presets + radar chart
    ├── macro_analytics_screen.dart # Heatmap + deltas + Sankey
    └── micro_insights_screen.dart  # Citizen anomaly hunter
```

---

## Design System

**Aesthetic:** Deep-space operative terminal. Dark background (#060810),
glowing accent borders, monospace typography throughout.

**Font:** Space Mono (fallback: system monospace)

**Color Palette:**
- Background: `#060810`
- Surface: `#0D1017` / `#131820` / `#1A2030`
- Cyan `#00E5FF` — primary interactive
- Green `#00FF9D` — positive/stable
- Amber `#FFB347` — warning/override
- Red `#FF4466` — critical/danger
- Purple `#BB66FF` — internal/cognitive
- Blue `#4488FF` — data/analytics

**Shared Components:**
- `GlassPanel` — tinted surface container with optional glow
- `SectionLabel` — uppercase tracking label
- `DotBadge` — glowing status dot

---

## Setup

```bash
# Install dependencies
flutter pub get

# Add Space Mono font (optional, improves aesthetics)
# Place in assets/fonts/ or use google_fonts package

# Run
flutter run -d macos    # Desktop (recommended, wider layout)
flutter run -d chrome   # Web
flutter run -d <device> # Mobile (responsive but optimized for desktop)
```

---

## Extending

**Adding a new knob:** Add a `SimKnob` to `defaultKnobs` in `sim_models.dart`.
The grid auto-expands.

**Adding a new citizen archetype:** Add a `Citizen` to `mockCitizens`
with `jsonOutput` and `internalMonologue` fields.

**Adding a heatmap metric:** Add to `sentimentMetrics` list and populate
`heatmapData` entries for each district.
