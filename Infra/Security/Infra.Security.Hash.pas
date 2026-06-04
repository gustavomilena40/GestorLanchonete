unit Infra.Security.Hash;

interface

type
  THashHelper = class
  public
    class function SHA256(const ATexto: string): string;
  end;

implementation

uses
  System.Hash;

class function THashHelper.SHA256(const ATexto: string): string;
begin
  Result := THashSHA2.GetHashString(ATexto, THashSHA2.TSHA2Version.SHA256);
end;

end.
