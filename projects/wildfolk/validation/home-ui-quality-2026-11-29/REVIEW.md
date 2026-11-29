# Lowfire Home UI Quality Review — 2026-11-29

## Result

**Implementation and focused QA: PASS.** Final visual approval remains with the user. The approved campsite background and Lowfire wordmark were not changed. No inventory, crafting, attendance-detail, gameplay, or world-art screen was edited.

The work started from local `main` / `origin/main` at `7ba51ce043e69e28788da12f054c035489d1fe17` (equal after `git fetch origin`). The final validated Unity project is `projects/wildfolk/client`, tested with Unity `6000.3.19f1`.

## Findings and fixes

1. **Profile/HUD:** The lower duplicate Profile action was hidden. The entire existing Survivor panel is now the click target for the existing Profile/Records hub route. Portrait, class name, and level were aligned within the visible frame. Gem and Gold panels use the same height and alignment; new separate 2D currency icons replace the old symbols. Actual economy data and the offline placeholder behavior remain connected.
2. **Play cards:** The source frame PNGs contain transparent top and bottom margins. Text anchors were positioned against the whole sprite rectangle, so the profile name/level and primary title/detail drifted onto those margins. Both runtime layout and the editor builder now use a narrower frame-safe text band. Primary-card artwork is clipped by an alpha-contour mask derived from the existing frame, not by a rectangular mask. A modest dark tint stays inside that mask to improve white-text contrast over the campfire.
3. **Auxiliary actions:** Class and Settings occupy the two-column area left by the removed Profile button. Store, Achievements, and Attendance are icon-first actions with consistent hit bounds and no heavy frames. Notification badges continue to depend on claimable reward state.
4. **Typography and states:** Home UI Text uses SUIT Regular/SemiBold/Bold with consistent roles and Korean/English content. Pressed and disabled colors are distinct; the disabled tint was darkened after the first state capture showed weak contrast.
5. **Independent audit:** Original-pixel review found the transparent-frame text drift, a bright campfire reducing title contrast, and a faint disabled frame. All three were corrected and recaptured. The button text stays in-frame and the masked card art does not leak past its curved frame.

## Art and font assets

- New standalone currency sprites: `client/Assets/Wildfolk/Art/home_remake_currency_gem.png` and `home_remake_currency_gold.png` (separate transparent 2D images).
- Technical masks generated from the existing card/tile frame alpha: `home_remake_button_mask.png` and `home_remake_tile_mask.png`, produced by `client/Assets/Wildfolk/Editor/HomeCardMaskGenerator.cs`. These are clipping masks, not replacement frame artwork.
- Bundled `SUIT-Regular.ttf`, `SUIT-SemiBold.ttf`, `SUIT-Bold.ttf`, and upstream `LICENSE.txt` are in `client/Assets/Wildfolk/Resources/Fonts/SUIT/`. SUIT describes itself as a UI body font and publishes it under SIL OFL 1.1; the license permits bundling/embedding with software subject to its conditions and reserved-name notice. See the [official SUIT repository](https://github.com/sun-typeface/SUIT) and [official license](https://github.com/sun-typeface/SUIT/blob/main/LICENSE).
- Existing brand files are byte-identical to their pre-work hashes: background `08DF37717AF0D094A43DDE6E1F2F25E6EBEC713B3D3F128DC57B57F0792605B8`; wordmark `6C0E541D7EDFB0D1E16E0B4F6CF4BCEFC031817B108F5CAEF506AA7EABA617F3`.

## Game View evidence

Unity generated fourteen original-resolution Game View screenshots in `captures/final/`:

- Twelve normal views: `no-save` and `saved` × Korean and English × 844×390, 1280×720, and 1920×1080.
- `pressed-ko-844x390.png` and `disabled-ko-844x390.png` show button feedback states.

Every normal capture was visually inspected at its original pixel size. The 844×390 and 1280×720 views were checked for text/frame contact, icon overlap, clipping, spacing, readability, and status clarity; 1920×1080 was checked for the same layout and proportional scaling. The pressed and disabled captures were compared against the normal Korean 844×390 view. The disabled frame is now visibly muted while its label remains readable.

The baseline is the prior real Unity capture set in [the Home screen remake review](../home-screen-remake-2026-11-29/captures/final/). For quick comparison: [before — saved Korean 844×390](../home-screen-remake-2026-11-29/captures/final/saved-ko-844x390.png), [after — saved Korean 844×390](captures/final/saved-ko-844x390.png), [before — no-save English 1280×720](../home-screen-remake-2026-11-29/captures/final/no-save-en-1280x720.png), [after — no-save English 1280×720](captures/final/no-save-en-1280x720.png).

![Final saved Korean Home Game View at 844×390](captures/final/saved-ko-844x390.png)

The full capture list and SHA-256 values are in [HomeRemakeVisualQa-results.json](evidence/HomeRemakeVisualQa-results.json). It reports 14/14 captures with exact dimensions and the structural QA checks.

## Regression tests

- `HomeRemakeVisualQa`: **PASS**, 14 captures. Across the twelve normal views it checks the existing profile route, the hidden duplicate action, contour masks, localized labels, screen bounds, non-overlapping touch areas, shared HUD heights, primary text-safe anchors, and distinct Button state colors. It also creates and saves a disposable QA world to verify the enabled Continue state; it does not use the user's save profile.
- `Wildfolk.Tests.FrontendPlayTests` PlayMode: **PASS, 5/5**, final run duration 26.095 seconds. Tests cover starting/continuing and preserving/canceling saves, Settings and Korean/English transitions, Multiplayer navigation, Store/Achievements/Attendance/Class/Profile destinations, button feedback targets, and the actual rendered disabled tint via `CanvasRenderer`.
- Unity generated `evidence/FrontendPlayTests.xml` and the screenshot hash manifest under `evidence/`.
- No Android device test or physical touchscreen test was run. The PlayMode pointer driver and Game View bounds checks are not a substitute for device safe-area/touch verification.

## Preservation and remaining verification

- The 632 pre-existing protected worktree entries were hash-compared with the start snapshot: **0 drift**. They were not staged by this work.
- All six protected `client/UserData` save/economy/profile files match their original size and SHA-256: **0 drift**.
- The final staged change list is restricted to this Home UI work, its Unity asset metadata, documentation, tests, and this validation evidence. No existing protected files were committed.
- Unity startup logged that an access token was initially unavailable, then resolved entitlement and updated the token. This did not block compile, capture, or tests. Online store/economy service behavior and real claimable-reward delivery remain **UNVERIFIED**.
- Unity's test runner also wrote its standard `C:\Users\skanya\AppData\LocalLow\DefaultCompany\Lowfire\TestResults.xml`; that QA artifact was left in place. The six game save-data files remained unchanged.
- Final visual design approval is **PENDING USER REVIEW** of the screenshots above.

GitHub `main` commit SHA and push result are reported in the delivery message after the allowlisted commit is published.
