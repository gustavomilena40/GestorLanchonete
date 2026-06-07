unit Model.Classes.PedidoProdutoIngrediente;

interface

type
  TPedidoProdutoIngrediente = class
  private
    FId: Integer;
    FIdPedido: Integer;
    FIdPedidoProduto: Integer;
    FIdIngrediente: Integer;
    FNomeIngrediente: string;
    FValor: Double;
    FTipo: string;   // 'adicional' ou 'removido'
  published
    property Id: Integer read FId write FId;
    property IdPedido: Integer read FIdPedido write FIdPedido;
    property IdPedidoProduto: Integer read FIdPedidoProduto write FIdPedidoProduto;
    property IdIngrediente: Integer read FIdIngrediente write FIdIngrediente;
    property NomeIngrediente: string read FNomeIngrediente write FNomeIngrediente;
    property Valor: Double read FValor write FValor;
    property Tipo: string read FTipo write FTipo;
  end;

implementation

end.
