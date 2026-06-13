# Changelog

All notable changes to this project are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0-alpha.1] - 2026-05-16

### Added
- **Typed interface API**: `TJson.Deserialize<T: IInvokable>(const AJson: string): T` and `TJson.Serialize<T: IInvokable>(const AInstance: T): string`. `Deserialize<T>` returns a dynamic proxy (via `System.Rtti.TVirtualInterface`) that responds to getters/setters by routing reads/writes through the indexed `IJsonDocument`. `Serialize<T>` produces the corresponding JSON — preserving original keys when applied to a Json4D proxy.
- **Public RTTI attributes** for annotating consumer interfaces and classes:
  - `[JsonName('key')]` — maps a method to a JSON key different from the Delphi identifier.
  - `[JsonIgnore]` — skipped by `Serialize`; returns the type default on `Deserialize`.
  - `[JsonRequired]` — raises `EJson4DRequiredFieldException` when the key is missing.
  - `[JsonFormat('fmt')]` — custom formatting for `TDateTime`/floats.
  - `[JsonDefault('val')]` — value to use when the key is absent.
- Shared helper `TJsonRttiAttributes` (`Json4D.Domain.Rtti.Attributes`) reusable by consumers who need to build their own RTTI utilities on top of the same attribute set.
- New exceptions: `EJson4DInterfaceProxyException` and `EJson4DRequiredFieldException`.
- DUnitX test fixture `Json4D.Tests.Application.InterfaceProxyTest` covering primitives, defaults, attributes, nesting, arrays (primitives and interfaces), setters, exact round-trip, and error cases.
- Sample `samples/BasicUsage/BasicUsage.dpr` now demonstrates the typed API end-to-end alongside the classic `TJsonValue` API.

### Changed
- `Json4D.pas` re-exports `JsonNameAttribute`, `JsonIgnoreAttribute`, `JsonRequiredAttribute`, `JsonFormatAttribute`, and `JsonDefaultAttribute` — `uses Json4D;` remains the only import required by consumers.

## [0.1.1] - 2026-05-12

### Architecture
- Promoted **every** interface to the sibling folder `02 - Application Contracts`, renaming `Json4D.Domain.Abstractions.*` → `Json4D.Application.Contracts.*`. The Domain layer is now interface-free (only `TJsonValueKind`, `TJsonPath`, exceptions).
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
