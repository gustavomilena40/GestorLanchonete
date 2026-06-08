unit Infra.Messaging.Atalho;

interface

uses
  System.Messaging, System.Classes, System.UITypes;

type
  // payload do atalho: a tecla e os modificadores (shift/ctrl/alt)
  TAtalhoData = record
    Key: Word;
    Shift: TShiftState;
    constructor Create(AKey: Word; AShift: TShiftState);
  end;

  // mensagem que o form publica e os frames assinam
  TAtalhoMessage = class(TMessage<TAtalhoData>);

implementation

{ TAtalhoData }

constructor TAtalhoData.Create(AKey: Word; AShift: TShiftState);
begin
  Key := AKey;
  Shift := AShift;
end;

end.
