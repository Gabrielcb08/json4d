unit Json4D.Core.Paths;

interface

type
  TJsonPath = record
  public
    class function Compose     (const AParent, AKey : string) : string; static; inline;
    class function ComposeIndex(const AParent : string; const AIndex : Integer) : string; static; inline;

    class function Parent  (const APath : string) : string; static;
    class function LastKey (const APath : string) : string; static;

    class function HasIndex(const APath : string) : Boolean; static; inline;
  end;

implementation

uses
  System.SysUtils;

class function TJsonPath.Compose(const AParent, AKey : string) : string;
begin
  if AParent = '' then
    Result := AKey
  else
    Result := AParent + '.' + AKey;
end;

class function TJsonPath.ComposeIndex(const AParent : string; const AIndex : Integer) : string;
begin
  Result := AParent + '[' + IntToStr(AIndex) + ']';
end;

class function TJsonPath.Parent(const APath : string) : string;
var
  I  : Integer;
  Ch : Char;
begin
  for I := Length(APath) downto 1 do
  begin
    Ch := APath[I];
    if (Ch = '.') or (Ch = '[') then
      Exit(Copy(APath, 1, I - 1));
  end;
  Result := '';
end;

class function TJsonPath.LastKey(const APath : string) : string;
var
  I : Integer;
begin
  for I := Length(APath) downto 1 do
    if APath[I] = '.' then
      Exit(Copy(APath, I + 1, MaxInt));
  Result := APath;
end;

class function TJsonPath.HasIndex(const APath : string) : Boolean;
begin
  Result := Pos('[', APath) > 0;
end;

end.
