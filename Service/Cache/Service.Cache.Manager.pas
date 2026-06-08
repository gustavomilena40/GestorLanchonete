unit Service.Cache.Manager;

interface

uses
  System.Generics.Collections,
  Service.Cache.Lista,
  Model.Classes.Ingrediente, Model.Classes.Produto, Model.Classes.Categoria,
  Model.Classes.Usuario, Service.Cache.Carrinho,
  Model.Classes.Cliente;

type
  TCacheManager = class
  private
    class var FIngredientes: TListaCache<TIngrediente>;
    class var FProdutos: TListaCache<TProduto>;
    class var FCategorias: TListaCache<TCategoria>;
    class var FUsuarios: TListaCache<TUsuario>;
    class var FClientes:TListaCache<TCliente>;
    class var FCarrinho: TCarrinho;
  public
    class function Ingredientes: TListaCache<TIngrediente>;
    class function Produtos: TListaCache<TProduto>;
    class function Categorias: TListaCache<TCategoria>;
    class function Usuarios: TListaCache<TUsuario>;
    class function Clientes: TListaCache<TCliente>;
    class function Carrinho: TCarrinho;
    class procedure Liberar;
  end;

implementation

uses
  Service.API.Manager;

class function TCacheManager.Ingredientes: TListaCache<TIngrediente>;
begin
  if not Assigned(FIngredientes) then
    FIngredientes := TListaCache<TIngrediente>.Create(
      function: TObjectList<TIngrediente>
      begin
        Result := TApiManager.Ingredientes.GetTodos;   // como carrega
      end,
      function(I: TIngrediente): Integer
      begin
        Result := I.Id;   // como pega o id
      end);
  Result := FIngredientes;
end;

class function TCacheManager.Produtos: TListaCache<TProduto>;
begin
  if not Assigned(FProdutos) then
    FProdutos := TListaCache<TProduto>.Create(
      function: TObjectList<TProduto>
      begin
        Result := TApiManager.Produtos.GetTodos;
      end,
      function(P: TProduto): Integer
      begin
        Result := P.Id;
      end);
  Result := FProdutos;
end;

class function TCacheManager.Carrinho: TCarrinho;
begin
  if not Assigned(FCarrinho) then
    FCarrinho := TCarrinho.Create;
  Result := FCarrinho;
end;

class function TCacheManager.Categorias: TListaCache<TCategoria>;
begin
  if not Assigned(FCategorias) then
    FCategorias := TListaCache<TCategoria>.Create(
      function: TObjectList<TCategoria>
      begin
        Result := TApiManager.Categorias.GetTodos;
      end,
      function(C: TCategoria): Integer
      begin
        Result := C.Id;
      end);
  Result := FCategorias;
end;

class function TCacheManager.Clientes: TListaCache<TCliente>;
begin
  if not Assigned(FClientes) then
    FClientes := TListaCache<TCliente>.Create(
      function: TObjectList<TCliente>
      begin
        Result := TApiManager.Clientes.GetTodos;   // como carrega
      end,
      function(C: TCliente): Integer
      begin
        Result := C.Id;   // como pega o id
      end);
  Result := FClientes;
end;

class function TCacheManager.Usuarios: TListaCache<TUsuario>;
begin
  if not Assigned(FUsuarios) then
    FUsuarios := TListaCache<TUsuario>.Create(
      function: TObjectList<TUsuario>
      begin
        Result := TApiManager.Usuarios.GetTodos;
      end,
      function(U: TUsuario): Integer
      begin
        Result := U.Id;
      end);
  Result := FUsuarios;
end;

class procedure TCacheManager.Liberar;
begin
  FIngredientes.Free;
  FProdutos.Free;
  FCategorias.Free;
  FUsuarios.free;
  FCarrinho.Free;
end;

end.
