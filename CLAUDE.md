# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Notice 101: a single-screen school notice board, built for an assessment (`Assessment Brief.pdf`). Feature-first Clean Architecture. Requires Dart SDK `^3.11.0`.

Stack required by the brief: flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed, easy_localization (en + bn), mock data only.

## Commands

```bash
flutter pub get
dart run build_runner build                     # after touching freezed / @riverpod / json code
flutter run --flavor development --target lib/main_development.dart   # offline, mock API
flutter test                                    # all tests
flutter test --plain-name "double tap"          # by name
flutter analyze
dart format lib test
```
Generated files (`*.g.dart`, `*.freezed.dart`) are checked in and excluded from analysis. Do not hand-edit them.

## Architecture

- `features/notices/{domain,data,presentation}`.
  - `domain/`: `Notice` and `NoticeFeed` entities (freezed), `enum/notice_category.dart`, `enum/notice_filter.dart`, `NoticeRepository` interface and its `noticeRepositoryProvider`. The provider throws by default and is bound in `app/dependencies.dart`.
  - `data/`: DTOs in `models/` (json_serializable, snake_case via `build.yaml`), `remapper/`, `repository_impl/` (sorts newest first), `data_source/remote/` (`NoticeRemoteDataSource`, Dio) and `data_source/mock/` (`NoticeMockInterceptor`, the mock API).
  - `presentation/`: `NoticesScreen` (extends `shared/widgets/screen.dart` and returns `NoticesPortraitView` / `NoticesLandscapeView`), `providers/notices_view_state.dart` (filter + opened notice, survives rotation), `providers/visible_notices.dart` (filtered list; the opened notice stays visible), `providers/notices_controller.dart` (an `AsyncNotifier` holding the optimistic update and rollback logic), and `components/`.
- Screens never import `data/`. They use domain providers only. `core/` never imports a feature.
- `app/`: `app.dart` (MaterialApp.router, themes, locales), `router.dart` (go_router), `dependencies.dart` (composition root overrides).
- `core/`
  - `env/`: flavors. `Env.bootstrap` sets up `ProviderScope` (retry disabled, overrides) and `EasyLocalization`.
  - `debug/fail_switch.dart`: fails the next load or save once.
  - `helper/relative_time.dart`: localized relative times ("2 h ago", "Yesterday").
  - `providers/`: SharedPreferences, Connectivity, Dio, and `dioInterceptorsProvider` (empty by default, overridden in `app/dependencies.dart`).
- `shared/theme/app_theme.dart`: palette, `AppSpacing`, light and dark `ThemeData`. Take colours and spacing from here.

**Riverpod is the only DI.** get_it/injectable were removed because `injectable_generator` conflicts with `riverpod_generator`.

**Adding an endpoint:** add the call to the Dio data source in `data_source/remote/`, then answer it in the feature's mock interceptor. The interceptor must resolve or reject every request and never call `handler.next`, so nothing reaches the network.

**Mock API:** `NoticeMockInterceptor`, installed on Dio in the development flavor only, answers the brief's 4 endpoints from `assets/mock/notices.json` (12 notices). GET waits 5 s and saves wait 0.5 s, before any error. Unknown routes and ids get a 404. Read flags are kept in memory and persisted to shared_preferences under the `notice_read_ids` key. Calls fail when connectivity_plus reports offline, and once when the debug `FailSwitch` is set.

**Strings:** all user text lives in `assets/translations/{en,bn}.json` and is read with `'key'.tr()`. No hard-coded user text.

## Testing conventions
`test/` mirrors `lib/`. Each layer is tested by mocking the layer beneath it with `mocktail`. Controller tests override `noticeRepositoryProvider` in a `ProviderContainer`. The mock interceptor tests run a real `Dio` with the interceptor, `SharedPreferences.setMockInitialValues` and a mocked `Connectivity`. Widget tests that show translated text must pump `EasyLocalization` around a `MaterialApp` using `context.localizationDelegates` inside `tester.runAsync`, or `.tr()` returns the raw keys.

The build plan and every architectural decision are in `docs/PLAN.md`.
