unit Json4D.Contracts.IJsonPathCompiler;

interface

uses
  Json4D.Contracts.IJsonCompiledPath;

type
  IJsonPathCompiler = interface
    ['{01234567-89AB-CDEF-1234-567890123457}']

    function Compile(const APath : string) : IJsonCompiledPath;
  end;

implementation

end.
