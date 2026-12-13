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
  mAction.OnExecute := @ImportXMLBusOrder;
end;

procedure ImportXMLBusOrder(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS:TNxCustomObjectSpace;
  mXML, currNode, EntryNode, tmpNode: Variant;
  AttachNodes, AttachNode: Variant;
  mAttachName, mBase64, mAttachID: string;
  mOpenDlg: TOpenDialog;
  mCount, i, j: integer;
  mBusOrderCode, mBusOrderName, mFirmCode, mDivisionCode, mDateString, mDateZahajString,mDateKonecString:string;
  mFlexiID, mFirm_ID, mDivision_ID, mBusOrder_ID, mDocument_ID, mRelation_ID, mBusOrderType_ID, mBusOrderState_ID:string;
  mBO, mDocBO, mRelBO, mDocContent, mBusOrderEIDBO, mDocEIDBO :TNxCustomBusinessObject;
  mBusOrderTypeName, mBusOrderTypeCode, mBusOrderStateCode, mBusOrderStateName: string;
  mDocContents, mBusOrderEIDS, mDocEIDS:TNxCustomBusinessMonikerCollection;
  mFileStream:TMemoryStream;
  mDocDate, mDatZahaj, mDateKonec:Extended;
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
        EntryNode := mXML.documentElement.selectNodes('zakazka');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        mBO:=mOS.CreateObject(Class_BusOrder);
        try
        WaitWin.StartProgress('Čekejte, prosím ...', '', mCount);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mFlexiID:='';
          mBusOrderCode:='';
          mBusOrderName:='';
          mFirmCode:='';
          mDivisionCode:='';
          mBusOrderStateCode:='';
          mDateString:='';
          mDateZahajString:='';
          mDateKonecString:='';
          mDocDate:=0;
          mDatZahaj:=0;
          mDateKonec:=0;
          try
            mFirmCode := currNode.selectSingleNode('firma').text;
            if Pos(':', mFirmCode) > 0 then
              mFirmCode := Copy(mFirmCode, Pos(':', mFirmCode) + 1, Length(mFirmCode));
          except
            mFirmCode := '';
          end;
          try
            mDivisionCode := currNode.selectSingleNode('stredisko').text;
            if Pos(':', mDivisionCode) > 0 then
              mDivisionCode := Copy(mDivisionCode, Pos(':', mDivisionCode) + 1, Length(mDivisionCode));
          except
            mDivisionCode := '';
          end;
          try
            mBusOrderStateCode := currNode.selectSingleNode('stavZakazky').text;
            if Pos(':', mBusOrderStateCode) > 0 then
              mBusOrderStateCode := Copy(mBusOrderStateCode, Pos(':', mBusOrderStateCode) + 1, Length(mBusOrderStateCode));
          except
            mBusOrderStateCode := '';
          end;
          try
            mBusOrderStateName := currNode.selectSingleNode('stavZakazky').getAttribute('showAs');
            if Pos(':', mBusOrderStateName) > 0 then
              mBusOrderStateName := Copy(mBusOrderStateName, Pos(':', mBusOrderStateName) + 1, Length(mBusOrderStateName));
          except
            mBusOrderStateName := '';
          end;
          try
            mBusOrderTypeCode := currNode.selectSingleNode('typZakazky').text;
            if Pos(':', mBusOrderTypeCode) > 0 then
              mBusOrderTypeCode := Copy(mBusOrderTypeCode, Pos(':', mBusOrderTypeCode) + 1, Length(mBusOrderTypeCode));
          except
            mBusOrderTypeCode := '';
          end;
          try
            mBusOrderTypeName := currNode.selectSingleNode('typZakazky').getAttribute('showAs');
            if Pos(':', mBusOrderTypeName) > 0 then
              mBusOrderTypeName := Copy(mBusOrderTypeName, Pos(':', mBusOrderTypeName) + 1, Length(mBusOrderTypeName));
          except
            mBusOrderTypeName := '';
          end;
          mBusOrderState_ID:=GetBusOrderState(mOS, mBusOrderStateCode, mBusOrderStateName);
          mBusOrderType_ID:=GetBusOrderType(mOS, mBusOrderTypeCode, mBusOrderTypeName);
          try mFlexiID := currNode.selectSingleNode('id').text; except end;
          try mDateString := currNode.selectSingleNode('lastUpdate').text; except end;
          try mDateZahajString := currNode.selectSingleNode('datZahaj').text; except end;
          try mDateKonecString := currNode.selectSingleNode('datKonec').text; except end;
          try mBusOrderCode := currNode.selectSingleNode('kod').text; except end;
          try mBusOrderName := currNode.selectSingleNode('nazev').text; except end;
          mBusOrder_ID:=mOS.SQLSelectFirstAsString('Select BO.id from BusOrders BO join BusOrdereids BOids on BO.id=BOids.parent_id where bo.hidden=''N'' and BOids.ExternalID='+QuotedStr(mFlexiID),'');
          mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and code='+QuotedStr(mFirmCode),'');
          case mDivisionCode of
           'C': mDivision_ID:='1000000101';
           'E': mDivision_ID:='2000000101';
           'PŘEPRODEJ': mDivision_ID:='3000000101';
           'VÝROBA OVA': mDivision_ID:='4000000101';
           'VÝROBA SVIT': mDivision_ID:='5000000101';
          end;
          if not(NxIsBlank(mDateString)) then mDocDate:=ParseIsoDate(mDateString);
          if not(NxIsBlank(mDateZahajString)) then mDatZahaj:=ParseIsoDate(mDateZahajString);
          if not(NxIsBlank(mDateKonecString)) then mDateKonec:=ParseIsoDate(mDateKonecString);
           if NxIsEmptyOID(mBusOrder_ID) then begin
            mBO.New;
            mBO.Prefill;
            mBO.SetFieldValueAsString('Code', mBusOrderCode);
            if Length(mBusOrderName)>100 then begin
             mBO.SetFieldValueAsString('Name', AnsiLeftStr(mBusOrderName,100));
             mBO.SetFieldValueAsString('Note', mBusOrderName);
            end else
             mBO.SetFieldValueAsString('Name', mBusOrderName);
            mBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
            mBO.SetFieldValueAsString('Division_ID', mDivision_ID);
            mBO.SetFieldValueAsString('X_BusOrderState_ID', mBusOrderState_ID);
            mBO.SetFieldValueAsString('X_BusOrderType_ID', mBusOrderType_ID);
            if mDatZahaj>0 then mBO.SetFieldValueAsDateTime('Date$Date',mDatZahaj)
             else mBO.SetFieldValueAsDateTime('Date$Date',mDocDate);
            if (mDateKonec<mDocDate) and (mDateKonec>0) then mBO.SetFieldValueAsDateTime('Date$Date',mDateKonec);
            if mDateKonec>0 then mBO.SetFieldValueAsDateTime('PlannedEndDate$Date', mDateKonec);
            mBusOrderEIDS:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ExternalIDs'));
            mBusOrderEIDBO:=mBusOrderEIDS.AddNewObject;
            mBusOrderEIDBO.Prefill;
            mBusOrderEIDBO.SetFieldValueAsString('ExternalID', mFlexiID);
            mBO.Save;
           end else begin
            mBO.Load(mBusOrder_ID,nil);
            mBO.SetFieldValueAsString('X_BusOrderState_ID', mBusOrderState_ID);
            mBO.SetFieldValueAsString('X_BusOrderType_ID', mBusOrderType_ID);
            if mDatZahaj>0 then mBO.SetFieldValueAsDateTime('Date$Date',mDatZahaj)
             else mBO.SetFieldValueAsDateTime('Date$Date',mDocDate);
            if (mDateKonec<mDocDate) and (mDateKonec>0) then mBO.SetFieldValueAsDateTime('Date$Date',mDateKonec);
            if mDateKonec>0 then mBO.SetFieldValueAsDateTime('PlannedEndDate$Date', mDateKonec);
            mBO.Save;
           end;
            AttachNodes := currNode.selectNodes('prilohy/priloha');
            for j := 0 to AttachNodes.Length - 1 do begin
                AttachNode := AttachNodes.Item(j);
                mAttachName := '';
                mAttachID := '';
                mBase64 := '';
                try mAttachID := AttachNode.selectSingleNode('id').text; except end;
                try mAttachName := AttachNode.selectSingleNode('nazSoub').text; except end;
                try mBase64 := AttachNode.selectSingleNode('content').text; except end;
                mDocBO:=mOS.CreateObject(Class_Document);
                mDocument_ID:=mOS.SQLSelectFirstAsString('Select d.id from documents d join DOCUMENTEIDS dids on d.id=dids.parent_id where dids.ExternalID='+QuotedStr(mAttachID),'');
                try
                 if NxIsEmptyOID(mDocument_ID) then begin
                  mDocBO.new;
                  mDocBO.Prefill;
                  mDocBO.SetFieldValueAsString('DocQueue_ID','E200000101');
                  mDocBo.SetFieldValueAsString('Category_ID','5000000000');
                  if NxIsEmptyOID(mBO.GetFieldValueAsString('Firm_ID')) then mDocBO.SetFieldValueAsString('Firm_ID','AAA1000000') else
                    mdocBo.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                  mdocBo.SetFieldValueAsString('Division_ID',mBO.GetFieldValueAsString('Division_ID'));
                  mdocBo.SetFieldValueAsString('BusOrder_ID',mBO.OID);
                  mDocEIDS:=mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('ExternalIDs'));
                  mDocEIDBO:=mDocEIDS.AddNewObject;
                  mDocEIDBO.Prefill;
                  mDocEIDBO.SetFieldValueAsString('ExternalID', mAttachID);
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
                  mrelbo.SetFieldValueAsInteger('Rel_Def', 679);
                  mrelbo.save;
                  mrelbo.free;
                 end else begin
                   mRelation_ID:=mOS.SQLSelectFirstAsString('Select id from relations where rel_def=679 and leftside_id='+
                                                             QuotedStr(mBO.OID)+' and rightside_id='+QuotedStr(mDocument_ID),'');
                   if NxIsEmptyOID(mRelation_ID) then begin
                      mRelBO:=mOS.CreateObject(Class_Relation);
                      mRelBO.New;
                      mrelbo.Prefill;
                      mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                      mrelbo.SetFieldValueAsString('RightSide_ID',mDocBO.OID);
                      mrelbo.SetFieldValueAsInteger('Rel_Def', 679);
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
       finally
           mBO.Free
       end;
      end;
    end;
  finally

  end;
end;

begin
end.