unit Model.Classes.Categoria;

interface

type
  TCategoria = class
  private
    FId: Integer;
    FNome: string;
  published
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
  end;

implementation

end.
