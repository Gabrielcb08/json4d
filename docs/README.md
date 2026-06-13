# Json4D Documentation

Welcome to the Json4D documentation. The main entry points are the project [README](../README.md) (English) and [README.pt-BR](../README.pt-BR.md) (Portuguese summary). This folder holds the deeper material.

## Index

| Document                          | What's inside                                                |
| --------------------------------- | ------------------------------------------------------------ |
| [ARCHITECTURE.md](ARCHITECTURE.md)| Layering, components, parse/read/mutation/typed-API flows.   |
| [TESTING.md](TESTING.md)          | DUnitX framework, fixture layout, running, conventions.      |
| [PERFORMANCE.md](PERFORMANCE.md)  | Indexing strategy, cost model, benchmarks, tuning tips.      |
| [CONTRIBUTING.md](CONTRIBUTING.md)| Coding standards, PR checklist, bug reporting.               |
| [BOSS.md](BOSS.md)                | Install/update via Boss, release workflow, publish checklist.|
| [CHANGELOG.md](CHANGELOG.md)      | Version-by-version change log (mirrors the root one).        |

## Quick links

- **Public API surface** — re-exported via `Json4D.pas`: `TJson`, `TJsonValue`, `Json*Attribute`, exception types.
- **Sample**: [samples/BasicUsage/BasicUsage.dpr](../samples/BasicUsage/BasicUsage.dpr) — runnable end-to-end demo of every feature.
- **Tests**: [tests/Json4D.Tests/](../tests/Json4D.Tests/) — DUnitX test suite (parse, builder, path index, Variant, typed API, performance).

## Project status

Json4D is in **alpha** (`0.1.0-alpha.1`). The public API is stable for the documented features; the [roadmap](../README.md#roadmap) lists what's coming next.

Bug reports and feature requests are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).
