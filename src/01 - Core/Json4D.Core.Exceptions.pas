unit Json4D.Core.Exceptions;

interface

uses
  System.SysUtils;

type
  EJson4DException               = class(Exception);
  EJson4DParseException          = class(EJson4DException);
  EJson4DInvalidTypeException    = class(EJson4DException);
  EJson4DPathException           = class(EJson4DException);
  EJson4DInterfaceProxyException = class(EJson4DException);
  EJson4DRequiredFieldException  = class(EJson4DInterfaceProxyException);

implementation

end.
