unit UFormMain;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Json4D, Json4D.Presentation.Components.TJson4D;

type
  TFormMain = class(TForm)
    pnlTop          : TPanel;
    splMain         : TSplitter;

    pnlLeft         : TPanel;
    lblInput        : TLabel;
    memInput        : TMemo;

    pnlRight        : TPanel;
    lblOutput       : TLabel;
    memOutput       : TMemo;

    pnlButtons      : TPanel;
    btnParse        : TButton;
    btnPretty       : TButton;
    btnCompact      : TButton;
    btnSample       : TButton;
    btnReadValues   : TButton;
    btnBuilder      : TButton;
    btnClear        : TButton;

    chkPretty       : TCheckBox;
    chkAutoParse    : TCheckBox;
    stbStatus       : TStatusBar;

    Json4D1         : TJson4D;

    procedure FormCreate (Sender : TObject);
    procedure btnParseClick      (Sender : TObject);
    procedure btnPrettyClick     (Sender : TObject);
    procedure btnCompactClick    (Sender : TObject);
    procedure btnSampleClick     (Sender : TObject);
    procedure btnReadValuesClick (Sender : TObject);
    procedure btnBuilderClick    (Sender : TObject);
    procedure btnClearClick      (Sender : TObject);
    procedure chkPrettyClick     (Sender : TObject);
    procedure chkAutoParseClick  (Sender : TObject);

    procedure Json4D1Parse  (Sender : TObject; const AValue : TJsonValue);
    procedure Json4D1Error  (Sender : TObject; E : Exception; var AHandled : Boolean);
    procedure Json4D1Change (Sender : TObject);
  private
    procedure SetStatus(const AMessage : string);
    procedure SyncInputToComponent;
  end;

var
  FormMain : TFormMain;

implementation

{$R *.dfm}

const
  SAMPLE_JSON =
    '{'                                                         + sLineBreak +
    '  "cliente": {'                                            + sLineBreak +
    '    "nome": "Maria Silva",'                                + sLineBreak +
    '    "idade": 32,'                                          + sLineBreak +
    '    "ativo": true,'                                        + sLineBreak +
    '    "endereco": {'                                         + sLineBreak +
    '      "cidade": "Curitiba",'                               + sLineBreak +
    '      "uf": "PR"'                                          + sLineBreak +
    '    },'                                                    + sLineBreak +
    '    "telefones": ["(41) 99999-0000", "(41) 3333-1111"]'    + sLineBreak +
    '  }'                                                       + sLineBreak +
    '}';

procedure TFormMain.FormCreate(Sender : TObject);
begin
  chkPretty.Checked    := Json4D1.PrettyPrint;
  chkAutoParse.Checked := Json4D1.AutoParse;
  SetStatus('Pronto');
end;

procedure TFormMain.SetStatus(const AMessage : string);
begin
  stbStatus.SimpleText := AMessage;
end;

procedure TFormMain.SyncInputToComponent;
begin
  Json4D1.Json.Assign(memInput.Lines);
end;

procedure TFormMain.btnSampleClick(Sender : TObject);
begin
  memInput.Lines.Text := SAMPLE_JSON;
  SyncInputToComponent;
end;

procedure TFormMain.btnClearClick(Sender : TObject);
begin
  memInput.Lines.Clear;
  memOutput.Lines.Clear;
  Json4D1.Clear;
  SetStatus('Limpo');
end;

procedure TFormMain.btnParseClick(Sender : TObject);
var
  Value : TJsonValue;
begin
  SyncInputToComponent;
  Value := Json4D1.Parse;
  if Json4D1.PrettyPrint then
    memOutput.Lines.Text := Value.ToPrettyJson
  else
    memOutput.Lines.Text := Value.ToJson;
end;

procedure TFormMain.btnPrettyClick(Sender : TObject);
begin
  SyncInputToComponent;
  memOutput.Lines.Text := Json4D1.AsPrettyText;
  SetStatus('Formatado (pretty)');
end;

procedure TFormMain.btnCompactClick(Sender : TObject);
begin
  SyncInputToComponent;
  memOutput.Lines.Text := Json4D1.Parse.ToJson;
  SetStatus('Compactado');
end;

procedure TFormMain.btnReadValuesClick(Sender : TObject);
var
  Value    : TJsonValue;
  Nome     : string;
  Idade    : Integer;
  Cidade   : string;
  Telefone : string;
begin
  SyncInputToComponent;
  Value := Json4D1.Parse;
  Nome     := Value['cliente']['nome'].AsString('-');
  Idade    := Value['cliente']['idade'].AsInteger(0);
  Cidade   := Value['cliente']['endereco']['cidade'].AsString('-');
  Telefone := Value['cliente']['telefones'][0].AsString('-');

  memOutput.Lines.Clear;
  memOutput.Lines.Add('=== Leitura via bracket/path ===');
  memOutput.Lines.Add('Nome     : ' + Nome);
  memOutput.Lines.Add('Idade    : ' + Idade.ToString);
  memOutput.Lines.Add('Cidade   : ' + Cidade);
  memOutput.Lines.Add('Telefone : ' + Telefone);
  SetStatus('Valores lidos via bracket syntax');
end;

procedure TFormMain.btnBuilderClick(Sender : TObject);
var
  Value : TJsonValue;
begin
  Value := Json4D1.ObjectValue;
  Value
    .Add('produto', 'Notebook')
    .Add('preco', 4599.90)
    .Add('disponivel', True)
    .AddObj('especificacoes')
      .Add('cpu', 'Intel i7')
      .Add('ram', 16)
      .Add('ssd', 512)
    .EndObj
    .AddArray('tags')
      .Add('eletronico')
      .Add('portatil')
      .Add('promocao')
    .EndArray;

  memInput.Lines.Text  := Value.ToJson;
  memOutput.Lines.Text := Value.ToPrettyJson;
  SetStatus('JSON construido via fluent builder');
end;

procedure TFormMain.chkPrettyClick(Sender : TObject);
begin
  Json4D1.PrettyPrint := chkPretty.Checked;
end;

procedure TFormMain.chkAutoParseClick(Sender : TObject);
begin
  Json4D1.AutoParse := chkAutoParse.Checked;
end;

procedure TFormMain.Json4D1Parse(Sender : TObject; const AValue : TJsonValue);
begin
  SetStatus(Format('OnParse disparado - root e %s',
    [BoolToStr(AValue.IsObject, True) + ' (objeto)']));
end;

procedure TFormMain.Json4D1Error(Sender : TObject; E : Exception; var AHandled : Boolean);
begin
  SetStatus('OnError: ' + E.ClassName + ' - ' + E.Message);
  AHandled := True;
end;

procedure TFormMain.Json4D1Change(Sender : TObject);
begin
  SetStatus(Format('OnChange - %d caracteres no buffer', [Length(Json4D1.AsText)]));
end;

end.
