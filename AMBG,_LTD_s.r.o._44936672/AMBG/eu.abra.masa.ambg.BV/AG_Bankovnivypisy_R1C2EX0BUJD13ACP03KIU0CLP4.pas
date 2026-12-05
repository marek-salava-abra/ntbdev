{
    Inicializuje novou akci ve formuláři stránky pro seřazení řádků bankovního výpisu.

    procedure InitSite_Hook(Self: TSiteForm);
        - Vytvoří novou akci s popiskem '## Seřadit řádky ##' a nápovědou 'Seřadí řádky bankovního výpisu'.
        - Přiřadí proceduru SortRows k události OnExecute této akce.

    procedure SortRows(Sender: TObject);
        - Zajišťuje seřazení řádků bankovního výpisu.
        - Před seřazením se zeptá uživatele na potvrzení.
        - Zkontroluje, zda jsou k dispozici alespoň dva řádky pro seřazení.
        - Pro každý řádek vytvoří klíč pro řazení na základě typu (kredit/debet) a částky.
        - Seřadí řádky pomocí TStringList.
        - Aktualizuje pozici každého řádku podle nového pořadí.
        - Uloží změny a informuje uživatele o dokončení operace.
}



procedure InitSite_Hook(Self: TSiteForm);
var
    mAction: TAction;
begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := '## Seřadit řádky ##';
    mAction.Hint := 'Seřadí řádky bankovního výpisu';
    mAction.Category := 'tabList';
    mAction.OnExecute := @SortRows;
end;

procedure SortRows(Sender: TObject);
var
  mDynSite: TDynSiteForm;
  mO: TNxHeaderBusinessObject;
  mORow: TNxRowBusinessObject;
  mOSC: TNxCustomBusinessObject;
  i, mPOSIndex: integer;
  ss, ss2: TStringList;
  s, mSCName: String;
  mDS: TDataSet;
  mAmountStr:string;
begin
  mDynSite := TComponent(Sender).DynSite;
  try
    ss := TStringList.Create;
    ss2 := TStringList.Create;
    mO := TNxHeaderBusinessObject(TDynSiteForm(mDynSite).CurrentObject);
    //formulovat lépe dotaz do dialogu o seřazení než jen 'Seřadit '
    if NxMessageBox('Dotaz', 'Opravdu chcete seřadit ' + mO.DisplayName + '?', mdConfirm, mdbYesNo, 0, 0, False, Nil) = mrYes then begin
        if not Assigned(mO) or (mO.Rows.Count < 2) then begin
          NxShowSimpleMessage('Není co třídit.',mDynSite);
          exit;
        end;
        for i:=0 to mO.Rows.Count-1 do begin
          mORow := TNxRowBusinessObject(mO.Rows.BusinessObject[i]);
          mPOSIndex := mORow.GetFieldValueAsInteger('POSIndex');
          mAmountStr:= NxFloatToIBStr(100*mORow.GetFieldValueAsFloat('LocalTAmount'));
          while Length(mAmountStr) < 13 do
                mAmountStr := '0' + mAmountStr;
          if mORow.GetFieldValueAsBoolean('Credit') then mSCName:='0'+mAmountStr else mSCName:='1'+mAmountStr;
          ss.Values[mSCName + mORow.OID] := mORow.OID + IntToStr(mPOSIndex);
        end;
        ss.Sort;
        for i:=0 to ss.Count-1 do begin
          s := Copy(ss.ValueFromIndex(i), 1, 10);
          ss2.Values[s] := IntToStr(i+1);
        end;
        for i:=0 to mO.Rows.Count-1 do begin
          mORow := TNxRowBusinessObject(mO.Rows.BusinessObject[i]);
          mORow.Position := StrToInt(ss2.Values[mORow.OID]);
        end;
        mo.save;
        NxShowSimpleMessage('Seřazeno', mDynSite);
    end;
  finally
    ss.Free;
    ss2.Free;
  end;
end;


begin
end.