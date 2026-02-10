unit ifood_item_service;

interface

uses
  System.SysUtils,
  System.JSON,
  REST.Client,
  REST.Types,
  ifood.config,
  ifood.item;

type
  TIFoodItemService = class
  private
    FClientId: string;
    FClientSecret: string;
    FMerchantId: string;
    FAccessToken: string;

    function GerarToken: Boolean;
    function CriarJSONItems(AItems: TArray<TIFoodItemDTO>): string;

    function ExecutarRequest(
      AMethod: TRESTRequestMethod;
      const AResource: string;
      AItems: TArray<TIFoodItemDTO>
    ): Boolean;
  public
    constructor Create(
      const AClientId, AClientSecret, AMerchantId: string);

    function EnviarItens(AItems: TArray<TIFoodItemDTO>): Boolean;
    function AtualizarItensParcial(AItems: TArray<TIFoodItemDTO>): Boolean;
  end;

implementation

{ TIFoodItemService }

constructor TIFoodItemService.Create(
  const AClientId, AClientSecret, AMerchantId: string);
begin
  FClientId := AClientId;
  FClientSecret := AClientSecret;
  FMerchantId := AMerchantId;
  FAccessToken := '';
end;

function TIFoodItemService.GerarToken: Boolean;
var
  RESTClient: TRESTClient;
  RESTRequest: TRESTRequest;
  RESTResponse: TRESTResponse;
  Body: string;
  Json: TJSONObject;
begin
  Result := False;

  Body :=
    'grant_type=client_credentials' +
    '&client_id=' + FClientId +
    '&client_secret=' + FClientSecret;

  RESTClient := TRESTClient.Create(IFOOD_BASE_URL);
  RESTRequest := TRESTRequest.Create(nil);
  RESTResponse := TRESTResponse.Create(nil);
  try
    RESTRequest.Client := RESTClient;
    RESTRequest.Response := RESTResponse;
    RESTRequest.Method := rmPOST;
    RESTRequest.Resource := IFOOD_TOKEN_URL;

    RESTRequest.AddParameter('Content-Type',
      'application/x-www-form-urlencoded', pkHTTPHEADER, [poDoNotEncode]);
    RESTRequest.AddBody(Body, ctAPPLICATION_X_WWW_FORM_URLENCODED);

    RESTRequest.Execute;

    if RESTResponse.StatusCode = 200 then
    begin
      Json := TJSONObject.ParseJSONValue(RESTResponse.Content) as TJSONObject;
      if Json <> nil then
      try
        FAccessToken := Json.GetValue('access_token').Value;
        Result := True;
      finally
        Json.Free;
      end;
    end;
  finally
    RESTResponse.Free;
    RESTRequest.Free;
    RESTClient.Free;
  end;
end;

function TIFoodItemService.CriarJSONItems(
  AItems: TArray<TIFoodItemDTO>): string;
var
  Root: TJSONArray;
  Item: TIFoodItemDTO;
  Obj, Details, Cat, Prices, Inventory, Multiple: TJSONObject;
  ScaleArr, ChannelsArr: TJSONArray;
  i: Integer;
  ScalePrice: TIFoodItemScalePriceDTO;
  ch: string;
  ScaleObj: TJSONObject;
begin
  Root := TJSONArray.Create;
  try
    for Item in AItems do
    begin
      Obj := TJSONObject.Create;
      Obj.AddPair('barcode', Item.Barcode);
      Obj.AddPair('name', Item.Name);
      Obj.AddPair('plu', Item.Plu);
      Obj.AddPair('active', TJSONBool.Create(Item.Active));

      // details
      Details := TJSONObject.Create;
      Cat := TJSONObject.Create;
      Cat.AddPair('department', Item.Details.Categorization.Department);
      Cat.AddPair('category', Item.Details.Categorization.Category);
      Cat.AddPair('subCategory', Item.Details.Categorization.SubCategory);
      Details.AddPair('categorization', Cat);

      Details.AddPair('brand', Item.Details.Brand);
      Details.AddPair('volume', Item.Details.Volume);
      Details.AddPair('unit', Item.Details.UnitMeasure);
      Details.AddPair('imageUrl', Item.Details.ImageUrl);
      Details.AddPair('description', Item.Details.Description);
      Details.AddPair('nearExpiration',
        TJSONBool.Create(Item.Details.NearExpiration));
      Obj.AddPair('details', Details);

      // prices
      Prices := TJSONObject.Create;
      Prices.AddPair('price',
        TJSONString.Create(FormatFloat('0.##', Item.Prices.Price)));
      Prices.AddPair('promotionPrice',
        TJSONString.Create(FormatFloat('0.##', Item.Prices.PromotionPrice)));
      Obj.AddPair('prices', Prices);

      // scalePrices
      ScaleArr := TJSONArray.Create;
      for i := 0 to Length(Item.ScalePrices) - 1 do
      begin
        ScalePrice := Item.ScalePrices[i];
        ScaleObj := TJSONObject.Create;
        ScaleObj.AddPair('price',
          TJSONString.Create(FormatFloat('0.##', ScalePrice.Price)));
        ScaleObj.AddPair('quantity',
          TJSONString.Create(FormatFloat('0.##', ScalePrice.Quantity)));
        ScaleArr.AddElement(ScaleObj);
      end;
      Obj.AddPair('scalePrices', ScaleArr);

      // inventory
      Inventory := TJSONObject.Create;
      Inventory.AddPair('stock',
        TJSONString.Create(FormatFloat('0.##', Item.Inventory.Stock)));
      Obj.AddPair('inventory', Inventory);

      // multiple
      Multiple := TJSONObject.Create;
      Multiple.AddPair('originalEan', Item.Multiple.OriginalEan);
      Multiple.AddPair('quantity',
        TJSONString.Create(FormatFloat('0.##', Item.Multiple.Quantity)));
      Obj.AddPair('multiple', Multiple);

      // channels
      ChannelsArr := TJSONArray.Create;
      for i := 0 to Length(Item.Channels) - 1 do
      begin
        ch := Item.Channels[i];
        ChannelsArr.Add(ch);
      end;
      Obj.AddPair('channels', ChannelsArr);

      Root.AddElement(Obj);
    end;

    Result := Root.ToString;
  finally
    Root.Free;
  end;
end;

function TIFoodItemService.ExecutarRequest(
  AMethod: TRESTRequestMethod;
  const AResource: string; AItems: TArray<TIFoodItemDTO>): Boolean;
var
  RESTClient: TRESTClient;
  RESTRequest: TRESTRequest;
  RESTResponse: TRESTResponse;
begin
  Result := False;

  if (FAccessToken = '') and (not GerarToken) then
    Exit;

  RESTClient := TRESTClient.Create(IFOOD_BASE_URL);
  RESTRequest := TRESTRequest.Create(nil);
  RESTResponse := TRESTResponse.Create(nil);
  try
    RESTRequest.Client := RESTClient;
    RESTRequest.Response := RESTResponse;
    RESTRequest.Method := AMethod;
    RESTRequest.Resource := AResource;

    RESTRequest.AddParameter('Authorization', 'Bearer ' + FAccessToken,
      pkHTTPHEADER, [poDoNotEncode]);
    RESTRequest.AddParameter('Content-Type',
      'application/json', pkHTTPHEADER, [poDoNotEncode]);

    RESTRequest.AddBody(CriarJSONItems(AItems), ctAPPLICATION_JSON);

    RESTRequest.Execute;

    Result := RESTResponse.StatusCode in [200, 201, 202];
  finally
    RESTResponse.Free;
    RESTRequest.Free;
    RESTClient.Free;
  end;
end;

function TIFoodItemService.EnviarItens(
  AItems: TArray<TIFoodItemDTO>): Boolean;
begin
  Result :=
    ExecutarRequest(rmPOST,
      '/item/v1.0/ingestion/' + FMerchantId + '?reset=false',
      AItems);
end;

function TIFoodItemService.AtualizarItensParcial(
  AItems: TArray<TIFoodItemDTO>): Boolean;
begin
  Result :=
    ExecutarRequest(rmPATCH,
      '/item/v1.0/ingestion/' + FMerchantId, AItems);
end;

end.
