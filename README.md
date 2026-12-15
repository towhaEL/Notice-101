# Notice 101

A small school notice board on a single screen. Students see notices, unread ones stand out, and tapping a notice opens it in place and marks it read straight away. If the save fails, the notice goes back to unread and a snackbar offers Retry.

## How to run

Requires Flutter (stable, Dart `^3.11`).

```bash
flutter pub get
dart run build_runner build      # only needed after changing freezed / riverpod / json code
flutter run --flavor development --target lib/main_development.dart
```

`development` serves sample notices from the on-device mock API. `production` serves an empty notice list locally until a real backend is available; neither flavor sends requests to a server. `staging` points at the placeholder URL (`https://api.example.com`).

Build release APKs with:

```bash
flutter build apk --release --flavor development --target lib/main_development.dart
flutter build apk --release --flavor production --target lib/main_production.dart
```

The APKs are written to `build/app/outputs/flutter-apk/` as `app-development-release.apk` and `app-production-release.apk`. Configure `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD`, and `ANDROID_KEYSTORE_PASSWORD` to sign with your own release key.

```bash
flutter test       # all tests (see Testing below)
flutter analyze    # lints (flutter_lints)
dart format lib test
```

### Seeing each state

| State | How to trigger it |
|---|---|
| Loading | Start the app. The mock GET waits **5 s**, so the skeleton stays visible. |
| Empty | In `lib/features/notices/data/data_source/mock/notice_mock_interceptor.dart`, comment out the line under `// Comment out the next line to see the empty state.` and restart. |
| Error | Turn off Wi-Fi and mobile data, then start the app or tap Retry. Turn the connection back on and tap **Retry**. Or use the bug icon → *Fail next load* (debug builds only). |
| Rollback | Bug icon → *Fail next save*, then tap an unread notice or *Mark all read*. The notice opens with a shimmering body skeleton while the save runs, then it reverts to unread, collapses, and a snackbar offers **RETRY** (which reopens it and saves again). |
| All caught up | Pick the **Unread** chip after reading everything. |

The read state persists across restarts. To reset it, clear the app data or reinstall.

## What is built

**Must have**
- Notices load through a repository from a mock API: a Dio interceptor that answers the brief's four endpoints from `assets/mock/notices.json` (12 notices in English and Bangla) after 5 s.
- Filter chips for All / Unread, with an unread count badge on the Unread chip. Pull to refresh.
- Optimistic mark-as-read when a notice opens, and *Mark all read*. Both roll back if the save fails. Double taps are guarded.
- Tapping a notice expands it in place. There is no detail screen. While the read save is in flight, the body shows a shimmer skeleton (the brief's *Notice opened* wireframe). If the save fails, the notice collapses as it rolls back.
- Read state survives an app restart (shared_preferences).
- Loading skeleton, empty view, error view with Retry, and the "You're all caught up" view.
- English and Bangla through easy_localization, with a toggle in the app bar. No hard-coded user text. Numbers and dates use Bangla digits in Bangla.
- Light and dark mode follow the system. All colours and spacing come from `shared/theme/app_theme.dart`.

**Bonus**
- Category filter chips: Exams, Classes, General.

## Architecture

```
lib/
├── main_<flavor>.dart        # entry per flavor → Env subclass → bootstrap
├── app/
│   ├── app.dart              # MaterialApp.router, themes, locales
│   ├── router.dart           # go_router (one route)
│   └── dependencies.dart     # composition root: binds domain interfaces to data impls
├── core/
│   ├── env/                  # flavors + bootstrap (ProviderScope, EasyLocalization)
│   ├── debug/fail_switch.dart# "fail next load/save once" switch
│   ├── helper/relative_time.dart # "2 h ago" / "Yesterday" formatting
│   └── providers/            # SharedPreferences, Connectivity, Dio + its interceptors
├── shared/
│   ├── theme/                # palette, spacing, light/dark ThemeData
│   └── widgets/screen.dart   # template base class: picks portrait/landscape/tablet view
└── features/notices/
    ├── domain/               # Notice entity, NoticeFilter enum, NoticeRepository interface + provider
    ├── data/                 # models (DTOs), remapper, repository impl,
    │                         # data_source/remote/ (Dio) and data_source/mock/ (the mock API interceptor)
    └── presentation/         # Screen → portrait/landscape views, providers (Riverpod), components
```

The dependency rule: presentation imports only `domain/`, `core/` and `shared/`. Screens never import `data/`, and `core/` never imports a feature. The repository provider is declared in `domain/` and bound to `NoticeRepositoryImpl` in `app/dependencies.dart`, which `Env.bootstrap` passes to `ProviderScope.overrides`. In development, `app/dependencies.dart` also adds the mock API interceptor to Dio through `dioInterceptorsProvider`.

**Data flow:** `NoticesScreen` → `NoticesController` (Riverpod `AsyncNotifier`) → `NoticeRepository` (domain) → `NoticeRepositoryImpl` → `NoticeRemoteDataSource` (Dio) → `NoticeMockInterceptor` in development.

The full plan, with every decision and the phase-by-phase build order, is in [docs/PLAN.md](docs/PLAN.md).

## Key decisions

- **Riverpod is the only state and DI tool.** The starter template used get_it/injectable, BLoC and auto_route. The brief asks for Riverpod with codegen, go_router and easy_localization, and `injectable_generator` cannot resolve alongside `riverpod_generator` (analyzer version clash). So I removed get_it, injectable, bloc, auto_route, retrofit and gen-l10n, and kept a single system.
- **The mock API is a Dio interceptor.** The brief suggests a Dio mock adapter and lists dio in the stack, so the one Dio data source runs for real and the interceptor answers it. It never passes a request on, so nothing reaches the network; unknown routes and ids get a 404. It implements the API contract, including `?filter=unread` and `{ updated: n }`. It keeps read flags in memory, so the next GET reflects a save, and writes read IDs to shared_preferences, so they survive a restart. A failed save changes nothing. The flavor only decides whether the interceptor is installed, so the starter template's data source Abstract Factory was removed: with one data source it had nothing to choose between.
- **The error state needs a real connection check.** A local fake never fails when offline, so the mock checks `connectivity_plus` and fails when there is no network. This makes the brief's "turn off the internet" test work.
- **No random errors.** A debug-only switch makes the next load or save fail exactly once.
- **Delays:** loads take 5 s and saves take 0.5 s. The brief says 5 s in "Must have" and about half a second in "Mock API". I used 5 s for loading so the skeleton is visible, and kept saves short so the optimistic UI and rollback feel real. The delay comes before any error, so the skeleton shows before the error view too. Both are constructor parameters, and the tests pass zero.
- **Optimistic updates live in the controller.** It flips `isRead` first, then saves. On failure it restores exactly what it changed. *Mark all read* restores only the notices that were unread before. In-flight IDs (`savingIds`) and a `markingAll` flag make repeat taps no-ops, and the button is disabled while saving. A snackbar with an action stays until it is dismissed, so the "Couldn't mark as read" snackbar closes itself once that change is saved another way (*Mark all read*, or opening the notice again). A save of a different notice leaves it up, because its Retry still applies.
- **Unread filter and opening a notice:** the opened notice stays visible under "Unread" even after it becomes read, so it doesn't vanish while you read it. It drops out when you collapse it or change the filter (`visibleNoticesProvider`).
- **Filtering happens on the client.** One GET loads every notice, and the filters and the badge are worked out in memory, so they never disagree. The mock still supports `?filter=unread`, and it is tested.
- **The filter chips sit inside the list**, so they scroll with it and pull to refresh works over them. They are hidden while loading, on error and when there are no notices, as in the wireframes.
- **Unread doesn't rely on colour alone.** Unread notices have a "New" text label, a bold title and a thicker accent border, and screen readers announce "Unread". Read notices fade to 60 % opacity.
- **Relative times** ("2 h ago", "Yesterday", "Mon") are computed against `server_time` from the response, not the device clock. That is why the API returns it. The brief's sample `published_at` is time-of-day only, so the mock JSON uses full ISO timestamps with the same times. A fixed `server_time` keeps screenshots stable.
- **Failed refresh keeps the list.** If pull to refresh fails while notices are already shown, the list stays and a snackbar says so. The full error view appears only when there is nothing to show.
- **Bottom safe area:** the portrait list scrolls edge to edge behind the gesture bar, and its bottom padding adds the inset so the last card can scroll clear of it. The landscape view wraps its body in `SafeArea` for the notch and the bar.
- **Portrait and landscape views** follow the template pattern: `NoticesScreen extends Screen` returns `NoticesPortraitView` or `NoticesLandscapeView` (filter chips in a side panel). The filter and the opened notice live in `noticesViewProvider`, so they survive rotation. See *Screen layout rules* below.
- **Riverpod auto-retry is disabled**, so a failed load shows the error view and Retry right away instead of retrying silently.

### Screen layout rules

`shared/widgets/screen.dart` picks a view from the window's **width and height**, never the device type or aspect ratio. It is the same logic as the starter template's newer version, without `flutter_screenutil`.

| Window | Layout | Notices shows |
|---|---|---|
| Height < 480 (any phone held sideways) | phone landscape | `NoticesLandscapeView` (filter side panel) |
| Width ≥ 600 (tablet, desktop) | tablet | no tablet view, so it falls back to `NoticesLandscapeView` |
| Width < 600, taller than wide | phone portrait | `NoticesPortraitView` (chips above the list) |

A split-screen or resized window is treated by the size it actually has, so a half-width tablet window gets the phone portrait layout. The old aspect-ratio check sent iPads in landscape to the phone portrait view; that is fixed.

## Testing

`test/` mirrors `lib/`. Each layer is tested with the layer below it mocked (`mocktail`).

| File | Covers |
|---|---|
| `test/core/debug/fail_switch_test.dart` | each flag fails exactly once |
| `test/core/helper/relative_time_test.dart` | every relative-time rule in English and Bangla (Bangla digits), a future time, and "yesterday" less than 24 h ago |
| `test/features/notices/domain/` | the language fallback for title and body; each filter |
| `test/features/notices/data/notice_mock_interceptor_test.dart` | through a real Dio: 12 notices, `?filter=unread`, a read shows on the next GET and survives a restart, `read-all` count, 404s, offline, fail switch for load and save (a failed save changes nothing) |
| `test/features/notices/data/notice_repository_impl_test.dart` | mapping, newest first, saves and errors passed through |
| `test/features/notices/data/notice_model_mapper_test.dart` | snake_case JSON to the entity; an unknown category becomes General |
| `test/features/notices/presentation/notices_controller_test.dart` | load and unread count, refresh, optimistic mark-read, rollback, double tap sends one save, *Mark all read* rollback and double tap |
| `test/features/notices/presentation/notices_view_state_test.dart` | open and collapse, `close` only collapses the notice it names, filter change closes the notice, the opened notice stays under Unread |
| `test/features/notices/presentation/notices_screen_test.dart` | tap expands and marks read, body skeleton while the save runs, a failed save collapses and rolls back, Retry reopens and saves, the failure snackbar closes once *Mark all read* saves the notice, caught-up view, landscape keeps state on rotate, error view and Retry, skeleton, empty view, a failed refresh keeps the list, the list clears the bottom safe area |
| `test/shared/widgets/screen_test.dart` | layout chosen for phone, tablet and split-screen sizes, and the tablet → landscape fallback |

Run one test by name: `flutter test --plain-name "double tap"`.

## What I cut

- Swipe to mark read/unread with undo (bonus).
- Attachment chip for notices with a link (bonus). The data has no links.
- The template's unused parts: splash screen, the example `user` feature, shared widget library, screen-size utilities, theme/locale cubits, Google Fonts (they fetch at runtime, which breaks the offline demo), WebView and the feature/l10n generator scripts.
- Golden tests. The 55 tests cover every layer: core helpers, domain, the mock API and repository, the controller and view state, and the screen.

## With more time

- Swipe actions with undo, and the attachment chip.
- Golden tests in light/dark × en/bn.
- A shimmer on the loading skeleton too (only the opened notice's body skeleton shimmers now).
- Use `?filter=unread` from the server for very long lists, and add pagination.
- Queue failed saves and retry them when the connection comes back, instead of rolling back.
- Bundle a Bangla font (e.g. Noto Sans Bengali) for consistent rendering on all devices.

## Platform notes

- **Android:** the starter template's toolchain was too old for the current Flutter, so it was bumped to Gradle 8.14, AGP 8.11.1 and Kotlin 2.2.20. `flutter build apk --flavor development` builds.
- **iOS:** not built or tested. Run `pod install` in `ios/` first, because plugins were removed.

## Screenshots and recording

All taken on one phone (Android 15, 720 × 1608, system dark mode) with the development flavor in a debug build, which the fail switch needs. *Seeing each state* above explains how to reach each one.

| Screen | File |
|---|---|
| Notices | [`docs/screenshots/01_notices.png`](docs/screenshots/01_notices.png) |
| Notice opening (body skeleton while the save runs) | [`docs/screenshots/02a_notice_saving.png`](docs/screenshots/02a_notice_saving.png) |
| Notice opened (in place) | [`docs/screenshots/02_notice_opened.png`](docs/screenshots/02_notice_opened.png) |
| Save failed (rollback) | [`docs/screenshots/03_rollback.png`](docs/screenshots/03_rollback.png) |
| Loading | [`docs/screenshots/04_loading.png`](docs/screenshots/04_loading.png) |
| Empty | [`docs/screenshots/05_empty.png`](docs/screenshots/05_empty.png) |
| Error | [`docs/screenshots/06_error.png`](docs/screenshots/06_error.png) |
| All caught up | [`docs/screenshots/07_caught_up.png`](docs/screenshots/07_caught_up.png) |

30-second recording: [`docs/recording.mp4`](docs/recording.mp4). Splash and the 5 s skeleton, open a notice (body skeleton, then text; the badge drops to 4), *Fail next save* and open another (it rolls back, collapses, and the snackbar offers Retry), Retry (reopens and saves), *Mark all read*, then the Unread filter shows "You're all caught up".

## AI usage

I used **Claude Code** (Anthropic) throughout, in three sessions.

1. **First build.** It switched the starter template to the brief's stack, wrote a first version of the `notices` feature, mock API, tests and docs, updated the screen template, and explained design choices when I asked.
2. **Rebuild, layer by layer.** It stripped the feature back to a bare template, wrote [docs/PLAN.md](docs/PLAN.md) (architectural decisions first, then one phase per layer), and each phase stopped for my review before I asked for the commit: core (`0776fc2`), domain (`250c415`), data (`ef800f3`), presentation (`4d9dece`), then these docs. This is where the mock moved from a plain fake class to a Dio interceptor.
3. **Cleanup.** The history was squashed into one commit per layer, built from the real snapshots, and stale files were removed.

How the output was checked: after every phase, `flutter analyze`, `dart format --set-exit-if-changed` and `flutter test` were run, and each phase ended with a review checklist from the plan before I asked for the commit. The steps that need a phone (see *Seeing each state*) are checked by hand. I asked it to explain parts I was unsure of, for example why Riverpod replaced get_it/injectable, and what `@Riverpod(keepAlive: true)` does.

[AI_Prompts.md](AI_Prompts.md) lists the prompts to rebuild this project from the scaffold commit with Claude Code, one group per commit. It was written after the fact, so it is a guide rather than a word-for-word record of the prompts I sent.
