uses
  'Admis.JIRO.VirtuosCashDrawer.VisualLib',
  'Admis.JIRO.VirtuosCashDrawer.Common';

procedure _InitSelf_PostHook(Self: TSiteForm);
const
  ButtonsLocation = 'tabList;tabDetail';
begin
  CreateSeparatorAction(Self, ButtonsLocation);
  if Pos('ADMIS', UpperCase(TSiteForm(Self).CompanyCache.GetUserName)) > 0 then begin
    CreateMultiAction(Self, 'Otevřít zásuvku' + CRLF +
                            '-' + CRLF +
                            'Nastavení pokladní zásuvky' + CRLF +
                            'Inicializační založení tabulek',
                            @OnClickCashDrawer, nil, ButtonsLocation, 'Otevřít zásuvku', 'Otevřít pokladní zásuvku', '');
  end
  else begin
    CreateMultiAction(Self, 'Otevřít zásuvku' + CRLF +
                            '-' + CRLF +
                            'Nastavení pokladní zásuvky',
                            @OnClickCashDrawer, nil, ButtonsLocation, 'Otevřít zásuvku', 'Otevřít pokladní zásuvku', '');
  end;
end;

begin
end.