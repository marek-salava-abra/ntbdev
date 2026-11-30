procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Prohlídky/revize';
  mAction.Items.Add('Prohlídky/revize');
  mAction.Items.Add('Provedené prohlídky/revize');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Zobrazí data';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ShowData;

  {mAction2 := Self.GetNewMultiAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Generovat revizi';
  mAction2.Items.Add('Generovat revize');
  mAction2.Hint := 'Vygeneruje prohlídky dle výběru';
  mAction2.Category := 'tabList';
  mAction2.OnExecuteItem := @Generate; }
end;

Procedure Generate(Sender:tcomponent;Index:integer);
var
 mSite:TSiteForm;
 mList,mStr:TStringList;
 mBO, mNewBO:TNxCustomBusinessObject;
 i:Integer;
 mAOle,mRoll,_ss : Variant;
begin
  mSite:=TComponent(Sender).DynSite;
  mBO:=TDynSiteForm(mSite).CurrentObject;
  if Assigned(mBO) then begin
        mStr:=TStringList.create;
        mList:=TStringList.create;
        msite.BaseObjectSpace.SQLSelect('Select id from defrolldata where clsid=''2AYTITELSLWO50TBRM2XMVFC1O'' and hidden=''N'' ',mStr);
        mAOle := GetAbraOLEApplication;
        mRoll := mAOle.GetRoll('1R4EHNHZXMG4VFGDRENK0K4XQG',0);
        mRoll.Params.Add('_Allowed=' + mStr.Text);
        _ss := mAOle.CreateStrings;
        mRoll.MultiSelectDialog(True, _ss);
        mList.Text:=_ss.text;
     for i:=0 to mList.count-1 do begin
         mNewBO:=mSite.BaseObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
         mNewBO.New;
         mNewBO.SetFieldValueAsString('Code',mBO.GetFieldValueAsString('PersonalNumber'));
         mNewBO.SetFieldValueAsString('Name',mBO.GetFieldValueAsString('LastAndFirstName'));
         mNewBO.SetFieldValueAsString('X_Selected_ID',mbo.OID);
         mNewBO.SetFieldValueAsString('X_RevisionType_ID',mList.Strings[i]);
         mNewBO.SetFieldValueAsInteger('X_SelectedType',2);
         mNewBO.SetFieldValueAsBoolean('X_GenerateNext',true);
         mNewBO.Save;
         mNewBO.free;

     end;
    NxShowSimpleMessage('Vygenerováno',mSite);
  end;
end;

Procedure ShowData(Sender:tcomponent;Index:integer);
var
 mSite:TSiteForm;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mSite:=TComponent(Sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   if Index=0 then begin
     mList:=TStringList.Create;
     mbo.ObjectSpace.SQLSelect(format('select id from defrolldata where X_Selected_ID=''%s'' and X_SelectedType=2 ',[mbo.OID]),mList);
     for i:=0 to mlist.Count-1 do mList.Strings[i]:=QuotedStr(mlist.Strings[i]);
     if mlist.count>0 then
     TDynSiteForm(mSite).ShowSite('MUMU1ZHTUMNOJ0WDLC5VGK2JTW',false,'FilterByUserDynSQLCondition;A.ID in ('+mList.CommaText+')') else
     NxShowSimpleMessage('Dlouhodobý majetek '+mbo.DisplayName+' nemá žádnou aktivní prohlídku',msite);
   end;
   if Index=1 then begin
     mList:=TStringList.Create;
     mbo.ObjectSpace.SQLSelect(format('select id from defrolldata where X_Selected_ID=''%s'' and X_SelectedType=2 ',[mbo.OID]),mList);
     for i:=0 to mlist.Count-1 do mList.Strings[i]:=QuotedStr(mlist.Strings[i]);
     if mlist.count>0 then
     TDynSiteForm(mSite).ShowSite('OYC0P3TDDY1ORIJO2SKTP2KZKG',false,'QueryByUserDynSQLCondition;A.X_Revision_ID in ('+mList.CommaText+')') else
      NxShowSimpleMessage('Dlouhodobý majetek '+mbo.DisplayName+' nemá žádnou provedenou prohlídku',msite);
   end;
 end;
end;

begin
end.