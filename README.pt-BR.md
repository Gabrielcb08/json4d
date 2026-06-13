<div align="center">

# Json4D

**Manipulação de JSON de alta performance para Delphi 12** — API fluente, busca indexada por path, paths compilados, leitura segura contra `null`, um acessador dinâmico via `Variant` e uma API tipada por interfaces, com RTTI + atributos customizados.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Delphi 12](https://img.shields.io/badge/Delphi-12%20Athens-red.svg)](https://www.embarcadero.com/products/delphi)
[![Boss](https://img.shields.io/badge/Boss-package-orange.svg)](https://github.com/HashLoad/boss)
[![Version](https://img.shields.io/badge/version-0.1.0--alpha.1-green.svg)](CHANGELOG.md)
[![Tests](https://img.shields.io/badge/tests-DUnitX-brightgreen.svg)](tests/Json4D.Tests)

[English](README.md) · [Português (BR)](README.pt-BR.md)

</div>

---

## Índice

- [Por que Json4D?](#por-que-json4d)
- [Recursos](#recursos)
- [Instalação](#instalação)
- [Início rápido](#início-rápido)
- [As quatro APIs](#as-quatro-apis)
- [Lendo dados](#lendo-dados)
- [Escrevendo dados](#escrevendo-dados)
- [API dinâmica via Variant](#api-dinâmica-via-variant)
- [API tipada por interfaces](#api-tipada-por-interfaces)
- [O componente `TJson4D`](#o-componente-tjson4d)
- [Comparação com `System.JSON`](#comparação-com-systemjson)
- [Performance](#performance)
- [Arquitetura](#arquitetura)
- [Roadmap](#roadmap)
- [Documentação](#documentação)
- [Como contribuir](#como-contribuir)
- [Licença](#licença)

---

## Por que Json4D?

O `System.JSON` nativo do Delphi funciona, mas cobra um preço em código real: casts ruidosos de `TJSONObject`, varreduras repetidas da árvore, conversões manuais sujeitas a erro e zero IntelliSense sobre o formato dos dados. **Json4D** é uma camada fina e opinativa sobre o `System.JSON`, focada em três pontos:

1. **Leituras rápidas.** Cada parse constrói um índice de paths em memória; lookups seguintes são leituras O(1) em dicionário — sem varredura recursiva.
2. **Leituras seguras.** Chaves ausentes retornam wrappers null-safe com defaults; cadeias profundas `Json['a']['b']['c']` nunca lançam exceção em intermediários ausentes.
3. **Leituras tipadas.** Declare uma interface, tenha IntelliSense e deixe `TJson.Deserialize<IClient>(json)` retornar algo que se comporta *exatamente* como `IClient` — incluindo interfaces aninhadas e `TArray<T>` — sem uma linha de mapeamento manual.

Se seu projeto faz muito I/O de JSON — clientes REST, arquivos de configuração, filas de mensagens, integrações — o Json4D se paga já nos primeiros endpoints.

## Recursos

- **API fluente `TJsonValue`** com acesso por colchetes (`Json['key'][0]`) e tratamento seguro de `null` em cadeia.
- **Índice de paths construído no parse** — lookup O(1) médio, sem percorrer a árvore.
- **Paths compilados** — texto + hash pré-computados para leituras repetidas em hot path.
- **Setter por colchetes com auto-criação** — `Json['a']['b']['c'] := 'x'` cria os objetos pais ausentes.
- **Builder fluente** — `Add` / `AddObj` / `AddArray` / `EndObj` / `EndArray` para contextos de objeto e array.
- **API dinâmica via `Variant`** — `TJson.ParseVariant` para acesso por ponto estilo JavaScript (`JsonVar.user.name`), leitura *e* escrita.
- **API tipada por interfaces** — `TJson.Deserialize<T>` / `TJson.Serialize<T>` via proxies `TVirtualInterface`.
- **Atributos RTTI** — `[JsonName]`, `[JsonIgnore]`, `[JsonRequired]`, `[JsonFormat]`, `[JsonDefault]`.
- **Componente não-visual `TJson4D`** na paleta `ORData` — JSON em design-time, sem código.
- **Clean Architecture** — camadas Core / Contracts / Infrastructure / Presentation, dependências apontando para dentro.
- **Suíte DUnitX** cobrindo parse, builder, índice de paths, performance, API Variant e API tipada.
- **Instalável via Boss** para Delphi 12, sem dependências de runtime de terceiros (constrói sobre o `System.JSON`).

## Instalação

[Boss](https://github.com/HashLoad/boss) é o caminho mais fácil:

```bash
# Fixar em uma tag de release (recomendado)
boss install github.com/gabrielcb08/json4d@v0.1.0-alpha.1

# Ou o último commit (não fixado — só para experimentação)
boss install github.com/gabrielcb08/json4d
```

Depois de instalar, basta importar `Json4D` — a facade reexporta todos os tipos e atributos públicos:

```delphi
uses
  Json4D;
```

> Veja [docs/BOSS.md](docs/BOSS.md) para o fluxo completo do Boss (publicar tags, atualizar `boss.json`, releases).

## Início rápido

```delphi
uses
  Json4D;

var
  Json  : TJsonValue;
  Nome  : string;
  Fone  : Integer;
begin
  Json := TJson.Parse('{"name":"Gabriel","contacts":[{"phone":99999}]}');

  Nome := Json['name'];                  // conversão implícita para string
  Fone := Json['contacts'][0]['phone'];  // conversão implícita para Integer

  Writeln(Nome, ' / ', Fone);
end;
```

Veja [samples/BasicUsage/BasicUsage.dpr](samples/BasicUsage/BasicUsage.dpr) para uma demo completa de ponta a ponta.

---

## As quatro APIs

O Json4D expõe o **mesmo documento parseado** por quatro superfícies. Escolha a que cabe no ponto de chamada — elas interoperam livremente.

| API | Ponto de entrada | Indicada para |
| --- | ---------------- | ------------- |
| **Clássica / fluente** | `TJson.Parse` → `TJsonValue` | Leitura/escrita geral, builders, hot paths |
| **Variant dinâmica** | `TJson.ParseVariant` → `Variant` | Scripts rápidos, acesso `obj.campo` estilo JS |
| **Interface tipada** | `TJson.Deserialize<T>` → `T` | DTOs, IntelliSense, formato em tempo de compilação |
| **Componente design-time** | `TJson4D` na paleta `ORData` | Forms RAD, JSON sem código |

```mermaid
flowchart LR
    S["string JSON"] -->|TJson.Parse| C["TJsonValue<br/>(fluente)"]
    S -->|TJson.ParseVariant| V["Variant<br/>(acesso dinâmico)"]
    S -->|TJson.Deserialize&lt;T&gt;| T["proxy T<br/>(tipado)"]
    C -.mesmo IJsonDocument.-> V
    V -.mesmo IJsonDocument.-> T
```

---

## Lendo dados

### Acesso por colchetes

```delphi
Json := TJson.Parse('{"client":{"name":"Maria","age":30,"tags":["vip","gold"]}}');

ShowMessage(Json['client']['name']);     // "Maria"
ShowMessage(Json['client']['age']);      // 30 (conversão implícita)
ShowMessage(Json['client']['tags'][0]);  // "vip"
```

O acesso encadeado nunca lança em intermediários ausentes — `Json['a']['b'][10]['c'].AsString('fallback')` devolve `'fallback'` mesmo que nada disso exista.

### Leitura segura com defaults

Todo acessador primitivo aceita um default aplicado quando o path está ausente ou é `null`:

```delphi
Cidade  := Json['client']['address']['city'].AsString('Não informado');
Idade   := Json['client']['age'].AsInteger(18);
Ativo   := Json['client']['active'].AsBoolean(False);
Salario := Json['client']['salary'].AsFloat(0.0);
```

### Path e Path compilado

Para lookups programáticos ou leituras em hot path:

```delphi
Fone := Json.Path('contacts[0].phone');           // dinâmico, um único lookup por hash

var CP := Json.CompilePath('contacts[0].phone');   // pré-computa texto + hash
Fone   := Json.Get(CP);                             // leituras repetidas via path cacheado
```

---

## Escrevendo dados

### Setter por colchetes

Objetos pais ausentes são criados automaticamente:

```delphi
Json['name']                       := 'João';
Json['client']['address']['city']  := 'São Paulo';   // cria client e address
```

> ⚠️ O setter por colchetes **recusa paths com índices de array** — `Json['items'][0]['x'] := ...` lança `EJson4DPathException`. Arrays devem ser montados pelo builder fluente para manter a semântica posicional explícita.

### Builder fluente

```delphi
Json := TJson.ObjectValue;

Json
  .Add('name', 'João')
  .Add('age', 30)
  .AddObj('address')
    .Add('city', 'São Paulo')
    .Add('state', 'SP')
  .EndObj
  .AddArray('phones')
    .Add('1111')
    .Add('2222')
  .EndArray;

Writeln(Json.ToPrettyJson);
```

Contextos de objeto e array têm overloads separados — `Add(key, value)` para objetos, `Add(value)` para arrays. `EndObj` / `EndArray` voltam ao pai; na raiz retornam `Self` (idempotente).

---

## API dinâmica via Variant

`TJson.ParseVariant` devolve um `Variant` com **acesso dinâmico estilo JavaScript/PHP** — ponto para chaves, colchetes para índices, em leitura e escrita. As chaves JSON são **sensíveis a maiúsculas** (`JsonVar.name` ≠ `JsonVar.Name`).

```delphi
uses
  Json4D;

var
  Doc : Variant;
begin
  Doc := TJson.ParseVariant('{"user":{"name":"Gabriel","roles":["admin","ops"]}}');

  // Leitura — o cast explícito é obrigatório (o retorno é Variant, não string)
  Writeln(string(Doc.user.name));        // "Gabriel"
  Writeln(string(Doc.user.roles[0]));    // "admin"

  // Escrita — sobrescreve chave existente
  Doc.user.name := 'João';

  // Escrita — acesso encadeado auto-cria objetos intermediários
  Doc.user.contact.phone := '18981367440';

  // Serializa de volta
  Writeln(string(Doc.ToJson));
end;
```

As leituras retornam `Variant`, então use cast explícito (`string(...)`, `Integer(...)`, `Boolean(...)`) no ponto de uso. Use esta API para acesso rápido e dinâmico; prefira a API tipada quando quiser IntelliSense e checagem em compilação.

---

## API tipada por interfaces

Declare uma interface, tenha IntelliSense e parseie o JSON direto nela. A biblioteca usa `System.Rtti.TVirtualInterface` para materializar um proxy dinâmico que responde a cada getter/setter roteando pelo `IJsonDocument` parseado.

```delphi
uses
  Json4D;

type
  IAddress = interface(IInvokable)
    ['{B1E11AC0-7F46-4D27-8E2A-3C5C4A91D001}']
    function city  : string;
    function state : string;
  end;

  IClient = interface(IInvokable)
    ['{B1E11AC0-7F46-4D27-8E2A-3C5C4A91D003}']
    function name   : string;
    function age    : Integer;
    function active : Boolean;
    function salary : Double;

    [JsonName('first_name')]
    function firstName : string;

    [JsonRequired]
    function cpf : string;

    [JsonIgnore]
    function internalPassword : string;

    [JsonDefault('99')]
    function score : Integer;

    function address : IAddress;
    function tags    : TArray<string>;

    procedure SetName(const V : string);
  end;

var
  Client : IClient;
  Output : string;
begin
  Client := TJson.Deserialize<IClient>(
    '{"name":"Maria","age":28,"first_name":"Maria","cpf":"123",' +
    '"address":{"city":"Curitiba","state":"PR"},"tags":["vip","gold"]}'
  );

  Writeln(Client.name);             // "Maria"
  Writeln(Client.firstName);        // "Maria" (lido de "first_name")
  Writeln(Client.score.ToString);   // 99 (default — chave ausente)
  Writeln(Client.address.city);     // "Curitiba"

  Client.SetName('Maria Joana');

  Output := TJson.Serialize<IClient>(Client);   // round-trip preserva extras
end;
```

### Atributos

Todos os atributos vivem em `Json4D.Presentation.Serialization.Attributes` e são reexportados pela facade `Json4D` — `uses Json4D;` basta.

| Atributo | Efeito |
| -------- | ------ |
| `[JsonName('key')]` | Mapeia o método para uma chave JSON diferente do identificador Delphi. |
| `[JsonIgnore]` | Ignorado por `Serialize`; retorna o default do tipo no `Deserialize`. |
| `[JsonRequired]` | Lança `EJson4DRequiredFieldException` quando a chave está ausente. |
| `[JsonFormat('fmt')]` | Formatação custom para `TDateTime`/floats via `FormatDateTime`/`FormatFloat`. |
| `[JsonDefault('val')]` | Valor quando a chave está ausente (sobrepõe o default do tipo). |

### Regras e limitações

- `T` precisa ter **GUID** e herdar de `IInvokable` (ou ter `{$M+}`).
- Setters seguem `procedure SetXxx(const V: ...)` — o prefixo `Set` é removido e a primeira letra fica minúscula (`SetName` → `name`). Para JSON `PascalCase`/`snake_case`, anote com `[JsonName(...)]`.
- Setters aceitam apenas tipos primitivos. Para substituir subárvores inteiras, use `TJson.Parse` + setter por colchetes.
- `TArray<T>` é suportado para `T` primitivo e `T` interface. `IList<T>` / `IEnumerable<T>` estão no roadmap.
- `Serialize<T>` em **proxies** (retornados por `Deserialize`) faz round-trip exato — chaves não declaradas em `T` são preservadas.
- `Serialize<T>` em **implementações próprias** (mocks, classes suas) percorre o RTTI: só getters declarados em `T` saem na saída (após filtro `[JsonIgnore]`).
- O Json4D ignora atributos desconhecidos (ex.: um `[PrimaryKey]` do consumidor). A biblioteca só lida com JSON — questões de ORM/identidade são do projeto consumidor.

---

## O componente `TJson4D`

Para fluxos RAD / baseados em form, solte um componente não-visual **`TJson4D`** (paleta **`ORData`**) no form e use-o pelo Object Inspector e por código, sem importar as units explicitamente. Ele encapsula o mesmo motor do `TJson`. Veja [samples/FormUsage](samples/FormUsage) para um exemplo VCL.

---

## Comparação com `System.JSON`

| Aspecto | `System.JSON` | Json4D |
| ------- | ------------- | ------ |
| Gerência de memória | `try / finally / Free` manual | Baseado em interface — automático |
| Chave ausente em path profundo | Lança / retorna `nil` | Wrapper null-safe com default |
| Custo de lookup em leituras repetidas | O(profundidade) | O(1) médio — indexado no parse |
| Mutação | `RemovePair` + `AddPair` | Setter por colchetes, builder ou setter tipado |
| Binding tipado | Casts manuais / DTOs à mão | `TJson.Deserialize<T>` via proxy de interface |

O Json4D **não** substitui o `System.JSON` — ele constrói sobre ele (o parser delega ao `System.JSON`). O ganho está na ergonomia e na camada de indexação acima da árvore parseada.

---

## Performance

Os benchmarks vivem em [tests/Json4D.Tests/Performance/Json4D.Tests.Performance.BenchmarkTest.pas](tests/Json4D.Tests/Performance/Json4D.Tests.Performance.BenchmarkTest.pas).

Números de referência (build Debug, notebook típico):

| Operação | Amostra | Tempo |
| -------- | ------- | ----- |
| `TJson.Parse` (árvore + índice) | 10 000 objetos | ~109 ms |
| Lookup dinâmico (`Json.Path('...')`) | 10 000 iterações | ~2 ms |
| Path compilado (`Json.Get(CP)`) | 10 000 iterações | ~2 ms |

O parse é mais pesado por design (indexa todos os nós). As leituras são então baseadas em dicionário. Veja [docs/PERFORMANCE.md](docs/PERFORMANCE.md).

---

## Arquitetura

O Json4D segue **Clean Architecture** com quatro camadas e dependências apontando para dentro — camadas externas dependem apenas dos **Contracts**, nunca das implementações concretas.

```
src/
├─ 01 - Core/            ← tipos puros, exceções, helpers de path (sem dependências)
├─ 02 - Contracts/       ← toda interface/porta (IJsonValue, IJsonDocument, …)
├─ 03 - Infrastructure/  ← adapter System.JSON, indexação, paths compilados
│  ├─ Indexing/
│  └─ SystemJson/
└─ 04 - Presentation/    ← facade TJson, wrapper TJsonValue, proxies, Variant, componente
   ├─ Facades/  Wrappers/  Proxies/  Serialization/  Variants/  Components/
```

```mermaid
flowchart TD
    P["04 · Presentation<br/>TJson · TJsonValue · proxies · Variant · TJson4D"]
    I["03 · Infrastructure<br/>adapter System.JSON · indexação · paths compilados"]
    K["02 · Contracts<br/>IJsonValue · IJsonDocument · IJsonParser · …"]
    D["01 · Core<br/>TJsonValueKind · TJsonPath · exceções"]
    P --> K
    I --> K
    K --> D
    P -. instancia em runtime .-> I
```

A facade (`TJson`) instancia a Infrastructure concreta diretamente — **não há container de IoC nem estado global**. O detalhamento completo, com diagramas de sequência e de classes, está em **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**.

---

## Roadmap

- [ ] Suporte a **`IList<T>` / `IEnumerable<T>`** na API tipada (hoje só `TArray<T>`).
- [ ] **Setters de interface/array** — escrever subárvores inteiras via API tipada.
- [ ] Validação por **JSON Schema** (pacote companion opcional).
- [ ] **Parser streaming** para documentos muito grandes.
- [ ] **Source generators** para emitir classes concretas a partir de interfaces.
- [ ] Builds verificados em **Win64 + macOS / Linux** (matriz de CI).

---

## Documentação

| Documento | Conteúdo |
| --------- | -------- |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Camadas, componentes, fluxos de parse/leitura/mutação/tipado, diagramas |
| [docs/TESTING.md](docs/TESTING.md) | Framework de teste, layout de fixtures, como rodar |
| [docs/PERFORMANCE.md](docs/PERFORMANCE.md) | Estratégia de indexação, comportamento dos benchmarks |
| [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) | Padrões de código, checklist de PR |
| [docs/BOSS.md](docs/BOSS.md) | Instalação Boss, fluxo de release |
| [docs/CHANGELOG.md](docs/CHANGELOG.md) | Histórico de versões |

---

## Como contribuir

Contribuições são bem-vindas — bugs, correções de docs, novos recursos. Antes do PR:

1. Leia [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).
2. Adicione testes para mudanças de comportamento (DUnitX).
3. Preserve as fronteiras de camada (sem atalhos `Presentation` ↔ `Infrastructure` que pulem `Contracts`).
4. Atualize [docs/CHANGELOG.md](docs/CHANGELOG.md).

Rodar a suíte localmente:

```bash
msbuild packages/Delphi12/Json4D.dproj /p:Config=Debug /p:Platform=Win32
msbuild tests/Json4D.Tests/Json4D.Tests.dproj /p:Config=Debug /p:Platform=Win32
tests/Json4D.Tests/build/Win32/Debug/Json4D.Tests.exe --console
```

---

## Licença

Sob a [licença MIT](LICENSE) — livre para uso comercial e pessoal.
