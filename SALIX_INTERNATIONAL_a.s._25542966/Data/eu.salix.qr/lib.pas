
{ExtNum}

function ExtNum(AReportHelper:TNxQRScriptHelper;Order_ID:String):String;
Var
 mBO:TNxCustomBusinessObject;
begin
   Result:='';
   if not(NxIsEmptyOID(Order_ID)) then begin
    mBO:=AReportHelper.ObjectSpace.CreateObject(Class_ReceivedOrder);
    mbo.Load(Order_ID,nil);
    Result:=mbo.GetFieldValueAsString('ExternalNumber');
    mbo.free;


   end;
end;

function GetOrderName(AReportHelper:TNxQRScriptHelper;VYP_ID:String):String;
Var
 mBO:TNxCustomBusinessObject;
 mOrder_ID:string;
 mList:TStringList;
begin
   Result:='';
   Result:=AReportHelper.ObjectSpace.SQLSelectFirstAsString(Format('Select dq.code||'+QuotedStr('-')+'||ro.ordnumber||'+Quotedstr('/')+'||p.code'+
                                              ' from receivedorders ro left join periods p on p.id=ro.period_id '+
                                              ' join docqueues dq on dq.id=ro.docqueue_id '+
                                              ' join relations r on r.LeftSide_ID=ro.id '+
                                              ' join plmproducerequests pq on pq.id=r.rightside_id '+
                                              ' where R.Rel_def=1620 and pq.joborder_id=''%s'' ',[VYP_ID]),'');
   //mList:=TStringList.Create;
   {AReportHelper.ObjectSpace.SQLSelect(Format('Select r.LeftSide_ID from plmproducerequests pq join relations R on pq.id=r.rightside_id where R.Rel_def=1620 and pq.joborder_id=''%s'' ',[VYP_ID]),mList);
   if mList.count>0 then begin
     mOrder_ID:=mlist.Strings[0];
     if not(NxIsEmptyOID(mOrder_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_ReceivedOrder);
      mbo.Load(mOrder_ID,nil);
      Result:=mbo.DisplayName;
      mbo.free;


     end;
   end;  }
end;

function PrintPLM(AReportHelper:TNxQRScriptHelper;mVYP_ID:String):String;
var
 mPrintList, mExceptList:tstringlist;
 i:Integer;
 mPrinterName:string;
begin
    try
     mPrintList:=tstringlist.Create;
     mPrintList.Add(mVYP_ID);
     mPrintList.savetofile('c:\AbraGen\test.txt');
     for i:=0 to Printer.Printers.Count-1 do begin
       if NxSearch(Printer.Printers.Strings[i],'Brother_QL',[srall],0)>0 then mPrinterName:= Printer.Printers.Strings[i];
     //NxShowSimpleMessage(Printer.Printers.Strings[i],mSite);
      end;
     //for n:=1 to trunc(mQuantity) do begin
        CFxReportManager.PrintByIDs(NxCreateContext(AReportHelper.ObjectSpace), mPrintList, GetDynSource(AReportHelper.ObjectSpace,'KID0000101'), 'KID0000101', rtoPrint, pekPDF, mPrinterName, '',1);
     //end;
     mPrintList.Free;
    except
     mExceptList:=tstringlist.Create;
     mExceptList.add(ExceptionMessage);
     mExceptList.SaveToFile('c:\AbraGen\except.txt');
    end;
end;

function POST_PrintPLM(Acontext: TNxContext; Ainput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mPrintList, mExceptList:tstringlist;
  i:Integer;
  mPrinterName:string;
  mVYP_ID: String;
  mOS: TNxCustomObjectSpace;
begin
  Result:=TJSONSuperObject.CreateByDataType(jtObject);
  mOS:=Acontext.GetObjectSpace;
  mVYP_ID:=Ainput.S['paramID'];
  try
    mPrintList:=tstringlist.Create;
    mPrintList.Add(mVYP_ID);
    mPrintList.savetofile('c:\AbraGen\test.txt');
    for i:=0 to Printer.Printers.Count-1 do begin
      if NxSearch(Printer.Printers.Strings[i],'Brother_QL',[srall],0)>0 then mPrinterName:= Printer.Printers.Strings[i];
     //NxShowSimpleMessage(Printer.Printers.Strings[i],mSite);
      end;
     //for n:=1 to trunc(mQuantity) do begin
      CFxReportManager.PrintByIDs(NxCreateContext(mOS), mPrintList, GetDynSource(mOS,'KID0000101'), 'KID0000101', rtoPrint, pekPDF, mPrinterName, '',1);
     //end;
      mPrintList.Free;
      Result.S['message']:= 'Vytištěno';
  except
    mExceptList:=tstringlist.Create;
    mExceptList.add(ExceptionMessage);
    mExceptList.SaveToFile('c:\AbraGen\except.txt');
    Result.S['message']:= 'Chyba tisku';
  end;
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

begin
end.