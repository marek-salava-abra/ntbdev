uses 'eu.forbyt.suppliers.ParseData', 'eu.forbyt.suppliers.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import Vesna';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mFirmBO, mbankBO, mSupplierBO, mSCBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mUnit:TNxCustomBusinessObject;
 mList, mErrorList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k, m:integer;
 mStoreCard_ID, mSupplier_ID, mFirm_ID, mMainUnitCode, mStorePrice_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 {'code','name','date','price','quantity','odpis','stredisko','SN'}
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mErrorList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import dodavatelů...', j);
           for i := 1 to j - 1 do begin
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
            {['name','name2','sku','price','price2','description','description2','short_description','short_description2','ean','ean2']}
           try
            mStoreCard_id:=GetSToreCard_ID(mOS,NxSearchReplace(mParRow.ParamByName('ean').AsString,'"','',[srAll]));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                mSCBO:=mOS.CreateObject(Class_StoreCard);
                mSCBO.Load(mStoreCard_ID,nil);
                mMainUnitCode:=mSCBO.GetFieldValueAsString('MainUnitCode');
                mscbo.free;
            end;
            mFirm_ID:='QX71000101'; //GetFirm_ID(mOS,NxSearchReplace(mParRow.ParamByName('IC').AsString,'"','',[srAll]));
            mSupplier_ID:=GetSupplier_ID(mOS,mFirm_ID,mStoreCard_ID);
            if NxIsEmptyOID(mSupplier_ID) then begin
             mSMBO:=mos.CreateObject(Class_Subscriber);
             mSMBO.New;
             mSMBO.prefill;
             {['Code','ic','name','number','qunit','bal','weight'];8900000102}
             mSMBO.SetFieldValueAsString('StoreCard_id',mStoreCard_ID);
             msmbo.SetFieldValueAsString('Firm_ID',mFirm_ID);
             //msmbo.SetFieldValueAsString('Qunit',mMainUnitCode);
             msmbo.SetFieldValueAsString('ExternalNumber',NxSearchReplace(mParRow.ParamByName('EanV').AsString,'"','',[srAll]));
             msmbo.SetFieldValueAsString('Name',NxSearchReplace(mParRow.ParamByName('NazevV').AsString,'"','',[srAll]));

             msmbo.save;
             mSMBO.Free;


            end;
            if not(NxIsEmptyOID(mSupplier_ID)) then begin
             mSMBO:=mos.CreateObject(Class_Supplier);
             mSMBO.Load(mSupplier_ID,nil);
             msmbo.SetFieldValueAsString('ExternalNumber',NxSearchReplace(mParRow.ParamByName('EanV').AsString,'"','',[srAll]));
             msmbo.SetFieldValueAsString('Name',NxSearchReplace(mParRow.ParamByName('NazevV').AsString,'"','',[srAll]));
             msmbo.save;
             mSMBO.Free;
            end;
            mStorePrice_ID:=GetPrice_ID(mOS, mStoreCard_ID,'8900000102');
            if NxIsEmptyOID(mStorePrice_ID) then begin
             mSMBO:=mos.CreateObject(Class_StorePrice);
             mSMBO.New;
             mSMBO.SetFieldValueAsString('StoreCard_id',mStoreCard_ID);
             msmbo.SetFieldValueAsString('PriceList_ID','8900000102');
             mUnits:=mSMBO.GetCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
             mUnit:=mUnits.AddNewObject;
             mUnit.SetFieldValueAsString('Price_ID','1000000101');
             mUnit.SetFieldValueAsString('Qunit', mMainUnitCode);
             mUnit.SetFieldValueAsFloat('UnitRate',1);
             mUnit.SetFieldValueAsFloat('Amount',NxIBStrToFloat(NxSearchReplace(mParRow.ParamByName('CenaV').AsString,'"','',[srAll])));
             msmbo.save;
             mSMBO.Free;


            end;
            if not(NxIsEmptyOID(mStorePrice_ID)) then begin
             mSMBO:=mos.CreateObject(Class_StorePrice);
             mSMBO.Load(mStorePrice_ID,nil);
             mUnits:=mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
            for m:=0 to mUnits.count-1 do begin
            mUnit:=mUnits.BusinessObject[m];
             //NxShowSimpleMessage(mUnit.GetFieldValueAsString('Price_ID'),mSite);
             if mUnit.GetFieldValueAsString('Price_ID')='1000000101' then begin
                if mUnit.GetFieldValueAsString('Qunit')=mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode') then begin
                 //NxShowSimpleMessage(NxSearchReplace(mParRow.ParamByName('price').AsString,'"','',[srAll]),mSite);
                  mUnit.SetFieldValueAsFloat('Amount',NxIBStrToFloat(NxSearchReplace(mParRow.ParamByName('CenaV').AsString,'"','',[srAll])));
                  mUnit.save;
                end;
             end;
            end;
             msmbo.save;
             mSMBO.Free;
            end;
           except
             mErrorList.Add('Karta :'+NxSearchReplace(mParRow.ParamByName('Code').AsString,'"','',[srAll])+'; pozice: '+IntToStr(i)+';'+ExceptionMessage);
           end;
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
        finally


        end;
      finally
      end;
    end;
  finally
  end;
   if mErrorList.Count>0 then  begin
          if not(DirectoryExists('C:\AbraG4')) then  NxCreateDir('C:\AbraG4');
          NxShowSimpleMessage('chybový soubor leží na cestě C:\AbraG4\data.txt',mSite);
          mErrorList.SaveToFile('C:\AbraG4\data.txt');
      end;
  end;

end;
begin
end.