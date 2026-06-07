unit Infra.Repository.Cliente;

interface

uses
  Infra.Repository.Generic, Model.Classes.Cliente;

type
  TClienteRepository = class(TRepositoryGeneric<TCliente>)
  public
    constructor Create;
    function Insert(AObj: TCliente): Integer;
    procedure Update(AObj: TCliente);
  end;

implementation

uses
  System.SysUtils;

constructor TClienteRepository.Create;
begin
  inherited Create('clientes');
end;

function TClienteRepository.Insert(AObj: TCliente): Integer;
begin
  FDM.FQuery.SQL.Text :=
    'INSERT INTO clientes (nome, dataCadastro, telefone) VALUES (:nome, :dataCadastro, :Telefone)';
  FDM.FQuery.ParamByName('nome').AsString         := AObj.Nome;
  FDM.FQuery.ParamByName('dataCadastro').AsString := AObj.DataCadastro;
  FDM.FQuery.ParamByName('telefone').asstring := aobj.Telefone;
  FDM.FQuery.ExecSQL;

  FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
  FDM.FQuery.Open;
  Result := FDM.FQuery.FieldByName('id').AsInteger;
  FDM.FQuery.Close;
end;

procedure TClienteRepository.Update(AObj: TCliente);
begin
  FDM.FQuery.SQL.Text :=
    'UPDATE clientes SET nome = :nome, dataCadastro = :dataCadastro, '+
    'telefone = :telefone '+
    ' WHERE id = :id';
  FDM.FQuery.ParamByName('nome').AsString         := AObj.Nome;
  FDM.FQuery.ParamByName('dataCadastro').AsString := AObj.DataCadastro;
  FDM.FQuery.ParamByName('id').AsInteger          := AObj.Id;
  FDM.FQuery.ParamByName('telefone').AsString     := AObj.telefone;
  FDM.FQuery.ExecSQL;
end;

end.
