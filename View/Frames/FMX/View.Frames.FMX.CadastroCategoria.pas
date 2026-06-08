unit View.Frames.FMX.CadastroCategoria;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Layouts, FMX.ListBox, FMX.Edit,
  FMX.Controls.Presentation, FMX.Objects,
  Model.Classes.Categoria;

type
  TFrameCadastroCategoria = class(TFrameBase)
    LayoutRaiz: TLayout;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    recConteudo: TRectangle;
    layForm: TLayout;
    recCardForm: TRectangle;
    VertScrollBox1: TVertScrollBox;
    flowBotoes: TFlowLayout;
    layNome: TLayout;
    lbNome: TLabel;
    recNome: TRectangle;
    edNome: TEdit;
    recBtnNovo: TRectangle;
    lbBtnNovo: TLabel;
    recBtnSalvar: TRectangle;
    lbBtnSalvar: TLabel;
    recBtnExcluir: TRectangle;
    lbBtnExcluir: TLabel;
    layLista: TLayout;
    ListBoxCategorias: TListBox;
    Label3: TLabel;
    Label1: TLabel;
    procedure recBtnSalvarClick(Sender: TObject);
    procedure recBtnNovoClick(Sender: TObject);
    procedure recBtnExcluirClick(Sender: TObject);
    procedure ListBoxIngredientesItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
    procedure FramePainting(Sender: TObject; Canvas: TCanvas;
      const ARect: TRectF);
  private
    FIdEmEdicao: Integer;
    procedure CarregarLista;
    procedure PreencherForm(ACat: TCategoria);
    procedure LimparForm;
    function FormParaObjeto: TCategoria;
    procedure AdicionarItemNaLista(ACat: TCategoria);
  public
    procedure Iniciar; override;
  end;

implementation

{$R *.fmx}

uses
  System.Threading, System.Generics.Collections,
  Service.Cache.Manager, Service.API.Manager,
  Service.Navigation.Manager, Model.Generics.Types,
  Infra.API.Util;   // ajuste pro nome da unit do ExtrairMensagemErro

{ Ciclo de vida }

procedure TFrameCadastroCategoria.Iniciar;
begin
  inherited;
  FIdEmEdicao := 0;
  CarregarLista;
end;

{ Lista }

procedure TFrameCadastroCategoria.CarregarLista;
begin
  ListBoxCategorias.Clear;
  TTask.Run(
    procedure
    begin
      try
        TCacheManager.Categorias.Lista;   // garante carregado
        TThread.Queue(nil,
          procedure
          var
            Cat: TCategoria;
          begin
            for Cat in TCacheManager.Categorias.Lista do
              AdicionarItemNaLista(Cat);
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

procedure TFrameCadastroCategoria.AdicionarItemNaLista(ACat: TCategoria);
var
  Item: TListBoxItem;
begin
  Item := TListBoxItem.Create(ListBoxCategorias);
  Item.Parent := ListBoxCategorias;
  Item.Text := ACat.Nome;
  Item.Tag := ACat.Id;
  Item.Height := 44;
end;

procedure TFrameCadastroCategoria.ListBoxIngredientesItemClick(
  const Sender: TCustomListBox; const Item: TListBoxItem);
var
  Cat: TCategoria;
begin
  Cat := TCacheManager.Categorias.BuscarPorId(Item.Tag);   // lookup local
  if Assigned(Cat) then
    PreencherForm(Cat);
end;

{ Form }

procedure TFrameCadastroCategoria.PreencherForm(ACat: TCategoria);
begin
  FIdEmEdicao := ACat.Id;
  edNome.Text := ACat.Nome;
  lbBtnSalvar.Text := 'Atualizar';
end;

procedure TFrameCadastroCategoria.LimparForm;
begin
  FIdEmEdicao := 0;
  edNome.Text := '';
  lbBtnSalvar.Text := 'Salvar';
  edNome.SetFocus;
end;

function TFrameCadastroCategoria.FormParaObjeto: TCategoria;
begin
  Result := TCategoria.Create;
  Result.Id := FIdEmEdicao;
  Result.Nome := edNome.Text.Trim;
end;

procedure TFrameCadastroCategoria.FramePainting(Sender: TObject;
  Canvas: TCanvas; const ARect: TRectF);
begin
  inherited;
  ListBoxCategorias.Height := layLista.Height - 20;
  layNome.Width := reccardform.Width-20;

end;

{ Botões }

procedure TFrameCadastroCategoria.recBtnNovoClick(Sender: TObject);
begin
  LimparForm;
end;

procedure TFrameCadastroCategoria.recBtnSalvarClick(Sender: TObject);
var
  Cat: TCategoria;
  Editando: Boolean;
begin
  if edNome.Text.Trim.IsEmpty then
  begin
    TNavigationManager.Mensagem('Atenção', 'Informe o nome da categoria.', MTAviso);
    Exit;
  end;

  Cat := FormParaObjeto;
  Editando := FIdEmEdicao > 0;

  recBtnSalvar.Enabled := False;
  lbBtnSalvar.Text := 'Salvando...';

  TTask.Run(
    procedure
    begin
      try
        if Editando then
          TApiManager.Categorias.Atualizar(Cat)
        else
          TApiManager.Categorias.Criar(Cat);

        TThread.Queue(nil,
          procedure
          begin
            recBtnSalvar.Enabled := True;
            Cat.Free;
            TCacheManager.Categorias.Invalidar;
            LimparForm;
            CarregarLista;
          end);
      except
        on E: Exception do
        begin
          var LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              recBtnSalvar.Enabled := True;
              lbBtnSalvar.Text := 'Salvar';
              Cat.Free;
              TNavigationManager.Mensagem('Erro', 'Erro ao salvar: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFrameCadastroCategoria.recBtnExcluirClick(Sender: TObject);
var
  LId: Integer;
begin
  if FIdEmEdicao <= 0 then
  begin
    TNavigationManager.Mensagem('Atenção', 'Selecione uma categoria para excluir.', MTAviso);
    Exit;
  end;

  LId := FIdEmEdicao;
  recBtnExcluir.Enabled := False;

  TTask.Run(
    procedure
    begin
      try
        TApiManager.Categorias.Excluir(LId);
        TThread.Queue(nil,
          procedure
          begin
            recBtnExcluir.Enabled := True;
            TCacheManager.Categorias.Invalidar;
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
