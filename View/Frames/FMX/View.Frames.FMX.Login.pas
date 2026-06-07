unit View.Frames.FMX.Login;

interface

uses
  System.SysUtils, System.Classes, System.Threading,
  FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Edit, FMX.Layouts, View.Frames.FMX.Base, FMX.Effects, FMX.Objects, FMX.Ani;

type
  TFrameLogin = class(TFrameBase)
    Image1: TImage;
    lbInfo: TLabel;
    Line1: TLine;
    layDados: TLayout;
    layUser: TLayout;
    lbUsuario: TLabel;
    recUser: TRectangle;
    edUser: TEdit;
    lbIConUser: TLabel;
    LaySenha: TLayout;
    lbSenha: TLabel;
    recSenha: TRectangle;
    edSenha: TEdit;
    lbIconSenha: TLabel;
    recBtLogin: TRectangle;
    LBBtnFechar: TLabel;
    lbErro: TLabel;
    procedure recBtLoginClick(Sender: TObject);
    procedure edUserKeyUp(Sender: TObject; var Key: Word; var KeyChar: WideChar;
      Shift: TShiftState);
    procedure edSenhaKeyUp(Sender: TObject; var Key: Word;
      var KeyChar: WideChar; Shift: TShiftState);
  private
    procedure SetCarregando(ACarregando: Boolean);
    procedure MostrarErro(const AMensagem: string);
    procedure FazerLogin;
  public
    constructor Create(AOwner: TComponent); override;
    procedure iniciar; override;

  end;

implementation

{$R *.fmx}

uses
  Service.API.Manager,
  Service.Security.Sessao,
  Model.Classes.Usuario,
  Infra.API.Cliente, System.UITypes;

constructor TFrameLogin.Create(AOwner: TComponent);
begin
  inherited;
  edSenha.Password := True;
  // se tiver um label de erro, esconde aqui: LblErro.Visible := False;
end;

procedure TFrameLogin.SetCarregando(ACarregando: Boolean);
begin
  recBtLogin.Enabled := not ACarregando;
  edUser.Enabled := not ACarregando;
  edSenha.Enabled := not ACarregando;
  if ACarregando then
    LBBtnFechar.Text := 'Entrando...'
  else
    LBBtnFechar.Text := 'Entrar';
end;

procedure TFrameLogin.MostrarErro(const AMensagem: string);
begin
  // se criar um LblErro, mostra aqui. Por enquanto, provisório:
  lberro.Text := AMensagem;
  lberro.TextSettings.FontColor := TAlphaColors.Red;
end;

procedure TFrameLogin.recBtLoginClick(Sender: TObject);
begin
  if edUser.Text.Trim.IsEmpty or edSenha.Text.IsEmpty then
  begin
    MostrarErro('Informe usuário e senha.');
    Exit;
  end;
  FazerLogin;
end;

procedure TFrameLogin.edSenhaKeyUp(Sender: TObject; var Key: Word;
  var KeyChar: WideChar; Shift: TShiftState);
begin
  inherited;
  if Key = vkTab then
    begin
      eduser.SetFocus;
      Key := 0;
    end;

  if Key = 13 then
    begin
      recBtLoginClick(nil);
      Key := 0;
    end;


end;

procedure TFrameLogin.edUserKeyUp(Sender: TObject; var Key: Word;
  var KeyChar: WideChar; Shift: TShiftState);
begin
  inherited;
    if Key = vkTab then
  begin
    edSenha.SetFocus;
    Key := 0;   // consome o tab, evita comportamento padrão
  end;

end;

procedure TFrameLogin.FazerLogin;
var
  LLogin, LSenha: string;
begin
  LLogin := edUser.Text.Trim;
  LSenha := edSenha.Text;
  SetCarregando(True);

  TTask.Run(
    procedure
    var
      Usuario: TUsuario;
    begin
      try
        Usuario := TApiManager.Auth.Login(LLogin, LSenha);
        TThread.Queue(nil,
          procedure
          begin
            SetCarregando(False);
            TSessao.Instancia.Login(Usuario);
            DispararClose;   // fecha o overlay -> revela o menu
          end);
      except
        on E: EApiException do
          TThread.Queue(nil,
            procedure
            begin
              SetCarregando(False);
              MostrarErro('Usuário ou senha inválidos.');
            end);
        on E: Exception do
        begin
          var LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              SetCarregando(False);
              MostrarErro('Erro ao conectar: ' + LMsg);
            end);
        end;
      end;
    end);
end;

procedure TFrameLogin.iniciar;
begin
  inherited;
  eduser.SetFocus;

  {$ifdef debug}
  eduser.text:='admin';
  edsenha.text:='admin123';
  {$endif}
end;

end.
