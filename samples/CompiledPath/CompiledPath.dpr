program CompiledPath;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Json4D,
  Json4D.Contracts.IJsonCompiledPath;

var
  Json: TJsonValue;
  CP: IJsonCompiledPath;
  Telefone: Integer;
begin
  Json := TJson.Parse('{"contatos":[{"telefone":99999},1020]}');
  CP := Json.CompilePath('contatos[0].telefone');

  Telefone := Json.Get(CP);
  Writeln('Telefone: ' + IntToStr(Telefone));

  Writeln;
  Write('Pressione ENTER para sair...');
  Readln;
end.
