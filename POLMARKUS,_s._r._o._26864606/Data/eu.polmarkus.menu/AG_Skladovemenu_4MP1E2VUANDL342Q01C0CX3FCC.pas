uses 'eu.polmarkus.menu.ParseData', 'eu.polmarkus.menu.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import Menu';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mFirmBO, mbankBO:TNxCustomBusinessObject;
 mPLRows:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mNazev,mNIP,mValuta,mPSC,mObec,mUlica,mCislo_domu,mCislo_bytu,mProvoz:string;
 mIndex, mLevel4, mLevel3, mLevel1, mLevel2:string;
 mMenuItem_ID4, mMenuItem_ID3, mMenuItem_ID2, mMenuItem_ID1:string;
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
           ProgressInit(mSite, 'Import firem...', j);
           for i := 1 to j - 1 do begin
            mIndex:=NxTrapStr(mlist.strings[i],';');
            mLevel4:=NxTrapStr(mlist.strings[i],';');
            mLevel3:=NxTrapStr(mlist.strings[i],';');
            mLevel2:=NxTrapStr(mlist.strings[i],';');
            mLevel1:=NxTrapStr(mlist.strings[i],';');
            mMenuItem_ID1:=GetOrCreateMenu1(mOS,mLevel1);
            mMenuItem_ID2:=GetOrCreateMenu23(mOS,mLevel2, mMenuItem_ID1);
            mMenuItem_ID3:=GetOrCreateMenu23(mOS,mLevel3, mMenuItem_ID2);
            mMenuItem_ID4:=GetOrCreateMenu4(mOS,mLevel4, mMenuItem_ID3,mIndex);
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