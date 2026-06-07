unit Infra.Frames.ConfigCardIngrediente;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Infra.Frames.GenericCardManager,
  Model.Classes.Ingrediente,
  View.Frames.FMX.CardIngrediente;

type
  TIngredienteCardConfig = class(TInterfacedObject, ICardConfiguration<TIngrediente>)
  private
    FOnClick: TProc<TIngrediente>;
    FIsSelecionado: TFunc<TIngrediente, Boolean>;
  public
    constructor Create(AOnClick: TProc<TIngrediente>;
      AIsSelecionado: TFunc<TIngrediente, Boolean>);
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: TIngrediente);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;

  end;

implementation

constructor TIngredienteCardConfig.Create(AOnClick: TProc<TIngrediente>;
  AIsSelecionado: TFunc<TIngrediente, Boolean>);
begin
  inherited Create;
  FOnClick := AOnClick;
  FIsSelecionado := AIsSelecionado;
end;

function TIngredienteCardConfig.CreateCardFrame: TFrame;
begin
  Result := TFrameCardIngrediente.Create(nil);
end;

function TIngredienteCardConfig.GetCardHeight: Single;
begin
result:= 60;
end;

function TIngredienteCardConfig.GetCardMargin: Single;
begin
result:=0;
end;

function TIngredienteCardConfig.GetCardWidth: Single;
begin
result:=400;
end;

procedure TIngredienteCardConfig.ConfigureCard(AFrame: TFrame; AData: TIngrediente);
var
  LCard: TFrameCardIngrediente;
  LIng: TIngrediente;
begin
  LCard := TFrameCardIngrediente(AFrame);
  LIng := AData;

  LCard.SetNome(AData.Nome);
  LCard.SetValor(AData.Valor);

  if Assigned(FIsSelecionado) then
    LCard.SetSelecionado(FIsSelecionado(LIng))
  else
    LCard.SetSelecionado(False);

  LCard.OnClick :=
    procedure
    begin
      if Assigned(FOnClick) then
        FOnClick(LIng);
    end;
end;

end.
