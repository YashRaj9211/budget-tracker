# 06. Design system

Soft, rounded cards on a grey-green background, with mint and lavender accents and near-black "ink" for emphasis. Older docs describe a "neo-brutalist" style with black borders and hard shadows: that is **out of date**. The source of truth is `web/src/index.css`.

## Colors

Put these in a `ThemeExtension` called `AppColors` and read them with `context.colors.x`. Do not write hex values in widgets.

| Token | Light | Dark | Use |
|---|---|---|---|
| `canvas` | `#D6DDD3` | `#0F120F` | Screen background |
| `surface` | `#EEF0EC` | `#181C18` | Inputs, inner tiles, segmented tabs |
| `card` | `#FFFFFF` | `#212621` | Cards, sheets |
| `ink` | `#1E1E1E` | `#0A0C0A` | Primary buttons, bottom bar, budget card |
| `inkSoft` | `#2A2A2A` | `#151915` | Tiles on ink |
| `fg` | `#1E1E1E` | `#ECEFEA` | Borders and outlines |
| `mint` | `#A8F5A2` | `#A8F5A2` | Accent, active tab, positive chip |
| `mintDeep` | `#2E7D32` | `#6FD875` | Positive text |
| `lavender` | `#AFA0F8` | `#AFA0F8` | Second accent, avatars |
| `lavenderDeep` | `#5B47D6` | `#A596F5` | "Split" and "Lent" text |
| `text` | `#1C1C1C` | `#ECEFEA` | Main text |
| `textMuted` | `#6B706A` | `#9AA096` | Secondary text |
| `textOnInk` | `#FFFFFF` | `#FFFFFF` | Text on ink |
| `textOnInkMuted` | `#9A9F98` | `#9A9F98` | Secondary text on ink |
| `danger` | `#C62828` | `#FF6B6B` | Owed amounts, delete |
| `dangerSoft` | `#FBE3E3` | `#3A1E1E` | Error background |
| `warningSoft` | `#FFF3C4` | `#3A3314` | Warning background |

**Mint and lavender stay light in dark mode.** Text on them is always dark: `#1C1C1C`, muted `#4E544C`.

Do not rely on color alone. Pair it with a sign or word: `+₹50`, "You owe".

## Type

Poppins, weights 400, 500 and 600.

| Style | Size / weight |
|---|---|
| Hero amount | 36 / 500 |
| Detail amount | 28–34 / 600 |
| Card amount | 22–26 / 500 |
| Screen title | 20 / 500 |
| Sheet title | 17 / 500 |
| Section title | 15 / 500 |
| Body | 14 / 400–500 |
| Caption | 12 / 400 |
| Small chip | 11 / 500 |

Support system text scaling up to 1.3 without clipped amounts.

## Shape and spacing

| Item | Value |
|---|---|
| Card radius | 28, nested 20, small rows 16 |
| Sheet radius | 32 on top |
| Buttons, inputs, chips | Fully rounded |
| Card padding | 16–20, nested 12–16 |
| Screen side padding | 12–16 |
| Gap between cards | 12 |
| Input height | 48 |
| Minimum touch target | 48 × 48 |
| Shadows | None on cards; soft on the add button and sheets |

## Shared widgets

Build these first in `core/widgets` and reuse them.

| Widget | Variants and notes |
|---|---|
| `AppCard` | `ink`, `mint`, `lavender`, `light`, `white`; `nested` |
| `AppButton` | `primary` (ink), `secondary` (outline), `accent` (mint), `danger`; loading state; scales to 0.98 when pressed |
| `AppChip` | `positive`, `neutral`, `negative`, `info` |
| `SegmentedTabs` | Surface track, ink for the active tab |
| `AppTextField` | Surface fill, no border, 2 px focus ring |
| `AmountField` | ₹ prefix, maths, live result |
| `AppSheet` | Handle, title, close button, max 90% height, moves above the keyboard |
| `ConfirmSheet` | Title, consequence, danger button, Cancel |
| `AppProgressBar` | 20 px high, mint fill on ink, diagonal hatch on the empty part |
| `InitialsAvatar` | First two letters; color chosen from the **user ID** |
| `CategoryIcon` | Icon and tint from the category table |
| `MonthSwitcher` | Previous, label, next |
| `MoneyText` | Takes paise and a format from `04-domain-rules.md` |
| `ChartCard` | Title, subtitle, icon, empty text |
| `EmptyState`, `ErrorState`, `Skeleton`, `OfflineBanner` | Used on every data screen |

## Bottom bar

A floating ink pill, 60 px high, 16 px from the sides and above the safe area. Five icons; the active one becomes a mint pill with icon and label. It must fit a 360 px wide screen. Icons: Home `house`, Split `sliders`, Friends `user-check`, Analytics `chart-column`, Profile `user`. If the icon package names them differently, use the nearest match.

Web's liquid "+" menu is not needed. Scrollable screens need about 112 px of bottom padding so nothing hides behind the bar.

## Charts

| Series | Color |
|---|---|
| Income | `#8FD1A8` |
| Expense | `#F3A6A6` |
| Savings, actual | `#7C9CD6` |
| Personal, current | `#8ECAE6` |
| Shared | `#B8B5FF` |
| Lent | `#B7E4C7` |
| Ideal pace | `#9AA5B1` |
| Over budget | `#F08A8A` |

Categories use `color` from the API. If it is empty, take the next from: `#8ECAE6 #B8B5FF #FFC8DD #B7E4C7 #FFE5A5 #FFB4A2 #A8DADC #CDB4DB #D4E09B #F6BD60`. Grid lines are `fg` at 10%.

These pastels are weak on white, so always show labels and values next to them.

## Motion

150–300 ms, ease-out. Respect the system "reduce motion" setting. Light haptic on successful save and on destructive confirmation.

## Assets

App icon and logo: `web/public/budget-tracker-icon.svg` and `.png`. The animated mascot (`web/src/components/common/AnimatedLogo.tsx`) is optional; use the static logo in v1.
