# Integração iFood ITEM API - Delphi Seattle


Este repositório fornece uma **integração pronta com a API de itens do iFood** usando Delphi Seattle.  
Inclui DTOs, serviço para enviar/atualizar itens e um **formulário de exemplo** (`frmPrincipal.pas`) mostrando como usar.


---


## Estrutura do projeto

/dto
ifood.item.pas -> DTOs dos itens do iFood
ifood.auth.pas -> DTO da autenticação
/infra
ifood.config.pas

/services
ifood_item_service.pas -> Serviço de integração (token, POST, PATCH)

./
frmPrincipal.pas -> Exemplo de uso



---


## Como usar


1. Copie os arquivos para o seu projeto Delphi:
	- Todos os arquivos, exceto o frmPrincipal.pas
2. Adicione-os ao projeto.
3. Use o `TIFoodItemService` para enviar ou atualizar itens:


```delphi
var
  Service: TIFoodItemService;
  Item: TIFoodItemDTO;
begin
  Service := TIFoodItemService.Create('SEU_CLIENT_ID', 'SEU_CLIENT_SECRET', 'SEU_MERCHANT_ID');
  try
    // Preencher dados do item
    Item.Barcode := '7891234567890';
    Item.Name := 'Paracetamol 500mg';
    Item.PlU := 'PARA500';
    Item.Active := True;
    // Outros campos conforme DTO


    // Enviar item
    Service.EnviarItens([Item]);


    // Atualizar parcialmente
    // Service.AtualizarItensParcial([Item]);
  finally
    Service.Free;
  end;
end;

O frmPrincipal.pas é um exemplo de formulário mostrando como criar e enviar itens, pode ser usado para testes.

Observações

JSON gerado segue o formato oficial do iFood ITEM API.

Basta copiar os arquivos e importar no seu projeto, não precisa configurar nada adicional.