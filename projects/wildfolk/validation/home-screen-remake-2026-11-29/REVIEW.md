# Lowfire Home Screen Art/UI Remake · 2026-11-29

**Status: implementation and technical QA complete; final design approval remains with the user.** This pass replaces the Main Menu visual system to follow the attached campsite design. It does not start another screen redesign or change gameplay systems.

## Baseline and protection

- Repository: `q93503128-a11y/mobile-game-builds`, local project `projects/wildfolk/client`.
- `origin/main` at the start: `92ffaa21f68a791b601c173d86d2c28843baaf36`; the local `HEAD` matched after a fresh fetch. The current dev-playbook main read for this work was `6c6f3e0fbb9e223fb2030248fa8db1c9c674a9e4`.
- Unity: `6000.3.19f1` (`7689f4515d75`).
- Existing local work was snapshotted before implementation at `D:\Lowfire-Home-Remake-protection-20261129-start\protection-manifest.json`: 632 protected worktree entries, including 88 pre-existing modified `.meta` files, `DefaultNetworkPrefabs.asset`, and 6 canonical `UserData` files. The Home scene and new Home assets were not among those protected edits.
- QA ran against the disposable clone at `D:\Lowfire-Home-Remake-QA-20261129`, with a unique temporary profile and generated disposable world. The canonical `UserData` files were not used by the capture flow.

## Implementation

The previous `Quiet Woodland` home background and its 86 independently placed scenery objects (87 GameObjects including the root) were removed from `MainMenu.unity`. The replacement scene uses a full-bleed campsite image behind independently interactive Unity UI.

- `HomeScreen.cs` composes the responsive layout, chooses Continue vs. Start New World from `SaveRepository`, and fills the player role, level, gem, and gold HUD from the current profile/economy/save state. A missing value displays an em dash; the UI does not substitute sample currency. The final compact layout gives the profile HUD extra height and assigns separate rows to player name and level.
- `FrontendSceneBuilder.cs` builds the new wordmark, scenery, HUD, primary card, single/multiplayer cards, and existing class/settings/profile/store/achievement/attendance buttons. Their existing button routes remain the source of navigation.
- `StoreScreen.cs` now refreshes the Home store entry as the localized store title only. The actual balance is displayed once in the top HUD, so the footer no longer reads as `Gem Store · —` when no economy balance is available. The store view itself was not redesigned.
- `EconomyScreen.cs` exposes the current cached balance and actual achievement/attendance availability to the Home HUD. Existing screens remain in their current layout.
- The no-save helper was shortened to “No saved world / 저장된 세계 없음”. The Start New World primary label already states the action and the previous long line crowded it at 844×390.
- Runtime text remains Unity `Text` and localization content. The six PNGs are separate background, card-art, frame, icon-atlas, and wordmark assets; no complete screenshot is embedded behind transparent buttons.

## Generated and replaced art

Source PNGs and byte/hash manifest: [`art-source/home-screen-remake-2026-11-29/`](../../art-source/home-screen-remake-2026-11-29/).

| Unity art asset | Size | Use |
|---|---:|---|
| `home_remake_background.png` | 1672×941 · 2,233,329 bytes | Separate campsite background |
| `home_remake_cards.png` | 2172×724 · 2,649,144 bytes | Three scene illustrations for main actions |
| `home_remake_button_frame.png` | 2172×724 · 711,047 bytes | Wide 9-slice frame |
| `home_remake_tile_frame.png` | 1254×1254 · 1,073,263 bytes | Square 9-slice frame for tiles/HUD |
| `home_remake_icons.png` | 1536×1024 · 2,183,414 bytes | 3×3 action icon atlas |
| `home_remake_wordmark.png` | 1983×793 · 1,527,485 bytes | Locale-independent Lowfire wordmark |

Total Unity PNG art: **10,377,682 bytes**. The importer uses Sprite settings and defined 9-slice borders for both frames. The menu labels, currencies, badges, and button hit areas are real UI elements.

## Reference comparison

![Approved reference](reference-approved-home.png)

![Unity Game View, saved world, Korean, 844×390](captures/final/saved-ko-844x390.png)

![Unity Game View, saved world, Korean, 1280×720](captures/final/saved-ko-1280x720.png)

The implementation follows the reference’s left-side Lowfire brand/campsite and right-side action-card hierarchy, with top profile/economy information and separate bottom utilities. Pixel review found that the initial CTA title/subtitle and compact profile rows were too close; the final layout separates those rows and gives the compact HUD more vertical room. The earlier footer and CTA collisions are retained as before evidence: [`footer-overlap-saved-ko-844x390.png`](captures/before/footer-overlap-saved-ko-844x390.png) and [`footer-overlap-saved-ko-1280x720.png`](captures/before/footer-overlap-saved-ko-1280x720.png). At all three requested view sizes, both CTA lines now sit within their frame without colliding, and the profile name and level remain separate.

Visible differences remain for design review:

1. The generated background is more painterly, detailed, and saturated than the reference’s simpler outlined illustration. Its campsite composition is similar, but the individual trees, tent, fire, and path are newly generated artwork rather than a pixel-matched redraw.
2. The new wood/metal frames are thinner and more ornate than the reference’s heavier angular dark borders. Card scenes are more detailed and include small survivor figures, while the reference uses simpler landscape art and person/group symbols.
3. The HUD portrait is a generic survivor silhouette, not a rendered character portrait. The currency panels show values only; the reference’s plus affordances are not shown because the current project has no distinct gold purchase flow. The existing Gem Store route remains accessible from its footer button.
4. The screen uses the same composition at 844×390, but the top HUD and action cards necessarily have less physical pixel area than the 1280×720 and 1920×1080 captures. Android device safe-area, DP scaling, and touch targets were not physically tested.

These are observed differences, not claims of exact visual reproduction. Final approval is pending user review.

## Game View visual QA

`HomeRemakeVisualQa` opened the actual MainMenu in Unity Editor Play Mode and captured `ScreenCapture` output after selecting the requested Game View size. The final set (`final11`) includes the no-save state and a generated/saved disposable world in Korean and English at 844×390, 1280×720, and 1920×1080. `captures/final/results.json` records dimensions and SHA-256 for all 12 files; all copied capture hashes match the recorded values.

| State | Language | 844×390 | 1280×720 | 1920×1080 |
|---|---|---|---|---|
| No save | Korean | [PNG](captures/final/no-save-ko-844x390.png) | [PNG](captures/final/no-save-ko-1280x720.png) | [PNG](captures/final/no-save-ko-1920x1080.png) |
| No save | English | [PNG](captures/final/no-save-en-844x390.png) | [PNG](captures/final/no-save-en-1280x720.png) | [PNG](captures/final/no-save-en-1920x1080.png) |
| Saved world | Korean | [PNG](captures/final/saved-ko-844x390.png) | [PNG](captures/final/saved-ko-1280x720.png) | [PNG](captures/final/saved-ko-1920x1080.png) |
| Saved world | English | [PNG](captures/final/saved-en-844x390.png) | [PNG](captures/final/saved-en-1280x720.png) | [PNG](captures/final/saved-en-1920x1080.png) |

Original full-resolution PNGs were inspected, not resized thumbnails. Checks covered text/frame collision, CTA subtitle separation, small-button label bounds, localization, background crop, and screen edges. This is a desktop Unity Game View review; it is not physical-device or touch testing.

## Functional regression tests

Unity PlayMode `Wildfolk.Tests.FrontendPlayTests`: **5 passed, 0 failed**. XML: [`tests/frontend-playmode.xml`](tests/frontend-playmode.xml).

- `ActualButtonsStartSaveReturnConfirmCancelAndContinueWithoutDuplicateServices`
- `CampNavigationAndProfileRowsReachTheirRealDestinations`
- `EmptyAndCorruptSaveDisableContinueAndBackupIsValidated`
- `HomeIdleKeepsStaticUiAndNoGameplaySimulation`
- `SharedSettingsAndBilingualLabelsSurviveSceneChanges`

The five focused PlayMode tests were rerun after the final responsive text and HUD changes: **5 passed, 0 failed**. They cover starting and continuing a world, confirmation/cancellation, save recovery, bilingual settings, navigation, and idle Home behavior. The QA test used disposable temporary save files.

## Console and environment notes

- Unity Editor startup logged an `ArgumentOutOfRangeException` from `UnityEditor.Search.SearchDatabase.EnumerateAll`, plus a non-blocking UI Toolkit render-chain trace. Both were Editor startup traces; the scene ran and all 12 captures completed. No project C# compile errors appeared.
- The optional iOS resolver assembly did not load in this Windows Editor because `UnityEditor.iOS.Extensions.Xcode` was unavailable. No iOS/Android build was part of this work.
- Unity Licensing reported that no access token was available for an update, and D3D12 could not query its optional info-queue interface. Neither stopped Editor play, capture, or tests.
- CoplayDev MCP was not available in the active tool session; Unity Editor CLI/execute-method workflow was used instead.
- No Android device, physical touch input, safe-area cutout, or installed production economy backend was tested.

## Protected local state and data

Final protected-manifest verification: **PASS**. All 632 protected worktree file hashes match the pre-work snapshot, including all 88 pre-existing modified `.meta` files. All 6 canonical `UserData` SHA-256 hashes match the snapshot. The protected files and save data are excluded from this commit.

The Unity Test Runner updated `C:\Users\skanya\AppData\LocalLow\DefaultCompany\Lowfire\TestResults.xml` during the PlayMode run. That file is a test-result side effect, not one of the six game-save files, and its previous contents were not present in the protection snapshot. The test result used for this report is separately retained above.

## Commit and work time

- Implementation commit pushed to `main`: **ec427608baf4b9c5a12388bb99cca3a08e010b98**.
- Work start (protection snapshot): **2026-11-29 10:49:02 KST**.
- Work end (final QA and implementation push): **2026-11-29 13:36:09 KST**.
- Elapsed: **02:47:06**.
