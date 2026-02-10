program ProjetoIfoodFarmacia;

uses
  Vcl.Forms,
  frmPrincipal in 'frmPrincipal.pas' {Form1},
  ifood.config in 'infra\ifood.config.pas',
  ifood.auth in 'dto\ifood.auth.pas',
  ifood.item in 'dto\ifood.item.pas',
  ifood_item_service in 'services\ifood_item_service.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
