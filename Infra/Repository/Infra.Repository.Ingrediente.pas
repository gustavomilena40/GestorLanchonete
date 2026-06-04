unit Infra.Repository.Ingrediente;

interface

uses
  Infra.Repository.Generic, Model.Classes.Ingrediente;

type
  TIngredienteRepository = class(TRepositoryGeneric<TIngrediente>)
  public
    constructor Create;
    function Insert(AObj: TIngrediente): Integer;
    procedure Update(AObj: TIngrediente);
  end;

implementation

constructor TIngredienteRepository.Create;
begin
  inherited Create('ingredientes');   // só diz qual tabela
end;

function TIngredienteRepository.Insert(AObj: TIngrediente): Integer;
begin
  FDM.FQuery.SQL.Text :=
    'INSERT INTO ingredientes (nome, valor) VALUES (:nome, :valor)';
  FDM.FQuery.ParamByName('nome').AsString := AObj.Nome;
  FDM.FQuery.ParamByName('valor').AsFloat := AObj.Valor;
  FDM.FQuery.ExecSQL;

  // pega o id gerado
  FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
  FDM.FQuery.Open;
  Result := FDM.FQuery.FieldByName('id').AsInteger;
  FDM.FQuery.Close;
end;

procedure TIngredienteRepository.Update(AObj: TIngrediente);
begin
  FDM.FQuery.SQL.Text :=
    'UPDATE ingredientes SET nome = :nome, valor = :valor WHERE id = :id';
  FDM.FQuery.ParamByName('nome').AsString := AObj.Nome;
  FDM.FQuery.ParamByName('valor').AsFloat := AObj.Valor;
  FDM.FQuery.ParamByName('id').AsInteger := AObj.Id;
  FDM.FQuery.ExecSQL;
end;

end.
