unit Json4D;

interface

uses
  {Public API surface}
  Json4D.Presentation.Wrappers.TJsonValue,
  Json4D.Presentation.Facades.TJson,

  {Variant-based dynamic property access}
  Json4D.Presentation.Variants.TJsonVariantType,

  {Domain types exposed for consumers}
  Json4D.Core.Types,
  Json4D.Core.Exceptions,
  Json4D.Presentation.Serialization.Attributes,
  Json4D.Presentation.Serialization.RttiHelper,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonCompiledPath,
  Json4D.Contracts.IJsonDocument,

  {Interface proxy + serializer (kept in uses so RTTI initialization runs)}
  Json4D.Presentation.Proxies.TJsonInterfaceProxy,
  Json4D.Presentation.Proxies.TJsonInterfaceSerializer;

{ Re-export the two primary types so callers only need "uses Json4D" }
type
  TJson      = Json4D.Presentation.Facades.TJson.TJsonFacade;
  TJsonValue = Json4D.Presentation.Wrappers.TJsonValue.TJsonValueWrapper;

  JsonNameAttribute     = Json4D.Presentation.Serialization.Attributes.JsonNameAttribute;
  JsonIgnoreAttribute   = Json4D.Presentation.Serialization.Attributes.JsonIgnoreAttribute;
  JsonRequiredAttribute = Json4D.Presentation.Serialization.Attributes.JsonRequiredAttribute;
  JsonFormatAttribute   = Json4D.Presentation.Serialization.Attributes.JsonFormatAttribute;
  JsonDefaultAttribute  = Json4D.Presentation.Serialization.Attributes.JsonDefaultAttribute;

implementation

end.
