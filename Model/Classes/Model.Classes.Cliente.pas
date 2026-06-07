unit Model.Classes.Cliente;

interface

type
  TCliente = class
  private
    FId: Integer;
    FNome: string;
    FDataCadastro: string;   // ISO 8601, ex: '2026-06-04'
    FTelefone:String;
  published
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property DataCadastro: string read FDataCadastro write FDataCadastro;
    Property Telefone :STring read FTelefone write FTelefone;
  end;

implementation

end.
