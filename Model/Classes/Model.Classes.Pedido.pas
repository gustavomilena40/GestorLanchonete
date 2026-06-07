unit Model.Classes.Pedido;

interface

uses
  System.Generics.Collections, Model.Classes.PedidoProduto;

type
  TPedido = class
  private
    FId: Integer;
    FIdCliente: Integer;
    FData: string;
    FStatus: string;
    FValorTotal: Double;
    FDesconto: Double;
    FProdutos: TObjectList<TPedidoProduto>;
  public
    constructor Create;
    destructor Destroy; override;
  published
    property Id: Integer read FId write FId;
    property IdCliente: Integer read FIdCliente write FIdCliente;
    property Data: string read FData write FData;
    property Status: string read FStatus write FStatus;
    property ValorTotal: Double read FValorTotal write FValorTotal;
    property Desconto: Double read FDesconto write FDesconto;
    property Produtos: TObjectList<TPedidoProduto> read FProdutos write FProdutos;
  end;

implementation

constructor TPedido.Create;
begin
  inherited;
  FProdutos := TObjectList<TPedidoProduto>.Create;
end;

destructor TPedido.Destroy;
begin
  FProdutos.Free;
  inherited;
end;

end.
