procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '###Vrácení###';
  mAction.Hint := 'Vrátí letošní dodací listy';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateReturn;

end;


Procedure CreateReturn(sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mBoDBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mBODDQ_ID, mVRDQ_ID,mStore_ID, mDivision_ID, mPeriod_ID:string;
 mBODQuantity, mQuantity, mReturnedQuantity, mReturnedQuantity2, mDate:Extended;
 mResult,i,j:integer;
 mBODList, mRowsList, mVRList, mQuueueList:TStringList;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mVRRows:TNxCustomBusinessMonikerCollection;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 mOS:=mBO.ObjectSpace;
 if Assigned(mBO) then begin
   if NxMessageBox('Dotaz', 'Přejete si vrátit skladovou kartu '+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
     mResult:=0;
     mStore_ID:='1000000101';
     mDivision_ID:='V000000101';
     mBODDQ_ID:='6C00000101';
     mVRDQ_ID:='8C00000101';
     mQuantity:=0;
     mDate:=Date;
     GetDataForReturn(mSite,mStore_ID, mDivision_ID,mBODDQ_ID, mVRDQ_ID,mQuantity,mDate, mResult);
      if mResult=1 then begin
         mPeriod_ID:=GetPeriod_ID(mOS,IntToStr(YearOf(mDate)));
          if not(mQuantity>0) or NxIsEmptyOID(mStore_ID) or NxIsEmptyOID(mDivision_ID) or NxIsEmptyOID(mBODDQ_ID) or NxIsEmptyOID(mVRDQ_ID) then begin
             NxShowSimpleMessage('Není zadaný sklad,středisko, řada dokladů nebo množství není kladné, ukončuji.',msite);
           end else begin
             mBODQuantity:=GetQuantityBOD(mOS, mBODDQ_ID, mPeriod_ID, mBO.OID, mStore_ID);
             if mBODQuantity<mQuantity then begin
               NxShowSimpleMessage('Chcete vrátit '+FloatToStr(mQuantity)+', ale je možno vrátit jen '+FloatToStr(mBODQuantity),mSite);
             end else begin
                mReturnedQuantity:=0;
                mReturnedQuantity2:=0;
                mBODList:=TStringList.Create;
                mVRList:=TStringList.Create;
                mOS.SQLSelect(Format('SELECT distinct(sd.id) from storedocuments sd left join storedocuments2 sd2 on sd.id=sd2.parent_id WHERE sd.DocQueue_ID=''%s'' and sd.Period_ID=''%s'' and sd2.StoreCard_ID=''%s'' and sd2.Store_ID=''%s'' ',[mBODDQ_ID, mPeriod_ID, mBO.OID, mStore_ID]),mBODList);
                for i:=0 to mBODList.Count-1 do begin
                 if mReturnedQuantity<mQuantity then begin
                    mBoDBO:=mOS.CreateObject(Class_BillOfDelivery);
                    mBOdBO.Load(mBODList.Strings[i],nil);
                    mRowsList:=TStringList.create;
                    mOS.SQLSelect(Format('Select id from storedocuments2 where parent_id=''%s'' and storecard_id=''%s'' ',[mBoDBO.OID, mBO.OID]),mRowsList);
                    try
                        mInputParams := TNxParameters.Create;
                        mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                        mParam.AsString := mVRDQ_ID;
                        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                        mParam.AsString := mBoDBO.OID;
                        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows');
                        mParam.AsString := mRowsList.Text;
                        mImportMan:=NxCreateDocumentImportManager(mOS,Class_BillOfDelivery,Class_RefundedBillOfDelivery);
                        mImportMan.AddInputDocument(mBoDBO.OID);
                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mVRDQ_ID);
                        mImportMan.OutputDocument.SetFieldValueAsString('Period_ID',mPeriod_ID);
                        mImportMan.OutputDocument.SetFieldValueAsDateTime('DocDate$Date',mDate);
                        mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mBoDBO.GetFieldValueAsString('Firm_ID'));
                        mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID',mBoDBO.GetFieldValueAsString('FirmOffice_ID'));
                        mVRRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                        for j:=0 to mVRRows.Count-1 do begin
                          mReturnedQuantity:=mReturnedQuantity+mVRRows.BusinessObject[j].GetFieldValueAsFloat('Quantity');
                          if mReturnedQuantity>mQuantity then mVRRows.BusinessObject[j].SetFieldValueAsFloat('Quantity',mQuantity-mReturnedQuantity2);
                          mReturnedQuantity2:=mReturnedQuantity2+mVRRows.BusinessObject[j].GetFieldValueAsFloat('Quantity');
                        end;
                        mImportMan.OutputDocument.save;
                        mVRList.Add(mImportMan.OutputDocument.OID);
                    Except
                     NxShowSimpleMessage('Doklad :'+mBoDBO.displayname+#13#10+'Chyba: '+#13#10+
                     ExceptionMessage,mSite);
                    end;
                    mRowsList.free;
                    mBoDBO.free;
                   end;
                end;
             end;
          end;
        if mVRList.Count>0 then begin
          mQuueueList:=TStringList.Create;
          for i:=0 to mVRList.count-1 do begin
            mQuueueList.Add(QuotedStr(mVRList.strings[i]));
          end;
          mSite.ShowSite('BL0I5SAOS3DL3ACU03KIU0CLP4',true,'QueryByUserDynSQLCondition;A.ID in ('+mQuueueList.DelimitedText+')');
        end;
      end;
   end;
 end;
end;

function GetPeriod_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Periods WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetQuantityBOD(AOS : TNxCustomObjectSpace; aDocQueue_ID, aPeriod_ID, aStoreCard_ID, aStore_ID : string) : Extended;
const
  cSQL = 'SELECT sum(sd2.quantity) from storedocuments sd left join storedocuments2 sd2 on sd.id=sd2.parent_id WHERE sd.DocQueue_ID=''%s'' and sd.Period_ID=''%s'' and sd2.StoreCard_ID=''%s'' and sd2.Store_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aDocQueue_ID, aPeriod_ID, aStoreCard_ID, aStore_ID]), mList);
    if mList.Count > 0 then
      Result := NxIBStrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;


Function GetDataForReturn(var ASite : TSiteform; var aStore_ID, aDivision_ID, aBODDQ_ID, aVRDQ_ID : string; var aQuantity, aDate:Extended;var aResult:integer;):Boolean;
var
    mLabel1,mCbCCMaterialComposition, mCbCCDivision, mCBBOD, mCBVR: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mDed:TDateEdit;
    mCbMaterialComposition, mCbDivision, mBODDQ, mVRDQ: TRollComboEdit;
    mAllowedBOD, mAllowedVR:TStringList;
    mParBOD, mParVR:String;
    {mAllowed:=TStringList.create;
    mSQL3 := 'select id from StoreCards where hidden=''N'' ';
    dSite.BaseObjectSpace.SQLSelect(mSQL3,mAllowed);
    mParam3:=mAllowed.DelimitedText;
    mCbMaterial.Parameters.Clear;
    mCbMaterial.Parameters.Add('_Allowed='+mParam3);}
begin
 if ASite <> nil then begin
    mAllowedBOD:=TStringList.create;
    mAllowedVR:=TStringList.create;
    ASite.BaseObjectSpace.SQLSelect('Select id from docqueues where documenttype='+QuotedStr('21'),mAllowedBOD);
    ASite.BaseObjectSpace.SQLSelect('Select id from docqueues where documenttype='+QuotedStr('23'),mAllowedVR);
    mParBOD:=mAllowedBOD.DelimitedText;
    mParVR:=mAllowedVR.DelimitedText;
    Result:=False;
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 220;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro vracení:';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Sklad:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 10;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;

    mCbMaterialComposition.ClassID:= 'O3ZO2K155FDL3CL100C4RHECN0';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 110;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aStore_ID;
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Středisko:';
    mLabel1.Top := 30;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCDivision:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCDivision.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCDivision.Left:= 236;
    mCbCCDivision.Top:= 31;
    mCbCCDivision.Width:= 255;

    mCbDivision:= TRollComboEdit.Create(mForm);
    mCbDivision.Parent:= mForm;

    mCbDivision.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCbDivision.Complete:= True;
    mCbDivision.Prefilling:= pmNone;
    mCbDivision.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbDivision.Top:= 31;
    mCbDivision.Left:= 110;
    mCbDivision.Width:= 108;
    mCbDivision.DataText:=aDivision_ID;
    mCbDivision.ConnectedControl:= mCbCCDivision;
    mCbDivision.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Dodací listy:';
    mLabel1.Top := 50;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCBBOD:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCBBOD.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCBBOD.Left:= 236;
    mCBBOD.Top:= 51;
    mCBBOD.Width:= 255;

    mBODDQ:= TRollComboEdit.Create(mForm);
    mBODDQ.Parent:= mForm;

    mBODDQ.ClassID:= 'W2XNBCJK3ZD13ACL03KIU0CLP4';
    mBODDQ.Complete:= True;
    mBODDQ.Prefilling:= pmNone;
    mBODDQ.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mBODDQ.Top:= 51;
    mBODDQ.Left:= 110;
    mBODDQ.Width:= 108;
    mBODDQ.DataText:=aBODDQ_ID;
    mBODDQ.Parameters.Clear;
    mBODDQ.Parameters.Add('_Allowed='+mParBOD);
    mBODDQ.ConnectedControl:= mCBBOD;
    mBODDQ.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Vratky:';
    mLabel1.Top := 70;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCBVR:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCBVR.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCBVR.Left:= 236;
    mCBVR.Top:= 71;
    mCBVR.Width:= 255;

    mVRDQ:= TRollComboEdit.Create(mForm);
    mVRDQ.Parent:= mForm;

    mVRDQ.ClassID:= 'W2XNBCJK3ZD13ACL03KIU0CLP4';
    mVRDQ.Complete:= True;
    mVRDQ.Prefilling:= pmNone;
    mVRDQ.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mVRDQ.Top:= 71;
    mVRDQ.Left:= 110;
    mVRDQ.Width:= 108;
    mVRDQ.DataText:=aVRDQ_ID;
    mVRDQ.Parameters.Clear;
    mVRDQ.Parameters.Add('_Allowed='+mParVR);
    mVRDQ.ConnectedControl:= mCBVR;
    mVRDQ.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Množství:';
    mLabel1.Top := 92;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNumEd := TNumEdit.Create(mForm);
    mNumEd.Left := 110;
    mNumEd.Top := 91;
    mNumEd.Width := 80;
    mNumEd.Value := aQuantity;
    mNumEd.DecimalPlaces:= 2;
    mNumEd.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Datum:';
    mLabel1.Top := 113;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mDed := TDateEdit.Create(mForm);
    mDed.Left := 110;
    mDed.Top := 111;
    mDed.Width := 80;
    mDed.Date := aDate;
    mDed.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 145;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 145;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then
         aResult:=1;
         aStore_ID:=mCbMaterialComposition.DataText;
         aDivision_ID:=mCbDivision.DataText;
         aBODDQ_ID:=mBODDQ.DataText;
         aVRDQ_ID:=mVRDQ.DataText;
         aQuantity:=mNumEd.Value;
         aDate:=mDed.Date;
         Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;


begin
end.