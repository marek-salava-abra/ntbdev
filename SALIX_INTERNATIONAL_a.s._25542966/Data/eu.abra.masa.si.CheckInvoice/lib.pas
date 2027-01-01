procedure CheckII (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mPrintList:TStringList;
 i,j:integer;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mStorePrice, mMargin:Extended;
 mfilename,mSubject, mBody:string;
begin
  mList:=TStringList.create;
  OS.sqlSelect('Select distinct(A.ID) from IssuedInvoices A left join IssuedInvoices2 ii2 on a.id=ii2.parent_id left join storecards sc on sc.id=ii2.storecard_id '+
               ' where a.createdat$date>'+IntToStr(trunc(date-1))+' and sc.usualgrossprofit>0', mList);
  if mList.Count>0 then begin
    mPrintList:=TStringList.Create;
    for i:=0 to mList.count-1 do begin
      mBO:=OS.CreateObject(Class_IssuedInvoice);
      mBO.Load(mlist.Strings[i],nil);
      mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
      for j:=0 to mrows.Count-1 do begin
        mRowBO:=mRows.BusinessObject[j];
        if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
          mStorePrice:=os.SQLSelectFirstAsExtended('Select localtamount from storedocuments2 where id='+Quotedstr(mRowBO.GetFieldValueAsString('ProvideRow_ID')),0);
          if mStorePrice>0 then begin
          mMargin:=0;
           if mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT')>0 then
             mMargin:=100*((mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT')-mStorePrice)/mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT'));
          if mMargin<mRowBO.GetFieldValueAsFloat('StoreCard_ID.UsualGrossProfit') then mPrintList.Add(mBO.OID);
          end;
        end;
      end;
      mbo.free;
    end;
  end;
  if mPrintList.count>0 then begin
      mfilename:='report_faktur';
      mSubject:='Faktury pod obvyklou marži';
      mBody:='V příloze faktury za včerešek pod obvyklou marži';
      CFxReportManager.PrintByIDs(NxCreateContext(OS), mPrintList, GetDynSource(OS,'3ID0000101'), '3ID0000101', rtoFile, pekPDF, NxGetTempDir, mFileName + '.pdf');
      SendInternalMail(OS, 'lstojar@salixtesneni.cz','','',
                         mSubject,mBody,
                         NxGetTempDir+'\'+ mFileName + '.pdf','9I10000101',
                         '2000000101',
                         '');
      DeleteFile(NxGetTempDir+'\'+ mFileName + '.pdf');
  end;
  Success := True;
  LogInfoStr := '';
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusTransaction_ID:String);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusTransaction_ID',ABusTransaction_ID);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;




     mMailBO.Save;
     mMailBO.free;

  end;
end;


begin
end.