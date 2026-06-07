unit View.Frames.FMX.CadastroProduto;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Layouts, FMX.ListBox, FMX.Edit,
  FMX.Controls.Presentation, FMX.Objects,
  System.Generics.Collections,
  Model.Classes.Produto, Model.Classes.Ingrediente, Model.Classes.Categoria;

type
  TFrameCadastroProduto = class(TFrameBase)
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
    layCategoria: TLayout;
    lbCategoria: TLabel;
    cbCategoria: TComboBox;
    layPreco: TLayout;
    laySwitch: TLayout;
    lbPrecoManual: TLabel;
    swPrecoManual: TSwitch;
    layValor: TLayout;
    lbValor: TLabel;
    recValor: TRectangle;
    edValor: TEdit;
    layIngredientes: TLayout;
    layHeaderIng: TLayout;
    lbIngredientes: TLabel;
    recBtnAddIng: TRectangle;
    lbBtnAddIng: TLabel;
    ListBoxIngProduto: TListBox;
    layBotoesForm: TFlowLayout;
    recBtnNovo: TRectangle;
    lbBtnNovo: TLabel;
    recBtnSalvar: TRectangle;
    lbBtnSalvar: TLabel;
    recBtnExcluir: TRectangle;
    lbBtnExcluir: TLabel;
    layLista: TLayout;
    ListBoxProdutos: TListBox;
    recBtnRemoverIng: TRectangle;
    Label1: TLabel;
    recHeaderLista: TRectangle;
    lbColNome: TLabel;
    Label2: TLabel;
    procedure recBtnSalvarClick(Sender: TObject);
    procedure recBtnNovoClick(Sender: TObject);
    procedure recBtnExcluirClick(Sender: TObject);
    procedure recBtnAddIngClick(Sender: TObject);
    procedure swPrecoManualSwitch(Sender: TObject);
    procedure ListBoxProdutosItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
    procedure recBtnRemoverIngClick(Sender: TObject);
  private
    FIdEmEdicao: Integer;
    FIngredientesProduto: TObjectList<TIngrediente>;   // composição em edição (cópias próprias)
    procedure CarregarLista;
    procedure CarregarCategorias;
    procedure PreencherForm(AProd: TProduto);
    procedure LimparForm;
    function FormParaObjeto: TProduto;
    procedure AdicionarItemNaLista(AProd: TProduto);
    procedure AtualizarListaIngredientes;
    procedure AtualizarVisibilidadeValor;
    function IdCategoriaSelecionada: Integer;
    procedure AtualizarValorCalculado;
  public
    procedure Iniciar; override;
    destructor Destroy; override;
  end;

implementation

{$R *.fmx}

uses
  System.Threading,
  Service.Cache.Manager, Service.API.Manager,
  Service.Navigation.Manager, Model.Generics.Types,
  Infra.API.Util, Model.Generics.ItemBusca;

{ Ciclo de vida }

procedure TFrameCadastroProduto.Iniciar;
begin
  inherited;
  FIdEmEdicao := 0;
  if not Assigned(FIngredientesProduto) then
    FIngredientesProduto := TObjectList<TIngrediente>.Create;
  CarregarCategorias;
  CarregarLista;
  AtualizarVisibilidadeValor;
end;

destructor TFrameCadastroProduto.Destroy;
begin
  FIngredientesProduto.Free;   // a composição em edição é minha, eu libero
  inherited;
end;

{ Categorias (combo) }

procedure TFrameCadastroProduto.CarregarCategorias;
begin
  TTask.Run(
    procedure
    begin
      try
        TCacheManager.Categorias.Lista;
        TThread.Queue(nil,
          procedure
          var
            Cat: TCategoria;
          begin
            cbCategoria.Clear;
            for Cat in TCacheManager.Categorias.Lista do
              cbCategoria.Items.AddObject(Cat.Nome, TObject(Cat.Id));  // guarda o id no objeto
          end);
      except
        on E: Exception do ;
      end;
    end);
end;

function TFrameCadastroProduto.IdCategoriaSelecionada: Integer;
begin
  Result := 0;
  if cbCategoria.ItemIndex >= 0 then
    Result := Integer(cbCategoria.Items.Objects[cbCategoria.ItemIndex]);
end;

{ Lista de produtos }

procedure TFrameCadastroProduto.CarregarLista;
begin
  ListBoxProdutos.Clear;
  TTask.Run(
    procedure
    begin
      try
        TCacheManager.Produtos.Lista;
        TThread.Queue(nil,
          procedure
          var
            Prod: TProduto;
          begin
            for Prod in TCacheManager.Produtos.Lista do
              AdicionarItemNaLista(Prod);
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

procedure TFrameCadastroProduto.AdicionarItemNaLista(AProd: TProduto);
var
  Item: TListBoxItem;
begin
  Item := TListBoxItem.Create(ListBoxProdutos);
  Item.Parent := ListBoxProdutos;
  Item.Text := AProd.Nome + ' - ' + FormatFloat('R$ ##0.00',AProd.ValorBase) ;
  Item.Tag := AProd.Id;
  Item.Height := 30;
end;

procedure TFrameCadastroProduto.ListBoxProdutosItemClick(
  const Sender: TCustomListBox; const Item: TListBoxItem);
var
  Prod: TProduto;
begin
  Prod := TCacheManager.Produtos.BuscarPorId(Item.Tag);   // lookup local
  if Assigned(Prod) then
    PreencherForm(Prod);
end;

{ Composição de ingredientes do produto }

procedure TFrameCadastroProduto.AtualizarListaIngredientes;
var
  Item: TListBoxItem;
  Ing: TIngrediente;
begin
  ListBoxIngProduto.Clear;
  for Ing in FIngredientesProduto do
  begin
    Item := TListBoxItem.Create(ListBoxIngProduto);
    Item.Parent := ListBoxIngProduto;
    Item.Text := Format('%s  -  R$ %.2f', [Ing.Nome, Ing.Valor]);
    Item.Tag := Ing.Id;
    Item.Height := 30;
  end;
end;

  procedure TFrameCadastroProduto.recBtnAddIngClick(Sender: TObject);
  var
    Itens: TList<TItemBusca>;
    Lista: TObjectList<TIngrediente>;
    Ing: TIngrediente;
    JaAdicionado: Boolean;
    J: Integer;
  begin
    Itens := TList<TItemBusca>.Create;
    try
      Lista := TCacheManager.Ingredientes.Lista;
      for Ing in Lista do
      begin
        // pula os que já estão na composição
        JaAdicionado := False;
        for J := 0 to FIngredientesProduto.Count - 1 do
          if FIngredientesProduto[J].Id = Ing.Id then
          begin
            JaAdicionado := True;
            Break;
          end;

        if not JaAdicionado then
          Itens.Add(TItemBusca.Create(
            Format('%s - R$ %.2f', [Ing.Nome, Ing.Valor]), Ing));
      end;

      TNavigationManager.AbrirBusca('Selecionar ingredientes', Itens.ToArray, True,
        procedure(const ASelecionados: TArray<TObject>)
        var Obj: TObject; LCopia: TIngrediente;
        begin
          for Obj in ASelecionados do
          begin
            LCopia := TIngrediente.Create;
            LCopia.Id := TIngrediente(Obj).Id;
            LCopia.Nome := TIngrediente(Obj).Nome;
            LCopia.Valor := TIngrediente(Obj).Valor;
            FIngredientesProduto.Add(LCopia);
          end;
          AtualizarListaIngredientes;
          AtualizarValorCalculado;
        end);
    finally
      Itens.Free;
    end;
  end;



{ Switch preço manual }

procedure TFrameCadastroProduto.swPrecoManualSwitch(Sender: TObject);
begin
swPrecoManual.IsChecked := not swPrecoManual.IsChecked;
  AtualizarVisibilidadeValor;
  AtualizarValorCalculado;
end;

procedure TFrameCadastroProduto.AtualizarVisibilidadeValor;
begin
  // preço manual ON -> mostra/habilita o campo valor; OFF -> esconde (preço vem dos ingredientes)
  layValor.enabled := swPrecoManual.IsChecked;
end;

{ Form }

procedure TFrameCadastroProduto.PreencherForm(AProd: TProduto);
var
  Ing, LCopia: TIngrediente;
begin
  FIdEmEdicao := AProd.Id;
  edNome.Text := AProd.Nome;
  edValor.Text := FormatFloat('0.00', AProd.ValorBase);
  swPrecoManual.IsChecked := AProd.tipoPreco;

  // seleciona a categoria no combo pelo id
  cbCategoria.ItemIndex := -1;
  for var I := 0 to cbCategoria.Items.Count - 1 do
    if Integer(cbCategoria.Items.Objects[I]) = AProd.IdCategoria then
    begin
      cbCategoria.ItemIndex := I;
      Break;
    end;

  // copia os ingredientes do produto pra composição em edição (cópias próprias)
  FIngredientesProduto.Clear;
  for Ing in AProd.Ingredientes do
  begin
    LCopia := TIngrediente.Create;
    LCopia.Id := Ing.Id;
    LCopia.Nome := Ing.Nome;
    LCopia.Valor := Ing.Valor;
    FIngredientesProduto.Add(LCopia);
  end;
  AtualizarListaIngredientes;
  AtualizarVisibilidadeValor;
  AtualizarValorCalculado;
  lbBtnSalvar.Text := 'Atualizar';
end;

procedure TFrameCadastroProduto.LimparForm;
begin
  FIdEmEdicao := 0;
  edNome.Text := '';
  edValor.Text := '';
  swPrecoManual.IsChecked := False;
  cbCategoria.ItemIndex := -1;
  FIngredientesProduto.Clear;
  AtualizarListaIngredientes;
  AtualizarVisibilidadeValor;
  AtualizarValorCalculado;
  lbBtnSalvar.Text := 'Salvar';
  edNome.SetFocus;
end;

function TFrameCadastroProduto.FormParaObjeto: TProduto;
var
  LValor: Double;
  LFmt: TFormatSettings;
  Ing, LCopia: TIngrediente;
begin
  Result := TProduto.Create;
  Result.Id := FIdEmEdicao;
  Result.Nome := edNome.Text.Trim;
  Result.IdCategoria := IdCategoriaSelecionada;
  Result.tipoPreco := swPrecoManual.IsChecked;

  LFmt := TFormatSettings.Create;
  LFmt.DecimalSeparator := '.';
  if not TryStrToFloat(StringReplace(edValor.Text, ',', '.', [rfReplaceAll]), LValor, LFmt) then
    LValor := 0;
  Result.ValorBase := LValor;

  // copia a composição pro objeto (o objeto é dono das suas cópias)
  for Ing in FIngredientesProduto do
  begin
    LCopia := TIngrediente.Create;
    LCopia.Id := Ing.Id;
    LCopia.Nome := Ing.Nome;
    LCopia.Valor := Ing.Valor;
    Result.Ingredientes.Add(LCopia);
  end;
end;

{ Botões }

procedure TFrameCadastroProduto.recBtnNovoClick(Sender: TObject);
begin
  LimparForm;
end;

procedure TFrameCadastroProduto.recBtnRemoverIngClick(Sender: TObject);
var
  LId: Integer;
begin
  // pega o item selecionado na lista
  if not Assigned(ListBoxIngProduto.Selected) then
  begin
    TNavigationManager.Mensagem('Atenção', 'Selecione um ingrediente para remover.', MTAviso);
    Exit;
  end;

  LId := ListBoxIngProduto.Selected.Tag;
  for var I := FIngredientesProduto.Count - 1 downto 0 do
    if FIngredientesProduto[I].Id = LId then
      FIngredientesProduto.Delete(I);   // OwnsObjects libera a cópia

  AtualizarListaIngredientes;
  AtualizarValorCalculado;
end;

procedure TFrameCadastroProduto.recBtnSalvarClick(Sender: TObject);
var
  Prod: TProduto;
  Editando: Boolean;
  LValor: Double;
  LFmt: TFormatSettings;
begin
  if edNome.Text.Trim.IsEmpty then
  begin
    TNavigationManager.Mensagem('Atenção', 'Informe o nome do produto.', MTAviso);
    Exit;
  end;

  if IdCategoriaSelecionada <= 0 then
  begin
    TNavigationManager.Mensagem('Atenção', 'Selecione uma categoria.', MTAviso);
    Exit;
  end;

  if swPrecoManual.IsChecked then
  begin
    // modo manual: valida que o valor digitado é > 0
    LFmt := TFormatSettings.Create;
    LFmt.DecimalSeparator := '.';
    if not TryStrToFloat(StringReplace(edValor.Text, ',', '.', [rfReplaceAll]), LValor, LFmt) then
      LValor := 0;
    if LValor <= 0 then
    begin
      TNavigationManager.Mensagem('Atenção', 'Informe um valor maior que zero.', MTAviso);
      Exit;
    end;
  end
  else
  begin
    // modo por ingredientes: precisa ter ingredientes (senão preço seria 0)
    if FIngredientesProduto.Count = 0 then
    begin
      TNavigationManager.Mensagem('Atenção',
        'Adicione ingredientes ou marque preço manual.', MTAviso);
      Exit;
    end;
  end;

  Prod := FormParaObjeto;
  Editando := FIdEmEdicao > 0;

  recBtnSalvar.Enabled := False;
  lbBtnSalvar.Text := 'Salvando...';

  TTask.Run(
    procedure
    begin
      try
        if Editando then
          TApiManager.Produtos.Atualizar(Prod).Free
        else
          TApiManager.Produtos.Criar(Prod).Free;

        TThread.Queue(nil,
          procedure
          begin
            recBtnSalvar.Enabled := True;
            Prod.Free;
            TCacheManager.Produtos.Invalidar;
            LimparForm;
            CarregarLista;
            // feedback de sucesso (diferencia criar de atualizar)
            if Editando then
              TNavigationManager.Mensagem('Sucesso', 'Produto atualizado com sucesso.', MTSucesso)
            else
              TNavigationManager.Mensagem('Sucesso', 'Produto cadastrado com sucesso.', MTSucesso);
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
              Prod.Free;
              TNavigationManager.Mensagem('Erro', 'Erro ao salvar: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFrameCadastroProduto.recBtnExcluirClick(Sender: TObject);
var
  LId: Integer;
begin
  if FIdEmEdicao <= 0 then
  begin
    TNavigationManager.Mensagem('Atenção', 'Selecione um produto para excluir.', MTAviso);
    Exit;
  end;

  LId := FIdEmEdicao;
  recBtnExcluir.Enabled := False;

  TTask.Run(
    procedure
    begin
      try
        TApiManager.Produtos.Excluir(LId);
        TThread.Queue(nil,
          procedure
          begin
            recBtnExcluir.Enabled := True;
            TCacheManager.Produtos.Invalidar;
            LimparForm;
            CarregarLista;
            TNavigationManager.Mensagem('Sucesso', 'Produto excluído com sucesso.', MTSucesso);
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

procedure TFrameCadastroProduto.AtualizarValorCalculado;
var
  Soma: Double;
  Ing: TIngrediente;
begin
  if swPrecoManual.IsChecked then
  begin
    // manual: o usuário digita, não mexe no que ele pôs
    edValor.Enabled := True;
  end
  else
  begin
    // por ingredientes: soma e mostra (read-only)
    Soma := 0;
    for Ing in FIngredientesProduto do
      Soma := Soma + Ing.Valor;
    edValor.Text := FormatFloat('0.00', Soma);
    edValor.Enabled := False;
  end;
end;

end.
