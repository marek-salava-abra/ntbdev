uses 'eu.schafferova.signys.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'Import Signys';
  mBut.Category := 'tabDetail';
  mBut.OnExecute := @ImportSignys;
end;

Procedure ImportSignys(sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 i,j:integer;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mBO, mRowBO:TNxCustomBusinessObject;
 mStoreCard_ID:string;
 mRows:TNxCustomBusinessMonikerCollection;
 mCena:Extended;
 mDQCode, mOrdNumber, mPeriodCode, mString:string;
 mListOV,mListRowOV, mNotFound:TStringList;
begin
 mSite:=TComponent(sender).DynSite;
  if not(TDynSiteForm(mSite).Edit) then begin
    NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.',mSite);
    exit;
  end;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
       mXMLHead:=TNxScriptingXMLWrapper.create;
       mXMLHead.loadFromFile(mOpenDlg.FileName);
       if mXMLHead.getElementsCountInArray('faktura')>0 then begin
         j:=mXMLHead.getElementsCountInArray('faktura');

         mControl:= mSite.FindChildControl('tabRows.grdRows');
         mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
         if Assigned(mDataset) then begin
         mDataSet.DisableControls;
          WaitWin.StartProgress('Čekejte, prosím ...', '', mXMLHead.getElementsCountInArray('faktura'));
           mNotFound:=TStringList.create;
           for i:=0 to mXMLHead.getElementsCountInArray('faktura')-1 do begin
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(mOS,mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].KTGREF'));
            if (NxIsEmptyOID(mStoreCard_ID)) then begin
             mNotFound.Add(mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].KTGREF'));
            end;
            WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
            WaitWin.StepIt;
          end;
          WaitWin.Stop;
          if mNotFound.count>0 then begin
            NxShowSimpleMessage('Nenalezeno '+IntToStr(mNotFound.Count)+' záznamů.'+#13#10+mNotFound.DelimitedText,msite);
            mNotFound.free;
            exit;
          end;
          WaitWin.StartProgress('Čekejte, prosím ...', '', mXMLHead.getElementsCountInArray('faktura'));
          TDynSiteForm(mSite).CurrentObject.SetFieldValueAsBoolean('U_Signys',true);

          for i:=0 to mXMLHead.getElementsCountInArray('faktura')-1 do begin
            if i=0 then TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('Description',mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].CISLO'));
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(mOS,mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].KTGREF'));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
              mDQCode:='';
              mOrdNumber:='';
              mPeriodCode:='';
              mString:=mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].OBJEDNAVKA');
              mDQCode:=NxToken(mString,'-');
              mOrdNumber:=NxToken(mString,'/');
              mPeriodCode:=mString;
              if not(NxIsBlank(mPeriodCode)) then begin
                mListOV:=TStringList.Create;
                mOS.SQLSelect(format('Select io.id from issuedorders io  join periods p on p.id=io.period_id join docqueues dq on dq.id=io.docqueue_id where dq.code=''%s'' and p.code=''%s'' and io.ordnumber=%s ',[UpperCase(mDQCode),mPeriodCode,mOrdNumber]),mListOV);
                if mListOV.Count>0 then begin
                  mListRowOV:=TStringList.create;
                  mOS.SQLSelect(format('select id from issuedorders2 where parent_id=''%s'' and storecard_id=''%s'' and deliveredquantity=0 ',[mListOV.Strings[0],mStoreCard_ID]),mListRowOV);
                end;
              end;
              mRowBO:=mDataset.CreateBusinessObject;
              mRowBo.Prefill;
              mrowbo.SetFieldValueAsString('Store_ID','6510000101');
              mRowBo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
              mRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].POCET')));
              mRowBo.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('faktura['+IntToStr(i)+'].PRODEJ')));
              mRowBo.SetFieldValueAsString('Division_ID','1000000102');
              mRowBO.SetFieldValueAsString('BusTransaction_ID','9000000102');
             { if mListRowOV.count>0 then begin
               mRowBo.SetFieldValueAsString('Provide_ID',mListOV.Strings[0]);
               mRowBo.SetFieldValueAsString('ProvideRow_ID',mListRowOV.Strings[0]);
              end;}
            end;


            WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
            WaitWin.StepIt;
          end;

         WaitWin.Stop;
         TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
         mDataset.RefreshAndRestoreLastSelectedItem;
         mDataSet.EnableControls;
        end;
       end;
  end;

end;

begin
end.