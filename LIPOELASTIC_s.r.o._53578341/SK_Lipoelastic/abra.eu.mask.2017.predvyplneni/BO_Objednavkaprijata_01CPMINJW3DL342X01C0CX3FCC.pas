uses 'abra.eu.mask.2017.predvyplneni.funkce','EU.Aabra.Mask.Validace.lib';
Var
mChange:boolean;

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mCode,xi: integer;
begin
  if AFieldCode = Self.GetFieldCode('Firm_ID') then begin
          if avalue<>AOriginalValue then begin
              // if trim(Self.GetFieldValueAsString('X_Poznam_exp')) <>'' then  begin
                    if trim(Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp')) <> trim(Self.GetFieldValueAsString('X_Poznam_exp')) then begin
                       //xi:=NxMessageBox('Na dokladu je již poznámka pro expedici vyplněna . Přejete si ji aktualizovat',
                       //Self.GetFieldValueAsString('X_Poznam_exp') + ' na ' + Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp') , mdConfirm, mdbOkCancel, 0, 0, true, nil) ;   //1,2
                       //if xi=1 then begin
                             Self.setFieldValueAsString('X_Poznam_exp', Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp'))  ;
                       //end;
                   end;
               //end;
          End;
  end;

 { if AFieldCode = Self.GetFieldCode('FirmOffice_ID') then begin
               if avalue<>AOriginalValue then begin
                  // if trim(Self.GetFieldValueAsString('X_Poznam_exp')) <>'' then  begin
                      if trim(Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp')) <> trim(Self.GetFieldValueAsString('X_Poznam_exp')) then begin
                         //xi:=NxMessageBox('Na dokladu je již poznámka pro expedici vyplněna . Přejete si ji aktualizovat',
                         //Self.GetFieldValueAsString('X_Poznam_exp') + ' na ' + Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp') , mdConfirm, mdbOkCancel, 0, 0, true, nil) ;   //1,2
                         //if xi=1 then begin
                           Self.setFieldValueAsString('X_Poznam_exp', Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp'))  ;
                         //end;
                      end;
               end;
  end;
  }


end;



procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
          Self.setFieldValueAsString('X_Poznam_exp', self.GetFieldValueAsString('Firm_ID.X_Poznam_exp') + ' ' + Self.GetFieldValueAsString('FirmOffice_ID.X_Poznam_exp'))  ;
          if ((nxisblank(Self.getFieldValueAsString('X_Identifikace'))) or (Self.getFieldValueAsString('X_Identifikace')='0')) then Self.SetFieldValueAsString('X_Identifikace',Self.GetFieldValueAsString('Firm_ID.Name')) ;
end;




{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mMon:TNxCustomBusinessMonikerCollection;
i:integer;
mr:TStringList;
mList:TStringList;
mText:string;
  mDivision_id,mBusOrder_ID,mBustransaction_ID,mBusProject_ID,mbo_id:string;
begin
if true then begin

 mlist:=TStringList.create;
   // NxShowSimpleMessage('validace osoby 1', nil);
if (copy(self.GetFieldValueAsString('FIRM_ID.K7'),4,1)='1') or (copy(self.GetFieldValueAsString('FIRM_ID.K7'),5,1)='1' ) then begin
        //NxShowSimpleMessage('validace osoby 2 ', nil);
                            if nxisemptyoid(self.GetFieldValueAsString('Person_ID')) then begin
                             // NxShowSimpleMessage('validace osoby', nil);
                                   mList.Add('Pro ' + self.GetFieldValueAsString('Firm_ID.Name') + ' není uvedena osoba pro provizi');
                                   aresult:=false;
                            end;
end;
mMon := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
        try
                for i := 0 to mMon.Count - 1 do begin
                  if mMon.BusinessObject[i].getFieldValueAsString('BusTransaction_ID.X_Typ_certifikace.X_MX_NAZEV') = 'A' then begin
                   if mMon.BusinessObject[i].GetFieldValueAsInteger('Rowtype')=3 then begin
                               if not NxIsEmptyOID((mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                    mBustransaction_ID:=(mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                    mMon.BusinessObject[i].SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );
                                end;
                                if NxIsEmptyOID(mMon.BusinessObject[i].getFieldValueAsString('BusOrder_id')) then begin
                                      mBusOrder_ID:=GetBusOrder_ID(mMon.BusinessObject[i]);
                                      if not nxisblank(mBusProject_ID) then mMon.BusinessObject[i].SetFieldValueAsString('BusOrder_id',mBusOrder_ID);
                                end;
                                if NxIsEmptyOID(mMon.BusinessObject[i].getFieldValueAsString('BusProject_id')) then begin
                                      mBusProject_ID:=GetProject_ID(mMon.BusinessObject[i]);
                                      if not nxisblank(mBusProject_ID) then mMon.BusinessObject[i].SetFieldValueAsString('BusProject_id',mBusProject_ID);
                                end;
                            end;








                      mr:=TStringList.create;
                      try
                        self.ObjectSpace.SQLSelect('SELECT A.ID FROM DefRollData A WHERE A.CLSID = ' + quotedstr('LZVISPIWYGE4HIAJ5PX0LGPWWC') +
                          ' AND (A.X_BusTransaction_ID = ' + quotedstr(mMon.BusinessObject[i].getFieldValueAsString('BusTransaction_ID')) + ') AND (A.X_Person_ID = ' + quotedstr(self.GetFieldValueAsString('Person_ID')) + ')',mr);
                          if mr.count=0 then begin
                               if not NxIsEmptyOID(self.GetFieldValueAsString('Person_ID')) then begin
                                     mList.Add('Pro ' + mMon.BusinessObject[i].getFieldValueAsString('Storecard_ID.Name') + ' nemá osoba '
                                         + self.GetFieldValueAsString('Person_ID.LastName') + ' certifikaci');
                                         aresult:=false;
                               end else begin
                                     mList.Add('Pro ' + mMon.BusinessObject[i].getFieldValueAsString('Storecard_ID.Name') + ' musí být uvedena osoba s certifikací');
                                         aresult:=false;
                               end;
                          end;

                      finally
                          mr.free;
                      end;
                  end;
                end;

                if mlist.Count>0 then begin
                    mText := mList.Text;
                    //MessageDlg('Objednávku nelze uložit z těchto důvodů:' + #13#10 + mText,mtWarning, [mbOK], 0);
                    self.AddValidateError(self.GetFieldCode('Person_ID'),'Objednávku nelze uložit z těchto důvodů:' + #13#10 + mText);
               //     NxShowSimpleMessage('chyba osoby', nil);
                end;

           finally
               mlist.free;
           end;


//  mStore


  // certifikace
  if mChange then begin
      // přepočet ceny, změna osoby, firmy, provozovny
      //GetPrice_ID
      //GetBusOrder_ID
      //GetBusTransaction_ID
  end;
end;

end;

begin
end.