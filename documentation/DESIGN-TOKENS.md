# 🎨 PICXY Design Tokens

> Single source of truth for the PICXY monochrome design system.
> Applications must consume these tokens — never hardcode inconsistent values.

## 🎨 Color Tokens

| Token | Value | Usage |
|---|---|---|
| `--px-bg-main` | `#080808` | Main background |
| `--px-bg-secondary` | `#151515` | Secondary background |
| `--px-surface-card` | `#1B1B1B` | Cards and panels |
| `--px-surface-inner` | `#202020` | Inner surfaces, inputs |
| `--px-text-primary` | `#F5F5F5` | Primary text |
| `--px-text-secondary` | `#E0E0E0` | Secondary text |
| `--px-accent` | `#FFFFFF` | Accent, focus, active states |
| `--px-border` | `rgba(255,255,255,0.08)` | Hairline borders |
| `--px-overlay` | `rgba(0,0,0,0.6)` | Modals, popovers |
| `--px-shadow` | `rgba(0,0,0,0.5)` | Elevation shadows |

> ❌ Forbidden: blue, purple, pink accents; colorful gradients; random status colors.
> Statuses use **monochrome indicators** (opacity + shape + iconography).

## 🔤 Typography Tokens

| Token | Value |
|---|---|
| `--px-font-family` | `Inter, "Noto Sans", "Vazirmatn", system-ui, sans-serif` |
| `--px-font-size-xs` | `11px` |
| `--px-font-size-sm` | `13px` |
| `--px-font-size-md` | `15px` |
| `--px-font-size-lg` | `18px` |
| `--px-font-size-xl` | `24px` |
| `--px-font-size-hero` | `34px` |
| `--px-font-weight-regular` | `400` |
| `--px-font-weight-medium` | `500` |
| `--px-font-weight-semibold` | `600` |
| `--px-line-height` | `1.45` |

- 🌐 Persian/Arabic fallback: **Vazirmatn** (SIL OFL) after Inter
- ↔️ RTL: layout flips via logical properties (`margin-inline`, `padding-inline`)

## 📐 Spacing Tokens (4px grid)

| Token | Value |
|---|---|
| `--px-space-1` | `4px` |
| `--px-space-2` | `8px` |
| `--px-space-3` | `12px` |
| `--px-space-4` | `16px` |
| `--px-space-5` | `24px` |
| `--px-space-6` | `32px` |
| `--px-space-7` | `48px` |

## 📏 Radius Tokens

| Token | Value |
|---|---|
| `--px-radius-sm` | `6px` |
| `--px-radius-md` | `10px` |
| `--px-radius-lg` | `16px` |
| `--px-radius-xl` | `24px` |
| `--px-radius-full` | `999px` (window controls, pills) |

## 🪜 Elevation Tokens

| Token | Value |
|---|---|
| `--px-elev-0` | none (flat surfaces) |
| `--px-elev-1` | `0 2px 8px rgba(0,0,0,0.35)` |
| `--px-elev-2` | `0 8px 24px rgba(0,0,0,0.45)` |
| `--px-elev-3` | `0 16px 48px rgba(0,0,0,0.55)` (popovers, dock) |

## 🎬 Animation Tokens

| Token | Value |
|---|---|
| `--px-duration-fast` | `120ms` |
| `--px-duration-base` | `220ms` |
| `--px-duration-slow` | `380ms` |
| `--px-ease-standard` | `cubic-bezier(0.2, 0, 0, 1)` |
| `--px-ease-decelerate` | `cubic-bezier(0, 0, 0, 1)` |
| `--px-ease-spring` | `cubic-bezier(0.34, 1.3, 0.64, 1)` |

- ⚡ All settings respect **Reduced Motion** and the animation-intensity preference
- 🔋 Performance-aware: effects degrade automatically on battery saver mode

## 🧩 Component States

| State | Treatment |
|---|---|
| `default` | surface + primary text |
| `hover` | surface +1 lightness step (`rgba(255,255,255,0.06)` overlay) |
| `pressed` | `rgba(0,0,0,0.25)` overlay |
| `focused` | 1px `--px-accent` ring, 40% opacity |
| `disabled` | 40% opacity, no shadow, not interactive |
| `active/toggled` | filled `--px-accent` with inverted `#080808` icon |
