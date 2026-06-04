unit View.Forms.Vcl.MainAPIConsole;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls;

type
  TFormAPIConsole = class(TForm)
    PanelTop: TPanel;
    BtnStart: TButton;
    BtnStop: TButton;
    LblStatus: TLabel;
    MemoLogs: TMemo;
    StatusBar: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
  private
    procedure StartServer;
    procedure StopServer;
    procedure Log(const AMsg: string);

    procedure SetServerRunning(ARunning: Boolean);
  public
  end;

var
  FormAPIConsole: TFormAPIConsole;

const
  SERVER_PORT = 9000;

implementation

{$R *.dfm}

uses
  Horse, Horse.Jhonson, System.JSON, System.Threading,
  Infra.DB.DataModule, Infra.HTTP.Routes, Infra.HTTP.Middleware.Logger;

procedure TFormAPIConsole.FormCreate(Sender: TObject);
begin
  Caption := 'API Lanchonete - Painel de Controle';
  SetServerRunning(False);
  Log('Painel iniciado. Clique em "Iniciar" para subir o servidor.');
  StartServer;
end;

procedure TFormAPIConsole.FormDestroy(Sender: TObject);
begin
  if THorse.IsRunning then
    StopServer;
end;

procedure TFormAPIConsole.BtnStartClick(Sender: TObject);
begin
  StartServer;
end;

procedure TFormAPIConsole.BtnStopClick(Sender: TObject);
begin
  StopServer;
end;

procedure TFormAPIConsole.StartServer;
begin

 var database:= TDatabaseManager.Create;     // cria tabelas se não existirem
 if database.ConectarBanco then
  Log('Conectado ao banco de dados com Sucesso')
 else
    Log('Não foi possivel conectar ao banco de dados');
 FreeAndNil(database) ;
  // Middlewares
//  THorse.Use(LogMiddleware);

  THorse.Use(Jhonson);


  // conecta o log do middleware ao Log do form
  ConfigurarLog(
    procedure(const AMsg: string)
    begin
      Self.Log(AMsg);   // teu método que joga no TMemo via TThread.Queue
    end);
  THorse.Use(LogMiddleware);



 RegisterRoutes;
  // Rota de teste

  // Sobe o Horse numa thread separada pra não travar a UI
  TThread.CreateAnonymousThread(
    procedure
    begin
      THorse.Listen(SERVER_PORT);
    end).Start;

  SetServerRunning(True);
  Log(Format('Servidor iniciado em http://localhost:%d', [SERVER_PORT]));
  Log(Format('Teste: http://localhost:%d/ping', [SERVER_PORT]));
end;

procedure TFormAPIConsole.StopServer;
begin
  if THorse.IsRunning then
  begin
    THorse.StopListen;
    Log('Servidor parado.');
  end;
  SetServerRunning(False);
end;

procedure TFormAPIConsole.Log(const AMsg: string);
begin
  // Garante escrita na thread da UI
  TThread.Queue(nil,
    procedure
    begin
      MemoLogs.Lines.Add(Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), AMsg]));
    end);
end;

procedure TFormAPIConsole.SetServerRunning(ARunning: Boolean);
begin
  BtnStart.Enabled := not ARunning;
  BtnStop.Enabled  := ARunning;
  if ARunning then
  begin
    LblStatus.Caption := 'Status: ONLINE';
    LblStatus.Font.Color := clGreen;
    StatusBar.SimpleText := Format('Rodando na porta %d', [SERVER_PORT]);
  end
  else
  begin
    LblStatus.Caption := 'Status: OFFLINE';
    LblStatus.Font.Color := clRed;
    StatusBar.SimpleText := 'Parado';
  end;
end;

end.
