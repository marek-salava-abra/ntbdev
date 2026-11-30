uses 'eu.abra.tour.APIWebServices.Lib';



function ControlLicWebModules(aOS : TNxCustomObjectSpace; aErrorXML : TNxScriptingXMLWrapper) :boolean;
var mStrCount : String;
    mCount : integer;
begin

   mStrCount := GetFirstSQLResult(cSQLLicWebmodulesCount, aOS,'0');
   if mStrCount = '' then mStrCount := '0';
   mCount := NxStrToInt(mStrCount);
   result := (GetLicence(cLicWebModul,cLicWebModules )  >= mCount);
   result := true;
   if not result then ErrorPost(aErrorXML, 20, cErrorLicWebModules,'eu.abra.tour.APIWebServices.Licence.ControlLicWebModules');
end;



begin
end.