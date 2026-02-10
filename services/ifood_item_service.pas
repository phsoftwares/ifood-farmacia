unit ifood_item_service;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Net.HttpClient,
  System.Net.URLClient,
  System.Net.HttpClientComponent,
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
      const AMethod: string;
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
  FClientId     := AClientId;
  FClientSecret := AClientSecret;
  FMerchantId   := AMerchantId;
  FAccessToken  := '';
end;

function TIFoodItemService.GerarToken: Boolean;
var
  Http: TNetHTTPClient;
  Params: TStringList;
  Resp: IHTTPResponse;
  Json: TJSONObject;
begin
  Result := False;

  Http := TNetHTTPClient.Create(nil);
  Params := TStringList.Create;
  try
    Http.ContentType := 'application/x-www-form-urlencoded';
    Http.CustomHeaders['Accept'] := 'application/json';

    Params.Add('grantType=client_credentials');
    Params.Add('clientId=' + FClientId);
    Params.Add('clientSecret=' + FClientSecret);

    Resp := Http.Post(
      IFOOD_BASE_URL + IFOOD_TOKEN_URL,
      Params
    );

    if Resp.StatusCode = 200 then
    begin
      Json := TJSONObject.ParseJSONValue(
        Resp.ContentAsString(TEncoding.UTF8)
      ) as TJSONObject;
      try
        if Assigned(Json) then
        begin
          FAccessToken := Json.GetValue('access_token').Value;
          Result := True;
        end;
      finally
        Json.Free;
      end;
    end;
  finally
    Params.Free;
    Http.Free;
  end;
end;

function TIFoodItemService.CriarJSONItems(
  AItems: TArray<TIFoodItemDTO>): string;
var
  Root: TJSONArray;
  Item: TIFoodItemDTO;
  Obj, Details, Cat, Prices, Inventory, Multiple: TJSONObject;
  ScaleArr, ChannelsArr: TJSONArray;
  ScaleObj: TJSONObject;
  ScalePrice: TIFoodItemScalePriceDTO;
  i: Integer;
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
      Details.AddPair(
        'nearExpiration',
        TJSONBool.Create(Item.Details.NearExpiration)
      );
      Obj.AddPair('details', Details);

      // prices
      Prices := TJSONObject.Create;
      Prices.AddPair('price',
        TJSONNumber.Create(Item.Prices.Price));
      Prices.AddPair('promotionPrice',
        TJSONNumber.Create(Item.Prices.PromotionPrice));
      Obj.AddPair('prices', Prices);

      // scalePrices
      ScaleArr := TJSONArray.Create;
      for ScalePrice in Item.ScalePrices do
      begin
        ScaleObj := TJSONObject.Create;
        ScaleObj.AddPair('price',
          TJSONNumber.Create(ScalePrice.Price));
        ScaleObj.AddPair('quantity',
          TJSONNumber.Create(ScalePrice.Quantity));
        ScaleArr.AddElement(ScaleObj);
      end;
      Obj.AddPair('scalePrices', ScaleArr);

      // inventory
      Inventory := TJSONObject.Create;
      Inventory.AddPair('stock',
        TJSONNumber.Create(Item.Inventory.Stock));
      Obj.AddPair('inventory', Inventory);

      // multiple
      Multiple := TJSONObject.Create;
      Multiple.AddPair('originalEan', Item.Multiple.OriginalEan);
      Multiple.AddPair('quantity',
        TJSONNumber.Create(Item.Multiple.Quantity));
      Obj.AddPair('multiple', Multiple);

      // channels
      ChannelsArr := TJSONArray.Create;
      for i := 0 to High(Item.Channels) do
        ChannelsArr.Add(Item.Channels[i]);
      Obj.AddPair('channels', ChannelsArr);

      Root.AddElement(Obj);
    end;

    Result := Root.ToString;
  finally
    Root.Free;
  end;
end;

function TIFoodItemService.ExecutarRequest(
  const AMethod: string;
  const AResource: string;
  AItems: TArray<TIFoodItemDTO>): Boolean;
var
  Http: TNetHTTPClient;
  Body: TStringStream;
  Resp: IHTTPResponse;
begin
  Result := False;

  if (FAccessToken = '') and (not GerarToken) then
    Exit;

  Http := TNetHTTPClient.Create(nil);
  Body := TStringStream.Create(CriarJSONItems(AItems), TEncoding.UTF8);
  try
    Http.ContentType := 'application/json';
    Http.CustomHeaders['Authorization'] := 'Bearer ' + FAccessToken;

    if SameText(AMethod, 'POST') then
      Resp := Http.Post(IFOOD_BASE_URL + AResource, Body)
    else if SameText(AMethod, 'PATCH') then
      Resp := Http.Patch(IFOOD_BASE_URL + AResource, Body)
    else
      Exit;

    Result := Resp.StatusCode in [200, 201, 202];
  finally
    Body.Free;
    Http.Free;
  end;
end;

function TIFoodItemService.EnviarItens(
  AItems: TArray<TIFoodItemDTO>): Boolean;
begin
  Result := ExecutarRequest(
    'POST',
    '/item/v1.0/ingestion/' + FMerchantId + '?reset=false',
    AItems
  );
end;

function TIFoodItemService.AtualizarItensParcial(
  AItems: TArray<TIFoodItemDTO>): Boolean;
begin
  Result := ExecutarRequest(
    'PATCH',
    '/item/v1.0/ingestion/' + FMerchantId,
    AItems
  );
end;

end.
