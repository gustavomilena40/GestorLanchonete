unit Model.Generics.ItemBusca;

interface

type
  // item genérico pro frame de busca: texto exibido + objeto real
  TItemBusca = record
    Texto: string;
    Objeto: TObject;
    constructor Create(const ATexto: string; AObjeto: TObject);
  end;

  // callback que devolve os objetos selecionados (o chamador faz o cast)
  TBuscaConfirmCallback = reference to procedure(const ASelecionados: TArray<TObject>);

implementation

constructor TItemBusca.Create(const ATexto: string; AObjeto: TObject);
begin
  Texto := ATexto;
  Objeto := AObjeto;
end;

end.
