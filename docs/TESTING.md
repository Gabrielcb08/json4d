# Testing

Json4D ships a DUnitX-based test suite that exercises every layer of the architecture — from the raw `System.JSON` adapter up to the typed interface API.

## Framework

- **[DUnitX](https://github.com/VSoftTechnologies/DUnitX)** — vendored under `modules/DUnitX/`.
- The test project is a Delphi 12 VCL application that also runs as a console runner (`--console`).
- Memory leak reporting is opt-in via `--leaks` (combined with `--console`).

## Project layout

```
tests/
└─ Json4D.Tests/
   ├─ Application/
   │  ├─ Json4D.Tests.Application.TJsonValueTest.pas      ← bracket access, navigation, defaults, ToJson
   │  ├─ Json4D.Tests.Application.BuilderTest.pas         ← bracket setter, fluent builder, auto-create
   │  └─ Json4D.Tests.Application.InterfaceProxyTest.pas  ← typed Deserialize<T>/Serialize<T> + attributes
   ├─ Infrastructure/
   │  ├─ Json4D.Tests.Infrastructure.JsonParserTest.pas        ← raw System.JSON adapter
   │  ├─ Json4D.Tests.Infrastructure.JsonPathIndexTest.pas     ← path index behavior
   │  └─ Json4D.Tests.Infrastructure.ArchitectureRegressionTest.pas
   ├─ Performance/
   │  └─ Json4D.Tests.Performance.BenchmarkTest.pas       ← parse + lookup throughput
   ├─ UI/
   │  ├─ Json4D.Tests.UI.MainForm.pas                     ← VCL test runner form
   │  └─ Json4D.Tests.UI.VisualLogger.pas
   ├─ Json4D.Tests.dpr
   └─ Json4D.Tests.dproj
```

## Coverage

The current suite has **92 tests** across the categories below:

- **Parse** — object root, array root, primitives, nested structures, invalid input.
- **Read** — bracket key/index access, deep nesting, mixed arrays/objects, missing-path null safety.
- **Defaults** — implicit conversions, `AsString/AsInteger/AsBoolean/AsFloat/AsCurrency` with explicit defaults.
- **Path API** — dynamic `Path` and `CompilePath`/`Get` consistency.
- **Builder** — bracket setter (auto-create, overwrite, type errors), fluent builder (object/array contexts, `EndObj`/`EndArray`).
- **Path index** — case sensitivity, contains / try-get / count, persistence across mutations.
- **Typed API** — `TJson.Deserialize<T>` / `TJson.Serialize<T>`:
  - Primitives (string/Integer/Boolean/Double).
  - Default-on-missing (type default and `[JsonDefault]`).
  - Attributes (`[JsonName]`, `[JsonIgnore]`, `[JsonRequired]`).
  - Nested interfaces and `TArray<T>` (primitive and interface elements).
  - Setter mutation reflected in `Serialize`.
  - Exact round-trip preserving keys not declared in `T`.
  - Error cases — interface without GUID, etc.
- **Performance** — parse and lookup benchmarks (see [PERFORMANCE.md](PERFORMANCE.md)).

## Running the tests

### Inside the IDE

Open `tests/Json4D.Tests/Json4D.Tests.dproj` in RAD Studio 12 and run (F9). The VCL form lets you tick fixtures and run subsets.

### Headless (CI-friendly)

Build and run with msbuild:

```powershell
# Set Spring4D path if it isn't on your global search paths
$env:Json4D_Spring4DPath = "d:/path/to/spring4d/Source"

# Build
msbuild tests/Json4D.Tests/Json4D.Tests.dproj `
        /t:Build /p:Config=Debug /p:Platform=Win32 /v:minimal

# Run in console mode
tests/Json4D.Tests/build/Win32/Debug/Json4D.Tests.exe --console
```

Expected tail:

```
Done testing.
Tests Found   : 92
Tests Ignored : 0
Tests Passed  : 92
Tests Leaked  : 0
Tests Failed  : 0
Tests Errored : 0
Success: 92 tests passed
```

Exit code is `0` on full success, `1` on any failure — usable directly from CI scripts.

### Flags

| Flag         | Effect                                                                |
| ------------ | --------------------------------------------------------------------- |
| `--console`  | Run the suite as a console process (no VCL form), prints DUnitX log.  |
| `--leaks`    | Enable `ReportMemoryLeaksOnShutdown` (combine with `--console`).      |
| `--pause`    | Wait for ENTER after console output (handy when launching from IDE).  |

## Adding a new test fixture

1. Create a unit under the appropriate folder (`Application/`, `Infrastructure/`, `Performance/`):

   ```delphi
   unit Json4D.Tests.Application.MyFeatureTest;

   interface

   uses
     DUnitX.TestFramework;

   type
     [TestFixture]
     TMyFeatureTest = class
     public
       [Test] procedure DoesTheRightThing;
     end;

   implementation

   uses
     Json4D;

   procedure TMyFeatureTest.DoesTheRightThing;
   begin
     Assert.AreEqual('expected', TJson.Parse('{"x":"expected"}')['x'].AsString);
   end;

   initialization
     TDUnitX.RegisterTestFixture(TMyFeatureTest);

   end.
   ```

2. Add it to **both** `Json4D.Tests.dpr` and `Json4D.Tests.dproj` (in the `<ItemGroup>` of `DCCReference`).
3. Rebuild and run.

## Conventions

- **One assertion per behavior** — prefer focused tests with clear names that read like English sentences (e.g., `Deserialize_JsonRequired_RaisesWhenMissing`).
- **No mocks for `IJsonDocument`** — integration tests against the real parser are cheap and catch more regressions.
- **Performance tests must assert relative behavior**, not absolute thresholds, so they remain stable across machines.
