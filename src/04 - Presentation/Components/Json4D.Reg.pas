unit Json4D.Reg;

interface

procedure Register;

implementation

uses
  System.Classes,
  Json4D.Presentation.Components.TJson4D;

procedure Register;
begin
  RegisterComponents('ORData', [TJson4D]);
end;

end.
