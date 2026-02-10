unit frmPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, ifood.item, ifood_item_service;

type
  TForm1 = class(TForm)
    btnEnviarProdutoParaIfood: TButton;
    procedure btnEnviarProdutoParaIfoodClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.btnEnviarProdutoParaIfoodClick(Sender: TObject);
var
  Service: TIFoodItemService;
  item: TIFoodItemDTO;
  ResultOk: Boolean;
begin
  // Cria o service com ClientId, ClientSecret e MerchantId
  Service := TIFoodItemService.Create('SEU_CLIENT_ID', 'SEU_CLIENT_SECRET',
    'SEU_MERCHANT_ID');
  try
    // Preenche um item de exemplo
    item.Barcode := '7891234567890';
    item.Name := 'Paracetamol 500mg';
    item.Plu := 'PARA500';
    item.Active := True;

    // Details
    item.Details.Categorization.Department := 'Farmacia';
    item.Details.Categorization.Category := 'Medicamentos';
    item.Details.Categorization.SubCategory := 'Analgesicos';
    item.Details.Brand := 'Genérico';
    item.Details.Volume := '20';
    item.Details.UnitMeasure := 'UN';
    item.Details.ImageUrl := 'https://meusite.com.br/paracetamol.jpg';
    item.Details.Description := 'Paracetamol 500mg com 20 comprimidos';
    item.Details.NearExpiration := False;

    // Prices
    item.Prices.Price := 12.50;
    item.Prices.PromotionPrice := 10.00;

    // ScalePrices (opcional)
    SetLength(item.ScalePrices, 1);
    item.ScalePrices[0].Price := 12.00;
    item.ScalePrices[0].Quantity := 2;

    // Inventory
    item.Inventory.Stock := 50;

    // Multiple
    item.Multiple.OriginalEan := '7891234567890';
    item.Multiple.Quantity := 1;

    // Channels
    SetLength(item.Channels, 1);
    item.Channels[0] := 'ifood-app';

    // Enviar para iFood
    ResultOk := Service.EnviarItens([item]);

    if ResultOk then
      ShowMessage('Item enviado com sucesso!')
    else
      ShowMessage('Falha ao enviar item.');
  finally
    Service.Free;
  end;
end;

end.
