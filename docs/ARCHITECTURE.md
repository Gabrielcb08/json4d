# Architecture

Json4D is built on **Clean Architecture** with four layers and dependencies that always point **inward** — toward the Core and the Contracts. This document covers the layering, the responsibility of each component, the runtime data model, and the flows that connect them.

> **At a glance:** a JSON string is parsed once into an immutable `IJsonDocument` (tree + flat path index). Every public API — fluent, dynamic `Variant`, and typed interface proxy — is a thin Presentation-layer view over that same document.

---

## Principles

- **Clean Architecture** — outer layers depend on inner layers, never the reverse. Concrete implementations depend on **Contracts**, not on each other.
- **Ports & adapters** — every collaboration crosses an interface (`IJsonValue`, `IJsonParser`, `IJsonPathIndex`, …). `System.JSON` is an *adapter detail* confined to Infrastructure.
- **No hidden global state** — there is **no IoC container**. The `TJson` facade instantiates the concrete factory/parser/compiler directly and hands back interface references; lifetimes are managed by Delphi's interface reference counting.
- **Parse once, read many** — the cost is paid up front at parse time (full tree + index build) so that reads are O(1) dictionary lookups.

---

## Layering

```
src/
├─ 01 - Core/            ← pure types, exceptions, path helpers (zero dependencies)
│   ├─ Json4D.Core.Types         (TJsonValueKind)
│   ├─ Json4D.Core.Paths         (TJsonPath — Compose / ComposeIndex / Parent / LastKey)
│   └─ Json4D.Core.Exceptions    (EJson4D* hierarchy)
│
├─ 02 - Contracts/       ← every interface / port
│   ├─ IJsonValue · IJsonObjectValue · IJsonArrayValue
│   ├─ IJsonDocument · IJsonPathIndex · IJsonPathIndexFactory · IJsonCompiledPath · IJsonPathCompiler
│   ├─ IJsonParser · IJsonValueFactory
│
├─ 03 - Infrastructure/  ← adapters over System.JSON + the indexing engine
│   ├─ SystemJson/   JsonParser, JsonValueFactory, value types (String/Number/Boolean/Null/Object/Array), JsonValueBase
│   └─ Indexing/     JsonDocument, JsonPathIndex, JsonPathIndexFactory, JsonPathCompiler, JsonCompiledPath
│
└─ 04 - Presentation/    ← everything a consumer touches
    ├─ Facades/        TJson              (Parse, ParseVariant, Deserialize<T>, Serialize<T>, builders)
    ├─ Wrappers/       TJsonValue         (record; fluent bracket navigation, null-safe reads)
    ├─ Variants/       TJsonVariantType   (custom Variant for dynamic dot access)
    ├─ Proxies/        TJsonInterfaceProxy + TJsonInterfaceSerializer (typed API via TVirtualInterface)
    ├─ Serialization/  Attributes ([JsonName], …) + RttiHelper
    └─ Components/      TJson4D            (non-visual VCL component) + Json4D.Reg
```

### Dependency rule

```mermaid
flowchart TD
    subgraph Presentation["04 · Presentation"]
        F["TJson (facade)"]
        W["TJsonValue (wrapper)"]
        V["TJsonVariantType"]
        X["TJsonInterfaceProxy / Serializer"]
        K4["TJson4D (component)"]
    end
    subgraph Infra["03 · Infrastructure"]
        PA["TJsonParser"]
        FA["TJsonValueFactory"]
        DO["TJsonDocument"]
        IX["TJsonPathIndex"]
        CP["TJsonPathCompiler"]
    end
    subgraph Contracts["02 · Contracts (ports)"]
        C1["IJsonValue / Object / Array"]
        C2["IJsonDocument / IJsonPathIndex"]
        C3["IJsonParser / IJsonValueFactory"]
    end
    subgraph Core["01 · Core"]
        T1["TJsonValueKind"]
        T2["TJsonPath"]
        T3["EJson4D* exceptions"]
    end

    Presentation --> Contracts
    Infra --> Contracts
    Contracts --> Core
    Presentation -. "instantiates concretes at runtime" .-> Infra
```

The dashed edge is the only place where Presentation references concrete Infrastructure (the facade `new`s up the parser/factory/compiler). Everything else flows through Contracts.

---

## The runtime data model

A parse produces an **immutable `IJsonDocument`** that holds two views of the same data:

1. a **tree** of `IJsonValue` nodes (objects/arrays/leaves), and
2. a **flat path index** (`IJsonPathIndex`) — a `Dictionary<string, IJsonValue>` mapping every node's canonical path (`""`, `"user"`, `"user.roles[0]"`, …) to that node.

```mermaid
classDiagram
    class IJsonValue {
        <<interface>>
        +Kind() TJsonValueKind
        +Path() string
        +IsNull() / IsObject() / IsArray() / ...
        +AsString(default) / AsInteger(default) / ...
        +ToJson() / ToPrettyJson()
    }
    class IJsonObjectValue {
        <<interface>>
        +GetValue(key) IJsonValue
        +SetValue(key, value)
    }
    class IJsonArrayValue {
        <<interface>>
        +Count() Integer
        +Items(i) IJsonValue
        +Add(value)
    }
    class IJsonDocument {
        <<interface>>
        +Root() IJsonValue
        +FindPath(path) IJsonValue
        +TryFindPath(path, out) Boolean
        +SetPath(path, value)
    }
    class IJsonPathIndex {
        <<interface>>
        +Add(path, value)
        +TryGet(path, out) Boolean
        +Contains(path) Boolean
    }

    IJsonValue <|-- IJsonObjectValue
    IJsonValue <|-- IJsonArrayValue
    IJsonDocument o-- IJsonValue : root tree
    IJsonDocument o-- IJsonPathIndex : flat index
    IJsonPathIndex o-- IJsonValue : path -> node
```

Path strings are produced by **`TJsonPath`** in Core: `Compose(parent, key)` → `parent.key` (or just `key` at the root) and `ComposeIndex(parent, i)` → `parent[i]`. Because the same helper builds both the index keys (at parse) and the lookup keys (at read), every API resolves against the exact same canonical form.

---

## Components

| Layer | Component | Responsibility |
| ----- | --------- | -------------- |
| Core | `TJsonValueKind` | Kind enum (`jvkNull`, `jvkBoolean`, `jvkString`, `jvkNumber`, `jvkObject`, `jvkArray`) |
| Core | `TJsonPath` | Canonical path composition / decomposition helpers |
| Core | `EJson4D*Exception` | Exception hierarchy (`EJson4DParseException`, `EJson4DPathException`, `EJson4DRequiredFieldException`, …) |
| Contract | `IJsonValue` (+ Object/Array) | Polymorphic JSON value ports |
| Contract | `IJsonDocument` | Immutable parsed document with path lookup + `SetPath` |
| Contract | `IJsonParser` | Parser port |
| Contract | `IJsonValueFactory` | Value-tree builder port (also populates the index) |
| Contract | `IJsonPathIndex` / `IJsonPathIndexFactory` | Path → value index + its factory |
| Contract | `IJsonCompiledPath` / `IJsonPathCompiler` | Pre-compiled path + compiler |
| Infrastructure | `TJsonParser` | `System.JSON` adapter — validates, delegates tree build |
| Infrastructure | `TJsonValueFactory` | Recursively builds the value tree and registers every node in the index |
| Infrastructure | `TJsonValueBase` + leaf/compound types | Concrete `IJsonValue` implementations |
| Infrastructure | `TJsonDocument` | Concrete `IJsonDocument` (root + index) |
| Infrastructure | `TJsonPathIndex` | Dictionary-backed path index |
| Infrastructure | `TJsonPathCompiler` | Compiled-path cache (DJB2 hash) |
| Presentation | `TJson` | Facade — `Parse`, `ParseVariant`, `Deserialize<T>`, `Serialize<T>`, `ObjectValue`/`ArrayValue` |
| Presentation | `TJsonValue` | Record wrapper — fluent bracket navigation, safe reads, builder |
| Presentation | `TJsonVariantType` | Custom `Variant` enabling dynamic dot/bracket access |
| Presentation | `TJsonInterfaceProxy` | `TVirtualInterface`-backed typed proxy |
| Presentation | `TJsonInterfaceSerializer` | Round-trip / RTTI serializer for typed interfaces |
| Presentation | `TJson4D` | Non-visual VCL component (palette `ORData`) |

---

## Flow · Parse

```mermaid
sequenceDiagram
    participant App
    participant TJson as TJson (facade)
    participant Parser as TJsonParser
    participant Factory as TJsonValueFactory
    participant Index as IJsonPathIndex
    participant Doc as IJsonDocument

    App->>TJson: Parse(jsonText)
    TJson->>Parser: Parse(jsonText)
    Parser->>Parser: System.JSON.ParseJSONValue (validate)
    Parser->>Factory: FromSystemJson(root, "", index)
    loop every node (recursive)
        Factory->>Factory: compose path via TJsonPath
        Factory->>Index: Add(path, node)
    end
    Factory-->>Parser: root IJsonValue
    Parser->>Doc: create(root, index)
    Parser-->>TJson: IJsonDocument
    TJson-->>App: TJsonValue wrapping the document
```

Invalid JSON raises `EJson4DParseException` at this stage. After this, the document is immutable except through the mutation API below.

## Flow · Read (`Json['k']`, `Path`, `Get`)

- `TJsonValue.GetItemByKey` / `GetItemByIndex` compose the target path via `TJsonPath`, then call `IJsonDocument.TryFindPath` — a **single dictionary read**, no tree walk.
- A missing path yields a **null-safe wrapper** (a `TJsonValue` whose inner value is `nil`), so chained access and `AsXxx(default)` never raise.
- `CompilePath(text)` pre-computes the canonical text + DJB2 hash into an `IJsonCompiledPath` (cached); `Get(compiledPath)` reuses it for hot-path repeated reads.

## Flow · Mutation (bracket setter & fluent builder)

Both write APIs funnel through `IJsonObjectValue.SetValue` / `IJsonArrayValue.Add` **and** `IJsonDocument.SetPath`, so the tree and the index never drift:

- **Bracket setter** `Json['a']['b'] := v` — `EnsureObject` auto-creates missing **object** ancestors (`AutoCreateObject`); array-indexed paths are refused (`EJson4DPathException`). The leaf is rebuilt at its final path so its internal `Path` matches the index key.
- **Fluent builder** `Add / AddObj / AddArray / EndObj / EndArray` — object-context overloads require an object node; array-context overloads append at `Count` (path via `ComposeIndex`). `EndObj`/`EndArray` walk to `TJsonPath.Parent`; at the root they return `Self`.

## Flow · Dynamic Variant (`ParseVariant`)

`TJsonVariantType` is a `TInvokeableVariantType`. Member access on the returned `Variant` is dispatched to the same document:

- `JsonVar.key` / `JsonVar.arr[0]` compose a path and resolve it against `IJsonDocument` (reads return a lazy sub-`Variant`; a final cast materializes the value).
- Writes (`JsonVar.key := v`) auto-create intermediate objects, mirroring the bracket setter.
- The type **preserves identifier case** (`FixupIdent` is overridden) because JSON keys are case-sensitive, and routes indexed member access (`tags[0]`) through `DispInvoke` → `DoFunction`.

## Flow · Typed interface (`Deserialize<T>` / `Serialize<T>`)

```mermaid
sequenceDiagram
    participant App
    participant TJson
    participant Proxy as TJsonInterfaceProxy (TVirtualInterface)
    participant Doc as IJsonDocument

    App->>TJson: Deserialize&lt;T&gt;(jsonText)
    TJson->>TJson: Parse → IJsonDocument
    TJson->>Proxy: CreateProxy&lt;T&gt;(document, basePath="")
    TJson-->>App: T (proxy)

    App->>Proxy: client.firstName
    Proxy->>Proxy: read [JsonName]/[JsonDefault]/... via RttiHelper
    Proxy->>Doc: TryFindPath(basePath + resolvedKey)
    Doc-->>Proxy: IJsonValue (or null)
    Proxy-->>App: TValue of the method's return type
    Note over Proxy: nested interface → new proxy on sub-path<br/>TArray&lt;T&gt; → per-element resolution
```

**Deserialize** builds a `TVirtualInterface` proxy whose `HandleInvoke` reads attributes (`[JsonName]`, `[JsonIgnore]`, `[JsonRequired]`, `[JsonFormat]`, `[JsonDefault]`), classifies each call as getter or setter, and resolves against the document — recursing into nested interfaces and `TArray<T>`.

**Serialize** has two paths: if the instance is a Json4D proxy it returns the underlying document's JSON verbatim (exact round-trip, preserving undeclared keys); otherwise it walks `T`'s RTTI getters and rebuilds an `IJsonValue` tree via the same factories used by the parser.

---

## Extending Json4D

Because every collaboration is a port, you can replace a piece without touching the rest:

- **Different backing parser** — implement `IJsonParser` + `IJsonValueFactory` and have the facade build them. The indexing, wrapper, Variant, and typed layers are unaffected.
- **Different index strategy** — implement `IJsonPathIndex` + `IJsonPathIndexFactory` (e.g. a trie instead of a dictionary).

No changes to the public API or to the Core are required.

---

## Coding style

The reference unit for formatting is `src/03 - Infrastructure/SystemJson/Json4D.Infrastructure.SystemJson.JsonParser.pas`:

- Aligned colons in field, parameter, and local-variable declarations.
- Spaces around `:` in every type annotation.
- One concept per method; private helpers split before logic grows past a screen.
- Custom attributes on their own line **above** the method they decorate.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full PR checklist.
