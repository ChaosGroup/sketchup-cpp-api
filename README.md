# SketchUp C++ API

A C++20 header-only, type-safe wrapper around the SketchUp Ruby API, for writing SketchUp extensions (Ruby C extensions) in C++. Methods that can return `nil` return `std::optional`, methods that return several types return `std::variant`, and methods are only available when the targeted SketchUp version has them.

> **Status:** v2 is being rebuilt from scratch on `feature/v2`. See [docs/v2-plan.md](docs/v2-plan.md) for the plan and progress order. Nothing is usable yet.

## Approach

- The API is **generated** from SketchUp's official YARD stubs ([ruby-api-stubs](https://github.com/SketchUp/ruby-api-stubs)), with an overrides layer for places where the stubs don't match runtime behaviour.
- Generated headers are **committed**, so changes to the generator show up as reviewable diffs. CI fails if the committed output is stale.
- One header set serves every SketchUp version. Methods are guarded by `SKETCHUP_VERSION`, set by the CMake target you link against.

## Supported versions

| SketchUp | Ruby |
|---|---|
| 2021–2023 | 2.7 |
| 2024–2026 | 3.2 |
| 2027 | 3.4 |

Windows (MSVC) and macOS only.

## Building

Requires CMake 3.30+.

```sh
git submodule update --init --recursive
cmake -B build
cmake --build build
ctest --test-dir build
```

## License

See [LICENSE.txt](LICENSE.txt).
