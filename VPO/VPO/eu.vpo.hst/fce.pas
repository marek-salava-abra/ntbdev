procedure ImportTranslator(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2:String;
 mTranslator_ID:String;
 mBO:TNxCustomBusinessObject;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetTranslator_ID( AOS, mCode);
 if NxIsEmptyOID(mTranslator_ID) then begin
   mBO:=aos.CreateObject('2L3ONTEAZAK4H01ESWOJTL13VS');
   mbo.New;
   mbo.SetFieldValueAsString('Code',mCode);
   mbo.SetFieldValueAsString('Name',mCode2);
   mbo.save;
   mbo.free;
  end;


 end;

end;



function GetTranslator_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT D.ID FROM defrolldata D WHERE d.code like ''%s'' and d.clsid=''2L3ONTEAZAK4H01ESWOJTL13VS'' and d.Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;



begin
end.