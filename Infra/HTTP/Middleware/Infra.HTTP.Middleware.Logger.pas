unit Infra.HTTP.Middleware.Logger;

interface

uses
  Horse, System.JSON;

type
  TLogProc = reference to procedure(const AMsg: string);

procedure ConfigurarLog(ALogProc: TLogProc);
procedure LogMiddleware(Req: THorseRequest; Res: THorseResponse; Next: TProc);
function FormatarResposta(const AConteudo: string): string;
implementation

uses
  System.SysUtils, System.Diagnostics;

var
  GLogProc: TLogProc;

procedure ConfigurarLog(ALogProc: TLogProc);
begin
  GLogProc := ALogProc;
end;

procedure DoLog(const AMsg: string);
begin
  if Assigned(GLogProc) then
    GLogProc(AMsg);
end;

function FormatarResposta(const AConteudo: string): string;
var
  LJson: TJSONValue;
begin
  Result := AConteudo;
  if AConteudo = '' then
    Exit;

  LJson := TJSONObject.ParseJSONValue(AConteudo);
  try
    if Assigned(LJson) then
      Result := LJson.ToString
    else
      Result := AConteudo;
  finally
    LJson.Free;
  end;
end;

procedure LogMiddleware(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LStopwatch: TStopwatch;
  LMethod, LPath: string;
begin
  LMethod := Req.RawWebRequest.Method;
  LPath   := Req.RawWebRequest.PathInfo;

  // entrada
  DoLog(Format('--> %s %s', [LMethod, LPath]));
  if Req.Body <> '' then
    DoLog(Format('    body: %s', [Req.Body]));

 LStopwatch := TStopwatch.StartNew;
  try
    Next();
  finally
    LStopwatch.Stop;
    DoLog(Format('<-- %s %s [%d] (%dms)',
      [LMethod, LPath, Res.Status, LStopwatch.ElapsedMilliseconds]));
    if Res.RawWebResponse.Content <> '' then
      DoLog(Format('    res: %s', [FormatarResposta(Res.RawWebResponse.Content)]));   // <- linha nova
  end;

end;

end.
