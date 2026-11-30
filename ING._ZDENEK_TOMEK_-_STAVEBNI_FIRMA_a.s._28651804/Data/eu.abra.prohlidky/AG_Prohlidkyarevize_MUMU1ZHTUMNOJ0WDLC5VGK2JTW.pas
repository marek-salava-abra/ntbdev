uses '.fce', '.dlg';


procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2, mAction3, mAction4: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Nový s připojením';
  mAction.Items.Add('Připojení osoby');
  mAction.Items.Add('Připojení DM');
  mAction.Items.Add('Připojení DrM');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede založení a připojení osoby nebo majetku k prohlídce/revizi';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @SetConnection;

  mAction2 := Self.GetNewMultiAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Ukončení prohlídky/revize';
  mAction2.Items.Add('Ukončení prohlídky/revize');
  mAction2.Items.Add('Zobrazí aktivity');
  mAction2.Hint := 'Provede ukončení aktivity, nebo zrušení aktivity';
  mAction2.Category := 'tabList';
  mAction2.OnExecuteItem := @ActivityActions;

  mAction3 := Self.GetNewMultiAction;
  mAction3.ShowControl := True;
  mAction3.ShowMenuItem := True;
  mAction3.Caption := 'Import z CSV';
  mAction3.Items.Add('Import z CSV');
  mAction3.Hint := 'provede import od 2. řádku, první počítá hlavičkový';
  mAction3.Category := 'tabList';
  mAction3.OnExecuteItem := @ImportData;


  mAction4 := Self.GetNewMultiAction;
  mAction4.ShowControl := True;
  mAction4.ShowMenuItem := True;
  mAction4.Caption := 'Zobrazit dokument';
  mAction4.Items.Add('Zobrazit dokument');
  mAction4.Hint := 'Zobrazit dokument';
  mAction4.Category := 'tabList';
  mAction4.OnExecuteItem := @Explorer;


end;

Procedure Explorer(Sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mPath:String;
begin
  mSite:=TComponent(Sender).BusRollSite;
  mBO:=TBusRollSiteForm(mSite).CurrentObject;
  if Assigned(mBO) then begin
   if not(NxIsBlank(mbo.GetFieldValueAsString('X_RevisionType_ID.X_Text'))) then begin
    mPath:=mbo.GetFieldValueAsString('X_RevisionType_ID.X_Text');
    ShellAPI.Execute('open',mPath,'','');
   end;
  end;
end;

Procedure SetConnection(Sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mAgenda: Variant;
 mOLE: Variant;
 mSelectedID, mCreatedID, mQuery, mRevisionID, mObjectID, mName: String;
 mBO, mSelectedBO:TNxCustomBusinessObject;
 mLastRevisionDate, mNextRevisionDate:Extended;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mOle:=GetAbraOLEApplication;
 mCreatedID:='';
 mSelectedID:='';
 mRevisionID:='';
 mObjectID:='';
 mLastRevisionDate:=0;
 mNextRevisionDate:=0;
 if index=0 then begin
   mAgenda:=mOLE.GetAgenda('NDC2EX0BUJD13ACP03KIU0CLP4');
   mQuery:='FilterByUserDynSQLCondition;(A.IsEmployee='+QuotedStr('A')+')';
   mSelectedID:=mAgenda.SingleSelect2(mQuery,'');
   if not(NxIsEmptyOID(mSelectedID)) then begin
     mSelectedBO:=mSite.BaseObjectSpace.CreateObject(Class_Person);
     mSelectedBO.Load(mSelectedID,nil);
     mName:=mSelectedBO.GetFieldValueAsString('LastAndFirstName');
     if GetDataForRevision(mSite,mName,mRevisionID,mObjectID,mLastRevisionDate,mNextRevisionDate) then begin
       mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
       mbo.New;
       mBO.SetFieldValueAsString('Code',mSelectedBO.GetFieldValueAsString('PersonalNumber'));
       mBO.SetFieldValueAsString('Name',mSelectedBO.GetFieldValueAsString('LastAndFirstName'));
       mBO.SetFieldValueAsString('X_Selected_ID',mSelectedID);
       mBO.SetFieldValueAsString('X_Person_ID',mBO.GetFieldValueAsString('X_Selected_ID'));
       mBO.SetFieldValueAsInteger('X_SelectedType',1);
       mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
       mBO.SetFieldValueAsDateTime('X_LastRevisionDate', mLastRevisionDate);
       mBO.SetFieldValueAsDateTime('X_NextRevisionDate', mNextRevisionDate);
       mBO.SetFieldValueAsString('X_RevisionType_ID',mRevisionID);
       //NxShowSimpleMessage(FloatToStr(mNextRevisionDate)+'   '+IntToStr(trunc(mBO.GetFieldValueAsFloat('X_RevisionType_ID.X_PeriodInMonth'))),mSite);
       if mNextRevisionDate=0 then mBO.SetFieldValueAsDateTime('X_NextRevisionDate',NxIncMonth(mLastRevisionDate,trunc(mBO.GetFieldValueAsFloat('X_RevisionType_ID.X_PeriodInMonth'))));
       mBO.SetFieldValueAsString('X_Object_ID', mObjectID);
       mBO.Save;
       mCreatedID:=mbo.OID;
       mbo.free;
     end;
     mSelectedBO.Free;
   end;
 end;
 if index=1 then begin
   mAgenda:=mOLE.GetAgenda('K0CPO0X11NEL314Z00C5PPZRR4');
   mSelectedID:=mAgenda.SingleSelect2('QueryByUserDynSQLCondition;','');
   if not(NxIsEmptyOID(mSelectedID)) then begin
     mSelectedBO:=mSite.BaseObjectSpace.CreateObject(Class_AssetCard);
     mSelectedBO.Load(mSelectedID,nil);
     mName:=mSelectedBO.GetFieldValueAsString('InventoryNr')+' '+mSelectedBO.GetFieldValueAsString('Name');
     if GetDataForRevision(mSite,mName,mRevisionID,mObjectID,mLastRevisionDate,mNextRevisionDate) then begin
       mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
       mbo.New;
       mBO.SetFieldValueAsString('Code',mSelectedBO.GetFieldValueAsString('InventoryNr'));
       mBO.SetFieldValueAsString('Name',mSelectedBO.GetFieldValueAsString('Name'));
       mBO.SetFieldValueAsString('X_Selected_ID',mSelectedID);
       mBO.SetFieldValueAsInteger('X_SelectedType',2);
       mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
       mBO.SetFieldValueAsDateTime('X_LastRevisionDate', mLastRevisionDate);
       mBO.SetFieldValueAsDateTime('X_NextRevisionDate', mNextRevisionDate);
       mBO.SetFieldValueAsString('X_RevisionType_ID',mRevisionID);
       if mNextRevisionDate=0 then mBO.SetFieldValueAsDateTime('X_NextRevisionDate',NxIncMonth(mLastRevisionDate,trunc(mBO.GetFieldValueAsFloat('X_RevisionType_ID.X_PeriodInMonth'))));
       mBO.SetFieldValueAsString('X_Object_ID', mObjectID);
       mBO.Save;
       mCreatedID:=mbo.OID;
       mbo.free;
     end;
     mSelectedBO.Free;
   end;
 end;
 if index=2 then begin
   mAgenda:=mOLE.GetAgenda('4M4R1JFNBREL31ME00C5PPBIWO');
   mSelectedID:=mAgenda.SingleSelect2('QueryByUserDynSQLCondition;','');
   if not(NxIsEmptyOID(mSelectedID)) then begin
     mSelectedBO:=mSite.BaseObjectSpace.CreateObject(Class_SmallAssetCard);
     mSelectedBO.Load(mSelectedID,nil);
     mName:=mSelectedBO.GetFieldValueAsString('InventoryNr')+' '+mSelectedBO.GetFieldValueAsString('Name');
     if GetDataForRevision(mSite,mName,mRevisionID,mObjectID,mLastRevisionDate,mNextRevisionDate) then begin
       mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
       mbo.New;
       mBO.SetFieldValueAsString('Code',mSelectedBO.GetFieldValueAsString('InventoryNr'));
       mBO.SetFieldValueAsString('Name',mSelectedBO.GetFieldValueAsString('Name'));
       mBO.SetFieldValueAsString('X_Selected_ID',mSelectedID);
       mBO.SetFieldValueAsInteger('X_SelectedType',3);
       mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
       mBO.SetFieldValueAsDateTime('X_LastRevisionDate', mLastRevisionDate);
       mBO.SetFieldValueAsDateTime('X_NextRevisionDate', mNextRevisionDate);
       mBO.SetFieldValueAsString('X_RevisionType_ID',mRevisionID);
       if mNextRevisionDate=0 then mBO.SetFieldValueAsDateTime('X_NextRevisionDate',NxIncMonth(mLastRevisionDate,trunc(mBO.GetFieldValueAsFloat('X_RevisionType_ID.X_PeriodInMonth'))));
       mBO.SetFieldValueAsString('X_Object_ID', mObjectID);
       mBO.Save;
       mCreatedID:=mbo.OID;
       mbo.free;
     end;
     mSelectedBO.Free;
   end;
 end;
 TBusRollSiteForm(mSite).RefreshData;
 TBusRollSiteForm(mSite).ShowSite(Site_UserRollSite_MUMU1ZHTUMNOJ0WDLC5VGK2JTW,true,'FilterByUserDynSQLCondition;A.ID='+QuotedStr(mCreatedID));
end;

Procedure ActivityActions(sender:TComponent; Index:integer);
var
 mSite:TSiteForm;
 mBO, mActivityBO:TNxCustomBusinessObject;
 mList:TStringList;
 mOS:TNxCustomObjectSpace;
 mLastRevDate, mDate:Extended;
 mResult:Integer;
begin
  mSite:=TComponent(sender).BusRollSite;
  mBO:=TBusRollSiteForm(msite).CurrentObject;
  mList:=TStringList.Create;
  if Assigned(mBO) then begin
     mOS:=mbo.ObjectSpace;
     if Index=0 then begin
       mOS.SQLSelect(format('select id from crmactivities where x_revision_id=''%s'' and status=1 ', [mbo.OID]),mList);
       if mlist.Count>0 then begin
           mActivityBO:=mos.CreateObject(Class_CRMActivity);
           mActivityBO.Load(mList.strings[0],nil);
           if NxMessageBox('Dotaz', 'Přejete si ukončit aktivitu '+mActivityBO.DisplayName+'?', mdConfirm, mdbYesNo, 1, nil, False, mSite.GetSiteAppForm) = mrYes then begin
            GetDate(msite,mdate,mresult);
            if mResult=1 then begin
              mActivityBO.SetFieldValueAsDateTime('RealEnd$DATE', trunc(mDate));
              mActivityBO.SetFieldValueAsInteger('Status',2);
              mActivityBO.save;
            end;
           end;
           mActivityBO.free;
       end;
     end;

   if Index=1 then begin
     TBusRollSiteForm(mSite).ShowSite('OYC0P3TDDY1ORIJO2SKTP2KZKG',false,'QueryByUserDynSQLCondition;A.X_Revision_ID ='+QuotedStr(mBO.OID));
   end;
    TBusRollSiteForm(mSite).RefreshData;
    TBusRollSiteForm(mSite).DataSet.SeekID(mbo.OID);
  end;
end;

procedure ImportData(sender:TComponent);
var
 mlist:TStringList;
 mopenDLG:TOpenDialog;
 msite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 i, mTrida:integer;
 mCode,mNazev,mObjekt,mKodRevize, mNazevRevize, mPosledniDatum, mNasledneDatum:string;
 mSelectedID:string;
 mBO, mSelectedBO:TNxCustomBusinessObject;
begin
  msite:=TComponent(sender).BusRollSite;
  mOS:=msite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        for i:=0 to mlist.count-1 do begin
          mTrida:=StrToInt(NxTrapStr(mlist.strings[i],';'));
          mCode:=NxTrapStr(mlist.strings[i],';');
          mNazev:=NxTrapStr(mlist.strings[i],';');
          mObjekt:=NxTrapStr(mlist.strings[i],';');
          mKodRevize:=NxTrapStr(mlist.strings[i],';');
          mNazevRevize:=NxTrapStr(mlist.strings[i],';');
          mPosledniDatum:=NxTrapStr(mlist.strings[i],';');
          mNasledneDatum:=NxTrapStr(mlist.strings[i],';');
          if mTrida=1 then begin
            mSelectedID:=GetPersonID(mOS,mCode);
            if not(NxIsEmptyOID(mSelectedID)) then begin
             mSelectedBO:=mSite.BaseObjectSpace.CreateObject(Class_Person);
             mSelectedBO.Load(mSelectedID,nil);
             mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
             mbo.New;
             mBO.SetFieldValueAsString('Code',mSelectedBO.GetFieldValueAsString('PersonalNumber'));
             mBO.SetFieldValueAsString('Name',mSelectedBO.GetFieldValueAsString('LastAndFirstName'));
             mBO.SetFieldValueAsString('X_Selected_ID',mSelectedID);
             mBO.SetFieldValueAsInteger('X_SelectedType',1);

             if not(nxisblank(mNasledneDatum)) then begin

             mBO.SetFieldValueAsDateTime('X_NextRevisionDate',StrToDate(mNasledneDatum));
             mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
             end;
             mBO.SetFieldValueAsString('X_RevisionType_ID',GetRevisionType_ID(mOS, mKodRevize));
             mBO.Save;
             mbo.free;
             mSelectedBO.Free;
           end;
          end;
         if mTrida=2 then begin
           mSelectedID:=GetAssetID(mOS,mCode);
           if not(NxIsEmptyOID(mSelectedID)) then begin
             mSelectedBO:=mSite.BaseObjectSpace.CreateObject(Class_AssetCard);
             mSelectedBO.Load(mSelectedID,nil);
             mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
             mbo.New;
             mBO.SetFieldValueAsString('Code',mSelectedBO.GetFieldValueAsString('InventoryNr'));
             mBO.SetFieldValueAsString('Name',mSelectedBO.GetFieldValueAsString('Name'));
             mBO.SetFieldValueAsString('X_Selected_ID',mSelectedID);
             mBO.SetFieldValueAsInteger('X_SelectedType',2);
             mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
             if not(nxisblank(mNasledneDatum)) then mBO.SetFieldValueAsDateTime('X_NextRevisionDate',StrToDate(mNasledneDatum));
             mBO.SetFieldValueAsString('X_RevisionType_ID',GetRevisionType_ID(mOS, mKodRevize));
             mBO.Save;
             mbo.free;
             mSelectedBO.Free;
           end;
         end;
         if mTrida=3 then begin
           mSelectedID:=GetSmallAssetID(mOS,mCode);
           if not(NxIsEmptyOID(mSelectedID)) then begin
             mSelectedBO:=mSite.BaseObjectSpace.CreateObject(Class_SmallAssetCard);
             mSelectedBO.Load(mSelectedID,nil);
             mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
             mbo.New;
             mBO.SetFieldValueAsString('Code',mSelectedBO.GetFieldValueAsString('InventoryNr'));
             mBO.SetFieldValueAsString('Name',mSelectedBO.GetFieldValueAsString('Name'));
             mBO.SetFieldValueAsString('X_Selected_ID',mSelectedID);
             mBO.SetFieldValueAsInteger('X_SelectedType',3);
             mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
             if not(nxisblank(mNasledneDatum)) then mBO.SetFieldValueAsDateTime('X_NextRevisionDate',StrToDate(mNasledneDatum));
             mBO.SetFieldValueAsString('X_RevisionType_ID',GetRevisionType_ID(mOS, mKodRevize));
             mBO.Save;
             mbo.free;
             mSelectedBO.Free;
           end;
         end;
        if mTrida=0 then begin
             mBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
             mbo.New;
             mBO.SetFieldValueAsString('Code',mCode);
             mBO.SetFieldValueAsString('Name',mNazev);
             mBO.SetFieldValueAsInteger('X_SelectedType',0);
             mBO.SetFieldValueAsBoolean('X_GenerateNext',true);
             mBo.SetFieldValueAsString('X_Object_ID',GetObjectID(mOS,mObjekt));
             if not(nxisblank(mNasledneDatum)) then mBO.SetFieldValueAsDateTime('X_NextRevisionDate',StrToDate(mNasledneDatum));
             mBO.SetFieldValueAsString('X_RevisionType_ID',GetRevisionType_ID(mOS, mKodRevize));
             mBO.Save;
             mbo.free;

        end;
        end;
      finally
      End;
    end;
   finally
    TBusRollSiteForm(mSite).RefreshData;
   end;
end;




begin
end.