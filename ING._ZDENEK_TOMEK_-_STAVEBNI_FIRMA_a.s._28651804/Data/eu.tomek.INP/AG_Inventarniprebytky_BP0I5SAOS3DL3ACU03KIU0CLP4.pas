uses 'eu.tomek.inp.fce', 'eu.tomek.inp.progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Založit data';
  mAct.Category := 'tabList';
  mAct.OnExecute := @CreateData;
end;

Procedure CreateData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 mList:TStringList;
 i,j:integer;
 mBO, mRowBO, mNewBO, mINPBO:TNxCustomBusinessObject;
 mNazev_ID, mPovrch_ID, mDruhKamene_ID, mSarzeText, mStoreCard_ID, mTloustka_ID:String;
 mRows, mUnits:TNxCustomBusinessMonikerCollection;
 mRozmerA, mRozmerB, mJakost :Integer;
 mQuantity, mUnitPrice:Extended;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=msite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mINPBO:=TDynSiteForm(mSite).CurrentObject;
 mRows:=mINPBO.GetLoadedCollectionMonikerForFieldCode(mINPBO.GetFieldCode('Rows'));
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import řádků...', j);
           for i:=1 to j-1 do begin
            mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
            {'kod','druh','zkrnazev','povrch','tloustka',
                      'nazev','nazev1','nazev2','sarze','mj','sklad','mnozstvi',
                      'rozmerA','rozmerB','jine','plocha','evcena'}
            mNazev_ID:=GetNazev_ID(mOS,NxSearchReplace(mParRow.ParamByName('zkrnazev').AsString,'"','',[srall]));
            mJakost:=1;
            mPovrch_ID:=GetPovrch_ID(mOS,NxSearchReplace(mParRow.ParamByName('povrch').AsString,'"','',[srall]));
            mDruhKamene_ID:=GetKamen_ID(mOS,NxSearchReplace(mParRow.ParamByName('druh').AsString,'"','',[srall]));
            mTloustka_ID:=GetTloustka_ID(mOS,NxSearchReplace(mParRow.ParamByName('tloustka').AsString,'"','',[srall]));
            mRozmerA:=mParRow.ParamByName('rozmerA').AsInteger;
            mRozmerB:=mParRow.ParamByName('rozmerB').AsInteger;
            mSarzeText:=mParRow.ParamByName('sarze').AsString;
            mUnitPrice:=NxIBStrToFloat(mParRow.ParamByName('evcena').AsString);
              mBO:=mOS.CreateObject(Class_StoreCard);
              mBO.New;
              mbo.Prefill;
              mBO.SetFieldValueAsString('X_Povrch_ID',mPovrch_ID);
              mBO.SetFieldValueAsString('X_Kamen_ID', mDruhKamene_ID);
              mBO.SetFieldValueAsString('X_Tloustka_ID', mTloustka_ID);
              mBO.SetFieldValueAsString('X_Nazev_ID', mNazev_ID);
              mBO.SetFieldValueAsInteger('X_Jakost', mJakost);
              mBO.SetFieldValueAsInteger('X_rozmer_A',mRozmerA);
              mBO.SetFieldValueAsInteger('X_rozmer_B',mRozmerB);
              mBO.SetFieldValueAsString('X_sarze',mSarzeText);
              mBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
              mBO.SetFieldValueAsString('Code',
               AnsiLeftStr(Format('%s-%s-%s-%s-%s-%s-%s-%s',
                [mBO.GetFieldValueAsString('X_Kamen_ID.code'),
                 mBO.GetFieldValueAsString('X_nazev_ID.code'),
                 mBO.GetFieldValueAsString('X_povrch_ID.code'),
                 mBO.GetFieldValueAsString('X_tloustka_ID.code'),
                 IntToStr(mJakost),
                 AnsiRightStr('000'+IntToStr(mRozmerA),4),
                 AnsiRightStr('000'+IntToStr(mRozmerB),4),
                 mSarzeText]),40));
               mBO.SetFieldValueAsString('Name',
               Format('%s %s %s šarže: %s ',
                [mBO.GetFieldValueAsString('X_nazev_ID.name'),
                 mBO.GetFieldValueAsString('X_povrch_ID.name'),
                 mBO.GetFieldValueAsString('X_tloustka_ID.name'),
                 mSarzeText]));
               mbo.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
               mbo.SetFieldValueAsString('VatRate_ID','02100X0000');
               mUnits:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits'));
               mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
               mBO.SetFieldValueAsString('MainUnitCode','m2');
             mbo.save;
             //aUnitPrice:=mUnitPrice;
             mQuantity:=NxRoundByValue((mRozmerA/1000)*(mRozmerB/1000),ctArithmetic,0.0001);
             mStoreCard_ID:=mBO.OID;
             mbo.Free;
             mRowBO := mRows.AddNewObject;
             mRowBO.Prefill;
             mRowBO.SetFieldValueAsString('Store_ID', cStore_ID);
             mRowBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
             mRowBo.SetFieldValueAsString('Division_ID', cDivision_ID);
             mRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
             mRowBO.SetFieldValueAsFloat('UnitPrice', mUnitPrice);
             mRowBO.SetFieldValueAsString('BusOrder_ID',cBusOrder_ID);

           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();
          mINPBO.save;
        end;
      finally
      end;
     end;
   finally
   end;
end;


begin
end.