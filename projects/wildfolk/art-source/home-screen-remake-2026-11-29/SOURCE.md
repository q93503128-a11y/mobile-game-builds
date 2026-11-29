# Home Screen Remake Art Sources · 2026-11-29

The six PNGs in this directory are the generated source images used by the Unity Home screen. `assets.json` records the source/Unity file byte counts and SHA-256 hashes. The Unity project uses matching PNG bytes under `client/Assets/Wildfolk/Art/`.

| Source image | Dimensions | Role |
|---|---:|---|
| `home_remake_background.png` | 1672×941 | Full-bleed campsite scenery. It contains no UI, text, or hit targets. |
| `home_remake_wordmark.png` | 1983×793 | Transparent Lowfire flame-and-branch wordmark, used independently of locale. |
| `home_remake_cards.png` | 2172×724 | Three independent illustrated card scenes for Continue, Single Player, and Multiplayer. |
| `home_remake_button_frame.png` | 2172×724 | Transparent wide wooden/metal frame for the primary action, imported as a 9-slice Sprite. |
| `home_remake_tile_frame.png` | 1254×1254 | Transparent square wooden/metal frame for secondary buttons and HUD panels. |
| `home_remake_icons.png` | 1536×1024 | 3×3 atlas of independent action, profile, and footer icons. `HomeMenuAtlasIcon` exposes each cell as a Sprite. |

The images were generated as separate art assets from the approved Home design brief. They are not crops of the screenshot and do not include button labels, currency values, or notification state. All text, live values, interactions, localization, and state changes are composed by Unity UI components. The approved reference and final Unity Game View pixel captures are retained in `../../validation/home-screen-remake-2026-11-29/`.
