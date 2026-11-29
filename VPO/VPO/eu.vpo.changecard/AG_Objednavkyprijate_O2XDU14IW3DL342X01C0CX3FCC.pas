uses 'eu.vpo.xml.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '+ Kooperace plast';
  mAction.ShortCut := TextToShortCut('Ctrl+D'); //16450;
  mAction.Hint := 'Přegeneruje vybraný řádek OP na plastové výrobky nakupované';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ChangeDiscount;
    //mAction.OnUpdate := @ImportOnUpdate;

end;


Procedure ChangeDiscount(sender:Tcomponent);
var
 msite:TSiteForm;
 mGRows:TMultiGrid;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j:integer;
 mDiscount:Extended;
 mStoreCard_ID, mIncomeType_ID, mMOPRCode:String;
 mImportMan:TNxDocumentImportManager;
 mParam:TNxParameter;
 mInputParams : TNxParameters;
 mQuantity:Extended;
begin
     mInputParams := TNxParameters.Create;
     mMOPRCode:='MOPR1906070927';
     msite:=TComponent(sender).DynSite;
     mBO:=TDynSiteForm(msite).CurrentObject;
     mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
     if (TDynSiteForm(msite).Edit) then begin
       NxShowSimpleMessage('Jste ve stavu editace.',msite);
       exit;
     end;
     mList:=TStringList.create;
     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mGRows.FillListFromSelectedRows_1(mList,false);
     //GetStockType(msite,mStockType_ID);
       for i:=0 to mList.count-1 do begin
          if mList.count=0 then begin
            NxShowSimpleMessage('Není označen žádný řádek.',msite);
            exit;
          end;
          if  true then begin
           for j:=0 to mrows.count-1 do begin
            if mRows.BusinessObject[j].OID=mList.Strings[i] then begin
              if not((mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1N10000101') or (mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2N10000101') or (mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='3N10000101')) then NxShowSimpleMessage(mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Name')+'vybraná položka není skladového typu V100, V101 nebo V102)',msite);
              if AnsiRightStr(mrows.BusinessObject[j].GetFieldValueAsString('IncomeType_ID.Code'),2)='SM' then
              mIncomeType_ID:=GetIncomeType_ID(msite.baseobjectspace,mMOPRCode) else
              mIncomeType_ID:=GetIncomeType2_ID(msite.baseobjectspace,mMOPRCode);
              if ((mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1N10000101') or (mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2N10000101') or (mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='3N10000101')) then begin
              mQuantity:=mrows.BusinessObject[j].GetFieldValueAsFloat('Quantity');
              //DeleteRowOV(msite.baseobjectspace,mrows.businessobject[j].oid);
              mStoreCard_ID:=CreateStoreCard(msite.baseobjectspace,mMOPRCode, mRows.BusinessObject[j].GetFieldValueAsString('BusOrder_ID.Code'),mRows.BusinessObject[j].GetFieldValueAsString('VatRate_ID'));
              mrows.businessobject[j].SetFieldvalueasstring('StoreCard_ID',mStoreCard_ID);
              mrows.businessobject[j].SetFieldvalueasstring('IncomeType_ID',mIncomeType_ID);
              mrows.BusinessObject[j].SetFieldValueAsString('X_kod_MOPR',mMOPRCode);
              mrows.BusinessObject[j].SetFieldValueAsFloat('Quantity',mQuantity);
              end;
            end;
           end;
          end;
       end;
     mbo.save;
     if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
     if mlist.Count>0 then begin
      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
      mParam.AsString := '1Q60000101';
      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
      mParam.AsString := mList.Text;
      mImportMan := NxCreateDocumentImportManager(msite.BaseObjectSpace, Class_ReceivedOrder, Class_IssuedOrder);
      try
        mImportMan.AddInputDocument(mbo.OID);
        mImportMan.LoadParams(mInputParams);
        mImportMan.Execute;
        mImportMan.CheckOutputDocument;
        if Assigned(mImportMan.OutputDocument) then begin
          mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '1Q60000101'); // musi byt...
          mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', 'AAA1000000');
          mImportMan.OutputDocument.SetFieldValueAsString('Description','Výrobky nakupované VPO');
          mImportMan.OutputDocument.Save;
          mImportMan.OutputDocument.OID;
        end;
      finally
        mImportMan.Free;
      end;
      end;
end;

Procedure DeleteRowOV(var aOS:tnxcustomobjectspace; var OPROW_ID:string;);
var
 mBO:tnxcustombusinessobject;
 mHeaderList,mRowList:TStringList;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
 mHeaderList:=TstringList.Create;
 AOS.SqlSelect(format('Select TargetHeader_ID from receivedorderstoISSUEDORDERS where Source_ID=''%s'' ',[OPROW_ID]),mHeaderList);
 if mHeaderList.count>0 then begin
    mRowList:=tstringlist.Create;
    AOS.SqlSelect(format('Select Target_ID from receivedorderstoISSUEDORDERS where Source_ID=''%s'' ',[OPROW_ID]),mrowList);
    mBO:=aos.CreateObject(Class_IssuedOrder);
    mBO.Load(mHeaderList.strings[0],nil);
    mrows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
    for i:=0 to mrows.Count-1 do begin
      if mrows.BusinessObject[i].OID=mRowList.strings[0] then mrows.BusinessObject[i].Delete;
    end;
    mbo.Save;
    mbo.free;
 end;
 mHeaderList.free;
end;


function CreateStoreCard(var aOS:TNxCustomObjectSpace;var MOPRCode, mBusOrderCode, mVATRate_ID:string):String;
var
 aStoreCard_ID:string;
 MOPRSuffix, MOPRName, MOPRCategory:string;
 MOPRIndex:integer;
 mStoreCard:TNxCustomBusinessObject;
begin

                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,MOPRCode);
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,MOPRCode);
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,MOPRCode);
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,MOPRCode);
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrdercode+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrderCode+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrderCode);
                  mStoreCard.SetFieldValueAsString('VatRate_ID', mVatRate_ID);
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                Result:=AStoreCard_ID;




end;

function GetIncomeType_ID(AOS : TNxCustomObjectSpace; MOPRCode : string) : string;
const
  cSQL = 'SELECT X_INCOME_SOD FROM defrolldata where X_KODKLAES=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [MOPRCode]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetIncomeType2_ID(AOS : TNxCustomObjectSpace; MOPRCode : string) : string;
const
  cSQL = 'SELECT X_INCOME_KS FROM defrolldata where X_KODKLAES=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [MOPRCode]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


begin
end.