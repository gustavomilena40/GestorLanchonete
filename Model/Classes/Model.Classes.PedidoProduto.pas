unit Model.Classes.PedidoProduto;

interface

uses
  System.Generics.Collections, Model.Classes.PedidoProdutoIngrediente;

type
  TPedidoProduto = class
  private
    FId: Integer;
    FIdPedido: Integer;
    FIdProduto: Integer;
    FNomeProduto: string;
    FValorUnitario: Double;
    FQuantidade: Integer;
    FValorTotal: Double;
    FIngredientes: TObjectList<TPedidoProdutoIngrediente>;
    FEhPromocao:Boolean;
  public
    constructor Create;
    destructor Destroy; override;
  published
    property Id: Integer read FId write FId;
    property IdPedido: Integer read FIdPedido write FIdPedido;
    property IdProduto: Integer read FIdProduto write FIdProduto;
    property NomeProduto: string read FNomeProduto write FNomeProduto;
    property ValorUnitario: Double read FValorUnitario write FValorUnitario;
    property Quantidade: Integer read FQuantidade write FQuantidade;
    property ValorTotal: Double read FValorTotal write FValorTotal;
    property Ingredientes: TObjectList<TPedidoProdutoIngrediente> read FIngredientes write FIngredientes;
    property EhPromocao: Boolean read FEhPromocao write FEhPromocao;
  end;

implementation

constructor TPedidoProduto.Create;
begin
  inherited;
  FIngredientes := TObjectList<TPedidoProdutoIngrediente>.Create;
end;

destructor TPedidoProduto.Destroy;
begin
  FIngredientes.Free;
  inherited;
end;

end.
