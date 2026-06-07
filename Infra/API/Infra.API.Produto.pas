  unit Infra.API.Produto;

  interface

  uses
    Infra.API.Base, Infra.API.Cliente, Model.Classes.Produto,
    System.SysUtils, REST.Json;

  type
    TInfraApiProduto = class(TInfraApiBase<TProduto>)
    public
      constructor Create(ACliente: TApiCliente);
      function Criar(AObj: TProduto): TProduto;
      function Atualizar(AObj: TProduto): TProduto;
    function GetImagem(AId: Integer): string;       // retorna base64
    procedure SetImagem(AId: Integer; const ABase64: string);

    end;

  implementation

  uses
    System.JSON;

  constructor TInfraApiProduto.Create(ACliente: TApiCliente);
  begin
    inherited Create(ACliente, '/produtos');
  end;

  function TInfraApiProduto.Criar(AObj: TProduto): TProduto;
  var
    Body, Resposta: string;
  begin
    Body := TJson.ObjectToJsonString(AObj);
    Resposta := FCliente.Post(FRota, Body);
    Result := TJson.JsonToObject<TProduto>(Resposta);
  end;

  function TInfraApiProduto.Atualizar(AObj: TProduto): TProduto;
  var
    Body, Resposta: string;
    LRota: string;
  begin
    Body := TJson.ObjectToJsonString(AObj);
    LRota := FRota + '/' + IntToStr(AObj.Id);
    Resposta := FCliente.Put(LRota, Body);
    Result := TJson.JsonToObject<TProduto>(Resposta);
  end;

  function TInfraApiProduto.GetImagem(AId: Integer): string;
  var
    Resposta: string;
    LJson: TJSONObject;
  begin
    Result := '';
    Resposta := FCliente.Get(FRota + '/' + IntToStr(AId) + '/imagem');
    LJson := TJSONObject.ParseJSONValue(Resposta) as TJSONObject;
    try
      if Assigned(LJson) then
        Result := LJson.GetValue('imagem').Value;
    finally
      LJson.Free;
    end;
  end;

  procedure TInfraApiProduto.SetImagem(AId: Integer; const ABase64: string);
  var
    Body: string;
  begin
    Body := Format('{"imagem":"%s"}', [ABase64]);
    FCliente.Put(FRota + '/' + IntToStr(AId) + '/imagem', Body);
  end;

  end.
