# Bailingu: developer notes

## Architecture map (after Stage 0)

```
lib/
  main.dart            App start, routes, page transitions (tabs instant, others fade/slide)
  strings.dart         New child-facing Cebuano text, collected for native-speaker review
  theme/
    tokens.dart        AppColors, AppSpace, AppRadius, AppBorder, AppShadow, AppText, AppSize, AppMotion
    app_theme.dart     display()/body() text styles + the Material theme
  models/
    word.dart          Word, the 15 starter words (kWords), splitWord()
  services/
    app_state.dart     AppState (stars, built words, custom words, sessions, struggles) + global `app`.
                       MEMORY ONLY (Stage 1 saves it)
    audio.dart         speak(), recording, playback (rewritten in Stage 3)
  widgets/             Shared building blocks. Screens import ONLY widgets/widgets.dart
    toy_button.dart    ToyButton (press-down, semantic label, 48px minimum tap)
    toy_surface.dart   ToySurface / ToyCard / SoftPanel
    layout.dart        PhoneShell (desktop backdrop), ScreenScaffold, ScreenHeader, BottomNav,
                       StatusPanel, ToyLoading, goTo()
    pills.dart         OutlinedStar, StarPill (bounces), ModeChip, RemoveDot
    mascot.dart        Mascot (moods by animation) and BrandLogo
    toy_input.dart, toy_snack.dart, confetti.dart, dashed.dart, word_picture.dart
  screens/             home, games, game, results, words, add_word, progress
```

Rule: screens use tokens (`AppSpace.md`, `AppRadius.lg`...) and shared widgets, not raw numbers.
Stage 0 moved the shared widgets and the obvious repeated decorations onto tokens.
Screens still contain some one-off numbers (icon sizes, text sizes, map positions);
Stage 5 finishes that pass.

## Assets
- `assets/basahay_logo.png` is the logo. The brief said `assets/logo.svg`, but that file does not
  exist in the project; only this PNG does. If you have the SVG, add it and we can switch.
- `assets/mascot.png` is the tarsier.
- Both were NOT declared in `pubspec.yaml`, which is why the paw placeholder always showed. Fixed.

## Bugs found and fixed in Stage 0
1. **Mascot and logo never loaded**: assets not declared in pubspec, so the paw fallback always showed.
2. **Web page said "basahay" / "A new Flutter project" / blue theme**: manifest, title, description,
   colors fixed. Added a cream splash so there is no white flash.
3. **Android label and iOS CFBundleName were lowercase "basahay"**: now "Bailingu". Launcher icons
   regenerated from the logo (Android, iOS, web).
4. **Game: double tap on "Padayon!" on the last word** could finish the game twice (3 stars added
   twice). Guarded.
5. **Game "Pangitaa ang Tunog" (listen mode)** showed only a speaker button and never played the
   word by itself. It now says the word at the start of each round.
6. **Game: "Magpulipuli ta og turno" checkbox** had a 24px tap area. The whole row is tappable now.
7. **Header overflowed with large text** (fixed 68px height). Now a minimum height; text scale
   capped at 1.3x.
8. **Buttons without an action** (the locked Sentence stop) still animated as if pressed. Now they
   don't; the locked stop shows a friendly message.
9. **`main.dart` crashed on a wrong route argument** (`as GameOptions?`). Now checked with `is`.
10. **English text shown to children** ("coming in a later step", "Family Bonding Mode"). Replaced
    with Cebuano.
11. **Default Material snackbars** (dark, English-styled) replaced with the toy-style message.
12. **Tap targets under 48px** (remove X buttons were 42px). Now 48px; icon buttons have
    screen-reader labels.
13. Analyzer: 3 infos removed (unnecessary import, null-aware element).

## Known problems NOT fixed yet (planned stages)
- **Nothing is saved.** Stars (start at a fake 12), built words, custom words and recordings vanish
  on refresh (Stage 1).
- **Recordings** on web are `blob:` URLs that die on refresh; on phones they are in a temp folder the
  OS may clean (Stage 1/3).
- **"Imong tingog" button** in the game help panel is not connected (Stage 3).
- Only 6 of the voice clips exist, so most syllables use the robot voice (Stage 3).
- **Letra and Silaba stops** show a "not ready" message (Stage 4). Sentence stays locked on purpose.
- **The child is called "Ana" everywhere** (progress title, "Turno ni Ana"). Hard-coded (Stage 2: profiles).
- **Progress screen is partly fake**: the "Karon nga stage 2 · Silaba" bar is fixed at 55%, the
  "Silaba" badge on the map is a fixed 12, and "this week" counts only sessions from this run
  (Stage 1, 4).
- **Results screen always says "Bag-ong pulong na-abli!"** even if no new word was unlocked, and the
  family badge text is static.
- The game uses only the first 4 starter words (plus custom words); the other 11 starter words are
  never played (Stage 4: bigger word bank).
- Microphone permission strings missing for Android/iOS (Stage 3).
- Word pictures exist only for dog, cat, horse and house; every other word shows its text on a
  star (Stage 4).
- Rapid taps can start several sounds at once (Stage 3: single-voice AudioService).
- The home map is a fixed 460px box with absolute positions. Looks right at 430px and on desktop;
  still to be checked at 360px on a real phone or emulator (headless Chrome cannot go below ~500px).

## Testing note
`flutter test` uses a very wide placeholder font, so overflow checks there are not reliable.
Check layouts in a browser instead (`flutter run -d web-server`).

## Stage A: redesign (what changed)
- **Scenery**: `widgets/scenery.dart` paints the golden-hour forest (sky, hills, trees, clouds, fireflies). Slow and still when "reduce motion" is on.
- **Tarsier drawn in code** (`widgets/mascot.dart`): blinks, looks around, wiggles ears, cheers, thinks, gets sleepy. The PNG is only used for the app icon.
- **Tab shell** (`screens/main_shell.dart`): the four tabs live in one shell with a floating pill menu. Other screens (game, results, add word) are separate pages.
- **Home map**: illustrated path with 5 landmarks (`widgets/landmarks.dart`). The tarsier hops to the stop you tap. Letra and Silaba say "hapit na" until Stage D. Sentence stays locked.
- **Real data**: stars start at 0; the results screen shows "new words" and the family badge only when true; progress screen uses real sessions (streak, weekly bars, strong and hard syllables). Until Stage B saves data, all of it resets on refresh.
- **Words** is a sticker book (collected vs locked). **Games** explains the family games in solo mode instead of hiding them.
- **Screenshots**: `tools/screenshots.sh` (see `docs/screens/`). Build with `--dart-define=SHOTS=true` to enable test links such as `/#/game?coop=1&fill=1` and `/#/progress?demo=1`. Normal builds ignore these.
- `tools/serve.ps1` serves `build/web` on port 8765 for the screenshots.

## Layout and overflow (fixes after the phone-width report)
- Syllable tiles size themselves from the available width (`_minTile` 68 px); if four will not fit in one row they flow into two centered rows. Labels use `FittedBox(scaleDown)`, one line, no wrap.
- `WeekChart` measures its label boxes with the text scale, so bars never push past the box.
- Test any width/scale with SHOTS builds: `/#/game?word=iring&w=340&ts=1.3`.
- `tools/overflow_sweep.sh` loads every screen at 340/360/390 px and text scale 1.0/1.3 in a DEBUG server and fails on any "RenderFlex overflowed" console message (last run: 102/102 clean).

## Performance (what was slow, what changed)
Measured with `tools/perf_measure.sh` (headless Chrome, release build with `--dart-define=PERF=true`).
- **Debug mode is the big one.** `flutter run -d chrome` (debug) needs about 14 s to the first frame (about 1,000 script files); release needs about 1.1 s. Use `tools/run_demo.ps1` for demos.
- Fonts are bundled (`assets/fonts`, variable Baloo 2 and Nunito, OFL licences beside them); `google_fonts` was removed, nothing is downloaded at start.
- Scenery: still layer (sky, hills, trees) is painted once; clouds and fireflies are a small separate layer. Fireflies 16 to 8 (night 26 to 12).
- All ambient animation (scenery, tarsier, landmark float, Pulse) runs on ONE shared `AmbientClock` (about 30 ticks per second), so each frame is drawn once for all of them, and nothing ticks on hidden tabs.
- Tab shell keeps tabs alive (`IndexedStack`, built on first visit, `TickerMode` pauses hidden ones): scenery is not rebuilt on tab change and Entrance animations play once.
- Logo is decoded at the size shown; unused `mascot.png` is no longer bundled.
- `PerfMonitor` (`services/perf.dart`): after 40 slow frames (over 24 ms) in a row it switches on "light effects" (no fireflies, clouds still, landmarks do not float). Parent can also set `AppSettings.lightPref` (the settings screen arrives in Stage B, next to reduce motion).
- Web renderer: the wasm build (`flutter build web --wasm`) measured the same as the default; no change recommended.

## Fixed phone frame (web)
`AppFrame` (lib/widgets/layout.dart, applied in `MaterialApp.builder`) draws the phone frame at one constant
size, 390 x 844 (`AppSize.frameWidth/frameHeight`), centered. It gives the app a fixed `MediaQuery` (no insets), so
screens, dialogs, the keyboard, scrollbars and text size cannot resize it. Only a smaller browser window scales
the whole frame down, uniformly. Not on web (real phones): the app fills the screen. The old `?w=` narrow-width
test link was removed, so `tools/overflow_sweep.sh` now ignores its `w` value.
