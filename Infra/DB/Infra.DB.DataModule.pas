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
    procedure SemearDadosPadrao;
  public
      class var DatabaseOverride: string;   // se preenchido, usa este banco

    Constructor create;
    destructor Destroy; override;
    function ConectarBanco:boolean;
  end;

const
  DATABASE_FILE = 'Data\APIServerDataBase.s3db';

  MIGRATIONS: array[1..3] of string = (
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
  '  valorBase   REAL NOT NULL DEFAULT 0,' +
  '  tipoPreco   INTEGER NOT NULL DEFAULT 0,' +
  '  imagem BLOB, ' +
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
  'WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE login = ''admin'');',

  'CREATE TABLE IF NOT EXISTS clientes (' +
  '  id           INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  nome         TEXT NOT NULL,' +
  '  telefone     Text,' +
  '  dataCadastro TEXT NOT NULL);' +

  'CREATE TABLE IF NOT EXISTS pedidos (' +
  '  id          INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  idCliente   INTEGER REFERENCES clientes(id),' +
  '  data        TEXT NOT NULL,' +
  '  status      TEXT NOT NULL DEFAULT ''aberto'',' +
  '  valorTotal  REAL NOT NULL DEFAULT 0,' +
  '  desconto    REAL NOT NULL DEFAULT 0);' +

  'CREATE TABLE IF NOT EXISTS pedidoProdutos (' +
  '  id            INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  idPedido      INTEGER NOT NULL REFERENCES pedidos(id),' +
  '  idProduto     INTEGER NOT NULL REFERENCES produtos(id),' +
  '  nomeProduto   TEXT,' +
  '  valorUnitario REAL NOT NULL DEFAULT 0,' +
  '  quantidade    INTEGER NOT NULL DEFAULT 1,' +
  '  valorTotal    REAL NOT NULL DEFAULT 0);' +

  'CREATE TABLE IF NOT EXISTS pedidoProdutoIngredientes (' +
  '  id               INTEGER PRIMARY KEY AUTOINCREMENT,' +
  '  idPedido         INTEGER NOT NULL REFERENCES pedidos(id),' +
  '  idPedidoProduto  INTEGER NOT NULL REFERENCES pedidoProdutos(id),' +
  '  idIngrediente    INTEGER NOT NULL REFERENCES ingredientes(id),' +
  '  nomeIngrediente  TEXT,' +
  '  valor            REAL NOT NULL DEFAULT 0,' +
  '  tipo             TEXT NOT NULL DEFAULT ''adicional'');');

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

    SemearDadosPadrao ;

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

procedure TDatabaseManager.SemearDadosPadrao;
const
  // ---- categorias ----
  SEED_CATEGORIAS =
    'INSERT INTO categorias (nome) SELECT ''Lanches'' ' +
    'WHERE NOT EXISTS (SELECT 1 FROM categorias WHERE nome = ''Lanches'');' +
    'INSERT INTO categorias (nome) SELECT ''Acompanhamentos'' ' +
    'WHERE NOT EXISTS (SELECT 1 FROM categorias WHERE nome = ''Acompanhamentos'');' +
    'INSERT INTO categorias (nome) SELECT ''Bebidas'' ' +
    'WHERE NOT EXISTS (SELECT 1 FROM categorias WHERE nome = ''Bebidas'');';

  // ---- ingredientes ----
  SEED_INGREDIENTES =
    'INSERT INTO ingredientes (nome, valor) SELECT ''Pao'', 3.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Pao'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Carne'', 8.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Carne'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Queijo'', 3.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Queijo'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Alface'', 1.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Alface'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Tomate'', 1.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Tomate'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Bacon'', 4.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Bacon'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Ovo'', 2.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Ovo'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Cebola'', 1.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Cebola'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Molho Especial'', 2.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Molho Especial'');' +
    'INSERT INTO ingredientes (nome, valor) SELECT ''Picles'', 1.0 ' +
    'WHERE NOT EXISTS (SELECT 1 FROM ingredientes WHERE nome = ''Picles'');';

  // ---- produtos ----
  // Lanches: tipoPreco = 0 (montavel, preco = soma dos ingredientes). valorBase 0.
  // Acompanhamentos/Bebidas: tipoPreco = 1 (manual). "Refrigerante"/"Batata Frita" nomes exatos (promo).
  SEED_PRODUTOS =
    // Lanches (montaveis)
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''X-Salada'', 16, 0, (SELECT id FROM categorias WHERE nome = ''Lanches'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''X-Salada'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''X-Bacon'', 19, 0, (SELECT id FROM categorias WHERE nome = ''Lanches'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''X-Bacon'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''X-Tudo'', 23, 0, (SELECT id FROM categorias WHERE nome = ''Lanches'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''X-Tudo'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Hamburguer'', 11, 0, (SELECT id FROM categorias WHERE nome = ''Lanches'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Hamburguer'');' +
    // Acompanhamentos (manual)
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Batata Frita'', 12.0, 1, (SELECT id FROM categorias WHERE nome = ''Acompanhamentos'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Batata Frita'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Onion Rings'', 14.0, 1, (SELECT id FROM categorias WHERE nome = ''Acompanhamentos'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Onion Rings'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Nuggets'', 15.0, 1, (SELECT id FROM categorias WHERE nome = ''Acompanhamentos'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Nuggets'');' +
    // Bebidas (manual) - "Refrigerante" e o item da promocao
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Refrigerante'', 6.0, 1, (SELECT id FROM categorias WHERE nome = ''Bebidas'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Refrigerante'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Suco de Laranja'', 8.0, 1, (SELECT id FROM categorias WHERE nome = ''Bebidas'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Suco de Laranja'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Agua Mineral'', 4.0, 1, (SELECT id FROM categorias WHERE nome = ''Bebidas'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Agua Mineral'');' +
    'INSERT INTO produtos (nome, valorBase, tipoPreco, idCategoria) ' +
    'SELECT ''Milkshake'', 12.0, 1, (SELECT id FROM categorias WHERE nome = ''Bebidas'') ' +
    'WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome = ''Milkshake'');';
var
  LSeedConsumidor: string;
  LComposicao: string;

  // helper local: monta o vinculo produto-ingrediente, resolvendo ambos os ids por nome,
  // idempotente (nao duplica o mesmo vinculo).
  function Vinculo(const AProduto, AIngrediente: string): string;
  begin
    Result :=
      'INSERT INTO produtoIngredientes (idProduto, idIngrediente) ' +
      'SELECT ' +
      '  (SELECT id FROM produtos WHERE nome = ''' + AProduto + '''), ' +
      '  (SELECT id FROM ingredientes WHERE nome = ''' + AIngrediente + ''') ' +
      'WHERE NOT EXISTS (' +
      '  SELECT 1 FROM produtoIngredientes ' +
      '  WHERE idProduto = (SELECT id FROM produtos WHERE nome = ''' + AProduto + ''') ' +
      '    AND idIngrediente = (SELECT id FROM ingredientes WHERE nome = ''' + AIngrediente + ''')' +
      ');';
  end;

begin
  // ordem importa: categorias e ingredientes ANTES dos produtos e vinculos
  ExecutarScript(SEED_CATEGORIAS);
  ExecutarScript(SEED_INGREDIENTES);
  ExecutarScript(SEED_PRODUTOS);

  // ---- composicao dos lanches (preco = soma destes ingredientes) ----
  LComposicao :=
    // X-Salada = Pao+Carne+Queijo+Alface+Tomate = R$16
    Vinculo('X-Salada', 'Pao') +
    Vinculo('X-Salada', 'Carne') +
    Vinculo('X-Salada', 'Queijo') +
    Vinculo('X-Salada', 'Alface') +
    Vinculo('X-Salada', 'Tomate') +
    // X-Bacon = Pao+Carne+Queijo+Bacon+Alface = R$19
    Vinculo('X-Bacon', 'Pao') +
    Vinculo('X-Bacon', 'Carne') +
    Vinculo('X-Bacon', 'Queijo') +
    Vinculo('X-Bacon', 'Bacon') +
    Vinculo('X-Bacon', 'Alface') +
    // X-Tudo = Pao+Carne+Queijo+Bacon+Ovo+Alface+Tomate+Cebola = R$23
    Vinculo('X-Tudo', 'Pao') +
    Vinculo('X-Tudo', 'Carne') +
    Vinculo('X-Tudo', 'Queijo') +
    Vinculo('X-Tudo', 'Bacon') +
    Vinculo('X-Tudo', 'Ovo') +
    Vinculo('X-Tudo', 'Alface') +
    Vinculo('X-Tudo', 'Tomate') +
    Vinculo('X-Tudo', 'Cebola') +
    // Hamburguer = Pao+Carne = R$11
    Vinculo('Hamburguer', 'Pao') +
    Vinculo('Hamburguer', 'Carne');
  ExecutarScript(LComposicao);

  // ---- consumidor padrao (id 1), data de hoje (nao dispara fidelidade) ----
  LSeedConsumidor :=
    'INSERT INTO clientes (id, nome, telefone, dataCadastro) ' +
    'SELECT 1, ''Consumidor'', '''', ''' + FormatDateTime('yyyy-mm-dd', Now) + ''' ' +
    'WHERE NOT EXISTS (SELECT 1 FROM clientes WHERE id = 1);';
  ExecutarScript(LSeedConsumidor);
end;
end.
