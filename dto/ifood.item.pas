unit ifood.item;

interface

type
  TIFoodItemCategorizationDTO = record
    Department: string;
    Category: string;
    SubCategory: string;
  end;

  TIFoodItemDetailsDTO = record
    Categorization: TIFoodItemCategorizationDTO;
    Brand: string;
    Volume: string;
    UnitMeasure: string;
    ImageUrl: string;
    Description: string;
    NearExpiration: Boolean;
  end;

  TIFoodItemPricesDTO = record
    Price: Double;
    PromotionPrice: Double;
  end;

  TIFoodItemScalePriceDTO = record
    Price: Double;
    Quantity: Double;
  end;

  TIFoodItemInventoryDTO = record
    Stock: Double;
  end;

  TIFoodItemMultipleDTO = record
    OriginalEan: string;
    Quantity: Double;
  end;

  TIFoodItemDTO = record
    Barcode: string;
    Name: string;
    Plu: string;
    Active: Boolean;
    Details: TIFoodItemDetailsDTO;
    Prices: TIFoodItemPricesDTO;
    ScalePrices: TArray<TIFoodItemScalePriceDTO>;
    Inventory: TIFoodItemInventoryDTO;
    Multiple: TIFoodItemMultipleDTO;
    Channels: TArray<string>;
  end;

implementation

end.
