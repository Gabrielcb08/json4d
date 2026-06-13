unit Json4D.Contracts.IJsonPathIndexFactory;

interface

uses
  Json4D.Contracts.IJsonPathIndex;

type
  IJsonPathIndexFactory = interface
    ['{BC62E0BA-E98E-461A-A3D5-B2E854D8068E}']

    function CreateIndex : IJsonPathIndex;
  end;

implementation

end.
