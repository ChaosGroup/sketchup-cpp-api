# v2: generated, type-safe C++ wrapper for the SketchUp Ruby API

## Context
Start over on `feature/v2` (branched from `main`, pushed). Goal unchanged: type-safe C++20 header-only wrapper over the SketchUp Ruby API. Approach: generate from SketchUp's YARD stubs, with an overrides layer and hand-written escape hatches, and commit the generated output. Work lands as many MRs targeting `feature/v2`, each TDD: tests first (red commit), then implementation. `feature/v2` itself stays green.

Decisions made:
- Supported versions: SketchUp 2021–2027. Ruby 2.7 for 2021–23, 3.2 for 2024–26, 3.4 for 2027. Headers and libs for all three are in `SketchUp/ruby-c-extension-examples` `ThirdParty/`.
- One generated header set. Methods are gated with `#if SKETCHUP_VERSION >= X`, taken from the stubs' `@version` tags.
- No configure-time SketchUp version. Every build defines targets for all versions; `SKETCHUP_VERSION` is set per target, never globally.
- Playground, the in-SketchUp test bundle and the compile checks exist once per version (`playground_2026`, `sketchup_tests_2026`, …).
- Tests that run inside SketchUp are local only. CI does compile/link validation for every version.

Prior art to port from (not copy blindly):
- `vray4sketchup/scripts/launch_sketchup.rb`: launching SketchUp and running Ruby inside it.
- `vray4sketchup/scripts/run_testup.rb` and `testup_runner.rb`: running TestUp.
- The old `feature/yard` branch: the generator skeleton (`generators/*.rb`), `_Types.hpp` (`to_ruby`/`from_ruby`/`protect`), `_Observers.hpp`, and `SketchUpCppAPIConfig.cmake`.

## Additions to the user's list ("what's missing")
1. **C++/Ruby boundary safety.** Policy needed for three hazards:
   - Ruby `longjmp` skipping C++ destructors.
   - C++ exceptions crossing Ruby frames.
   - `VALUE`s stored on the heap (e.g. in `std::vector`) not being seen by GC.

   Also: the Ruby API may only be called from the main thread. This needs to be designed and tested early, because everything generated depends on it.
2. **Generator unit tests.** Fast, run without SketchUp: fixture stubs plus golden output, run under ctest. These carry most of the TDD for the generator.
3. **Drift check.** Developers run `regenerate` after changing the generator, overrides or stubs, and commit the resulting diff for review. CI re-runs `regenerate` and fails if that produces any diff, which catches forgotten regenerations and hand edits to generated files.
4. **Reproducible generation.** Use a `Gemfile`/`Gemfile.lock` that pins `yard`, and pin the stubs submodule to a tag. Make the output deterministic (stable ordering and formatting).
5. **Unattended SketchUp runs.** Several things can block or break a run:
   - mac: SketchUp must be activated or plugins never load.
   - Welcome screen: skipped by passing a template `.skp`.
   - BugSplat crash queue: must be cleared.
   - Save prompt: avoided with `close(true)` before quit.
   - Timeouts and hard kills.
   - Crash detection via `.ips` reports.
6. **Escape hatch for hand-written code.** Iterators/blocks, operators, `Geom` value types and observers need idiomatic hand-written code. The generator skips them or calls into them.
7. **Header granularity.** One header per class/module plus an umbrella header, to keep compile times and diffs manageable.
8. **Releases.** A tag on the branch produces a GitHub release carrying the merged artifact.
9. **AI tooling.** A `.claude/skills/run-in-sketchup` skill wrapping the launcher, so agents can probe actual return values.

## Target layout
```
CMakeLists.txt                 loops over SKETCHUP_VERSIONS (2021–2027) → per-version targets
cmake/SketchUpRuby.cmake       Ruby include/lib lookup per version/platform (mac arch, 2.7-universal quirk)
cmake/SketchUpApp.cmake        SketchUp app path per version (used by debugger props and ctest)
cmake/SketchUpCppAPIConfig.cmake.in + version file (CMakePackageConfigHelpers)
include/SketchUpCppAPI/        hand-written core (_Types, _Protect, _Observers, …)
include/SketchUpCppAPI/generated/   committed generator output (one hpp per class/module)
generator/                     Ruby: parse stubs, apply overrides.rb, emit headers; Gemfile; test/
third_party/                   submodules: ruby-c-extension-examples, ruby-api-stubs, doctest
tools/sketchup_run.rb          launch SketchUp N, run Ruby (file/-e), stream STDOUT, timeout, exit codes
playground/                    playground.cpp + loader .rb
tests/                         doctest C++ tests compiled into a bundle; TestUp TC wrapper; consumer tests
.github/workflows/             build matrix, merge, validate, drift check
CLAUDE.md, README.md, docs/
```

## MR sequence (each targets `feature/v2`)
1. **Reset and docs.**
   - Remove all old code, keeping `LICENSE.txt`.
   - Set up the new layout, submodules under `third_party/`, `.gitignore` and `.clang-format`.
   - Rewrite `CLAUDE.md` and `README.md` for v2.
   - Make CI trigger on `feature/v2`.
2. **CMake core and install.**
   - No version cache variable. A single list `SKETCHUP_VERSIONS` (2021–2027) and a version→Ruby map drive every per-version target.
   - Interface targets `SketchUpCppAPI_<ver>` with alias `SketchUpCppAPI::<ver>` for all of 2021–2027. Each one defines `SKETCHUP_VERSION`, uses C++20, includes the Ruby headers and links Ruby.
   - Install layout:
     - `include/SketchUpCppAPI/…`
     - `ruby/<rubyver>/<mac|win>/{include,lib}`
     - `lib/cmake/SketchUpCppAPI/{Config,ConfigVersion}.cmake`
   - The Config file is hand-written. It creates IMPORTED INTERFACE targets per version and picks the platform at configure time, so a single merged mac+win tree works.
   - Tests (written first):
     - `test_inclusion_<ver>`: compile-only, one per version, so one build checks the headers against all seven versions and their Ruby headers.
     - `test_find_package`: install, then build a consumer project for every version.
3. **SketchUp launcher.** `tools/sketchup_run.rb`, ported from `launch_sketchup.rb`:
   - Arguments: `--version`, `--timeout`, `--file`/`-e`, and an optional result file.
   - Output is printed with `STDOUT` and markers.
   - Unattended-run handling: mac activation, BugSplat cleanup, template `.skp`, `close(true)` then quit or kill, and reporting crash `.ips` files.
   - Distinct exit codes: ok, Ruby error, timeout, SketchUp missing (used as the skip code), crash.
   - Plus the `run-in-sketchup` skill.
   - Tests: launcher self-tests via ctest, e.g. `-e "STDOUT.puts Sketchup.version"`. They are skipped when SketchUp is missing.
4. **Playground.** One shared `playground/playground.cpp`, built as `playground_<ver>` MODULE targets (one per version, IDE folder `playground`), each with its own loader `.rb`. Xcode/VS debugger properties (`XCODE_SCHEME_EXECUTABLE`/`_ARGUMENTS`, `VS_DEBUGGER_COMMAND`/`_ARGUMENTS`) launch that version's SketchUp with `-RubyStartup <loader>`, so picking `playground_2026` and pressing Run just works.
5. **In-SketchUp test harness.**
   - The C++ doctest tests are built into one bundle per version (`sketchup_tests_<ver>`) that exposes `CppTests.list` and `CppTests.run(name)`. Tests can use `#if SKETCHUP_VERSION` for version-specific behaviour.
   - A TestUp `TC_Cpp.rb` defines one minitest method per doctest case.
   - One ctest `sketchup_tests_<ver>` per version runs TestUp through the launcher in that SketchUp (labels allow `ctest -L 2026`). Results are written to a report file as each test finishes. A filter env var allows running a single test.
   - At run time the launcher checks that that SketchUp version and TestUp2 are installed. If not, it prints a clear message and returns the skip code (`SKIP_RETURN_CODE`).
6. **Boundary-safety core.** Hand-written `protect`, error translation, GC-safe `VALUE` holders and a main-thread assert. Tests come first and cover Ruby raise → C++ exception, C++ exception → Ruby error, and GC under stress.
7. **Generator skeleton.**
   - Stub parsing, `overrides.rb`, deterministic emission into `generated/`, and a `regenerate` target that is `EXCLUDE_FROM_ALL`.
   - Golden tests on fixture stubs.
   - The CI drift check.
8. **Generator features.** One MR each, each with generator golden tests plus in-SketchUp tests:
   1. Module functions (`Sketchup.*`).
   2. Classes and instance methods, primitives.
   3. Nil → `optional`, multiple types → `variant`, `Array` → `vector`/`pair`.
   4. Constants and enums.
   5. `@version` gating.
   6. Overloads.
   7. Blocks and iterators (hand-written).
   8. `Geom` value types.
   9. Observers.
   10. Overrides audit, using the launcher to confirm actual return values.
9. **CI.**
   - Matrix: {macos, windows} × {Debug, Release}. A single build covers all versions; then ctest (SketchUp tests skip).
   - Per-OS `install` artifacts, combined by a merge job into one package.
   - Validate job: on each OS, download the merged package and build the consumer project against every `SketchUpCppAPI::<ver>`.
   - Drift check (needs Ruby).
   - A release job on tags.

## Verification
- `cmake -B build && cmake --build build && ctest --test-dir build` passes locally. `sketchup_tests_2024`…`_2027` actually run (installed here with TestUp); 2021–2023 report as skipped.
- Running `playground_2026` (or `_2027`) in Xcode/VS opens that SketchUp with the playground bundle loaded.
- `ruby tools/sketchup_run.rb --version 2026 -e 'STDOUT.puts Sketchup.active_model.class'` prints `Sketchup::Model`. A hang is killed at `--timeout`.
- Changing an override and running `regenerate` shows the expected diff in `generated/`. Committing it makes the CI drift check pass; leaving it out makes the check fail.
- The CI matrix is green. The merged artifact's consumer build passes for every version on mac and Windows.
- Removing TestUp, or running a version that isn't installed, makes that version's SketchUp tests report as skipped with a clear message.
