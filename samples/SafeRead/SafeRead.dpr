program SafeRead;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Json4D;

var
  Json: TJsonValue;
  Cidade: string;
  Idade: Integer;
  Ativo: Boolean;
begin
  Json := TJson.Parse('{"cliente":{}}');

  Cidade := Json['cliente']['endereco']['cidade'].AsString('Não informado');
  Idade := Json['idade'].AsInteger(18);
  Ativo := Json['ativo'].AsBoolean(False);

  Writeln('Cidade: ' + Cidade);
  Writeln('Idade: ' + IntToStr(Idade));
  Writeln('Ativo: ' + BoolToStr(Ativo, True));

  Writeln;
  Write('Pressione ENTER para sair...');
  Readln;
end.
