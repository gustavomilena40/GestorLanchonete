unit Infra.DB.DataModule;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.ExprFuncs,
  FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.Phys.SQLiteDef, FireDAC.UI.Intf,
  FireDAC.FMXUI.Wait, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.SQLite, FireDAC.Stan.Param,
  FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, FireDAC.Comp.UI;

type
  TDatabaseManager = class(TDataModule)
    FDPhysSQLiteDriverLink1: TFDPhysSQLiteDriverLink;
    FDGUIxWaitCursor1: TFDGUIxWaitCursor;
    Conexao: TFDConnection;
    FQuery: TFDQuery;
  private
    procedure ExecutarScript(const AScript: string);
  public
      class var DatabaseOverride: string;   // se preenchido, usa este banco

    Constructor create;
    destructor Destroy; override;
    function ConectarBanco:boolean;
  end;

const
  DATABASE_FILE = 'Data\APIServerDataBase.s3db';

  MIGRATIONS: array[1..2] of string = (
  'CREATE TABLE IF NOT EXISTS categorias (' +
  '  id   INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  nome TEXT NOT NULL);' +

  'CREATE TABLE IF NOT EXISTS ingredientes (' +
  '  id    INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  nome  TEXT NOT NULL,' +
  '  valor REAL NOT NULL DEFAULT 0);' +

  'CREATE TABLE IF NOT EXISTS produtos (' +
  '  id          INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  nome        TEXT NOT NULL,' +
  '  valorBase   REAL NOT NULL DEFAULT 0,' +     // era valor_base
  '  idCategoria INTEGER REFERENCES categorias(id));' +   // era id_categoria

  'CREATE TABLE IF NOT EXISTS produtoIngredientes (' +    // era produto_ingredientes
  '  id            INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  idProduto     INTEGER NOT NULL REFERENCES produtos(id),' +
  '  idIngrediente INTEGER NOT NULL REFERENCES ingredientes(id));',
   // versão 2 - usuários
  'CREATE TABLE IF NOT EXISTS usuarios (' +
  '  id     INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  nome   TEXT NOT NULL,' +
  '  login  TEXT NOT NULL UNIQUE,' +
  '  senha  TEXT NOT NULL,' +              // armazena o hash, não a senha
  '  perfil TEXT NOT NULL DEFAULT ''atendente'');' +

  // usuário admin inicial pra conseguir logar a primeira vez
  // senha: admin123 (hash SHA256 calculado abaixo)
  'INSERT INTO usuarios (nome, login, senha, perfil) ' +
  'SELECT ''Administrador'', ''admin'', ' +
  '''240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9'', ''admin'' ' +
  'WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE login = ''admin'');'

);

implementation

uses
  System.IOUtils;

{%CLASSGROUP 'FMX.Controls.TControl'}
{$R *.dfm}

{ TDatabaseManager }

destructor TDatabaseManager.Destroy;
begin
  FreeAndNil(FQuery);
  inherited;
end;

constructor TDatabaseManager.create;
begin
  inherited create(nil);
  ConectarBanco;
end;


function TDatabaseManager.ConectarBanco:boolean;
var
  LPath: string;
begin
  try
    if DatabaseOverride <> '' then
      LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), DatabaseOverride)                                   // banco de teste
    else
      LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), DATABASE_FILE);  // banco normal

    ForceDirectories(ExtractFilePath(LPath));
    Conexao.Params.Values['DriverID'] := 'SQLite';
    Conexao.Params.Values['Database'] := LPath;
    Conexao.Params.Values['OpenMode'] := 'CreateUTF8';
    Conexao.Connected := True;

    // roda as migrations (cria as tabelas no banco de teste também)
    var LScript: string;
    for LScript in MIGRATIONS do
      ExecutarScript(LScript);

    Result := True;
  except
    Result := False;
  end;
end;

procedure TDatabaseManager.ExecutarScript(const AScript: string);
begin
  FQuery.SQL.Text := AScript;
  FQuery.ExecSQL;
end;

end.
