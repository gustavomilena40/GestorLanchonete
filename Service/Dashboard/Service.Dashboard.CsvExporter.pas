unit Service.Dashboard.CsvExporter  ;

interface

uses
  System.SysUtils, System.Classes,
  Model.Classes.Dashboard;

type
  IDashboardCsvExporter = interface
    ['{A1B2C3D4-E5F6-4A1B-9C2D-3E4F5A6B7C8D}']
    function Gerar(ADash: TDashboard): string;
    procedure Salvar(ADash: TDashboard; const AArquivo: string);
  end;

  TDashboardCsvExporter = class(TInterfacedObject, IDashboardCsvExporter)
  private
    function EscaparCampo(const AValor: string): string;
    function FormatarMoeda(const AValor: Double): string;
    procedure MontarResumo(ASb: TStringBuilder; ADash: TDashboard);
    procedure MontarProdutos(ASb: TStringBuilder; ADash: TDashboard);
    procedure MontarIngredientes(ASb: TStringBuilder; ADash: TDashboard);
  public
    function Gerar(ADash: TDashboard): string;
    procedure Salvar(ADash: TDashboard; const AArquivo: string);
  end;

implementation

uses
  System.IOUtils;



const
  SEP = ';';

{ TDashboardCsvExporter }

function TDashboardCsvExporter.EscaparCampo(const AValor: string): string;
begin
  // se tiver separador, aspas ou quebra de linha, envolve em aspas e duplica as aspas internas
  if (Pos(SEP, AValor) > 0) or (Pos('"', AValor) > 0) or
     (Pos(#13, AValor) > 0) or (Pos(#10, AValor) > 0) then
    Result := '"' + StringReplace(AValor, '"', '""', [rfReplaceAll]) + '"'
  else
    Result := AValor;
end;

function TDashboardCsvExporter.FormatarMoeda(const AValor: Double): string;
begin
  // R$ 1.234,56  (ponto de milhar, virgula decimal — padrao PT-BR)
  Result := FormatFloat('R$ #,##0.00', AValor);
end;

procedure TDashboardCsvExporter.MontarResumo(ASb: TStringBuilder; ADash: TDashboard);
begin
  ASb.AppendLine('RESUMO DO PERIODO');
  ASb.AppendLine('Indicador' + SEP + 'Valor');
  ASb.AppendLine('Total de pedidos' + SEP + EscaparCampo(IntToStr(ADash.TotalPedidos)));
  ASb.AppendLine('Faturamento'      + SEP + EscaparCampo(FormatarMoeda(ADash.Faturamento)));
  ASb.AppendLine('Descontos'        + SEP + EscaparCampo(FormatarMoeda(ADash.Descontos)));
  ASb.AppendLine('Ticket medio'     + SEP + EscaparCampo(FormatarMoeda(ADash.TicketMedio)));
end;

procedure TDashboardCsvExporter.MontarProdutos(ASb: TStringBuilder; ADash: TDashboard);
var
  LProd: TDashboardProduto;
begin
  ASb.AppendLine('LANCHES MAIS VENDIDOS');
  ASb.AppendLine('Posicao' + SEP + 'Produto' + SEP + 'Quantidade' + SEP + 'Total');
  for LProd in ADash.Produtos do
    ASb.AppendLine(
      IntToStr(LProd.Posicao) + SEP +
      EscaparCampo(LProd.Nome) + SEP +
      IntToStr(LProd.Quantidade) + SEP +
      EscaparCampo(FormatarMoeda(LProd.Total)));
end;

procedure TDashboardCsvExporter.MontarIngredientes(ASb: TStringBuilder; ADash: TDashboard);
var
  LIng: TDashboardIngrediente;
begin
  ASb.AppendLine('INGREDIENTES MAIS UTILIZADOS');
  ASb.AppendLine('Posicao' + SEP + 'Ingrediente' + SEP + 'Quantidade');
  for LIng in ADash.Ingredientes do
    ASb.AppendLine(
      IntToStr(LIng.Posicao) + SEP +
      EscaparCampo(LIng.Nome) + SEP +
      IntToStr(LIng.Quantidade));
end;

function TDashboardCsvExporter.Gerar(ADash: TDashboard): string;
var
  LSb: TStringBuilder;
begin
  LSb := TStringBuilder.Create;
  try
    MontarResumo(LSb, ADash);
    LSb.AppendLine;                 // linha em branco separando os blocos
    MontarProdutos(LSb, ADash);
    LSb.AppendLine;
    MontarIngredientes(LSb, ADash);
    Result := LSb.ToString;
  finally
    LSb.Free;
  end;
end;

procedure TDashboardCsvExporter.Salvar(ADash: TDashboard; const AArquivo: string);
var
  LConteudo: string;
begin
  LConteudo := Gerar(ADash);
  // TEncoding.UTF8 grava com BOM -> Excel abre com acentos certos
  TFile.WriteAllText(AArquivo, LConteudo, TEncoding.UTF8);
end;

end.
