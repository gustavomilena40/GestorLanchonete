unit Model.Classes.Produto;

interface

uses
  System.Generics.Collections, Model.classes.Ingrediente;

type
  TProduto = class
  private
    FId: Integer;
    FNome: string;
    FValorBase: Double;
    FIdCategoria: Integer;
    FIngredientes: TObjectList<TIngrediente>;
  public
    constructor Create;
    destructor Destroy; override;
  published
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property ValorBase: Double read FValorBase write FValorBase;
    property IdCategoria: Integer read FIdCategoria write FIdCategoria;
    property Ingredientes: TObjectList<TIngrediente> read FIngredientes write FIngredientes;
  end;

implementation

constructor TProduto.Create;
begin
  inherited;
  FIngredientes := TObjectList<TIngrediente>.Create;
end;

destructor TProduto.Destroy;
begin
  FIngredientes.Free;
  inherited;
end;

end.
