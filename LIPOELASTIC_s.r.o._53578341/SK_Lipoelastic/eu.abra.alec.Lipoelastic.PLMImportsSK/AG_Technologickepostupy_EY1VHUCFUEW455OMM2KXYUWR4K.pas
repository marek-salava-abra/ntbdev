uses 'eu.abra.alec.Lipoelastic.PLMImportsSK.fce';

const
  cSQL_X_AKTIVNI = ' AND X_Aktivni = ''A'' ';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import TPV (CSV)';
  mAction.Items.Add('Import TPV (CSV)');
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportPLMRoutineCSV;
end;


procedure ImportPLMRoutineCSV(sender:TComponent; Index: integer);
var
  mBO, mRow, mPicture, mMat: TNxCustomBusinessObject;
  mRows, mPictureRows, mMatRows: TNxCustomBusinessMonikerCollection;
  mOS: TNxCustomObjectSpace;
  mSite: TSiteForm;
  mFileName, mTempStr, mTempStrPlus1: String;
  mSCCode, mSCName, mTPVTypeCode, mTPVTypeName, mOperationIndex, mOperation, mWorkPlaceCode, mWorkPlaceName, mDivision_ID, mMatIDs, mMaterial_ID, mMaterialCode: string;
  mDivisionCode, mTarifName, mPhaseCode, mPhaseName, mTAC, mTBC, mDescription, mFinished, mPictureIDs, mPicID, mTempPic, mTPVNote: string;
  mSkippedCard, mNewCard, mPLMSCCode, mPLMSC_ID, mTPV_ID, mRoutineType_ID, mTarif_ID, mNextCard, mTPVBO_ID, mWorkPlace_ID, mWorkPlaceHRate: string;
  mList, mErrLog: TStringList;
  mOpenDlg: TOpenDialog;
  mPicturePipe, mMatPipe, i, j, k: integer;
begin
  mSite:= TComponent(sender).Site;
  mOS:= mSite.BaseObjectSpace;
  if index = 0 then begin
    mList:= TStringList.Create;
    mErrLog:= TStringList.Create;
    mOpenDlg := TOpenDialog.Create(Sender);
    mOpenDlg.Filter := 'Soubor importu (*.CSV,*.csv)|*.CSV;*.csv';
    if mOpenDlg.Execute then mFileName := mOpenDlg.FileName else Exit;
    try
      mList.LoadFromFile(mOpenDlg.FileName);
      mNewCard:= '';
      mPLMSCCode:= '';
      mNextCard:= '';
      ProgressInit(mSite, 'Import TPV...', mList.Count);
      for i:= 1 to mList.Count -1 do begin
        mTempStr:=          mlist.Strings[i];
        mPicturePipe:=        NxCharCount('|', mTempStr);
        mNewCard:=          CdTokenEx(mTempStr, ';');
        //mSCCode:=           CdTokenEx(mTempStr, ';');
        mSCName:=           CdTokenEx(mTempStr, ';');
        mTPVTypeCode:=      CdTokenEx(mTempStr, ';');
        mTPVTypeName:=      CdTokenEx(mTempStr, ';');
        mTPVNote:=          CdTokenEx(mTempStr, ';');
        mOperationIndex:=   CdTokenEx(mTempStr, ';');
        mOperation:=        CdTokenEx(mTempStr, ';');
        mWorkPlaceCode:=    CdTokenEx(mTempStr, ';');
        mWorkPlaceName:=    CdTokenEx(mTempStr, ';');
        mDivisionCode:=     CdTokenEx(mTempStr, ';');
        mWorkPlaceHRate:=   CdTokenEx(mTempStr, ';');
        mTarifName:=        CdTokenEx(mTempStr, ';');
        mPhaseCode:=        CdTokenEx(mTempStr, ';');
        mPhaseName:=        CdTokenEx(mTempStr, ';');
        mTAC:=              CdTokenEx(mTempStr, ';');
        mTBC:=              CdTokenEx(mTempStr, ';');
        mDescription:=      CdTokenEx(mTempStr, ';');
        mFinished:=         CdTokenEx(mTempStr, ';');
        mPictureIDs:=       CdTokenEx(mTempStr, ';');
        mPicturePipe:=      NxCharCount('|', mPictureIDs);
        mMatIDs:=           CdTokenEx(mTempStr, ';');
        mMatPipe:=          NxCharCount('|', mMatIDs);


        //NxShowSimpleMessage(mFinished, mSite);

        if (i <= mList.Count-2) then begin
          mTempStrPlus1:= mList[i+1];
          mNextCard:= CdTokenEx(mTempStrPlus1, ';')
        end else begin
          mNextCard:= '';
        end;

        if NxLeft(mWorkPlaceCode, 2) <> 'SK' then
        begin
          mErrLog.Add('Řádek: '+IntToStr(i)+' - Postup neobsahuje SK pracoviště. Řádek přeskočen.'+nxCrLf);
          mSkippedCard:= mPLMSCCode;
          continue;
        end;

        mDivision_ID:=    mOS.SQLSelectFirstAsString('SELECT ID FROM Divisions WHERE Hidden=''N'' AND Code ='+QuotedStr(mDivisionCode));
        //mWorkPlace_ID:= '';
        mWorkPlace_ID:= GetOrCreatePLMWorkPlaceID(mOS, mWorkPlaceCode, mWorkPlaceName, mDivision_ID, NxIBStrToFloat(mWorkPlaceHRate));

        if mNewCard = mSkippedCard then continue;

        if mNewCard <> mPLMSCCode then begin
          mPLMSCCode:=      mNewCard;
          mPLMSC_ID:=       mOS.SQLSelectFirstAsString('SELECT ID FROM StoreCards WHERE Hidden=''N'' '+cSQL_X_AKTIVNI+' AND IsProduct=''A'' AND Code='+QuotedStr(mPLMSCCode));
          mTPV_ID:=         mOS.SQLSelectFirstAsString('SELECT ID FROM PLMRoutines WHERE StoreCard_ID = '+QuotedStr(mPLMSC_ID));
          mRoutineType_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMRoutineTypes WHERE Code = '+QuotedStr(mTPVTypeCode));
          //mWorkPlace_ID:=   mOS.SQLSelectFirstAsString('SELECT ID FROM PLMWorkPlaces WHERE Hidden = ''N'' AND Code = '+QuotedStr(NxLeft(mWorkPlaceCode, 30)));
          mTarif_ID:=       mOS.SQLSelectFirstAsString('SELECT ID FROM PLMSalaryClasses WHERE Code = '+QuotedStr(mTarifName));


          if NxIsEmptyOID(mPLMSC_ID) then
          begin
            mErrLog.Add('Řádek: '+IntToStr(i)+' - skladová karta '+mPLMSCCode+' nenalezena, nebo nemá příznak "výrobek". Řádek přeskočen.'+nxCrLf);
            mSkippedCard:= mPLMSCCode;
            continue;
          end;

          if NxIsEmptyOID(mRoutineType_ID) then
          begin
            mErrLog.Add('Řádek: '+IntToStr(i)+' - typ postupu '+mTPVTypeCode+' '+mTPVTypeName+' nenalezen. Řádek přeskočen.'+nxCrLf);
            mSkippedCard:= mPLMSCCode;
            continue;
          end;

          {
          if NxIsEmptyOID(mWorkPlace_ID) then
          begin
            mErrLog.Add('Řádek: '+IntToStr(i)+' - pracoviště '+mWorkPlaceCode+' '+mWorkPlaceName+' nenalezeno. Řádek přeskočen.'+nxCrLf);
            mSkippedCard:= mPLMSCCode;
            continue;
          end;
          }

          if NxIsEmptyOID(mDivision_ID) then
          begin
            mErrLog.Add('Řádek: '+IntToStr(i)+' - Středisko s kódem '+mDivisionCode+' nenalezeno. Řádek přeskočen.'+nxCrLf);
            mSkippedCard:= mPLMSCCode;
            continue;
          end;

          if NxIsEmptyOID(mTarif_ID) then
          begin
            mErrLog.Add('Řádek: '+IntToStr(i)+' - Tarifní třída '+mTarifName+' nenalezena. Řádek přeskočen.'+nxCrLf);
            mSkippedCard:= mPLMSCCode;
            continue;
          end;



          mBO:= mOS.CreateObject(Class_PLMRoutine);
          try
            if NxIsEmptyOID(mTPV_ID) then begin
              mBO.New;
              mBO.Prefill;
            end else begin
              mBO.Load(mTPV_ID, nil);
            end;
            mBO.SetFieldValueAsString('StoreCard_ID', mPLMSC_ID);
            mBO.SetFieldValueAsString('Name', mBO.GetFieldValueAsString('StoreCard_ID.Name'));
            mBO.SetFieldValueAsString('RoutineType_ID', mRoutineType_ID);    //Kdyžtak změnit za konkrétní     U - univerzální
            mBO.SetFieldValueAsString('QUnit', mBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
            mTPVNote:= NxSearchReplace(mTPVNote, '#CHR10#', Chr(10), [srAll]);
            mTPVNote:= NxSearchReplace(mTPVNote, '#CHR13#', Chr(13), [srAll]);
            mBo.SetFieldValueAsString('Note', mTPVNote);
            mRows:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
            if mRows.Count > 0 then begin
              for j:= 0 to mRows.Count -1 do begin
                mRows.BusinessObject[j].MarkForDelete;
              end;
            end;
          except
            mErrLog.Add('Řádek '+IntToStr(i)+' - '+mPLMSCCode+ ' - Chyba: '+ExceptionMessage);
            mBO.Free;
            mBO:= nil;
            mPLMSCCode:= '';
            continue;
          end;
        end;
        try
          mRow:= mRows.AddNewObject;
          mRow.Prefill;
          mRow.SetFieldValueAsInteger('PosIndex', StrToInt(mOperationIndex));
          mRow.SetFieldValueAsString('Title', mOperation);
          mDescription:= NxSearchReplace(mDescription, '#CHR10#', Chr(10), [srAll]);
          mDescription:= NxSearchReplace(mDescription, '#CHR13#', Chr(13), [srAll]);
          mRow.SetFieldValueAsString('Note', mDescription);
          if NxIBStrToFloat(mTAC) > 0 then mRow.SetFieldValueAsFloat('TAC', NxIBStrToFloat(mTAC));
          if NxIBStrToFloat(mTBC) > 0 then mRow.SetFieldValueAsFloat('TBC', NxIBStrToFloat(mTBC));
          mRow.SetFieldValueAsBoolean('Batch', True);
          mRow.SetFieldValueAsBoolean('Finished', StrToBool(mFinished));
          mRow.SetFieldValueAsInteger('TACUnit', 1);
          mRow.SetFieldValueAsString('SalaryClass_ID', '1000000101');   // sazba 0,-            mTarifName
          mRow.SetFieldValueAsString('WorkPlace_ID', mWorkPlace_ID);     //mWorkPlace_ID

          if not(NxIsBlank(mPictureIDs)) then begin
            mPictureRows:= mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('Rows'));
            for j:= 0 to mPicturePipe -1 do begin
              mPicID:= CdTokenEx(mPictureIDs, '|');
              if not(NxIsEmptyOID(mPicID)) then begin
                mPicture:= mPictureRows.AddNewObject;
                mPicture.Prefill;
                mPicture.SetFieldValueAsString('PLMPicture_ID', ImportImage(mOS, mPicID));
              end;
            end;
          end;

          if not(NxIsBlank(mMatIDs)) then begin
            mMatRows:= mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('Materials'));
            for k:= 0 to mMatPipe -1 do begin
              mMaterialCode:= CdTokenEx(mMatIDs, '|');
              mMaterial_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM StoreCards WHERE Hidden=''N'' '+cSQL_X_AKTIVNI+' AND Code='+QuotedStr(mMaterialCode));
              if not(NxIsEmptyOID(mMaterial_ID)) then begin
                mMat:= mMatRows.AddNewObject;
                mMat.Prefill;
                mMat.SetFieldValueAsString('StoreCard_ID', mMaterial_ID);
                mMat.SetFieldValueAsBoolean('AllQuantity', false);
              end;
            end;
          end;

          //NxShowSimpleMessage(mname, mSite);

          if (mNextCard <> mPLMSCCode) and (i <= mList.Count) then begin
            mTPVBO_ID:= mBO.OID;
            mBO.Save;
            //NxShowSimpleMessage('mBO.saved', mSite);
            mBO.Free;
            mBO:= nil;
            mPLMSCCode:= '';
          end;
          ProgressSetPos(i);
        except
          mErrLog.Add('Řádek: '+IntToStr(i)+' - skladová karta '+mPLMSCCode+' '+ExceptionMessage);
          mBO.Free;
          mBO:= nil;
          mPLMSCCode:= '';
          continue;
        end;
      end;
      if mErrLog.Count > 0 then begin
        NxShowEditorSite(NxCreateContext(mOS), mErrLog.Text, True);
      end;
    finally
      ProgressDispose();
      mOpenDlg:= nil;
      mOpenDlg.Free;
      mList.Free;
      mErrLog.Free;
      TDynSiteForm(mSite).RefreshData;
      TDynSiteForm(mSite).ActiveDataSet.SeekID(mTPVBO_ID);
    end;
  end;
end;

function GetOrCreatePLMWorkPlaceID(AOS:TNxCustomObjectSpace; ACode, AName, ADivision_ID: string; AHourlyRate: Extended): string;
var
  mBO: TNxCustomBusinessObject;
  mWorkPlace_ID: string;
begin
  mWorkPlace_ID:= AOS.SQLSelectFirstAsString('SELECT ID FROM PLMWorkPlaces WHERE Hidden = ''N'' AND Code = '+QuotedStr(ACode));
  if NxIsEmptyOID(mWorkPlace_ID) then begin
    mBO:= AOS.CreateObject(Class_PLMWorkPlace);
    try
      mBO.New;
      mBO.Prefill;
      mBO.SetFieldValueAsString('Code', ACode);
      mBO.SetFieldValueAsString('Name', AName);
      mBO.SetFieldValueAsString('Division_ID', ADivision_ID);
      mBO.SetFieldValueAsFloat('HourlyRate', AHourlyRate);
      mBO.Save;
      mWorkPlace_ID:= mBO.OID;
      NxShowSimpleMessage(mWorkPlace_ID, nil);
    finally
      mBO.Free;
    end;
  end;
  Result:= mWorkPlace_ID;
end;


begin
end.