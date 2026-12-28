{
Vyvolává se při předvyplňování hodnot daného objektu.
}
{
Vyvolává se po fyzickém vymazání vlastního objektu z databáze.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i:Integer;
begin
  mList:=TStringList.create;
  self.ObjectSpace.SQLSelect('Select id from issuedinvoices where X_TransportationList_ID='+QuotedStr(Self.OID),mList);
  if mList.count>0 then begin
    for i:=0 to mList.count-1 do begin
       mBO:=self.ObjectSpace.CreateObject(Class_IssuedInvoice);
       mBO.load(mList.strings[i],nil);
       mBO.SetFieldValueAsString('X_TransportationList_ID','');
       mBO.save;
       mBO.free;
    end;
  end;
end;



{
Vyvolává se před fyzickým vymazáním vlastního objektu z databáze.
}
procedure BeforeDelete_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i:Integer;
begin
  mList:=TStringList.create;
  self.ObjectSpace.SQLSelect('Select id from issuedinvoices where X_TransportationList_ID='+QuotedStr(Self.OID),mList);
  if mList.count>0 then begin
    for i:=0 to mList.count-1 do begin
       mBO:=self.ObjectSpace.CreateObject(Class_IssuedInvoice);
       mBO.load(mList.strings[i],nil);
       mBO.SetFieldValueAsString('X_TransportationList_ID','');
       mBO.save;
       mBO.free;
    end;
  end;
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
var
 mCodeStr, mYear:string;
 mCode:Integer;
begin
  mYear:=IntToStr(NxExtractYear(Date));
  mCodeStr:=self.ObjectSpace.SQLSelectFirstAsString('Select max(code) from defrolldata where clsid=''3UXZAXXTFSVOBBIO0TSWNFYNIO'' and code like '+Quotedstr(mYear+'____'),'');
  if NxIBStrToFloat(mCodeStr)=0 then mCodeStr:=mYear+'0001' else mCodeStr:=IntToStr(StrToInt(mCodeStr)+1);
  self.SetFieldValueAsString('Code',mCodeStr);
end;



begin
end.