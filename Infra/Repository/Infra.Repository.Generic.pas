unit Infra.Repository.Generic;

interface

uses
  System.Generics.Collections, System.JSON, System.SysUtils,
  REST.Json, Data.DB, Infra.DB.DataModule;

type
  TRepositoryGeneric<T: class, constructor> = class
  protected
    FDM: TDatabaseManager;
    FTabela: string;
    function RowToJSON: string;
  public
    constructor Create(const ATabela: string);
    destructor Destroy; override;

    function GetAll: TObjectList<T>;
    function GetById(AId: Integer): T;
    procedure Delete(AId: Integer);
  end;

implementation

constructor TRepositoryGeneric<T>.Create(const ATabela: string);
begin
  inherited Create;
  FTabela := ATabela;
  FDM := TDatabaseManager.create;
    // conexão própria por requisição
end;

destructor TRepositoryGeneric<T>.Destroy;
begin
  FDM.Free;
  inherited;
end;

// Converte a linha atual do FQuery num JSON, pra o JsonToObject mapear
function TRepositoryGeneric<T>.RowToJSON: string;
var
  JSON: TJSONObject;
  i: Integer;
  Field: TField;
begin
  JSON := TJSONObject.Create;
  try
    for i := 0 to FDM.FQuery.FieldCount - 1 do
    begin
      Field := FDM.FQuery.Fields[i];
      if Field.IsNull then
        JSON.AddPair(Field.FieldName, TJSONNull.Create)
      else if Field.DataType in [ftInteger, ftSmallint, ftLargeint, ftWord] then
        JSON.AddPair(Field.FieldName, TJSONNumber.Create(Field.AsInteger))
      else if Field.DataType in [ftFloat, ftCurrency, ftBCD, ftFMTBcd] then
        JSON.AddPair(Field.FieldName, TJSONNumber.Create(Field.AsFloat))
      else
        JSON.AddPair(Field.FieldName, Field.AsString);
    end;
    Result := JSON.ToString;
  finally
    JSON.Free;
  end;
end;

function TRepositoryGeneric<T>.GetAll: TObjectList<T>;
begin
  Result := TObjectList<T>.Create;
  FDM.FQuery.SQL.Text := 'SELECT * FROM ' + FTabela;
  FDM.FQuery.Open;
  try
    while not FDM.FQuery.Eof do
    begin
      Result.Add(TJson.JsonToObject<T>(RowToJSON));
      FDM.FQuery.Next;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

function TRepositoryGeneric<T>.GetById(AId: Integer): T;
begin
  Result := nil;
  FDM.FQuery.SQL.Text := 'SELECT * FROM ' + FTabela + ' WHERE id = :id';
  FDM.FQuery.ParamByName('id').AsInteger := AId;
  FDM.FQuery.Open;
  try
    if not FDM.FQuery.IsEmpty then
      Result := TJson.JsonToObject<T>(RowToJSON);
  finally
    FDM.FQuery.Close;
  end;
end;

procedure TRepositoryGeneric<T>.Delete(AId: Integer);
begin
  FDM.FQuery.SQL.Text := 'DELETE FROM ' + FTabela + ' WHERE id = :id';
  FDM.FQuery.ParamByName('id').AsInteger := AId;
  FDM.FQuery.ExecSQL;
end;

end.
