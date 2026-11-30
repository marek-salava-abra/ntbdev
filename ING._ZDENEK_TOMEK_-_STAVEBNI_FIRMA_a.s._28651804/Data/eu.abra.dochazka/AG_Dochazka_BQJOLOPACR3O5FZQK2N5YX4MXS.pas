uses 'eu.abra.dochazka.dialog';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Nový záznam';
  mAct.Category := 'tabList';
  mAct.OnExecute := @NewRecord;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Hromadná oprava';
  mAct.Category := 'tabList';
  mAct.OnExecute := @MassCorrect;

  for i:=0 to mAlist.Actioncount-1 do begin
   if mAlist.Actions[i].Name='actNew' then TMultiAction(mAlist.Actions[i]).Visible:=false;
  end;
end;

Procedure MassCorrect(Sender:tcomponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i, mResult:integer;
 mOS:TNxCustomObjectSpace;
 mBusOrder_ID, mDivision_ID:string;
 mWLLog:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=TStringList.Create;
 mDivision_ID:='';
 mBusOrder_ID:='';
 mResult:=0;
 TDynSiteForm(mSite).list.GetSelectedId(mList);
   if mList.Count>0 then begin
     if NxMessageBox('Dotaz', 'Přejete si opravit '+IntToStr(mlist.Count)+' záznamů?', mdConfirm, mdbYesNo, 1, nil, False, mSite.GetSiteAppForm) = mrYes then begin
        GetCorrectData(msite, mDivision_ID, mBusOrder_ID, mResult);
         if mResult=1 then begin
           for i:=0 to mList.count-1 do begin
             mWLLog:=mOS.CreateObject(Class_WLWorkLog);
             mWLLog.Load(mlist.Strings[i],nil);
              if not(NxIsEmptyOID(mDivision_ID)) then mWLLog.SetFieldValueAsString('Division_ID',mDivision_ID);
              if not(NxIsEmptyOID(mBusOrder_ID)) then mWLLog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
             mWLLog.save;
             mWLLog.free;
           end;
         end;
         TDynSiteForm(mSite).RefreshData;
     end;
   end;
 mlist.free;
end;

Procedure NewRecord(Sender:tcomponent);
var
 mSite:TSiteForm;
 mWLWorker_ID, mBusOrder_ID, mDivision_ID, mEntryType_ID, mNote, mParent_ID:String;
 mWLWorkLog, mUser:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mDate, mHourFrom, mHours:Extended;
 mList, mCheckList:TStringList;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mUser:=mos.CreateObject(Class_SecurityUser);
 mUSer.Load(NxGetActualUserID(mOS),nil);
 mWLWorker_ID:=mUser.GetFieldValueAsString('U_WLWorker_ID');
 if not(NxIsEmptyOID(mWLWorker_ID)) then mDivision_ID:=muser.GetFieldValueAsString('U_WLWorker_ID.Division_ID');
 if not(NxIsemptyOID(mWLWorker_ID)) then mParent_ID:=mUser.GetFieldValueAsString('U_WLWorker_ID.Superior_ID');
 {mBusOrder_ID:='';}
 mEntryType_ID:='';
 mNote:='';
 mHourFrom:=cHourFrom;
 if GetWLWorkLogData(mSite,mWLWorker_ID, mDivision_ID, mBusOrder_ID ,mDate,mHourFrom, mHours, mEntryType_ID, mNote, mParent_ID) then begin
  mCheckList:=TStringList.Create;
  {mOS.SQLSelect(Format('Select id from wlworklogs where worker_id=''%s'' and begindate$date>%s and  begindate$date<%s ',
                [mWLWorker_ID,IntToStr(Trunc(mDate)),NxSearchReplace(FormatFloat('0.00000',mDate+(mHours/24)),',','.',[srall])]),mCheckList);
  if mCheckList.count>0 then begin
   NxShowSimpleMessage('Duplicitní začátek',mSite);
   mCheckList.clear;
   exit;
  end;  }
  mCheckList.Clear;
  mOS.SQLSelect(Format('Select id from wlworklogs where worker_id=''%s'' and BeginDate$date<%s and  Enddate$date>%s ',
                [mWLWorker_ID,NxSearchReplace(FormatFloat('0.00000',mDate+mHourFrom+(mhours/24)),',','.',[srall]),NxSearchReplace(FormatFloat('0.00000',mDate+mHourFrom+(mhours/24)),',','.',[srall])]),mCheckList);
  if mCheckList.count>0 then begin
   NxShowSimpleMessage('Konec zapadá do další směny',mSite);
   mCheckList.clear;
   exit;
  end;
  mCheckList.free;
  if not(mDivision_ID='2000000101') then begin
   if not(NxIsEmptyOID(mEntryType_ID)) then begin
     mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
     mWLWorkLog.new;
     mWLWorkLog.Prefill;
     mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
     mWLWorkLog.SetFieldValueAsString('EntryType_ID',mEntryType_ID);
     mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+mHourFrom);
     mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+roundhours(mHourFrom+(mHours/24)));
     mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));

     mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
     mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
     if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.01 then
     mWLWorkLog.Save;
     mWLWorkLog.free;


   end;
   if NxIsEmptyOID(mEntryType_ID) then begin
     if ((mHourFrom+(mHours/24))<cLunchPauseFrom+cSpare) or (mHourFrom>cLunchPauseTo) then begin
     mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
     mWLWorkLog.new;
     mWLWorkLog.Prefill;
     mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
     mWLWorkLog.SetFieldValueAsString('EntryType_ID','1000000000');
     mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+mHourFrom);
     mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+roundhours(mHourFrom+(mHours/24)));
     //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',mHours);
     mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
     mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
     mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
     if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.01 then mWLWorkLog.Save;
     mWLWorkLog.free;
     end else begin
      if ((mHourFrom+(mHours/24))>cLunchPauseFrom+cspare) then begin
          // před obědem
          mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
          mWLWorkLog.new;
          mWLWorkLog.Prefill;
          mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
          mWLWorkLog.SetFieldValueAsString('EntryType_ID','1000000000');
          mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+mHourFrom);
          mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+cLunchPauseFrom);
          //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',cLunchPauseFrom-mHourFrom);
          mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
          mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
          mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
          mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
          if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
          mWLWorkLog.free;
          // oběd
          mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
          mWLWorkLog.new;
          mWLWorkLog.Prefill;
          mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
          mWLWorkLog.SetFieldValueAsString('EntryType_ID','2000000000');
          mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+cLunchPauseFrom);
          mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+cLunchPauseTo);
          //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',0.5);
          mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
          mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
          mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
          if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
          mWLWorkLog.free;

          // po obědě
          mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
          mWLWorkLog.new;
          mWLWorkLog.Prefill;
          mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
          mWLWorkLog.SetFieldValueAsString('EntryType_ID','1000000000');
          mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+cLunchPauseTo);
          mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+roundhours(mHourFrom+(mHours/24)+(0.5/24)));
          //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',mHourFrom+(mHours/24)-cLunchPauseTo);
          mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
          mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
          mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
          mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
          if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
          mWLWorkLog.free;
      end;
     end;
    end;
    end;

   if (mDivision_ID='2000000101') then begin
   if not(NxIsEmptyOID(mEntryType_ID)) then begin
     mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
     mWLWorkLog.new;
     mWLWorkLog.Prefill;
     mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
     mWLWorkLog.SetFieldValueAsString('EntryType_ID',mEntryType_ID);
     mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+mHourFrom);
     mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+RoundHours(mHourFrom+(mHours/24)));
     //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',mHours);
     mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
     mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
     mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
     if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
     mWLWorkLog.free;


   end;
   if NxIsEmptyOID(mEntryType_ID) then begin
     if ((mHourFrom+(mHours/24))<cLunchPauseFrom2+cspare) or (mHourFrom>cLunchPauseTo2) then begin
     mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
     mWLWorkLog.new;
     mWLWorkLog.Prefill;
     mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
     mWLWorkLog.SetFieldValueAsString('EntryType_ID','1000000000');
     mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+mHourFrom);
     mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+mHourFrom+(mHours/24));
     //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',mHours);
     mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
     mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
     mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
     if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
     mWLWorkLog.free;
     end else begin
      if ((mHourFrom+(mHours/24))>cLunchPauseFrom2+cspare) then begin
          // před obědem
          mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
          mWLWorkLog.new;
          mWLWorkLog.Prefill;
          mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
          mWLWorkLog.SetFieldValueAsString('EntryType_ID','1000000000');
          mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+mHourFrom);
          mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+cLunchPauseFrom2);
          //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',cLunchPauseFrom-mHourFrom);
          mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
          mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
          mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
          mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
          if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
          mWLWorkLog.free;
          // oběd
          mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
          mWLWorkLog.new;
          mWLWorkLog.Prefill;
          mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
          mWLWorkLog.SetFieldValueAsString('EntryType_ID','2000000000');
          mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+cLunchPauseFrom2);
          mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+cLunchPauseTo2);
          //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',1);
          mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
          mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
          mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
          if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
          mWLWorkLog.free;

          // po obědě
          mWLWorkLog:=mOS.CreateObject(Class_WLWorkLog);
          mWLWorkLog.new;
          mWLWorkLog.Prefill;
          mWLWorkLog.SetFieldValueAsString('Worker_ID',mWLWorker_ID);
          mWLWorkLog.SetFieldValueAsString('EntryType_ID','1000000000');
          mWLWorklog.SetFieldValueAsDateTime('BeginDate$DATE',mdate+cLunchPauseTo2);
          mWLWorklog.SetFieldValueAsDateTime('EndDate$DATE',mdate+RoundHours(mHourFrom+(mHours/24)+(0.5/24)));
          //mWLWorkLog.SetFieldValueAsFloat('DurationInHours',mHourFrom+(mHours/24)+(1/24)-cLunchPauseTo2);
          mWLWorkLog.SetFieldValueAsFloat('DurationInHours',24*(mWLWorkLog.GetFieldValueAsDateTime('EndDate$Date')-mWLWorkLog.GetFieldValueAsDateTime('BeginDate$Date')));
          mWLWorklog.SetFieldValueAsString('Division_ID',mDivision_ID);
          mWLWorklog.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
          mWLWorkLog.SetFieldValueAsString('U_Note',mNote);
          if mWLWorkLog.GetFieldValueAsFloat('DurationInHours')>0.1 then mWLWorkLog.Save;
          mWLWorkLog.free;
      end;
     end;
    end;
    end;

     TDynSiteForm(mSite).RefreshData;
 end;
end;

Function RoundHours(aEntry:extended):extended;
var
 mResult:extended;
begin
  mResult:=aEntry*24;
  mResult:=NxRoundByValue(mresult,ctArithmetic,0.25);
  Result:=mResult/24;
end;

begin
end.