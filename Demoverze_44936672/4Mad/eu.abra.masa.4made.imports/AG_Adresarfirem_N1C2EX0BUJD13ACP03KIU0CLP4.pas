uses '.fce';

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
  AttachNodes, AttachNode: Variant;
  mAttachName, mBase64, mAttachID: string;
  mOpenDlg: TOpenDialog;
  mCount, i, j: integer;
  mFirmName, mFirmICO, mFirmDIC, mFirmStreet, mFirmCity, mFirmPSC, mFirmCode, mFirmTel, mFirmTel2, mFirmEmail, mFirmWWW, mFirmNote:string;
  mFlexiID, mFirm_ID, mOldICO, mErr:string;
  mBO, mFirmOfficeBO, mDocBO, mRelBO, mDocContent, mFirmEIDBO, mDocEIDBO :TNxCustomBusinessObject;
  mFirmPostName, mFirmPostStreet, mFirmPostCity, mFirmPostCode, mFirmCountry, mVATCountry_ID, mDocument_ID: string;
  mFirmPostCountry, mFirmPostRegion, mRelation_ID, mFirmCountryNyme: string;
  mFirmPostovniShodna: Boolean;
  mFirmOffices, mDocContents, mFirmEIDS, mDocEIDS:TNxCustomBusinessMonikerCollection;
  mFileStream:TMemoryStream;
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
        EntryNode := mXML.documentElement.selectNodes('adresar');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        mBO:=mOS.CreateObject(Class_Firm);
        try
        mErr := '';
        WaitWin.StartProgress('Čekejte, prosím ...', '', mCount);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mFlexiID:='';
          mFirmCode:='';
          mFirmName := '';
          mFirmICO :='';
          mFirmDIC :='';
          mFirmStreet:='';
          mFirmCity:='';
          mFirmPSC:='';
          mFirm_ID:='';
          mFirmTel:='';
          mFirmTel2:='';
          mFirmPostName := '';
          mFirmPostStreet := '';
          mFirmPostCity := '';
          mFirmPostCode := '';
          mFirmPostCountry := '';
          mFirmPostRegion := '';
          mFirmPostovniShodna := False;
          mFirmCountry := '';
          mFirmCountryNyme:='';
          mFirmEmail:='';
          mFirmWWW:='';
          mFirmNote:='';
          try
            mFirmCountry := currNode.selectSingleNode('stat').text;
            if Pos(':', mFirmCountry) > 0 then
              mFirmCountry := Copy(mFirmCountry, Pos(':', mFirmCountry) + 1, Length(mFirmCountry));
          except
            mFirmCountry := '';
          end;
          try mFirmCountryNyme:=currNode.selectSingleNode('stat').getAttribute('showAs'); except end;
          mFlexiID := Trim(XmlText(currNode, 'id'));
          try mFirmCode := currNode.selectSingleNode('kod').text; except end;
          try mFirmName := currNode.selectSingleNode('nazev').text; except end;
          try mFirmICO  := currNode.selectSingleNode('ic').text; except end;
          try mFirmDIC  := currNode.selectSingleNode('dic').text; except end;
          try mFirmStreet := currNode.selectSingleNode('ulice').text; except end;
          try mFirmCity := currNode.selectSingleNode('mesto').text; except end;
          try mFirmPSC := currNode.selectSingleNode('psc').text; except end;
          try mFirmTel := currNode.selectSingleNode('tel').text; except end;
          try mFirmTel2 := currNode.selectSingleNode('mobil').text; except end;
          try mFirmEmail := currNode.selectSingleNode('email').text; except end;
          try mFirmWWW := currNode.selectSingleNode('www').text; except end;
          try mFirmNote := currNode.selectSingleNode('popis').text; except end;
          try mFirmPostovniShodna := LowerCase(Trim(currNode.selectSingleNode('postovniShodna').text)) = 'true'; except end;
          try mFirmPostName := currNode.selectSingleNode('faJmenoFirmy').text; except end;
          try mFirmPostStreet := currNode.selectSingleNode('faUlice').text; except end;
          try mFirmPostCity := currNode.selectSingleNode('faMesto').text; except end;
          try mFirmPostCode := currNode.selectSingleNode('faPsc').text; except end;
          try mFirmPostCountry := currNode.selectSingleNode('faStat').text; except end;
          try mFirmPostRegion := currNode.selectSingleNode('faRegion').text; except end;
          mFirm_ID:=FindFlexiID(mOS, 'FirmEIDS', mFlexiID);
          if not(mFirmCountry='GB') then
          mVATCountry_ID:=mOS.SQLSelectFirstAsString('select c.id from countries c join countries2 c2 on c.id=c2.parent_id where c.hidden=''N'' and c2.eumember=''A'' and c.code='+QuotedStr(mFirmCountry),'');
          if NxIsEmptyOID(mFirm_ID) then begin
            mBO.New;
            mBO.Prefill;
            mBO.SetFieldValueAsString('Code', mFirmCode);
            mBO.SetFieldValueAsString('Name', mFirmName);
            mBO.SetFieldValueAsString('OrgIdentNumber', mFirmICO);
            mBO.SetFieldValueAsString('VATIdentNumber', mFirmDIC);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Street', AnsiLeftStr(mFirmStreet,60));
            mBO.SetFieldValueAsString('ResidenceAddress_ID.City', mFirmCity);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1', mFirmTel);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber2', mFirmTel2);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Email', mFirmEmail);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Postcode', mFirmPSC);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode', mFirmCountry);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Country', mFirmCountryNyme);
            mBO.SetFieldValueAsString('VATCountry_ID', mVATCountry_ID);
            mBO.SetFieldValueAsString('WWWAddress',mFirmWWW);
            mBO.SetFieldValueAsString('Note', mFirmNote);
            mFirmEIDS:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ExternalIDs'));
            mFirmEIDBO:=mFirmEIDS.AddNewObject;
            mFirmEIDBO.Prefill;
            mFirmEIDBO.SetFieldValueAsString('ExternalID', NormalizeFlexiID(mFlexiID));
            if not(mFirmPostovniShodna) then begin
              mFirmOffices:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('FirmOffices'));
              mFirmOfficeBO:=mFirmOffices.AddNewObject;
              mFirmOfficeBO.Prefill;
              mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress',False);
              if not(NxIsBlank(mFirmPostName)) then
               mFirmOfficeBO.SetFieldValueAsString('Name',mFirmPostName) else
               mFirmOfficeBO.SetFieldValueAsString('Name','Provozovna 2');
              mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',mFirmPostStreet);
              mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',mFirmPostCity);
              mFirmOfficeBO.SetFieldValueAsString('Address_ID.Postcode',mFirmPostCode);
            end;
            mBO.save;
            end else begin
             mbo.load(mFirm_ID,nil);
             mOldICO := Trim(mBO.GetFieldValueAsString('OrgIdentNumber'));
             if (mOldICO <> '') and (Trim(mFirmICO) <> '') and (mOldICO <> Trim(mFirmICO)) then begin
               mErr := mErr + NxCrLf + mFirmCode + ' (' + mFlexiID + '): IČO ' + mOldICO + ' / ' + mFirmICO;
               WaitWin.StepIt;
               Continue;
             end;
             mBO.SetFieldValueAsString('OrgIdentNumber', mFirmICO);
             mBO.SetFieldValueAsString('VATIdentNumber', mFirmDIC);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.Street', AnsiLeftStr(mFirmStreet,60));
             mBO.SetFieldValueAsString('ResidenceAddress_ID.City', mFirmCity);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1', mFirmTel);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber2', mFirmTel2);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.Email', mFirmEmail);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.Postcode', mFirmPSC);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode', mFirmCountry);
             mBO.SetFieldValueAsString('ResidenceAddress_ID.Country', mFirmCountryNyme);
             mBO.SetFieldValueAsString('VATCountry_ID', mVATCountry_ID);
             mBO.SetFieldValueAsString('WWWAddress',mFirmWWW);
             mBO.SetFieldValueAsString('Note', mFirmNote);
             mbo.save;
            end;
            AttachNodes := currNode.selectNodes('prilohy/priloha');
            for j := 0 to AttachNodes.Length - 1 do begin
                AttachNode := AttachNodes.Item(j);
                mAttachName := '';
                mAttachID := '';
                mBase64 := '';
                mAttachID := Trim(XmlText(AttachNode, 'id'));
                try mAttachName := AttachNode.selectSingleNode('nazSoub').text; except end;
                try mBase64 := AttachNode.selectSingleNode('content').text; except end;
                mDocument_ID := FindFlexiID(mOS, 'DocumentEIDS', mAttachID);
                mDocBO:=mOS.CreateObject(Class_Document);
                try
                 if NxIsEmptyOID(mDocument_ID) then begin
                  mDocBO.new;
                  mDocBO.Prefill;
                  mDocBO.SetFieldValueAsString('DocQueue_ID','E200000101');
                  mDocBo.SetFieldValueAsString('Category_ID','5000000000');
                  mdocBo.SetFieldValueAsString('Firm_ID',mBO.OID);
                  mDocEIDS:=mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('ExternalIDs'));
                  mDocEIDBO:=mDocEIDS.AddNewObject;
                  mDocEIDBO.Prefill;
                  mDocEIDBO.SetFieldValueAsString('ExternalID', NormalizeFlexiID(mAttachID));
                  mDocContents:= mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Contents'));
                  mDocContent:= mDocContents.AddNewObject;
                  mDocContent.SetFieldValueAsString('FileName',mAttachName);
                  mDocContent.SetFieldValueAsBytes('DataAsBytes', DecodeBase64(mBase64));
                  mDocContent.SetFieldValueAsBoolean('ExternalFile',False);
                  mDocBO.SetFieldValueAsString('Description',AnsiLeftStr(mDocContent.GetFieldValueAsString('FileName'),40));
                  mDocBO.save;
                  mRelBO:=mOS.CreateObject(Class_Relation);
                  mRelBO.New;
                  mrelbo.Prefill;
                  mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                  mrelbo.SetFieldValueAsString('RightSide_ID',mDocBO.OID);
                  mrelbo.SetFieldValueAsInteger('Rel_Def', 650);
                  mrelbo.save;
                  mrelbo.free;
                 end else begin
                   mRelation_ID:=mOS.SQLSelectFirstAsString('Select id from relations where rel_def=650 and leftside_id='+
                                                             QuotedStr(mBO.OID)+' and rightside_id='+QuotedStr(mDocument_ID),'');
                   if NxIsEmptyOID(mRelation_ID) then begin
                      mRelBO:=mOS.CreateObject(Class_Relation);
                      mRelBO.New;
                      mrelbo.Prefill;
                      mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                      mrelbo.SetFieldValueAsString('RightSide_ID',mDocument_ID);
                      mrelbo.SetFieldValueAsInteger('Rel_Def', 650);
                      mrelbo.save;
                      mrelbo.free;
                   end;
                 end;
                finally
                  mDocBO.Free;
                end;
              end;





          WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mCount));
          WaitWin.StepIt;
         end;
         WaitWin.Stop;
         if mErr <> '' then
           NxShowSimpleMessage('Vynechané firmy s rozdílným IČO (ABRA / XML):' + mErr, mSite);
        finally
         mBO.free;
        end;
      end;
    end;
  finally

  end;
end;



begin
end.