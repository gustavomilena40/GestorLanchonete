unit Service.Cache.Lista;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  // encapsula uma lista cacheada de T, com lógica de carga/busca/invalidação
  TListaCache<T: class> = class
  private
    FLista: TObjectList<T>;
    FCarregado: Boolean;
    FCarregador: TFunc<TObjectList<T>>;   // como buscar (injetado)
    FObterId: TFunc<T, Integer>;          // como pegar o id de um T (injetado)
  public
    constructor Create(ACarregador: TFunc<TObjectList<T>>; AObterId: TFunc<T, Integer>);
    destructor Destroy; override;

    function Lista: TObjectList<T>;       // serve do cache, carrega se preciso
    function BuscarPorId(AId: Integer): T;
    procedure Invalidar;
  end;

implementation

constructor TListaCache<T>.Create(ACarregador: TFunc<TObjectList<T>>; AObterId: TFunc<T, Integer>);
begin
  inherited Create;
  FCarregador := ACarregador;   // funcao que busca na API
  FObterId := AObterId;         // funcao que extrai o id de um item
  FCarregado := False;
end;

destructor TListaCache<T>.Destroy;
begin
  if Assigned(FLista) then
    FLista.Free;
  inherited;
end;

function TListaCache<T>.Lista: TObjectList<T>;
begin
  if not FCarregado then
  begin
    if Assigned(FLista) then
      FreeAndNil(FLista);
    FLista := FCarregador();   // chama a funcao injetada que busca na API
    FCarregado := True;
  end;
  Result := FLista;
end;

function TListaCache<T>.BuscarPorId(AId: Integer): T;
var
  Item: T;
begin
  Result := nil;
  for Item in Lista do
    if FObterId(Item) = AId then
      Exit(Item);
end;

procedure TListaCache<T>.Invalidar;
begin
  FCarregado := False;
end;

end.
