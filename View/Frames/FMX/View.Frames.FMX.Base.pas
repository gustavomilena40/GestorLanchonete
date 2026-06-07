unit View.Frames.FMX.Base;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms;

type
  TFrameBase = class(TFrame)
  private
    FOnClose: TNotifyEvent;
    FOnConfirm: TNotifyEvent;
  protected
    procedure DispararClose;
    procedure DispararConfirm;
  public
    procedure iniciar; virtual;
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
    property OnConfirm: TNotifyEvent read FOnConfirm write FOnConfirm;
  end;

implementation
{$R *.fmx}

procedure TFrameBase.DispararClose;
begin
  TThread.ForceQueue(nil,
    procedure
    begin
      if Assigned(FOnClose) then
        FOnClose(Self);
    end);
end;

procedure TFrameBase.DispararConfirm;
begin
  TThread.ForceQueue(nil,
    procedure
    begin
      if Assigned(FOnConfirm) then
        FOnConfirm(Self);
    end);
end;

procedure TFrameBase.iniciar;
begin

end;

end.
