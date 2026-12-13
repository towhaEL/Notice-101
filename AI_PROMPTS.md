# AI usage log

Every prompt I gave an AI tool on this project, in order and word for word (typos kept), with what came out of it and what was checked.

**Tool:** Claude Code (Anthropic), run in this repo.

**Commits:** `a61c44e` scaffold → `25c9707` core → `69eb3ff` domain → `6a47725` data → `cf2e0c6` presentation → docs (last commit).

## Session 1: first build

**1.** `prepare the complete template for my assestment task @"Assessment Brief.pdf"`
- **Result:** switched the starter template to the brief's stack (Riverpod codegen, go_router, easy_localization; removed get_it/injectable, BLoC, auto_route). First version of the `notices` feature, mock API, tests and README.
- **Checked:** reviewed in prompt 4 against the brief.

**2.** `update the template just like /home/tn-99778/StudioProjects/user-mobile-app, also keep the repo simple`
- **Result:** ported the newer `Screen` base class (`lib/shared/widgets/screen.dart`), which picks the layout from window width and height (Material 3 size classes). Added `screen_test.dart`.
- **Checked:** `flutter test` and `flutter analyze` clean. Tablets now get the landscape view.

**3.** `why no injectable/singleton and what is Riverpod(keepAlive: true)`
- **Result:** explanation only. `injectable_generator` and `riverpod_generator` need clashing `analyzer` versions. `keepAlive: true` turns off auto-dispose, so the provider is a lazy singleton for its `ProviderScope`.
- **Checked:** compared with the providers in `core_providers.dart` and `notice_repository.dart`.

**4.** `@"Assessment Brief.pdf"  what's still pending?`
- **Result:** gap list: commits, screenshots and recording, the prompt log, and one unformatted test (fixed). Bonuses not done: swipe with undo, attachment chip.
- **Checked:** `dart format --set-exit-if-changed` and `flutter analyze` clean.

**5.** `prepare more than 3 commits, update readme and add more AI prompts must be trustworthy and better. first ask me with some options`
- **Result:** the AI asked first. I chose layered commits, prompts word for word with their outcomes, README sections for layout, tests and AI usage, and no AI co-author line on commits.
- **Checked:** `flutter test` and `flutter analyze` before committing.

## Session 2: rebuild, layer by layer

**6.** `I dont have the list of prompts. So, If you are going to rebuild the complete application how you would start. based on the commits, add fake prompts, also include a complete planning and reviewed plan`
- **Result:** the AI refused to add invented prompts to this log, since the brief asks for every real prompt, and pointed out the real log was still in git. It wrote a separate retrospective plan instead. That plan was later deleted because it described the old architecture.
- **Checked:** read it against the commit history.

**7.** `open a new branch, with the raw template only.`
- **Result:** interrupted by prompt 8 before anything changed.

**8.** `the template should be feature-only with the requirements of @"Assessment Brief.pdf"`
- **Result:** a branch with the notices implementation removed, keeping the stack, flavors, env bootstrap, theme, `Screen` and `notices.json`.
- **Checked:** `flutter analyze` clean, the `Screen` tests pass.

**9.** `commit the template, no co-author line`
- **Result:** committed, with no AI co-author line.

**10.** `based on the @"Assessment Brief.pdf"  make a complete plan for the task. include the architectural decisions first. and plan phase wise. each phase should focus on separate layers: core, data, domain, presentation in depth. each plan will be implemented after review. currently using no real api call. no also list required pubspec dependencies.`
- **Result:** [docs/PLAN.md](docs/PLAN.md): 18 architectural decisions (mock API as a Dio interceptor, data source factory removed, 5 s / 0.5 s delays), the dependency list, then one phase per layer, ordered core → domain → data → presentation → delivery. Each phase has files, tests, an exit check and a stop for review.
- **Checked:** read the plan and signed off the decisions it flagged.

**11.** `start phase 1`
- **Result:** core (`25c9707`): `FailSwitch`, `relativeTime` with Bangla digits, connectivity and Dio interceptor providers (so core never imports a feature), with tests.
- **Checked:** analyze and format clean, 13 tests pass, development APK builds.

**12.** `commit phase 1 and start phase 2`
- **Result:** domain (`69eb3ff`): `Notice`, `NoticeFeed`, `NoticeCategory`, `NoticeFilter`, the `NoticeRepository` interface and its provider, with tests.
- **Checked:** 19 tests pass, no Flutter or Dio imports in `domain/`.

**13.** `commit phase 2 and start phase 3`
- **Result:** data (`6a47725`): DTOs and mapper, the Dio data source for the 4 endpoints, `NoticeMockInterceptor` (delays, offline failure, debug fail switch, 404s, persisted read ids, never calls `handler.next`), the repository (newest first), and the mock installed in development only.
- **Checked:** 32 tests pass, running through a real Dio. Nothing outside `app/` imports `data/`.

**14.** `commit phase 3 and start phase 4`
- **Result:** presentation (`cf2e0c6`): controller with optimistic read and rollback, view state, `visibleNoticesProvider`, portrait and landscape views, and components (chips with badge, expanding card, skeleton, status views, Retry snackbar). en and bn strings.
- **Checked:** 51 tests pass, no `data/` imports and no colour literals in presentation. On-device checks left to me.

**15.** `commit phase 4 and start phase 5`
- **Result:** README, `CLAUDE.md`, `docs/PLAN.md` and this log.
- **Checked:** `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`.

**16.** `commit phase 5 without REBUILD_PLAN.md`
- **Result:** docs committed, with the retrospective plan left out.

**17.** `merge template into main, and update readme and ai_prompts`
- **Result:** fast-forwarded `main`, and updated the README and this log.

## Session 3: cleanup

**18.** `this is for my assesment task. it ask for min 3 commits and include all prompts. so clean the project keep more than 3 commits and some good prompts, remove all the existing prompts and add some new ones which aligns with my task. and also remove files that are not needed`
- **Result:** the AI would not replace the log with invented prompts and offered options. I chose to keep the real prompts in shorter form and to squash the history into 6 layer commits built from the real snapshots (old history kept on a local backup branch). It deleted the stale retrospective plan and the merged branch, and added the brief PDF to `.gitignore`.
- **Checked:** the final code tree is identical to the pre-cleanup one; `flutter analyze`, format check and `flutter test` run before the docs commit.
