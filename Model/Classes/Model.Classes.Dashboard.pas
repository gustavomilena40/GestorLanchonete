unit Model.Classes.Dashboard;

interface

uses
  System.Generics.Collections;

type
  // produto vendido (lanches/produtos mais vendidos)
  TDashboardProduto = class
  private
    FNome: string;
    FQuantidade: Integer;
    FTotal: Double;
  FPosicao: Integer;
  published
    property Nome: string read FNome write FNome;
    property Quantidade: Integer read FQuantidade write FQuantidade;
    property Total: Double read FTotal write FTotal;
      property Posicao: Integer read FPosicao write FPosicao;
  end;

  // ingrediente utilizado (consumo real: composicao dos vendidos + adicionais)
  TDashboardIngrediente = class
  private
    FNome: string;
    FQuantidade: Integer;
      FPosicao: Integer;
  published
    property Nome: string read FNome write FNome;
    property Quantidade: Integer read FQuantidade write FQuantidade;
      property Posicao: Integer read FPosicao write FPosicao;
  end;

  // objeto raiz do relatorio: resumo + duas listas
  TDashboard = class
  private
    FTotalPedidos: Integer;
    FFaturamento: Double;
    FDescontos: Double;
    FTicketMedio: Double;
    FProdutos: TObjectList<TDashboardProduto>;
    FIngredientes: TObjectList<TDashboardIngrediente>;
  public
    constructor Create;
    destructor Destroy; override;
  published
    property TotalPedidos: Integer read FTotalPedidos write FTotalPedidos;
    property Faturamento: Double read FFaturamento write FFaturamento;
    property Descontos: Double read FDescontos write FDescontos;
    property TicketMedio: Double read FTicketMedio write FTicketMedio;
    property Produtos: TObjectList<TDashboardProduto> read FProdutos write FProdutos;
    property Ingredientes: TObjectList<TDashboardIngrediente> read FIngredientes write FIngredientes;
  end;

implementation

constructor TDashboard.Create;
begin
  inherited;
  FProdutos := TObjectList<TDashboardProduto>.Create;
  FIngredientes := TObjectList<TDashboardIngrediente>.Create;
end;

destructor TDashboard.Destroy;
begin
  FProdutos.Free;
  FIngredientes.Free;
  inherited;
end;

end.
