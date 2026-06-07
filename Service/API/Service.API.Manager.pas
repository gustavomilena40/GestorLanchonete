unit Service.API.Manager;

interface

uses
  Infra.API.Cliente,
  Infra.API.Auth,
  Infra.API.Ingrediente,
  Infra.API.Categoria,
  Infra.API.Produto,
  Infra.API.Usuario,
  Infra.API.Pedido,
  Infra.API.Entidade.Cliente,
  Infra.API.Dashboard;

type
  TApiManager = class
  private
    class var FCliente: TApiCliente;
    class var FAuth: TInfraApiAuth;
    class var FIngredientes: TInfraApiIngrediente;
    class var FCategorias: TInfraApiCategoria;
    class var FProdutos: TInfraApiProduto;
    class var FUsuarios:TInfraApiUsuario;
    class var FPedidos: TInfraApiPedido;
    class var FClientes: TInfraApiEntidadeCliente;
    class var FDashboard: TInfraApiDashboard;


    class function Cliente: TApiCliente;


  public
    class function Auth: TInfraApiAuth;
    class function Ingredientes: TInfraApiIngrediente;
    class function Categorias: TInfraApiCategoria;
    class function Produtos: TInfraApiProduto;
    class function Usuarios: TInfraApiUsuario;
    class function Pedidos: TInfraApiPedido;
    class function Clientes: TInfraApiEntidadeCliente;
    class function Dashboard: TInfraApiDashboard;

    class procedure Finalizar;
  end;

implementation

const
{$ifdef android}
  API_BASE_URL = 'http://192.168.15.68:9000';
{$else}
  API_BASE_URL = 'http://localhost:9000';
{$endif}


{ TApiManager }

// cliente lazy: cria na primeira vez que alguem precisar
class function TApiManager.Cliente: TApiCliente;
begin
  if not Assigned(FCliente) then
    FCliente := TApiCliente.Create(API_BASE_URL);
  Result := FCliente;
end;

class function TApiManager.Clientes: TInfraApiEntidadeCliente;
begin
  if not Assigned(FClientes) then
    FClientes := TInfraApiEntidadeCliente.Create(Cliente);
  Result := FClientes;

end;

class function TApiManager.Dashboard: TInfraApiDashboard;
begin
  if not Assigned(FDashboard) then
    FDashboard := TInfraApiDashboard.Create(Cliente);
  Result := FDashboard;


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

class function TApiManager.Pedidos: TInfraApiPedido;
begin
  if not Assigned(FPedidos) then
    FPedidos := TInfraApiPedido.Create(Cliente);
  Result := FPedidos;

end;

class function TApiManager.Produtos: TInfraApiProduto;
begin
  if not Assigned(FProdutos) then
    FProdutos := TInfraApiProduto.Create(Cliente);
  Result := FProdutos;
end;

class function TApiManager.Usuarios: TInfraApiUsuario;
begin
    if not Assigned(FUsuarios) then
    FUsuarios := TInfraApiUsuario.Create(Cliente);
  Result := FUsuarios;

end;

class procedure TApiManager.Finalizar;
begin
  FAuth.Free;
  FIngredientes.Free;
  FCategorias.Free;
  FProdutos.Free;
  FPedidos.free;
  FClientes.Free;
  FDashboard.Free;



  FCliente.Free;  //CLIENT /GESTOR

end;

end.
