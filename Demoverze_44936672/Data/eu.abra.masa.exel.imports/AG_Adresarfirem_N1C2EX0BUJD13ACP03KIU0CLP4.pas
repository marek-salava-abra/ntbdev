procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XML';
  mAction.Hint := 'XML';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXMLFirms;
end;

procedure ImportXMLFirms(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS:TNxCustomObjectSpace;
  mXML, currNode, EntryNode, tmpNode: Variant;
  mOpenDlg: TOpenDialog;
  mCount, i: integer;
  mFirmName, mFirmICO, mFirmDIC, mFirmStreet, mFirmCity, mFirmPostCode:string;
  mPohodaID, mFirm_ID, mErr:string;
  mBO:TNxCustomBusinessObject;
begin
  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import z XML';
    mOpenDlg.Filter := 'Soubory s daty (*.xml)|*.xml';
    if mOpenDlg.Execute then begin
      mXML := CreateOleObject('Msxml2.DOMDocument.6.0');
      mXML.async := false;
      mXML.resolveExternals := false;
      mXML.validateOnParse := false;

      if mXML.load(mOpenDlg.FileName) then begin
        EntryNode := mXML.documentElement.selectNodes('//*[local-name()="addressbook"]');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        mBO:=mOS.CreateObject(Class_Firm);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mPohodaID:='';
          mFirmName := '';
          mFirmICO :='';
          mFirmDIC :='';
          mFirmStreet:='';
          mFirmCity:='';
          mFirmPostCode:='';
          mFirm_ID:='';
          try mPohodaID := currNode.selectSingleNode('.//*[local-name()="addressbookHeader"]/*[local-name()="id"]').text; except end;
          try mFirmName := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="company"]').text; except end;
          try mFirmICO  := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="ico"]').text; except end;
          try mFirmDIC  := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="dic"]').text; except end;
          try mFirmStreet := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="street"]').text; except end;
          try mFirmCity := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="city"]').text; except end;
          try mFirmPostCode := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="zip"]').text; except end;
          if not(NxIsBlank(mFirmICO)) and NxIsEmptyOID(mFirm_ID) then
            mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and OrgIdentNumber='+QuotedStr(mFirmICO),'');
          if not(NxIsBlank(mFirmDIC)) and NxIsEmptyOID(mFirm_ID) then
            mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and VATIdentNumber='+QuotedStr(mFirmDIC),'');
          if not(NxIsBlank(mFirmName)) and NxIsEmptyOID(mFirm_ID) then
            mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and Name='+QuotedStr(mFirmName),'');
          if NxIsEmptyOID(mFirm_ID) then begin
            mBO.New;
            mBO.Prefill;
            mBO.SetFieldValueAsString('Name', mFirmName);
            mBO.SetFieldValueAsString('OrgIdentNumber', mFirmICO);
            mBO.SetFieldValueAsString('VATIdentNumber', mFirmDIC);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Street', mFirmStreet);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.City', mFirmCity);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Postcode', mFirmPostCode);
            mBO.SetFieldValueAsString('X_PohodaID',mPohodaID);
            mBO.save;
          end else begin
            mBO.load(mFirm_ID,nil);
            mBO.SetFieldValueAsString('X_PohodaID',mPohodaID);
            mBO.save;
          end;
          try
            TNxFirm(mBO).GetARESCZData(mErr);
           except
             //polknutí chyby ARES
           end;
        end;
      end
      else begin
        NxShowSimpleMessage('Chyba při načítání XML souboru.', nil);
      end;
    end;
  finally
    mOpenDlg.Free;
  end;
end;

begin
end.