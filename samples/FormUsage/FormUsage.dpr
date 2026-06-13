program FormUsage;

uses
  Vcl.Forms,
  UFormMain in 'UFormMain.pas' {FormMain};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title             := 'Json4D - Form Usage';
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
