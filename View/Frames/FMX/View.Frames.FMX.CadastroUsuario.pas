unit View.Frames.FMX.CadastroUsuario;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Layouts, FMX.ListBox, FMX.Edit,
  FMX.Controls.Presentation, FMX.Objects,
  Model.Classes.Usuario;

type
  TFrameCadastroUsuario = class(TFrameBase)
    LayoutRaiz: TLayout;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    recConteudo: TRectangle;
    layForm: TLayout;
    recCardForm: TRectangle;
    VertScrollBox1: TVertScrollBox;
    layCampos: TLayout;
    layNome: TLayout;
    lbNome: TLabel;
    recNome: TRectangle;
    edNome: TEdit;
    layLogin: TLayout;
    lbLogin: TLabel;
    recLogin: TRectangle;
    edLogin: TEdit;
    laySenha: TLayout;
    lbSenha: TLabel;
    recSenha: TRectangle;
    edSenha: TEdit;
    layPerfil: TLayout;
    lbPerfil: TLabel;
    cbPerfil: TComboBox;
    layBotoesForm: TFlowLayout;
    recBtnNovo: TRectangle;
    lbBtnNovo: TLabel;
    recBtnSalvar: TRectangle;
    lbBtnSalvar: TLabel;
    recBtnExcluir: TRectangle;
    lbBtnExcluir: TLabel;
    layLista: TLayout;
    ListBoxUsuarios: TListBox;
    Label1: TLabel;
    Label2: TLabel;
    procedure recBtnSalvarClick(Sender: TObject);
    procedure recBtnNovoClick(Sender: TObject);
    procedure recBtnExcluirClick(Sender: TObject);
    procedure ListBoxUsuariosItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
  private
    FIdEmEdicao: Integer;
    procedure CarregarLista;
    procedure PreencherForm(AUsr: TUsuario);
    procedure LimparForm;
    function FormParaObjeto: TUsuario;
    procedure AdicionarItemNaLista(AUsr: TUsuario);
  public
    procedure Iniciar; override;
  end;

implementation

{$R *.fmx}

uses
  System.Threading, System.Generics.Collections,
  Service.Cache.Manager, Service.API.Manager,
  Service.Navigation.Manager, Model.Generics.Types,
  Infra.API.Util,Service.Security.Sessao;

{ Ciclo de vida }

procedure TFrameCadastroUsuario.Iniciar;
begin
  inherited;
  FIdEmEdicao := 0;
  cbPerfil.ItemIndex := 2;   // default: atendente (o menos privilegiado)
  CarregarLista;
end;

{ Lista }

procedure TFrameCadastroUsuario.CarregarLista;
begin
  ListBoxUsuarios.Clear;
  TTask.Run(
    procedure
    begin
      try
        TCacheManager.Usuarios.Lista;
        TThread.Queue(nil,
          procedure
          var
            Usr: TUsuario;
          begin
            for Usr in TCacheManager.Usuarios.Lista do
              AdicionarItemNaLista(Usr);
          end);
      except
        on E: Exception do
        begin
          var LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              TNavigationManager.Mensagem('Erro', 'Erro ao carregar: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFrameCadastroUsuario.AdicionarItemNaLista(AUsr: TUsuario);
var
  Item: TListBoxItem;
begin
  Item := TListBoxItem.Create(ListBoxUsuarios);
  Item.Parent := ListBoxUsuarios;
  Item.Text := Format('%s  (%s)  -  %s', [AUsr.Nome, AUsr.Login, AUsr.Perfil]);
  Item.Tag := AUsr.Id;
  Item.Height := 44;
end;

procedure TFrameCadastroUsuario.ListBoxUsuariosItemClick(
  const Sender: TCustomListBox; const Item: TListBoxItem);
var
  Usr: TUsuario;
begin
  Usr := TCacheManager.Usuarios.BuscarPorId(Item.Tag);
  if Assigned(Usr) then
    PreencherForm(Usr);
end;

{ Form }

procedure TFrameCadastroUsuario.PreencherForm(AUsr: TUsuario);
begin
  FIdEmEdicao := AUsr.Id;
  edNome.Text := AUsr.Nome;
  edLogin.Text := AUsr.Login;
  edSenha.Text := '';   // nunca exibe a senha (vem hasheada); vazio = manter
  cbPerfil.ItemIndex := cbPerfil.Items.IndexOf(AUsr.Perfil);
  lbBtnSalvar.Text := 'Atualizar';
end;

procedure TFrameCadastroUsuario.LimparForm;
begin
  FIdEmEdicao := 0;
  edNome.Text := '';
  edLogin.Text := '';
  edSenha.Text := '';
  cbPerfil.ItemIndex := 2;   // atendente
  lbBtnSalvar.Text := 'Salvar';
  edNome.SetFocus;
end;

function TFrameCadastroUsuario.FormParaObjeto: TUsuario;
begin
  Result := TUsuario.Create;
  Result.Id := FIdEmEdicao;
  Result.Nome := edNome.Text.Trim;
  Result.Login := edLogin.Text.Trim;
  Result.Senha := edSenha.Text;   // texto puro; o back faz o hash. vazio = manter (back trata)
  if cbPerfil.ItemIndex >= 0 then
    Result.Perfil := cbPerfil.Items[cbPerfil.ItemIndex]
  else
    Result.Perfil := 'atendente';
end;

{ Botões }

procedure TFrameCadastroUsuario.recBtnNovoClick(Sender: TObject);
begin
  LimparForm;
end;

procedure TFrameCadastroUsuario.recBtnSalvarClick(Sender: TObject);
var
  Usr: TUsuario;
  Editando: Boolean;
begin
  if edNome.Text.Trim.IsEmpty then
  begin
    TNavigationManager.Mensagem('Atenção', 'Informe o nome.', MTAviso);
    Exit;
  end;
  if edLogin.Text.Trim.IsEmpty then
  begin
    TNavigationManager.Mensagem('Atenção', 'Informe o login.', MTAviso);
    Exit;
  end;

  Editando := FIdEmEdicao > 0;

  // na criação, senha é obrigatória; na edição, vazia = mantém a atual
  if (not Editando) and edSenha.Text.IsEmpty then
  begin
    TNavigationManager.Mensagem('Atenção', 'Informe uma senha para o novo usuário.', MTAviso);
    Exit;
  end;

  Usr := FormParaObjeto;

  recBtnSalvar.Enabled := False;
  lbBtnSalvar.Text := 'Salvando...';

  TTask.Run(
    procedure
    begin
      try
        if Editando then
          TApiManager.Usuarios.Atualizar(Usr)
        else
          TApiManager.Usuarios.Criar(Usr);

        TThread.Queue(nil,
          procedure
          begin
            recBtnSalvar.Enabled := True;
            Usr.Free;
            TCacheManager.Usuarios.Invalidar;
            LimparForm;
            CarregarLista;
          end);
      except
        on E: Exception do
        begin
          var LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              recBtnSalvar.Enabled := True;
              lbBtnSalvar.Text := 'Salvar';
              Usr.Free;
              TNavigationManager.Mensagem('Erro', 'Erro ao salvar: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFrameCadastroUsuario.recBtnExcluirClick(Sender: TObject);
var
  LId: Integer;
begin
  if FIdEmEdicao <= 0 then
  begin
    TNavigationManager.Mensagem('Atenção', 'Selecione um usuário para excluir.', MTAviso);
    Exit;
  end;


  if FIdEmEdicao = TSessao.Instancia.Usuario.Id then
  begin
    TNavigationManager.Mensagem('Atenção', 'Você não pode excluir o próprio usuário logado.', MTAviso);
    Exit;
  end;

  if FIdEmEdicao = 1 then
  begin
    TNavigationManager.Mensagem('Atenção', 'Você não pode excluir o usuario admin', MTAviso);
    Exit;
  end;


  LId := FIdEmEdicao;
  recBtnExcluir.Enabled := False;

  TTask.Run(
    procedure
    begin
      try
        TApiManager.Usuarios.Excluir(LId);
        TThread.Queue(nil,
          procedure
          begin
            recBtnExcluir.Enabled := True;
            TCacheManager.Usuarios.Invalidar;
            LimparForm;
            CarregarLista;
          end);
      except
        on E: Exception do
        begin
          var LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              recBtnExcluir.Enabled := True;
              TNavigationManager.Mensagem('Não foi possível excluir', LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

end.
