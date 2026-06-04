unit Model.Classes.Ingrediente;

interface

type
  TIngrediente = class
  private
    FId: Integer;
    FNome: string;
    FValor: Double;
  published
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property Valor: Double read FValor write FValor;
  end;

implementation

end.
