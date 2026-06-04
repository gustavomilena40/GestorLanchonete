unit Service.API.Manager;

interface

uses
  Infra.API.Cliente,
  Infra.API.Auth,
  Infra.API.Ingrediente,
  Infra.API.Categoria,
  Infra.API.Produto;

type
  TApiManager = class
  private
    class var FCliente: TApiCliente;
    class var FAuth: TInfraApiAuth;
    class var FIngredientes: TInfraApiIngrediente;
    class var FCategorias: TInfraApiCategoria;
    class var FProdutos: TInfraApiProduto;

    class function Cliente: TApiCliente;
  public
    class function Auth: TInfraApiAuth;
    class function Ingredientes: TInfraApiIngrediente;
    class function Categorias: TInfraApiCategoria;
    class function Produtos: TInfraApiProduto;

    class procedure Finalizar;
  end;

implementation

const
  API_BASE_URL = 'http://localhost:9000';

{ TApiManager }

// cliente lazy: cria na primeira vez que alguem precisar
class function TApiManager.Cliente: TApiCliente;
begin
  if not Assigned(FCliente) then
    FCliente := TApiCliente.Create(API_BASE_URL);
  Result := FCliente;
end;

class function TApiManager.Auth: TInfraApiAuth;
begin
  if not Assigned(FAuth) then
    FAuth := TInfraApiAuth.Create(Cliente);
  Result := FAuth;
end;

class function TApiManager.Ingredientes: TInfraApiIngrediente;
begin
  if not Assigned(FIngredientes) then
    FIngredientes := TInfraApiIngrediente.Create(Cliente);
  Result := FIngredientes;
end;

class function TApiManager.Categorias: TInfraApiCategoria;
begin
  if not Assigned(FCategorias) then
    FCategorias := TInfraApiCategoria.Create(Cliente);
  Result := FCategorias;
end;

class function TApiManager.Produtos: TInfraApiProduto;
begin
  if not Assigned(FProdutos) then
    FProdutos := TInfraApiProduto.Create(Cliente);
  Result := FProdutos;
end;

class procedure TApiManager.Finalizar;
begin
  FAuth.Free;
  FIngredientes.Free;
  FCategorias.Free;
  FProdutos.Free;
  FCliente.Free;       // o cliente por ultimo, pois os outros usam ele
end;

end.
