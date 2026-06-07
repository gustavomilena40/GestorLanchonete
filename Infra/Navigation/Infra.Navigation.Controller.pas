unit Infra.Navigation.Controller;

interface

uses
  System.SysUtils, FMX.Forms, FMX.Types,
  View.Frames.FMX.Base, system.Threading,
  Model.Generics.Types;

type
  TFrameBaseClass = class of TFrameBase;

  TNavigationController = class
  private
    class var FInstancia: TNavigationController;
    private
    FContainer: TFmxObject;        // client (recFrame) pros frames de tela
    FFormPrincipal: TForm;         // form todo, pros overlays
    FFrameAtual: TFrameBase;       // frame no client
    FOverlayAtual: TFrameBase;     // frame overlay (login, popups full)

    FFrameAntigo: TFrameBase;
    FOnOverlayFechado: TProc;

    constructor CreatePrivate;

    procedure HandleFrameClose(Sender: TObject);
    procedure HandleOverlayClose(Sender: TObject);
    procedure HandlePopupClose(Sender: TObject);
  public
    class function Instancia: TNavigationController;
    class procedure Liberar;

    procedure Inicializar(AContainer: TFmxObject; AFormPrincipal: TForm);

    // frames de tela (no client)
    procedure MostrarFrame(AClasseFrame: TFrameBaseClass);
    procedure LimparFrameAtual;

    // overlays (sobre o form todo)
    procedure MostrarOverlay(AClasseFrame: TFrameBaseClass);
    procedure FecharOverlay;

    function MostrarPopUp(AClasseFrame: TFrameBaseClass): TFrameBase;
    function FrameAtual: TFrameBase;

    property OnOverlayFechado: TProc read FOnOverlayFechado write FOnOverlayFechado;
  end;

implementation

uses
  System.Classes;

constructor TNavigationController.CreatePrivate;
begin
  inherited Create;
  FContainer := nil;
  FFormPrincipal := nil;
  FFrameAtual := nil;
  FOverlayAtual := nil;
end;

class function TNavigationController.Instancia: TNavigationController;
begin
  if not Assigned(FInstancia) then
    FInstancia := TNavigationController.CreatePrivate;
  Result := FInstancia;
end;

class procedure TNavigationController.Liberar;
begin
  if Assigned(FInstancia) then
    FreeAndNil(FInstancia);
end;

procedure TNavigationController.Inicializar(AContainer: TFmxObject; AFormPrincipal: TForm);
begin
  FContainer := AContainer;
  FFormPrincipal := AFormPrincipal;
end;

{ Frames de tela (client) }

procedure TNavigationController.LimparFrameAtual;
begin

//  TThread.forceQueue(nil,procedure
//  begin
    if Assigned(FFrameAtual) then
    begin
      FFrameAtual.Parent := nil;
      FreeAndNil(FFrameAtual);
    end;
//  end);
end;

procedure TNavigationController.HandleFrameClose(Sender: TObject);
begin
  LimparFrameAtual;   // o frame pediu pra fechar; o controller destrói (seguro, já fora do clique)
end;

procedure TNavigationController.MostrarFrame(AClasseFrame: TFrameBaseClass);
begin
  if not Assigned(FContainer) then
    raise Exception.Create('NavigationController nao inicializado.');

    if FFrameAtual is AClasseFrame then
      exit;

  // guarda o antigo, NÃO destrói ainda
  FFrameAntigo := FFrameAtual;

  // cria e mostra o novo imediatamente
  FFrameAtual := AClasseFrame.Create(FFormPrincipal);
  FFrameAtual.Name:='';
  FFrameAtual.OnClose := HandleFrameClose;
  FFrameAtual.Parent := FContainer;
  FFrameAtual.Align := TAlignLayout.Client;
  FFrameAtual.Iniciar;

  // destrói o ANTIGO no proximo ciclo (seguro - o clique dele ja terminou)
  if Assigned(FFrameAntigo) then
    TThread.ForceQueue(nil,
      procedure
      begin
        FFrameAntigo.Parent := nil;
        FFrameAntigo.Free;
      end);
end;

{ Overlays (form todo) }

procedure TNavigationController.HandleOverlayClose(Sender: TObject);
begin
  FecharOverlay;
end;

procedure TNavigationController.MostrarOverlay(AClasseFrame: TFrameBaseClass);
begin
  if not Assigned(FFormPrincipal) then
    raise Exception.Create('NavigationController sem form principal.');

  // se já tem overlay, remove antes
//  FecharOverlay;
  FFrameAntigo := FOverlayAtual;

  FOverlayAtual := AClasseFrame.Create(FFormPrincipal);
  FOverlayAtual.OnClose := HandleOverlayClose;
  FOverlayAtual.Parent := FFormPrincipal;        // ancora no form todo
  FOverlayAtual.Align := TAlignLayout.Contents;  // cobre tudo, inclusive sidebar
  FOverlayAtual.iniciar;

    if Assigned(FFrameAntigo) then
    TThread.ForceQueue(nil,
      procedure
      begin
        FFrameAntigo.Parent := nil;
        FFrameAntigo.Free;
      end);

end;

procedure TNavigationController.FecharOverlay;
var
  LCallback: TProc;
begin
//  TThread.forceQueue(nil,procedure
//  begin

    if Assigned(FOverlayAtual) then
    begin
      FOverlayAtual.Parent := nil;
      FreeAndNil(FOverlayAtual);
    end;

      LCallback := FOnOverlayFechado;
  FOnOverlayFechado := nil;
  if Assigned(LCallback) then
    LCallback();

//  end);
end;

function TNavigationController.FrameAtual: TFrameBase;
begin
  Result := FFrameAtual;
end;

function TNavigationController.MostrarPopUp(AClasseFrame: TFrameBaseClass): TFrameBase;
begin
  Result := AClasseFrame.Create(FFormPrincipal);
  Result.name   :='';
  Result.OnClose := HandlePopupClose;
  Result.Parent := FFormPrincipal;
  Result.Align := TAlignLayout.Contents;
end;

procedure TNavigationController.HandlePopupClose(Sender: TObject);
begin
  if Sender is TFrameBase then
  begin
    TFrameBase(Sender).Parent := nil;
    TThread.ForceQueue(nil,
      procedure
      begin
        TFrameBase(Sender).Free;
      end);
  end;

end;
end.
