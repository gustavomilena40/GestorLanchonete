unit Infra.Repository.Categoria;

interface

uses
  Infra.Repository.Generic, Model.classes.Categoria;

type
  TCategoriaRepository = class(TRepositoryGeneric<TCategoria>)
  public
    constructor Create;
    function Insert(AObj: TCategoria): Integer;
    procedure Update(AObj: TCategoria);
  end;

implementation

constructor TCategoriaRepository.Create;
begin
  inherited Create('categorias');
end;

function TCategoriaRepository.Insert(AObj: TCategoria): Integer;
begin
  FDM.FQuery.SQL.Text :=
    'INSERT INTO categorias (nome) VALUES (:nome)';
  FDM.FQuery.ParamByName('nome').AsString := AObj.Nome;
  FDM.FQuery.ExecSQL;

  FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
  FDM.FQuery.Open;
  Result := FDM.FQuery.FieldByName('id').AsInteger;
  FDM.FQuery.Close;
end;

procedure TCategoriaRepository.Update(AObj: TCategoria);
begin
  FDM.FQuery.SQL.Text :=
    'UPDATE categorias SET nome = :nome WHERE id = :id';
  FDM.FQuery.ParamByName('nome').AsString := AObj.Nome;
  FDM.FQuery.ParamByName('id').AsInteger := AObj.Id;
  FDM.FQuery.ExecSQL;
end;

end.
