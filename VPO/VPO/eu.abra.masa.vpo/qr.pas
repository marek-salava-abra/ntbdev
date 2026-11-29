
{GetList}

function GetPlace(AReportHelper:TNxQRScriptHelper;ID:String):String;
var
 mBO:TNxCustomBusinessObject;
 mMessage:string;
begin
  Result:='';
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
  mBO.Load(ID,nil);
  if not(mbo.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.Street')=mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street')) then
   mMessage:= mbo.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.Street')+', '+mbo.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.City')+', '+mbo.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.PostCode') else
   mMessage:= mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street')+', '+mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.City')+', '+mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PostCode');
  mBo.free;
  result:=mMessage;
end;

function GetPlace2(AReportHelper:TNxQRScriptHelper;ID:String):String;
var
 mBO:TNxCustomBusinessObject;
 mMessage:string;
begin
  Result:='Místem plnění je sídlo prodávajícího – Boskovická 250, 798 48 Protivanov, nedohodnou-li se strany jinak.';
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
  mBO.Load(ID,nil);
   mMessage:= mbo.GetFieldValueAsString('U_misto_plneni');
  mBo.free;
  result:=mMessage;
end;

function GetList(AReportHelper:TNxQRScriptHelper;ID:String):String;
var
 mBO, mTempBO:TNxCustomBusinessObject;
 mList, mResultList:TStringList;
 i:integer;
 mMessage:string;
 mAmount:Extended;
begin
  Result:='';
  mList:=TStringList.Create;
  mResultList:=TStringList.Create;
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
  mBO.Load(ID,nil);
  mMessage:='Prázdný seznam';
  if not(NxIsBlank(mbo.GetFieldValueAsString('X_Cislo_smlouvy'))) then begin
    AReportHelper.ObjectSpace.SQLSelect('Select id from busorders where X_Cislo_smlouvy='+QuotedStr(mbo.GetFieldValueAsString('X_Cislo_smlouvy'))+' order by code',mList);
    if mlist.count>0 then
     mMessage:='';
     for i:=0 to mList.count-1 do begin
      mTempBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
      mTempBO.Load(mlist.Strings[i],nil);
      mAmount:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select sum(r2.tamountwithoutvat) from receivedOrders r left join receivedorders2 r2 on r.id=r2.parent_id where r.docqueue_id='+
                                                                   QuotedStr('B200000101')+' and r2.busorder_id='+QuotedStr(mTempBO.OID));
      if i<(mlist.Count-1) then
       mMessage:=mMessage+('plnění číslo '+mTempBO.GetFieldValueAsString('Code')+', v ceně '+FormatFloat('0.00,',mAmount)+' Kč, předá zhotovitel do '+inttostr(mTempBO.GetFieldValueAsInteger('X_Termin_dodani'))+' týdnů'+#13{+#13#10})
      else
       mMessage:=mMessage+('plnění číslo '+mTempBO.GetFieldValueAsString('Code')+', v ceně '+FormatFloat('0.00,',mAmount)+' Kč, předá zhotovitel do '+inttostr(mTempBO.GetFieldValueAsInteger('X_Termin_dodani'))+' týdnů'{+#13#10});
     end;
   end else begin
     mAmount:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select sum(r2.tamountwithoutvat) from receivedOrders r left join receivedorders2 r2 on r.id=r2.parent_id where r.docqueue_id='+
                                                                   QuotedStr('B200000101')+' and r2.busorder_id='+QuotedStr(mBO.OID));
     if i<(mlist.Count-1) then
      mMessage:=mMessage+('plnění číslo '+mBO.GetFieldValueAsString('Code')+', v ceně '+FormatFloat('0.00,',mAmount)+' Kč, předá zhotovitel do '+inttostr(mbo.GetFieldValueAsInteger('X_Termin_dodani'))+' týdnů'+#13{+#13#10})
     else
      mMessage:=mMessage+('plnění číslo '+mBO.GetFieldValueAsString('Code')+', v ceně '+FormatFloat('0.00,',mAmount)+' Kč, předá zhotovitel do '+inttostr(mbo.GetFieldValueAsInteger('X_Termin_dodani'))+' týdnů'{+#13#10});
   end;
   Result:=mMessage;
  mbo.Free;
end;

function GetSum(AReportHelper:TNxQRScriptHelper;ID:String):String;
var
 mBO, mTempBO:TNxCustomBusinessObject;
 mList, mResultList:TStringList;
 i:integer;
 mMessage:string;
 mAmount, mTotalAmount:Extended;
begin
  Result:='';
  mList:=TStringList.Create;
  mResultList:=TStringList.Create;
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
  mBO.Load(ID,nil);
  mTotalAmount:=0;
  if not(NxIsBlank(mbo.GetFieldValueAsString('X_Cislo_smlouvy'))) then begin
    AReportHelper.ObjectSpace.SQLSelect('Select id from busorders where X_Cislo_smlouvy='+QuotedStr(mbo.GetFieldValueAsString('X_Cislo_smlouvy'))+' order by code',mList);
    if mlist.count>0 then
     for i:=0 to mList.count-1 do begin
      mTempBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
      mTempBO.Load(mlist.Strings[i],nil);
      mAmount:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select sum(r2.tamountwithoutvat) from receivedOrders r left join receivedorders2 r2 on r.id=r2.parent_id where r.docqueue_id='+
                                                                   QuotedStr('B200000101')+' and r2.busorder_id='+QuotedStr(mTempBO.OID));
      mTotalAmount:=mTotalAmount+mAmount;
     end;
   end else begin
     mTotalAmount:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select sum(r2.tamountwithoutvat) from receivedOrders r left join receivedorders2 r2 on r.id=r2.parent_id where r.docqueue_id='+
                                                                   QuotedStr('B200000101')+' and r2.busorder_id='+QuotedStr(mBO.OID));
    end;
   Result:=FormatFloat('0.00,',mTotalAmount)+' Kč';
  mbo.Free;
end;

function GetStavba(AReportHelper:TNxQRScriptHelper;ID:String):String;
var
 mVAT:Extended;
begin
  Result:='nelze';
  mVAT:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('select max(ro2.vatrate) from receivedorders ro left join receivedorders2 ro2 on ro.id=ro2.parent_id '+
                                                           'where ro2.busorder_id='+Quotedstr(ID)+' and ro.docqueue_id='+QuotedStr('B200000101'),0);
  if mVAT=12 then Result:='lze';
end;

function GetSumZL(AReportHelper:TNxQRScriptHelper;ID:String):String;
var
 mBO, mTempBO:TNxCustomBusinessObject;
 mList, mResultList:TStringList;
 i:integer;
 mMessage:string;
 mAmount, mTotalAmount:Extended;
begin
  Result:='';
  mList:=TStringList.Create;
  mResultList:=TStringList.Create;
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
  mBO.Load(ID,nil);
  mTotalAmount:=0;
  if not(NxIsBlank(mbo.GetFieldValueAsString('X_Cislo_smlouvy'))) then begin
    AReportHelper.ObjectSpace.SQLSelect('Select id from busorders where X_Cislo_smlouvy='+QuotedStr(mbo.GetFieldValueAsString('X_Cislo_smlouvy'))+' order by code',mList);
    if mlist.count>0 then
     for i:=0 to mList.count-1 do begin
      mTempBO:=AReportHelper.ObjectSpace.CreateObject(Class_BusOrder);
      mTempBO.Load(mlist.Strings[i],nil);
      mAmount:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select sum(localtamount) from issueddinvoices2 where rowtype=4 and busorder_id='+QuotedStr(mTempBO.OID));
      mTotalAmount:=mTotalAmount+mAmount;
     end;
   end else begin
     mTotalAmount:=AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select sum(localtamount) from issueddinvoices2 where rowtype=4 and busorder_id='+QuotedStr(mBO.OID));
    end;
   Result:=FormatFloat('0.00,',mTotalAmount)+' Kč';
  mbo.Free;
end;

begin
end.