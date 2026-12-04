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
 mNotFound:tstringlist;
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
       if mXMLHead.getElementsCountInArray('objednavka')>0 then begin
         j:=mXMLHead.getElementsCountInArray('objednavka');
         mControl:= mSite.FindChildControl('tabRows.grdRows');
         mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
         if Assigned(mDataset) then begin
         mDataSet.DisableControls;
          WaitWin.StartProgress('Čekejte, prosím ...', '', mXMLHead.getElementsCountInArray('objednavka'));
           mNotFound:=TStringList.create;
           for i:=0 to mXMLHead.getElementsCountInArray('objednavka')-1 do begin
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(mOS,mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].KTGREF'));
            if (NxIsEmptyOID(mStoreCard_ID)) then begin
             mNotFound.Add(mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].KTGREF'));
            end;
            WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
            WaitWin.StepIt;
          end;
          WaitWin.Stop;
          if mNotFound.count>0 then begin
            NxShowSimpleMessage('Nenalezeno '+IntToStr(mNotFound.Count)+' záznamů, tyto nebudou importovány.'+#13#10+mNotFound.DelimitedText,msite);
            mNotFound.free;
            //exit;
          end;
          WaitWin.StartProgress('Čekejte, prosím ...', '', mXMLHead.getElementsCountInArray('objednavka'));


          for i:=0 to mXMLHead.getElementsCountInArray('objednavka')-1 do begin
            if i=0 then TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].CISLO'));
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(mOS,mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].KTGREF'));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
              mRowBO:=mDataset.CreateBusinessObject;
              mRowBo.Prefill;
              mRowBo.SetFieldValueAsInteger('RowType',3);
              mrowbo.SetFieldValueAsString('Store_ID','6510000101');
              mRowBo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
              mRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('objednavka['+IntToStr(i)+'].POCET')));
              mRowBo.SetFieldValueAsString('Division_ID','1000000102');
              mRowBO.SetFieldValueAsString('BusTransaction_ID','D000000102');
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