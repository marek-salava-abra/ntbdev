uses 'eu.abra.masa.zjp.PLM.lib';


Procedure CreateVMV(sender:tcomponent);
var
 mSite:tsiteform;
 aOS:TNxCustomObjectSpace;
 mBO, mVYPBO:TNxCustomBusinessObject;
 i,j,y,z:integer;
 mVyplist:TStringList;
 mMaterial_ID, mStoreBatch_ID, mQunit:String;
 mQuantity, mPlannedQuantity, mPlannedUnitQuantity, mUnitRate, mKoef:Extended;
 mDistribQuantity, mVMVRowQuantity, mAvailableQuantity:Extended;
 mVMVHeadBO, mVMVRowBO, mInputBO, mJoMIPL, mObjRow, mJoMIPLMD, mStoreCardBO, mRowBatch, mRowBO :TNxCustomBusinessObject;
 mRows, mInputItems, mJoMIPLMDMon, mObjRowsMon, mRowBatches:TNxCustomBusinessMonikerCollection;
 mSQL:string;
 mList:TStringList;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
begin
 mSite:=TComponent(sender).BusRollSite;
 aOS:=msite.BaseObjectSpace;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 mVypList:=TStringList.Create;
 mPlannedQuantity:=0;
 mPlannedUnitQuantity:=0;
 mDistribQuantity:=0;
 mMaterial_ID:='';
 mStoreBatch_ID:='';
 mQuantity:=0;
 if Assigned(mBO) then begin
  if aos.SQLSelectFirstAsInteger('Select count(sd2.id) from  busorders bo left join storedocuments2 sd2 on sd2.busorder_id=bo.id where sd2.flowtype=''27'' and bo.code='+Quotedstr(mbo.GetFieldValueAsString('Code')))>0 then begin
    NxShowSimpleMessage('Již existuje VMV, nelze pokračovat.',mSite);
    exit;
  end;
  if NxMessageBox('Dotaz', 'Přejete si vydat materiál?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
   aOS.SqlSelect(format('Select id from plmjoborders where X_davka_id=''%s'' ',[mBO.OID]),mVypList);
   if (mVYPList.count>0)  then begin
     if GetVMVQuantity(msite,mMaterial_ID,mStoreBatch_ID,mQuantity) then begin

       if NxIsEmptyOID(mMaterial_ID) then begin
         NxShowSimpleMessage('Není vybrán materiál, ukončuji.',msite);
         exit;
       end;
       if mquantity=0 then begin
         NxShowSimpleMessage('Není zadáno množství, ukončuji.',msite);
         exit;
       end;
       mStoreCardBO:=aos.CreateObject(class_storecard);
       mStoreCardbo.Load(mMaterial_ID,nil);
       if NxIsEmptyOID(mStoreBatch_ID) and (mStoreCardBO.GetFieldValueAsInteger('Category')=2) then begin
         NxShowSimpleMessage('Není zadána šarže, ukončuji.',msite);
         exit;
       end;
       if not(mStoreCardBO.GetFieldValueAsFloat('X_tloustka')=mBO.GetFieldValueAsFloat('X_tloustka')) then begin
         NxShowSimpleMessage('Materiál má jinou tloušťku, než výrobní dávka. Ukončuji.',mSite);
         exit;
       end;
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mInputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('Inputs'));
          for j:=0 to mInputItems.count-1 do begin
           if mInputItems.BusinessObject[j].GetFieldValueAsInteger('Owner_ID.Issue')=0 then  begin
            mPlannedQuantity:=mPlannedQuantity+mVYPBO.GetFieldvalueasfloat('quantity')*mInputItems.BusinessObject[j].GetFieldValueAsFloat('Quantity');
            mPlannedUnitQuantity:=mPlannedUnitQuantity+mInputItems.BusinessObject[j].GetFieldValueAsFloat('UnitQuantity');
           end;
          end;
          mVYPBO.free;
       end;
       if not(NxIsEmptyOID(mMaterial_ID)) then begin
         munitrate:=1;
         mlist:=TStringList.create;
         aos.SQLSelect(format('Select su.unitrate from storecards sc left join storeunits su on su.parent_id=sc.id where su.code=sc.mainunitcode and sc.id=''%s'' ',[mMaterial_ID]),mList);
         if mlist.count>0 then mUnitRate:=StrToFloat(mList.strings[0]);

       end;
       mPlannedQuantity:=NxRoundByValue(mPlannedQuantity,ctArithmetic,0.001)/munitrate;
       //NxShowSimpleMessage(FloatToStr(mQuantity)+' '+ FloatToStr(mPlannedQuantity),nil);
       mKoef:=mQuantity/mPlannedQuantity;
       mAvailableQuantity:=aOS.SQLSelectFirstAsExtended('Select quantity from storesubcards where storecard_id='+QuotedStr(mMaterial_ID)+' and store_id='+Quotedstr('2A00000101'),0);
       if mAvailableQuantity<mPlannedQuantity then begin
         NxShowSimpleMessage('Není dost materiálu na skladě 22. Ukončuji.',mSite);
         exit;
       end;
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mInputParams := TNxParameters.Create;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'I100000101';
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
          mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
          mParam :=  mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
          mParam.AsInteger := 0;
          mParam := mInputParams.GetOrCreateParam(dtList,'JOQuantities').AsList;
          mParam.AsList.GetOrCreateParam(dtfloat,mVYPBO.OID).AsFloat:= mVYPBO.GetFieldValueAsFloat('Quantity');
          mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
          mImportMan.AddInputDocument(mVYPBO.OID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            for z:=0 to mRows.count-1 do begin
              mRowBO:=mrows.BusinessObject[z];
              mRowBo.SetFieldValueAsFloat('Quantity',NxRoundByValue(mKoef*mRowBO.GetFieldValueAsFloat('Quantity'),ctArithmetic,0.001));
            end;
          mImportMan.OutputDocument.save;
       end;
       mBO.SetFieldValueAsBoolean('X_VMVExists',true);
       mBO.Save;
       TBusRollSiteForm(mSite).RefreshData;
       NxShowSimpleMessage('Provedeno',msite);
     end;
   end;
  end;
 end;
 mVyplist.free;
end;

begin
end.