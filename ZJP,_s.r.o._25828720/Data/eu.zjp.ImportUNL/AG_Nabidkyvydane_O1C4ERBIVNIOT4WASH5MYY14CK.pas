uses 'eu.zjp.ImportUNL.fce', 'eu.zjp.ImportUNL.progress';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Import UNL';
  mAct.Category := 'tabList';
  mAct.OnExecute := @ImportUNL;
end;

Procedure ImportUNL(Sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j, k:integer;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow, mParTempRow : TNxParameters;
 mGRows:TMultiGrid;
 mOS:TNxCustomObjectSpace;
 mRozmerA, mSrot, mPrice, mHeadWVAT, mHead:extended;
begin
  mSite:=TComponent(Sender).DynSite;
  if Assigned(msite) then begin
     mCurrBO:=TDynSiteForm(mSite).CurrentObject;
     //mHead:=mCurrBO.GetFieldValueAsFloat('Amount');
     //mHeadWVAT:=mCurrBO.GetFieldValueAsFloat('AmountWithoutVAT');
     if Assigned(mCurrBO) then begin
       mOS:=mCurrBO.ObjectSpace;
       if not(TDynSiteForm(mSite).Edit) then begin
         mRows:=TNxHeaderBusinessObject(mCurrBO).Rows;
         mOpenDlg := TOpenDialog.Create(Sender);
         mOpenDlg.Filter := 'Soubor s daty (*.unl)|*.unl';
          try
            if mOpenDlg.Execute then begin
              try
                mList := TStringList.Create;
                mList.LoadFromFile(mOpenDlg.FileName);
                mParams := ParseData(mlist);
                j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
                try
                   ProgressInit(mSite, 'Import objednávky...', j);
                    for i := 0 to j - 1 do begin
                     mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                     if i=0 then begin
                       mRowBO:=mRows.AddNewObject;
                       mrowbo.Prefill;
                       mRowBO.SetFieldValueAsInteger('RowType',0);
                       mRowBO.SetFieldValueAsString('Text',mParRow.ParamByName('NazevP').AsString);
                       mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                     end;
                     if not(NxIsBlank(mParRow.ParamByName('NazevP').AsString)) then begin
                     // materiál
                       mSrot:=0;
                       mPrice:=0;
                       mRowBO:=mRows.AddNewObject;
                       mRowBO.Prefill;
                       mRowBO.SetFieldValueAsInteger('RowType',3);
                       mRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                       mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                       mRowBO.SetFieldValueAsString('StoreCard_ID', GetStoreCard_ID(mOS,'Z6',mParRow.ParamByName('jakost').AsString,FloatToStr(NxIBStrToFloat(mParRow.ParamByName('tloustka').AsString))));
                       if NxIsEmptyOID(mRowBO.GetFieldValueAsString('StoreCard_ID')) then begin
                         ProgressDispose();
                         NxShowSimpleMessage('Nenalezena karta pro kategorii Z6, jakost '+mParRow.ParamByName('jakost').AsString+' a tloušťku '+FloatToStr(NxIBStrToFloat(mParRow.ParamByName('tloustka').AsString)),msite);
                         exit
                       end;
                       mRowBO.SetFieldValueAsFloat('Quantity',NxRoundByValue(
                         NxIBStrToFloat(mParRow.ParamByName('kusy').AsString)*NxIBStrToFloat(mParRow.ParamByName('tloustka').AsString)*NxIBStrToFloat(mParRow.ParamByName('cistavaha').AsString)*7.85,ctArithmetic,0.01));
                       mRowBO.SetFieldValueAsString('U_PRIREZY_RADEK',mParRow.ParamByName('NazevD').AsString+'  - '+mParRow.ParamByName('kusy').AsString+' ks');
                       //NxShowSimpleMessage(FloatToStr(),msite);
                       mRozmerA:=0;
                       for k:=0 to j-1 do begin

                         mParTempRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(k));
                         if not(NxIsBlank(mParTempRow.ParamByName('NazevP').AsString)) then begin
                           mRozmerA:=mRozmerA+(NxIBStrToFloat(mParTempRow.ParamByName('cistavaha').AsString)*NxIBStrToFloat(mParTempRow.ParamByName('kusy').AsString));
                           //NxShowSimpleMessage(FloatToStr(mRozmerA),mSite);
                         end;
                       end;
                       if mRozmerA>0 then begin
                        mSrot:=((((NxIBStrToFloat(mParRow.ParamByName('sirka').AsString)/1000)*
                                  (NxIBStrToFloat(mParRow.ParamByName('delka').AsString)/1000))-mRozmerA)/mRozmerA)*
                               NxIBStrToFloat(mParRow.ParamByName('kusy').AsString)*
                               NxIBStrToFloat(mParRow.ParamByName('tloustka').AsString)*
                               NxIBStrToFloat(mParRow.ParamByName('cistavaha').AsString)*7.85;
                        mSrot:=NxRoundByValue(mSrot,ctUp,0.01);
                       end;
                       mRowBO.SetFieldValueAsFloat('X_Srot',mSrot);
                       //mHeadWVAT:=mHeadWVAT+mRowBO.GetFieldValueAsFloat('TAmountWithoutVAT');
                       //mHead:=mHead+mRowBO.GetFieldValueAsFloat('TAmount');
                       mPrice:=mSrot*mrowbo.GetFieldValueAsFloat('UnitPrice')*((100-mRowBO.GetFieldValueAsFloat('DealerDiscount'))/100);
                     // konec materiálu
                     // práce
                       mRowBO:=mRows.AddNewObject;
                       mRowBO.Prefill;
                       mRowBO.SetFieldValueAsInteger('RowType',3);
                       mRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                       mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                       mRowBO.SetFieldValueAsString('StoreCard_ID', GetStoreCard_ID(mOS,'Z9',mParRow.ParamByName('jakost').AsString,FloatToStr(NxIBStrToFloat(mParRow.ParamByName('tloustka').AsString))));
                       if NxIsEmptyOID(mRowBO.GetFieldValueAsString('StoreCard_ID')) then begin
                         ProgressDispose();
                         NxShowSimpleMessage('Nenalezena karta pro kategorii Z9, jakost '+mParRow.ParamByName('jakost').AsString+' a tloušťku '+FloatToStr(NxIBStrToFloat(mParRow.ParamByName('tloustka').AsString)),msite);
                         exit
                       end;
                       mRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('kusy').AsString)*NxIBStrToFloat(mParRow.ParamByName('delkarezu').AsString));
                       mPrice:=mprice+mRowBO.GetFieldValueAsFloat('TotalPrice');
                       mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                       mRowBO.SetFieldValueAsFloat('TotalPrice',mPrice);
                       //mRowBo.Setfieldvalueass
                       mRowBO.SetFieldValueAsString('U_PRIREZY_RADEK',mParRow.ParamByName('NazevD').AsString+'  - '+mParRow.ParamByName('kusy').AsString+' ks');
                       //mHeadWVAT:=mHeadWVAT+mRowBO.GetFieldValueAsFloat('TAmountWithoutVAT');
                       //mHead:=mHead+mRowBO.GetFieldValueAsFloat('TAmount');
                       // konec práce
                     end;
                     ProgressSetPos(i+1);
                    end;



              finally
                ProgressDispose();
                //mCurrBO.SetFieldValueAsFloat('Amount',mHead);
                //mCurrBO.SetFieldValueAsFloat('AmountWithoutVAT',mHeadWVAT);
                //mCurrBO.SetFieldValueAsFloat('LocalAmount',mHead);
                //mCurrBO.SetFieldValueAsFloat('LocalAmountWithoutVAT',mHeadWVAT);
                //NxShowSimpleMessage(FloatToStr(mCurrBO.GetFieldValueAsFloat('Amount'))+' lokálně '+ FloatToStr(mCurrBO.GetFieldValueAsFloat('localAmount')),mSite);
               // mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mSite), 'grdRows'));

               // if Assigned(mGRows) then begin

                 //mGRows.DataSource.DataSet.Refresh;
              //  end;
              end;
            finally
            end;
          end;
        finally
        end;
       end;
     end;
     mCurrBO.save;
     TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
  end;
end;

begin
end.