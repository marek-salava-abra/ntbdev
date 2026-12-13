function ParseISODate(const ADateStr: string): TDateTime;
var
  y, m, d: Word;
begin
  y := StrToInt(Copy(ADateStr, 1, 4));
  m := StrToInt(Copy(ADateStr, 6, 2));
  d := StrToInt(Copy(ADateStr, 9, 2));
  Result := EncodeDate(y, m, d);
end;

function StripOnlyNumbers(s:string):string;
var
  i,j:Integer;
begin
  for i:=1 to Length(s) do begin
    if (s[i] in ['0','1','2','3','4','5','6','7','8','9']) then
    begin
     result:= result + s[i];
    end;
  end;
end;

function GetBusOrderState(var aOS:TNxCustomObjectSpace;var aCode, aName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mID:String;
begin
 Result:='';
 if not(NxIsBlank(aCode)) then begin
   mID:=aOS.SQLSelectFirstAsString('Select id from ET$BusOrderStates where code='+QuotedStr(aCode),'');
   if NxIsEmptyOID(mID) then begin
     mBO:=aos.CreateObject(Class_DefBO_BusOrderState);
     mBO.new;
     mBO.SetFieldValueAsString('Code', aCode);
     mBO.SetFieldValueAsString('Name', aName);
     mBo.Save;
     Result:=mBO.OID;
     mBO.free;
   end else begin
     Result:=mID;
   end;
 end;
end;

function GetBusOrderType(var aOS:TNxCustomObjectSpace;var aCode, aName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mID:String;
begin
 Result:='';
 if not(NxIsBlank(aCode)) then begin
   mID:=aOS.SQLSelectFirstAsString('Select id from ET$BusOrderTypes where code='+QuotedStr(aCode),'');
   if NxIsEmptyOID(mID) then begin
     mBO:=aos.CreateObject(Class_DefBO_BusOrderType);
     mBO.new;
     mBO.SetFieldValueAsString('Code', aCode);
     mBO.SetFieldValueAsString('Name', aName);
     mBo.Save;
     Result:=mBO.OID;
     mBO.free;
   end else begin
     Result:=mID;
   end;
 end;
end;

function GetOrCreateFirm(var AOS:TNxCustomObjectSpace;var aFirmaName, aFirmaICO, aFirmaDIC, aFirmaStreet, aFirmaCity, aFirmaPostcode, aFirmCountry, aFirmCountryName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mID:string;
 mMaxcode:string;
begin
 Result:='AAA1000000';
 mID:='';
 if not(NxIsBlank(aFirmaICO)) then mID:=aos.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and OrgIdentNumber='+QuotedStr(aFirmaICO),'');

 if NxIsEmptyOID(mID) and not(NxIsBlank(aFirmaName)) then
  mID:=aos.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and Name='+QuotedStr(aFirmaName),'');
 if NxIsEmptyOID(mID) then begin
    mMaxcode:=GetMaxCode(AOS);
    mBO:=AOS.CreateObject(Class_Firm);
    mBO.New;
    mBO.Prefill;
    mBO.SetFieldValueAsString('Code',mMaxcode);
    mBO.SetFieldValueAsString('Name', aFirmaName);
    mBO.SetFieldValueAsString('OrgIdentNumber', aFirmaICO);
    mBO.SetFieldValueAsString('VATIdentNumber', aFirmaDIC);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.Street', aFirmaStreet);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.City', aFirmaCity);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode', aFirmaPostCode);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.Country', aFirmCountryName);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode', aFirmCountry);
    mBO.Save;
    Result:=mbo.OID;
    mbo.free;
 end else begin
  Result:=mID;
 end;
end;

Function CheckOrCreatePayment(var aOS:TNxCustomObjectSpace;var mBO:TNxCustomBusinessObject; var mDatUhrady:string;var mjuhSum, mjuhSumMen:Extended; var mDivision_ID:string):boolean;
var
 mPayment_ID, mDocQueue_ID:string;
 mPaymentBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
 mDocQueue_ID:='C300000101';
 mPayment_ID:=aos.SQLSelectFirstAsString('Select id from OtherExpenses where pdocumenttype=''04'' and pdocument_id='+QuotedStr(mBO.OID)+'and docqueue_id='+QuotedStr(mDocQueue_ID),'');
 if NxIsEmptyOID(mPayment_ID) then begin
    mPaymentBO:=aOS.CreateObject(Class_OtherExpense);
    mPaymentBO.new;
    mPaymentBO.prefill;
    mPaymentBO.SetFieldValueAsString('DocQueue_ID', mDocQueue_ID);
    mPaymentBO.SetFieldValueAsString('Firm_ID', mBO.GetFieldValueAsString('Firm_ID'));
    mPaymentBO.SetFieldValueAsDateTime('DocDate$Date',ParseISODate(mDatUhrady));
    mPaymentBO.SetFieldValueAsString('Period_ID',GetPeriod(aos,AnsiLeftStr(mDatUhrady,4)));
    mPaymentBO.SetFieldValueAsBoolean('VATDocument',false);
    mPaymentBO.SetFieldValueAsString('PDocumentType','04');
    mPaymentBO.SetFieldValueAsString('PDocument_ID',mBO.OID);
    mPaymentBO.SetFieldValueAsString('Currency_ID', mbo.GetFieldValueAsString('Currency_ID'));
    mPaymentBO.SetFieldValueAsFloat('CurrRate', mBO.GetFieldValueAsFloat('CurrRate'));
    mPaymentBO.SetFieldValueAsFloat('RefCurrRate', mBO.GetFieldValueAsFloat('RefCurrRate'));
    mRows:=mPaymentBO.GetCollectionMonikerForFieldCode(mPaymentBO.GetFieldCode('Rows'));
     mRowBO:=mRows.AddNewObject;
     mRowBO.Prefill;
     mRowBO.SetFieldValueAsString('Text','Zaplacení '+mbo.DisplayName);
     if mbo.GetFieldValueAsString('Currency_ID')='0000CZK000' then
     mRowBO.SetFieldValueAsFloat('TAmount',mjuhSum) else
     mRowBO.SetFieldValueAsFloat('TAmount',mjuhSumMen);
     mRowBO.SetFieldValueAsString('Division_ID',mDivision_ID);
    mPaymentBO.save;
    mPaymentBO.free;
 end;
end;

Function GetPeriod(var aOS:TNxCustomObjectSpace;var aCode:string):string;
begin
  Result:=aOS.SQLSelectFirstAsString('Select id from periods where code='+QuotedStr(aCode),'');
end;

Function GetMaxCode(var AOS:TNxCustomObjectSpace):String;
var
 mCode:string;
begin
 mCode:=AOS.SQLSelectFirstAsString('Select max(code) from firms where hidden=''N'' and firm_id is null and CHAR_LENGTH(code) = 5 AND code SIMILAR TO ''[0-9]{5}'' ','');
 if NxIsNumeric(mCode) then begin
   mCode:= AnsiRightStr('00000'+IntToStr(StrToInt(mCode)+1),5);
   Result:=mcode;
 end;
end;

begin
end.