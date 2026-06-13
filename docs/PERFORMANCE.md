# Performance

Json4D is designed for **read-heavy** workloads where the same document is queried many times after a single parse. This document describes the strategy, the trade-offs, and the benchmarks bundled with the test suite.

## Strategy

1. **Parse pays once, reads pay nothing.**
   - During `TJson.Parse`, the value tree and a **dictionary-backed path index** are built in a single pass.
   - Every object key, every array element, and every nested compound node becomes an entry in the index.
   - Runtime reads (`Json['a']['b'][0]`) compose the target path with `TJsonPath` and perform a **single** dictionary lookup. No recursive tree walks.

2. **Compiled paths amortize string work.**
   - `Json.CompilePath('a.b[0].c')` pre-computes the canonical text and a DJB2 hash, caching them inside an `IJsonCompiledPath`.
   - Subsequent `Json.Get(compiled)` skips path normalization and goes straight to the dictionary.

3. **Null safety is free.**
   - Missing-path reads return a phantom `TJsonValue` whose internal `IJsonValue` is `nil`.
   - `AsString(default)`, `AsInteger(default)`, etc. short-circuit to the default without raising — no try/except cost.

## Cost Model

| Operation                                | Cost                                                                 |
| ---------------------------------------- | -------------------------------------------------------------------- |
| `TJson.Parse` (parses + builds index)    | O(N) where N is the number of JSON nodes — single recursive pass.    |
| `Json['key']`                            | O(1) average (dictionary read) + O(K) for path composition.          |
| `Json.Path('a.b[0].c')`                  | O(1) average dictionary read; path string passed verbatim.           |
| `Json.CompilePath` (first call)          | O(K) — computes hash + caches.                                       |
| `Json.Get(compiled)` (subsequent calls)  | O(1) — bypasses path parsing/normalization.                          |
| `Json.ToJson` / `Json.ToPrettyJson`      | O(N) — single tree walk emitting the JSON text.                      |
| `TJson.Deserialize<T>` (typed API)       | Parse cost + `O(1)` proxy construction; no eager eval of getters.    |
| Getter on typed proxy                    | O(1) path lookup + RTTI dispatch overhead per call.                  |

## Benchmarks

The benchmark suite lives at [tests/Json4D.Tests/Performance/Json4D.Tests.Performance.BenchmarkTest.pas](../tests/Json4D.Tests/Performance/Json4D.Tests.Performance.BenchmarkTest.pas) and runs alongside the rest of the tests.

Reference numbers (Debug build, typical developer laptop, Win32):

| Benchmark                                       | Elapsed   |
| ----------------------------------------------- | --------- |
| Parse 10 000 objects                            | ~109 ms   |
| Dynamic path lookup (10 000 iterations)         | ~2 ms     |
| Compiled path (10 000 iterations)               | ~2 ms     |

> Release builds typically cut these numbers by 2-3×. The benchmark assertions are **relative** — they ensure compiled paths are not slower than dynamic paths — so they remain stable across machines without hard-coded thresholds.

## Expected Behavior

- **`GetItem` operations must not perform recursive tree traversal.** All read paths go through the index — if you measure a recursive scan in a profiler, that's a regression.
- **Compiled path should be faster or statistically equal to dynamic path lookup.** Both ultimately hit the same dictionary; the difference is whether path normalization runs per call or once.
- **Parse is heavier than `System.JSON.ParseJSONValue`** because Json4D walks the tree once more to populate the index. The break-even is typically reached after the **3rd–5th read** on the same document.
- **Mutation cost is bounded.** Bracket setters and the fluent builder both update the index incrementally — they never rebuild the whole tree.

## Tuning Tips

- **Reuse `IJsonCompiledPath`** instances for hot paths (e.g., paths accessed in inner loops or HTTP request handlers). The cache lives on the value, not the document, so keep a reference around.
- **Avoid `ToPrettyJson`** in tight loops — it allocates more than `ToJson`. Reserve it for logging/diagnostics.
- **For the typed API**, prefer accessing nested-interface properties through a local variable rather than re-evaluating the chain. Each `Client.address` call recomputes the sub-proxy.

  ```delphi
  // Less efficient — recomputes Client.address each line:
  Writeln(Client.address.city);
  Writeln(Client.address.state);

  // Preferred — captures the sub-proxy once:
  var Address := Client.address;
  Writeln(Address.city);
  Writeln(Address.state);
  ```

- **Profile before optimizing.** In most apps the JSON layer is not the bottleneck — disk/network I/O dominates.
