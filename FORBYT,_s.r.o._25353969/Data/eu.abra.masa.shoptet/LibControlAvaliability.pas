uses '.fce', '.const';

procedure SetClosed(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  os.SQLSelect('select id from receivedorders where pmstate_id=''7000000101'' and closed=''N'' ', mList);
  if mList.count>0 then begin
   for i:=0 to mlist.count-1 do begin
    Try
     mBO:=OS.CreateObject(Class_ReceivedOrder);
     mBO.Load(mList.strings[i],nil);
     mbo.SetFieldValueAsBoolean('Closed',True);
     mbo.save;
     mbo.free;
    except

    end;
   end;
  end;
  Success := True;
  LogInfoStr := 'Počet '+IntToStr(mlist.Count);
  mList.Free;
end;

procedure CheckOrderForBoD (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mNotOnStore:Boolean;
 mOrderBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mAvailableQuantity, mOrderedQuantity:Extended;
 mMessage:String;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
begin
  mList:=TStringList.Create;
  //natáhneme objednávky se stavem Přijatá (dobírkové, hotově na prodejně), Platba úspěšná (ostatní platby) a čeká na zboží
  OS.SQLSelect('Select ro.id from receivedorders ro where ro.confirmed=''A'' and ro.closed=''N'' and ro.docqueue_id='
                +Quotedstr(cDocQueue_ID)+' and ro.pmstate_id in ('+Quotedstr('2000000101')+','+Quotedstr('1020000101')+','+Quotedstr('1000000101')+') '+
                '  and (ro.x_deliverydate$date=0 or ro.x_deliverydate$date='+IntToStr(trunc(date))+')',mList);
  if mlist.count>0 then begin
   mMessage:='';
   for i:=0 to mlist.count-1 do begin
    mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
    mOrderBO.Load(mlist.Strings[i],nil);
    mNotOnStore:=False;
    mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
        for j:=0 to mrows.Count-1 do begin
          mRowBO:=mRows.BusinessObject[j];
          if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
           if not(mNotOnStore) then begin
            mAvailableQuantity:=GetAvailableQuantity(OS,mRowBO.GetFieldValueAsString('Store_ID'), mRowBO.GetFieldValueAsString('StoreCard_ID'));
            mOrderedQuantity:=GetOrderedQuantity(OS,mRowBO.GetFieldValueAsString('StoreCard_ID'), mRowBO.OID,mRowBO.GetFieldValueAsString('Store_ID'), mOrderBO.GetFieldValueAsDateTime('CreatedAt$DATE'));
            if (mAvailableQuantity-mOrderedQuantity-mRowBO.GetFieldValueAsFloat('Quantity'))<0 then mNotOnStore:=True;
            mMessage:=mMessage+#13#10+mRowBO.GetFieldValueAsString('StoreCard_ID.code')+'   dostupné '+FloatToStr(mAvailableQuantity)+'  objednané '+FloatToStr(mOrderedQuantity)+
                              '  výsledek '+FloatToStr(mAvailableQuantity-mOrderedQuantity-mRowBO.GetFieldValueAsFloat('Quantity'));
           end;
          end;
        end;
    if mNotOnStore then mOrderBO.SetFieldValueAsString('PMState_ID','1020000101') else begin
     mOrderBO.SetFieldValueAsString('PMState_ID','8000000101');
    // mOrderBO.SetFieldValueAsString('PMState_ID','8000000101'); dořešit osobní odběr
    end;
    mOrderBO.Save;
    mMessage:=mMessage+#13#10+mOrderBO.DisplayName+'   cílový stav: '+mOrderBO.GetFieldValueAsString('PMState_ID.Code')+' ('+mOrderBO.GetFieldValueAsString('PMState_ID')+')';
    if (mOrderBO.GetFieldValueAsString('PMState_ID')='8000000101') then begin
            try
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := cBODDocQueue_ID;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := mOrderBO.OID;
                      mImportMan:=NxCreateDocumentImportManager(OS,Class_ReceivedOrder,Class_BillOfDelivery);
                      mImportMan.AddInputDocument(mOrderBO.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', cBODDocQueue_ID);
                      mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mOrderBO.GetFieldValueAsString('Firm_ID'));
                      mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID',mOrderBO.GetFieldValueAsString('FirmOffice_ID'));
                      mImportMan.OutputDocument.SetFieldValueAsString('Description', mOrderBO.GetFieldValueAsString('ExternalNumber'));
                      mImportMan.OutputDocument.save;
                      mMessage:=mMessage+#13#10+'Vytvořen DL '+mImportMan.OutputDocument.DisplayName;
            Except
             mOrderBO.SetFieldValueAsString('PMState_ID','1020000101');
             mOrderBO.save;
             mMessage:=mMessage+#13#10+'Vrácení do kontrolního stavu';
            end;

    end;
  end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;



begin
end.