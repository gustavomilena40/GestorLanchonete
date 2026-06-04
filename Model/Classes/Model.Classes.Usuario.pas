unit Model.Classes.Usuario;

interface

type
  TUsuario = class
  private
    FId: Integer;
    FNome: string;
    FLogin: string;
    FSenha: string;
    FPerfil: string;
  published
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property Login: string read FLogin write FLogin;
    property Senha: string read FSenha write FSenha;
    property Perfil: string read FPerfil write FPerfil;
  end;

implementation

end.
