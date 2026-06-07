unit View.Frames.FMX.Busca;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.StdCtrls, FMX.Edit, FMX.ListBox,
  FMX.Objects, FMX.Layouts,
  View.Frames.FMX.Base, Model.Generics.ItemBusca, FMX.Controls.Presentation;

type
  TFrameBusca = class(TFrameBase)
    LayoutFundo: TLayout;
    RectangleFundoEscuro: TRectangle;
    RectangleCard: TRectangle;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    recBusca: TRectangle;
    edBusca: TEdit;
    ListBoxItens: TListBox;
    layBotoes: TLayout;
    recBtnConfirmar: TRectangle;
    lbBtnConfirmar: TLabel;
    recBtnCancelar: TRectangle;
    lbBtnCancelar: TLabel;
    recHeaderLista: TRectangle;
    lbColNome: TLabel;
    lbColValor: TLabel;
    procedure edBuscaChangeTracking(Sender: TObject);
    procedure recBtnConfirmarClick(Sender: TObject);
    procedure recBtnCancelarClick(Sender: TObject);
    procedure RectangleFundoEscuroClick(Sender: TObject);
    procedure ListBoxItensItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
  private
    FItens: TList<TItemBusca>;       // todos os itens injetados
    FMultiSelecao: Boolean;
    FOnConfirmar: TBuscaConfirmCallback;
    procedure RenderizarLista(const AFiltro: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    // injeção: o chamador passa os itens, o modo, o título e o callback
    procedure Configurar(const ATitulo: string; const AItens: TArray<TItemBusca>;
      AMultiSelecao: Boolean; AOnConfirmar: TBuscaConfirmCallback);
  end;

implementation

{$R *.fmx}

constructor TFrameBusca.Create(AOwner: TComponent);
begin
  inherited;
  FItens := TList<TItemBusca>.Create;
end;

destructor TFrameBusca.Destroy;
begin
  FItens.Free;
  inherited;
end;

procedure TFrameBusca.Configurar(const ATitulo: string; const AItens: TArray<TItemBusca>;
  AMultiSelecao: Boolean; AOnConfirmar: TBuscaConfirmCallback);
var
  Item: TItemBusca;
begin
  lbTitulo.Text := ATitulo;
  FMultiSelecao := AMultiSelecao;
  FOnConfirmar := AOnConfirmar;

  FItens.Clear;
  for Item in AItens do
    FItens.Add(Item);

  ListBoxItens.MultiSelect := AMultiSelecao;
  RenderizarLista('');
end;

procedure TFrameBusca.RenderizarLista(const AFiltro: string);
var
  Item: TItemBusca;
  LBItem: TListBoxItem;
  LFiltro: string;
begin
  ListBoxItens.Clear;
  LFiltro := AFiltro.Trim.ToLower;

  for Item in FItens do
  begin
    // filtra pelo texto digitado
    if (LFiltro = '') or (Pos(LFiltro, Item.Texto.ToLower) > 0) then
    begin
      LBItem := TListBoxItem.Create(ListBoxItens);
      LBItem.Parent := ListBoxItens;
      LBItem.Text := Item.Texto;
      LBItem.Data := Item.Objeto;   // guarda o objeto real no item
      LBItem.Height := 30;
    end;
  end;
end;

procedure TFrameBusca.edBuscaChangeTracking(Sender: TObject);
begin
  RenderizarLista(edBusca.Text);   // filtra ao digitar
end;

procedure TFrameBusca.ListBoxItensItemClick(const Sender: TCustomListBox;
  const Item: TListBoxItem);
begin
  inherited;
  if FMultiSelecao then
    Item.IsChecked := not Item.IsChecked;   // clicar no item (qualquer lugar) toggla a check

end;

procedure TFrameBusca.recBtnConfirmarClick(Sender: TObject);
var
  Selecionados: TList<TObject>;
  I: Integer;
begin
  Selecionados := TList<TObject>.Create;
  try
    if FMultiSelecao then
    begin
      for I := 0 to ListBoxItens.Count - 1 do
        if ListBoxItens.ListItems[I].IsChecked then
          Selecionados.Add(TObject(ListBoxItens.ListItems[I].Data));
    end
    else
      if Assigned(ListBoxItens.Selected) then
        Selecionados.Add(TObject(ListBoxItens.Selected.Data));

    if Assigned(FOnConfirmar) then
      FOnConfirmar(Selecionados.ToArray);
  finally
    Selecionados.Free;
  end;
  DispararClose;
end;

procedure TFrameBusca.recBtnCancelarClick(Sender: TObject);
begin
  DispararClose;   // fecha sem devolver nada
end;

procedure TFrameBusca.RectangleFundoEscuroClick(Sender: TObject);
begin
  DispararClose;
end;

end.
