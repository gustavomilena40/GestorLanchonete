unit View.Frames.FMX.CadastroIngrediente;

interface

uses
  System.SysUtils, System.Classes, System.Threading,
  System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Edit, FMX.Layouts, FMX.Objects, FMX.ListBox,
  View.Frames.FMX.Base, Model.Classes.Ingrediente, FMX.Graphics, System.Types;

type
  TFrameCadastroIngrediente = class(TFrameBase)
    LayoutRaiz: TLayout;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    recConteudo: TRectangle;
    layForm: TLayout;
    recCardForm: TRectangle;
    layNome: TLayout;
    lbNome: TLabel;
    recNome: TRectangle;
    edNome: TEdit;
    layValor: TLayout;
    lbValor: TLabel;
    recValor: TRectangle;
    edValor: TEdit;
    layLista: TLayout;
    ListBoxIngredientes: TListBox;
    flowBotoes: TFlowLayout;
    recBtnExcluir: TRectangle;
    lbBtnExcluir: TLabel;
    recBtnNovo: TRectangle;
    lbBtnNovo: TLabel;
    recBtnSalvar: TRectangle;
    lbBtnSalvar: TLabel;
    VertScrollBox1: TVertScrollBox;
    recHeaderLista: TRectangle;
    lbColNome: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    procedure recBtnSalvarClick(Sender: TObject);
    procedure recBtnNovoClick(Sender: TObject);
    procedure ListBoxIngredientesItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
    procedure recBtnExcluirClick(Sender: TObject);
    procedure FrameResized(Sender: TObject);
    procedure FramePainting(Sender: TObject; Canvas: TCanvas;
      const ARect: TRectF);
  private
    FIdEmEdicao: Integer;   // 0 = novo; >0 = editando
    procedure CarregarLista;
    procedure PreencherForm(AIng: TIngrediente);
    procedure LimparForm;
    function FormParaObjeto: TIngrediente;
    procedure AdicionarItemNaLista(AIng: TIngrediente);
  public
    procedure Iniciar; override;
  end;

implementation


{$R *.fmx}

uses
  Service.cache.Manager, Infra.API.Cliente, FMX.Dialogs,
  Service.API.Manager,Service.Navigation.Manager, Model.Generics.Types;

{ Ciclo de vida }

procedure TFrameCadastroIngrediente.Iniciar;
begin
  inherited;
  FIdEmEdicao := 0;
  CarregarLista;

  ListBoxIngredientes.Height := layLista.Height - 20;
    layNome.Width := flowBotoes.Width-6;
  layValor.Width := flowBotoes.Width-6;

end;

{ Lista }
procedure TFrameCadastroIngrediente.CarregarLista;
begin
  ListBoxIngredientes.Clear;
  TTask.Run(
    procedure
    begin
      try
        TCacheManager.Ingredientes.Invalidar;
        TCacheManager.Ingredientes.Lista;   // garante carregado
        TThread.Queue(nil,
          procedure
          var
            Ing: TIngrediente;
          begin
            for Ing in TCacheManager.Ingredientes.Lista do
              AdicionarItemNaLista(Ing);
          end);
      except
        on E: Exception do
        begin
          var LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              ShowMessage('Erro ao carregar: ' + LMsg);
            end);
        end;
      end;
    end);
end;

procedure TFrameCadastroIngrediente.AdicionarItemNaLista(AIng: TIngrediente);
var
  Item: TListBoxItem;
begin
  Item := TListBoxItem.Create(ListBoxIngredientes);
  Item.Parent := ListBoxIngredientes;
  Item.Text := Format('%s  -  R$ %.2f', [AIng.Nome, AIng.Valor]);
  Item.Tag := AIng.Id;   // guarda o id pra editar/excluir
  Item.Height := 35;
end;

procedure TFrameCadastroIngrediente.ListBoxIngredientesItemClick(
  const Sender: TCustomListBox; const Item: TListBoxItem);
var
  Ing: TIngrediente;
begin
  Ing := TCacheManager.Ingredientes.BuscarPorId(Item.Tag);   // lookup local, instantâneo
  if Assigned(Ing) then
    PreencherForm(Ing);   // só lê os dados, NÃO libera (é do cache)
end;

{ Form }

procedure TFrameCadastroIngrediente.PreencherForm(AIng: TIngrediente);
begin
  FIdEmEdicao := AIng.Id;
  edNome.Text := AIng.Nome;
  edValor.Text := FormatFloat('0.00', AIng.Valor);
  lbBtnSalvar.Text := 'Atualizar';
end;

procedure TFrameCadastroIngrediente.LimparForm;
begin
  FIdEmEdicao := 0;
  edNome.Text := '';
  edValor.Text := '';
  lbBtnSalvar.Text := 'Salvar';
  edNome.SetFocus;
end;

function TFrameCadastroIngrediente.FormParaObjeto: TIngrediente;
var
  LValor: Double;
    LFmt: TFormatSettings;
begin
  Result := TIngrediente.Create;
  Result.Id := FIdEmEdicao;
  Result.Nome := edNome.Text.Trim;
  // aceita vírgula ou ponto
  LFmt := TFormatSettings.Create;
  LFmt.DecimalSeparator := '.';   // diz explicitamente que o separador é ponto
  if not TryStrToFloat(StringReplace(edValor.Text, ',', '.', [rfReplaceAll]), LValor, LFmt) then
    LValor := 0;

  Result.Valor := LValor;
end;

procedure TFrameCadastroIngrediente.FramePainting(Sender: TObject;
  Canvas: TCanvas; const ARect: TRectF);
begin
  inherited;
  ListBoxIngredientes.Height := layLista.Height - 20;
  layNome.Width := reccardform.Width-20;
  layValor.Width := reccardform.Width-20;

end;

procedure TFrameCadastroIngrediente.FrameResized(Sender: TObject);
begin
  inherited;

end;

{ Botões }

procedure TFrameCadastroIngrediente.recBtnExcluirClick(Sender: TObject);
var
  LId: Integer;
begin
  if FIdEmEdicao <= 0 then
  begin
    ShowMessage('Selecione um ingrediente da lista para excluir.');
    Exit;
  end;

  LId := FIdEmEdicao;
  recBtnExcluir.Enabled := False;

  TTask.Run(
    procedure
    begin
      try
        TApiManager.Ingredientes.Excluir(LId);

        TThread.Queue(nil,
          procedure
          begin
            recBtnExcluir.Enabled := True;
            TCacheManager.Ingredientes.Invalidar;   // cache fica sujo
            LimparForm;
            CarregarLista;   // recarrega
          end);
      except
        on E: Exception do
        begin
          var LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              recBtnExcluir.Enabled := True;
              TNavigationManager.Mensagem('Erro', LMsg,MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFrameCadastroIngrediente.recBtnNovoClick(Sender: TObject);
begin
  LimparForm;
end;

procedure TFrameCadastroIngrediente.recBtnSalvarClick(Sender: TObject);
var
  Ing: TIngrediente;
  Editando: Boolean;
begin
  if edNome.Text.Trim.IsEmpty then
  begin
    ShowMessage('Informe o nome do ingrediente.');
    Exit;
  end;

  Ing := FormParaObjeto;
  Editando := FIdEmEdicao > 0;

  recBtnSalvar.Enabled := False;
  lbBtnSalvar.Text := 'Salvando...';

  TTask.Run(
    procedure
    begin
      try
        if Editando then
          TApiManager.Ingredientes.Atualizar(Ing)
        else
          TApiManager.Ingredientes.Criar(Ing);

        TThread.Queue(nil,
          procedure
          begin
            recBtnSalvar.Enabled := True;
            Ing.Free;
            TCacheManager.Ingredientes.Invalidar;   // <- cache fica sujo
            LimparForm;
            CarregarLista;   // recarrega (vai rebuscar da API pq invalidou)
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
              Ing.Free;
             // ShowMessage('Erro ao salvar: ' + LMsg);
              TNavigationManager.Mensagem('Erro', LMsg,MTErro);
            end);
        end;
      end;
    end);
end;

end.
