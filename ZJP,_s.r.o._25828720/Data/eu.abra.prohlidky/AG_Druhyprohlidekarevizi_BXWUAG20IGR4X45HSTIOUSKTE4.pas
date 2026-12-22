procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2, mAction3, mAction4: TMultiAction;
begin


  mAction3 := Self.GetNewMultiAction;
  mAction3.ShowControl := True;
  mAction3.ShowMenuItem := True;
  mAction3.Caption := 'Import z XML';
  mAction3.Items.Add('Import z XML');
  mAction3.Hint := 'provede import';
  mAction3.Category := 'tabList';
  mAction3.OnExecuteItem := @ImportData;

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
 mXMLHead:TNxScriptingXMLWrapper;
begin
  msite:=TComponent(sender).BusRollSite;
  mOS:=msite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.LoadFromFile(mOpenDlg.FileName);
        for i:=0 to mXMLHead.getElementsCountInArray('prohlidka')-1 do begin
             mBO:=mSite.BaseObjectSpace.CreateObject('2AYTITELSLWO50TBRM2XMVFC1O');
             mbo.New;
             mBO.SetFieldValueAsString('Code',mXMLHead.getElementAsString('prohlidka['+inttostr(i)+'].code'));
             mBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('prohlidka['+inttostr(i)+'].Name'));
             mBo.SetFieldValueAsString('X_GroupCode',mXMLHead.getElementAsString('prohlidka['+inttostr(i)+'].GroupCode'));
             mBo.SetFieldValueAsFloat('X_PeriodInMonth',mXMLHead.getElementAsFloat('prohlidka['+inttostr(i)+'].PeriodInMonth'));
             mBo.SetFieldValueAsInteger('X_DaysBefore',mXMLHead.getElementAsInteger('prohlidka['+inttostr(i)+'].DaysBefore'));
             mBO.SetFieldValueAsString('X_Note',mXMLHead.getElementAsString('prohlidka['+inttostr(i)+'].Note'));
             mbo.save;
             mbo.free;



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