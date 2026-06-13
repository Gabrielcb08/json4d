program BasicUsage;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Json4D;

type
  { Interface tipada — vive no projeto consumidor. Json4D só precisa do GUID
    e da decoração opcional com [JsonName]/[JsonIgnore]/[JsonRequired]/etc. }
  IAddress = interface(IInvokable)
    ['{B1E11AC0-7F46-4D27-8E2A-3C5C4A91D001}']
    function cidade : string;
    function uf     : string;
  end;

  IContact = interface(IInvokable)
    ['{B1E11AC0-7F46-4D27-8E2A-3C5C4A91D002}']
    function tipo  : string;
    function valor : string;
  end;

  IClient = interface(IInvokable)
    ['{B1E11AC0-7F46-4D27-8E2A-3C5C4A91D003}']
    function nome    : string;
    function idade   : Integer;
    function ativo   : Boolean;
    function salario : Double;

    [JsonName('first_name')]
    function primeiroNome : string;
    [JsonRequired]
    function cpf          : string;
    [JsonIgnore]
    function senhaInterna : string;
    [JsonDefault('99')]
    function score        : Integer;

    function endereco : IAddress;
    function tags     : TArray<string>;
    function contatos : TArray<IContact>;

    procedure SetNome(const V : string);
  end;

var
  Json      : TJsonValue;
  JsonVar   : Variant;
  Nome      : string;
  Telefone  : string;
  Telefone1 : Integer;
  Client    : IClient;
  JsonStr   : string;
  Contato   : IContact;
  I         : Integer;
begin
  { ================================================================= }
  { 1) API clássica: TJsonValue dinâmico via bracket / fluent builder  }
  { ================================================================= }

  Json := TJson.Parse('{"nome":"Gabriel","contatos":["telefone", 1020]}');

  Nome      := Json['nome'];
  Telefone  := Json['contatos'][0];
  Telefone1 := Json['contatos'][1];

  Writeln('=== API clássica (TJsonValue) ===');
  Writeln('Nome: '      + Nome);
  Writeln('Telefone: '  + Telefone);
  Writeln('Telefone1: ' + Telefone1.ToString);

  { Write: bracket setter (auto-creates missing parent objects) }
  Json['nome']                          := 'João';
  Json['cliente']['endereco']['cidade'] := 'São Paulo';

  Writeln('Novo nome: ' + Json['nome'].AsString);
  Writeln('Cidade: '    + Json['cliente']['endereco']['cidade'].AsString);

  { Write: fluent builder }
  Json := TJson.ObjectValue;
  Json
    .Add('nome', 'João')
    .Add('idade', 30)
    .AddObj('endereco')
      .AddArray('estados')
        .Add('São Paulo')
        .Add('Bahia')
      .EndArray
      .Add('uf', 'SP')
    .EndObj
    .AddArray('telefones')
      .Add('1111')
      .Add(2222)
    .EndArray;

  Writeln;
  Writeln('JSON construído (fluent):');
  Writeln(Json.ToPrettyJson);

  { ===================================================================== }
  { 2) API tipada: TJson.Deserialize<T> / TJson.Serialize<T> + atributos  }
  { ===================================================================== }

  JsonStr :=
    '{' +
      '"nome":"Maria",' +
      '"idade":28,' +
      '"ativo":true,' +
      '"salario":4567.89,' +
      '"first_name":"Maria",' +
      '"senhaInterna":"nao-deve-aparecer-no-output",' +
      '"cpf":"123.456.789-00",' +
      '"endereco":{"cidade":"Curitiba","uf":"PR"},' +
      '"tags":["vip","ativo"],' +
      '"contatos":[' +
        '{"tipo":"email","valor":"maria@exemplo.com"},' +
        '{"tipo":"fone","valor":"(41) 99999-0000"}' +
      '],' +
      '"campo_extra":"preservado-no-round-trip"' +
    '}';

  Client := TJson.Deserialize<IClient>(JsonStr);

  Writeln;
  Writeln('=== API tipada (TJson.Deserialize<IClient>) ===');
  Writeln('Nome..........: ' + Client.nome);
  Writeln('Idade.........: ' + Client.idade.ToString);
  Writeln('Ativo.........: ' + BoolToStr(Client.ativo, True));
  Writeln('Salário.......: ' + FormatFloat('#,##0.00', Client.salario));
  Writeln('PrimeiroNome..: ' + Client.primeiroNome + '   (lido de "first_name" via [JsonName])');
  Writeln('CPF...........: ' + Client.cpf + '   ([JsonRequired])');
  Writeln('SenhaInterna..: "' + Client.senhaInterna + '"   ([JsonIgnore] -> default)');
  Writeln('Score.........: ' + Client.score.ToString + '   (JSON sem chave; [JsonDefault(''99'')])');
  Writeln('Endereço......: ' + Client.endereco.cidade + ' / ' + Client.endereco.uf);

  Write  ('Tags..........: ');
  for I := Low(Client.tags) to High(Client.tags) do
  begin
    if I > 0 then
      Write(', ');
    Write(Client.tags[I]);
  end;
  Writeln;

  Writeln('Contatos:');
  for Contato in Client.contatos do
    Writeln('  - ' + Contato.tipo + ': ' + Contato.valor);

  { --- Setter: muda no documento; Serialize reflete --- }
  Client.SetNome('Maria Joana');

  Writeln;
  Writeln('Após Client.SetNome(''Maria Joana''):');
  Writeln('  Client.nome = ' + Client.nome);

  { --- Round-trip: preserva chaves não declaradas em IClient --- }
  Writeln;
  Writeln('=== TJson.Serialize<IClient>(Client) (round-trip) ===');
  Writeln(TJson.Serialize<IClient>(Client));

  { ---  [JsonRequired]: chave ausente dispara exceção --- }
  Writeln;
  Writeln('=== [JsonRequired] em chave ausente ===');
  try
    Client := TJson.Deserialize<IClient>('{"nome":"sem cpf"}');
    Client.cpf;   { aqui dispara — só ao acessar }
  except
    on E: Exception do
      Writeln('Capturado: ' + E.ClassName + ' -> ' + E.Message);
  end;

  { ================================================================= }
  { 3) API Variant: acesso dinâmico estilo JavaScript/PHP            }
  { ================================================================= }

  Writeln;
  Writeln('=== API Variant (TJson.ParseVariant) ===');

  JsonVar := TJson.ParseVariant('{"nome":"Gabriel","idade":30,"ativo":true}');

  { Leitura — cast explícito necessário (retorno é Variant, não TJsonValue) }
  Writeln('Nome..: ' + string(JsonVar.nome));
  Writeln('Idade.: ' + IntToStr(Integer(JsonVar.idade)));
  Writeln('Ativo.: ' + BoolToStr(Boolean(JsonVar.ativo), True));

  { Escrita — sobrescreve chave existente }
  JsonVar.nome := 'João';
  Writeln('Novo nome: ' + string(JsonVar.nome));

  { Escrita — cria chave nova }
  JsonVar.cidade := 'Presidente Prudente';
  Writeln('Cidade: ' + string(JsonVar.cidade));

  { Acesso encadeado — auto-cria objeto intermediário "contatos" }
  JsonVar.contatos.telefone := '18981367440';
  Writeln('Telefone: ' + string(JsonVar.contatos.telefone));

  { Leitura de array existente por índice }
  JsonVar := TJson.ParseVariant('{"tags":["alpha","beta","gamma"]}');
  Writeln('Tag[0]: ' + string(JsonVar.tags[0]));
  Writeln('Tag[1]: ' + string(JsonVar.tags[1]));

  { Serialização — método ToJson via DispatchInvoke }
  JsonVar := TJson.ParseVariant('{"x":1}');
  JsonVar.y := 2;
  Writeln('ToJson: ' + string(JsonVar.ToJson));

  Writeln;
  Write('Pressione ENTER para sair...');
  Readln;
end.
