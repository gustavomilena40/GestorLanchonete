unit Infra.Frames.ConfigCardCategoria;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Infra.Frames.GenericCardManager,
  Model.Classes.Categoria,
  View.Frames.FMX.CardCategoria;

type
  TCategoriaCardConfig = class(TInterfacedObject, ICardConfiguration<TCategoria>)
  private
    FOnCategoriaClick: TProc<TCategoria>;
  public
    constructor Create(AOnClick: TProc<TCategoria>);
    { ICardConfiguration<TCategoria> }
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: TCategoria);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;
  end;

implementation

constructor TCategoriaCardConfig.Create(AOnClick: TProc<TCategoria>);
begin
  inherited Create;
  FOnCategoriaClick := AOnClick;
end;

function TCategoriaCardConfig.CreateCardFrame: TFrame;
begin
  Result := TFrameCardCategoria.Create(nil);
end;

procedure TCategoriaCardConfig.ConfigureCard(AFrame: TFrame; AData: TCategoria);
var
  LCard: TFrameCardCategoria;
  LCategoria: TCategoria;
begin
  LCard := TFrameCardCategoria(AFrame);
  LCategoria := AData;   // capturada pela closure -> cada card aponta pra sua categoria

  LCard.SetNome(AData.Nome);
  LCard.SetSelecionado(False);

  LCard.OnClick :=
    procedure
    begin
      if Assigned(FOnCategoriaClick) then
        FOnCategoriaClick(LCategoria);
    end;
end;

function TCategoriaCardConfig.GetCardHeight: Single;
begin
  Result := 56;
end;

function TCategoriaCardConfig.GetCardWidth: Single;
begin
  Result := 200;
end;

function TCategoriaCardConfig.GetCardMargin: Single;
begin
  Result := 8;
end;

end.
