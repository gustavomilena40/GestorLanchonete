unit Infra.Frames.GenericCardManager;

interface

uses
  System.Classes, System.Generics.Collections, FMX.Layouts, FMX.Controls,
  FMX.Forms;

type
  // Interface para configuração de cards
  ICardConfiguration<T: class> = interface
    ['{DC098A16-6B29-4E50-A899-1895ACB93894}']
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: T);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;
  end;

  // Classe genérica para gerenciar cards
  TGenericCardManager<T: class> = class(TObject)
  private
    FContainer: TControl;                  // Layout ou VertScrollBox onde os cards vivem
    FCardConfiguration: ICardConfiguration<T>;
    FCards: TObjectList<TFrame>;           // NÃO owner (libera manualmente, ver ClearCards)
    FData: TObjectList<T>;                 // NÃO owner (os dados são do cache)
    FParentHeight: Single;
    procedure ClearCards;
    procedure CreateCard(AData: T);
    procedure ArrangeCards;
  public
    constructor Create(ALayout: TLayout; ACardConfiguration: ICardConfiguration<T>); overload;
    constructor Create(AScroll: TVertScrollBox; ACardConfiguration: ICardConfiguration<T>); overload;
    constructor Create(AScroll: TFlowLayout; ACardConfiguration: ICardConfiguration<T>); overload;

    destructor Destroy; override;

    procedure LoadData(ADataList: TObjectList<T>);
    procedure RefreshCards;
    procedure ClearAllCards;

    procedure RemoveCardByData(AData: T);
    procedure RemoveCardByIndex(AIndex: Integer);
    function FindCardByData(AData: T): TFrame;

    property Cards: TObjectList<TFrame> read FCards;
    property Data: TObjectList<T> read FData;
    property ParentHeight: Single read FParentHeight write FParentHeight;
  end;

implementation

uses
  System.SysUtils, FMX.Types;

{ TGenericCardManager<T> }

constructor TGenericCardManager<T>.Create(ALayout: TLayout;
  ACardConfiguration: ICardConfiguration<T>);
begin
  inherited Create;
  FContainer := ALayout;
  FCardConfiguration := ACardConfiguration;
  FCards := TObjectList<TFrame>.Create(False);  // não owner: liberamos manual em ClearCards
  FData  := TObjectList<T>.Create(False);       // não owner: dados pertencem ao cache
end;

constructor TGenericCardManager<T>.Create(AScroll: TVertScrollBox;
  ACardConfiguration: ICardConfiguration<T>);
begin
  inherited Create;
  FContainer := AScroll;
  FCardConfiguration := ACardConfiguration;
  FCards := TObjectList<TFrame>.Create(False);
  FData  := TObjectList<T>.Create(False);
end;

constructor TGenericCardManager<T>.Create(AScroll: TFlowLayout;
  ACardConfiguration: ICardConfiguration<T>);
begin
  inherited Create;
  FContainer := AScroll;
  FCardConfiguration := ACardConfiguration;
  FCards := TObjectList<TFrame>.Create(False);
  FData  := TObjectList<T>.Create(False);

end;

destructor TGenericCardManager<T>.Destroy;
begin
  ClearCards;   // libera os frames e esvazia as listas
  FCards.Free;
  FData.Free;
  inherited;
end;

procedure TGenericCardManager<T>.ClearCards;
var
  LFrame: TFrame;
begin
  for LFrame in FCards do
  begin
    LFrame.Parent := nil;
    LFrame.Free;
  end;
  FCards.Clear;
  FData.Clear;
end;

procedure TGenericCardManager<T>.LoadData(ADataList: TObjectList<T>);
var
  I: Integer;
begin
  ClearCards;

  if not Assigned(ADataList) then
    Exit;

  for I := 0 to ADataList.Count - 1 do
  begin
    FData.Add(ADataList[I]);
    CreateCard(ADataList[I]);
  end;

  ArrangeCards;
end;



procedure TGenericCardManager<T>.CreateCard(AData: T);
var
  LCardFrame: TFrame;
begin
  LCardFrame := FCardConfiguration.CreateCardFrame;
  if Assigned(LCardFrame) then
  begin
    LCardFrame.Name := '';
   // LCardFrame.Align := TAlignLayout.None;   // <-- ArrangeCards usa Position.X/Y; Align herdado ignoraria
    LCardFrame.Parent := FContainer;
    FCardConfiguration.ConfigureCard(LCardFrame, AData);
    FCards.Add(LCardFrame);
  end;end;

procedure TGenericCardManager<T>.ArrangeCards;
var
  I: Integer;
  LCurrentX, LCurrentY: Single;
  LCardWidth, LCardHeight, LMargin: Single;
  LColumnsPerRow: Integer;
  LContainerWidth: Single;
begin
  if FCards.Count = 0 then
  begin
    FParentHeight := 0;
    Exit;
  end;

  LCardWidth  := FCardConfiguration.GetCardWidth;
  LCardHeight := FCardConfiguration.GetCardHeight;
  LMargin     := FCardConfiguration.GetCardMargin;

  if (LCardWidth =0) and  (LCardHeight =0) then //controlado por align
    exit;

  LContainerWidth := FContainer.Width;

  LColumnsPerRow := Trunc((LContainerWidth - LMargin) / (LCardWidth + LMargin));
  if LColumnsPerRow < 1 then
    LColumnsPerRow := 1;

  LCurrentX := LMargin;
  LCurrentY := LMargin;

  for I := 0 to FCards.Count - 1 do
  begin
    FCards[I].Position.X := LCurrentX;
    FCards[I].Position.Y := LCurrentY;
    FCards[I].Width := LCardWidth;

    if FCards[I].Height < LCardHeight then
      FCards[I].Height := LCardHeight;

    if (I + 1) mod LColumnsPerRow = 0 then
    begin
      LCurrentX := LMargin;                              // nova linha
      LCurrentY := LCurrentY + LCardHeight + LMargin;
    end
    else
      LCurrentX := LCurrentX + LCardWidth + LMargin;     // próxima coluna
  end;

  FParentHeight := LCurrentY + LCardHeight + LMargin;
  FContainer.Height := FParentHeight;

end;

procedure TGenericCardManager<T>.RefreshCards;
var
  I: Integer;
begin
  for I := 0 to FCards.Count - 1 do
    if I < FData.Count then
      FCardConfiguration.ConfigureCard(FCards[I], FData[I]);
end;

procedure TGenericCardManager<T>.ClearAllCards;
begin
  ClearCards;
  FContainer.Height := 0;
end;

procedure TGenericCardManager<T>.RemoveCardByData(AData: T);
var
  I: Integer;
  LFrame: TFrame;
begin
  for I := FData.Count - 1 downto 0 do
    if FData[I] = AData then
    begin
      LFrame := FCards[I];
      FCards.Delete(I);
      FData.Delete(I);

      LFrame.Parent := nil;
      LFrame.Free;          // FCards não é owner -> libera aqui

      ArrangeCards;         // reorganiza os restantes
      Break;
    end;
end;

procedure TGenericCardManager<T>.RemoveCardByIndex(AIndex: Integer);
var
  LFrame: TFrame;
begin
  if (AIndex >= 0) and (AIndex < FCards.Count) then
  begin
    LFrame := FCards[AIndex];
    FCards.Delete(AIndex);
    FData.Delete(AIndex);

    LFrame.Parent := nil;
    LFrame.Free;

    ArrangeCards;
  end;
end;

function TGenericCardManager<T>.FindCardByData(AData: T): TFrame;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FData.Count - 1 do
    if FData[I] = AData then
      Exit(FCards[I]);
end;

end.
