# Changelog

All notable changes to this project are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

> This file mirrors the [root CHANGELOG.md](../CHANGELOG.md). Keep both in sync on every release.

## [0.2.0-alpha.1] - 2026-05-16

### Added
- **Typed interface API**: `TJson.Deserialize<T: IInvokable>(const AJson: string): T` and `TJson.Serialize<T: IInvokable>(const AInstance: T): string`. `Deserialize<T>` returns a `System.Rtti.TVirtualInterface`-backed proxy that maps getters/setters to `IJsonDocument` reads/writes. `Serialize<T>` performs exact round-trip on proxies (preserves keys not declared in `T`) and falls back to an RTTI walk for arbitrary implementations.
- **Public custom attributes**: `[JsonName]`, `[JsonIgnore]`, `[JsonRequired]`, `[JsonFormat]`, `[JsonDefault]`.
- Shared helper `TJsonRttiAttributes` (`Json4D.Domain.Rtti.Attributes`) reusable by consumers building their own RTTI utilities.
- New exceptions: `EJson4DInterfaceProxyException`, `EJson4DRequiredFieldException`.
- DUnitX test fixture `InterfaceProxyTest` covering primitives, defaults, attributes, nesting, arrays, setter, round-trip, and error cases.
- `samples/BasicUsage/BasicUsage.dpr` extended to demonstrate the typed API end-to-end.

### Changed
- `Json4D.pas` re-exports the five public attributes — `uses Json4D;` covers the full surface.

## [0.1.1] - 2026-05-12

### Architecture
- Promoted **every** interface to `02 - Application Contracts`, renaming `Json4D.Domain.Abstractions.*` → `Json4D.Application.Contracts.*`. The Domain layer is now interface-free (only `TJsonValueKind`, `TJsonPath`, exceptions).
- Added infrastructure base class `TJsonValueBase` (shared `IJsonValue` behavior) and domain helper `TJsonPath` (path composition) to remove cross-layer duplication.

### Removed
- Dead use case `ISerializeJsonUseCase` / `TSerializeJsonUseCase`.
- Unused exception types and legacy search paths in `.dproj` files.

### Style
- Unified formatting across all units using `Json4D.Infrastructure.SystemJson.JsonParser.pas` as the reference (aligned colons, spaces around `:`).

## [0.1.0-alpha.1] - 2026-05-12

### Added
- Bracket setter on `TJsonValue` (`Json['k'] := value`) with auto-create of missing parent objects.
- Fluent builder API: `Add`, `AddObj`, `AddArray`, `EndObj`, `EndArray`, with separate overloads for object and array contexts.
- `IJsonDocument.SetPath` exposed so mutations keep the path index in sync.
- 15 new builder/setter tests.

## [0.1.0] - 2026-05-08

- Initial public baseline.
- Fluent API (`TJson`, `TJsonValue`) with key/index/path access.
- Indexed `IJsonDocument` built during parse.
- Compiled path support (`IJsonCompiledPath`, `IJsonPathCompiler`).
- Null-safe behavior for missing paths.
- DUnitX test suites for Application/Infrastructure/Performance.
- Spring4D IoC registration (`TJson4DContainer`).
- Boss packaging metadata.
