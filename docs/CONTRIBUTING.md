# Contributing

Thanks for considering a contribution to Json4D. This document covers the guardrails — coding conventions, architectural rules, and the PR checklist — so your work merges cleanly.

## Ground Rules

- **Preserve architectural boundaries.** Outer layers depend only on `Application Contracts`. `Application` never depends on `Infrastructure`. Domain holds only pure types. If your change crosses these boundaries, open an issue first.
- **Add tests for behavioral changes.** Every bug fix, new feature, or behavior tweak needs a DUnitX test that fails before your change and passes after. See [TESTING.md](TESTING.md).
- **Keep methods small and focused.** Split private helpers before logic grows past one screen.
- **Don't introduce dependencies** beyond what's already in `boss.json`. New runtime deps need discussion.
- **Backwards compatibility on the public API** unless explicitly bumping a major/minor version. The public API is what `uses Json4D;` exposes.

## Coding Standards

- **Target:** Delphi 12 (Athens). Earlier versions are not supported.
- **Style reference:** `src/03 - Infrastructure/SystemJson/Json4D.Infrastructure.SystemJson.JsonParser.pas`. Mirror it.
- **Aligned colons** in field, parameter, and local-variable declarations:

  ```delphi
  var
    Document : IJsonDocument;
    Compiler : IJsonPathCompiler;
    Path     : string;
  ```

- **Spaces around `:`** in every type annotation:

  ```delphi
  procedure DoStuff(const AInput : string; AIndex : Integer); ✓
  procedure DoStuff(const AInput: string; AIndex: Integer);   ✗
  ```

- **Attributes on their own line** above the member they decorate:

  ```delphi
  [JsonRequired]
  function cpf : string;
  ```

- **Favor interfaces and explicit dependencies.** Concrete types are confined to Infrastructure and the IoC registrations.
- **No hidden side effects** — no implicit global state, no static `var` accumulators.
- **Do not use exceptions for control flow.** They're for exceptional paths (`EJson4DInterfaceProxyException`, etc.), not branching.

## Naming

- **Interfaces:** `IJsonXxx` (Application Contracts) or `IJson4DXxx` for internal contracts that leak into Presentation (e.g., `IJsonInterfaceProxyInternals`).
- **Classes:** `TJsonXxx` for value/factory/parser classes; `TJsonXxxValue` for `IJsonValue` implementations.
- **Exceptions:** `EJson4DXxxException`, all descending from `EJson4DException`.
- **Attributes:** `JsonXxxAttribute` (Domain layer, publicly exported).
- **Test fixtures:** `TXxxTest`, units named `Json4D.Tests.<Layer>.<XxxTest>.pas`.

## Pull Request Checklist

Before opening a PR:

- [ ] **Builds clean** on Delphi 12 (`packages/Delphi12/Json4D.dproj` and `tests/Json4D.Tests/Json4D.Tests.dproj`).
- [ ] **No new compile warnings** introduced by your code.
- [ ] **All 92+ tests pass** with `Json4D.Tests.exe --console`.
- [ ] **New tests added** for new behavior — naming follows `Method_Scenario_ExpectedResult` (e.g., `Deserialize_JsonRequired_RaisesWhenMissing`).
- [ ] **No layer-rule violations** — verify the `uses` clauses respect the dependency direction.
- [ ] **`docs/CHANGELOG.md` updated** with a one-line entry under `Unreleased` or a new version block.
- [ ] **`docs/ARCHITECTURE.md` updated** if you added/removed/renamed a component.
- [ ] **No generated binaries committed.** `build/`, `__history/`, `*.identcache`, `*.local` stay out (already in `.gitignore`).
- [ ] **No formatting churn** — touch only the lines your feature/fix actually changes.

## Commit Messages

Keep them short, imperative, and focused on the **why**:

```
fix: TJsonObjectValue.SetValue preserves insertion order on overwrite
feat: support [JsonDefault] for Integer/Double getters
docs: clarify round-trip semantics in README
test: cover empty array deserialization to TArray<IContact>
```

Prefixes (`fix`, `feat`, `docs`, `test`, `refactor`, `chore`) help the changelog automation but are not strictly required.

## Reporting Bugs

Open an issue with:

- **Json4D version** (commit or tag).
- **Delphi version** (12 Athens, build number).
- **Minimal repro** — ideally a 10-line `.dpr` that fails.
- **Expected vs actual behavior**.
- **Stack trace** if a crash is involved.

## Suggesting Features

Issues labeled `enhancement` are welcome. Before sending code:

1. Open an issue describing the use case and the proposed API.
2. Wait for a thumbs-up on the approach — saves rework when the design doesn't fit.
3. Send a PR referencing the issue.

The roadmap in the [README](../README.md#roadmap) lists items where contributions are particularly welcome.

## License

By contributing, you agree that your contributions will be licensed under the [MIT License](../LICENSE).
