uses 'eu.polmarkus.sc.ParseData', 'eu.polmarkus.sc.Progress';

{procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import karet';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end; }

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mMenuLinkBO, mSupplierBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mUnit:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mNazev,mNIP,mValuta,mPSC,mObec,mUlica,mCislo_domu,mSupplier_ID,mStoreCard_ID, mSMIL_ID:string;
 mIndex, mLevel4, mLevel3, mLevel1, mLevel2:string;
 mMenuItem_ID4, mMenuItem_ID3, mMenuItem_ID2, mMenuItem_ID1, mIndexPl, mPLName, mPLhurt, mEAN:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        //mParams := ParseData(mlist);
        j:=mList.count;
        try
           ProgressInit(mSite, 'Import karet...', j);
           for i := 1 to j - 1 do begin
            mIndex:=NxTrapStr(mlist.strings[i],';');
            mLevel4:=NxTrapStr(mlist.strings[i],';');
            mLevel3:=NxTrapStr(mlist.strings[i],';');
            mLevel2:=NxTrapStr(mlist.strings[i],';');
            mLevel1:=NxTrapStr(mlist.strings[i],';');
            mIndexPL:=NxTrapStr(mlist.strings[i],';');
            mPlName:=NxTrapStr(mlist.strings[i],';');
            mPLhurt:=NxTrapStr(mlist.strings[i],';');
            mEAN:=AnsiLeftStr(NxSearchReplace(NxTrim(NxTrapStr(mlist.strings[i],';'),' '),' ','',[srAll]),14);
            //if not(NxIsBlank(mEAN)) then begin
            mStoreCard_ID:=GetStoreCard_ID(mOS,mIndexPl);

            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
               mMenuItem_ID1:=GetMenu3_ID(mOS,mIndex);
               if not(NxIsBlank(mMenuItem_ID1)) then begin
                  mSMIL_ID:=GetSMIL_ID(mOS, mStoreCard_ID,mMenuItem_ID1);
                  if NxIsEmptyOID(mSMIL_ID) then begin
                    mMenuLinkBO:=mOS.CreateObject(Class_StoreCardMenuItemLink);
                    mMenuLinkBO.New;
                    mMenuLinkBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                    mMenuLinkBO.SetFieldValueAsString('StoreMenuItem_ID',mMenuItem_ID1);
                    mMenuLinkBO.SetFieldValueAsBoolean('IsBasicLink',false);
                    mMenuLinkBO.save;
                    mMenuLinkBO.free;
                  end;
               end;
             if not(NxIsBlank(mPLhurt)) then begin
               mSMBO:=mOS.CreateObject(Class_StoreCard);
               mSMBO.Load(mStoreCard_ID,nil);
               mSMBo.SetFieldValueAsString('X_PL_Hu',mPLhurt);
               {if NxIsBlank(mSMBO.GetFieldValueAsString('EAN')) then begin
                mUnits:=mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('StoreUnits'));
                for k:=0 to mUnits.count-1 do begin
                  if mUnits.BusinessObject[k].GetFieldValueAsString('Code')=msmbo.GetFieldValueAsString('MainUnitCode') then mUnits.BusinessObject[k].SetFieldValueAsString('EAN',mEAN);
                end;
                mSMBO.SetFieldValueAsString('EAN',mEAN);
                mSMBO.Save;
               end;}
               mSMBO.Save;
               mSMBO.free;
              end;
            //end;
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
  end;

end;
begin
end.