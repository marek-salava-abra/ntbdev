uses 'eu.vpo.constants.const';

const
 cBusCLSID = 'K2WTYL304VD13ACL03KIU0CLP4';
procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  //mMAction := Self.GetNewMultiAction;
  //mMAction.ShowControl := True;
  //mMAction.ShowMenuItem := True;
  //mMAction.Hint := 'Změna G08';
  //mMAction.Caption := '+ Změna G08';
  //mMAction.Items.Add('Změna G08');
  //mMAction.Category := 'tabList';
  //mMAction.OnExecuteItem := @MultiPrintOnExecute;

end;

Procedure MultiprintOnExecute(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mBusIDList : TStringList;
    mMessage, mText : string;
    i, j, k,l : integer;
    mBusBO : TNxCustomBusinessObject;
    mCollection : TNxCustomBusinessMonikerCollection;
    mFile : TstringList;
    FileName, Filename2, mString, datum, mDirectory: String;
begin
 mSite := TComponent(Sender).BusRollSite;
 if Assigned(mSite) then begin
  if mSite is TBusRollSiteForm then begin
    mBusIDList := TStringList.create;
    try
     TBusRollSiteForm(mSite).FillListWithSelectedRows(mBusIDList);
     if mBusIDList.Count > 0 then begin
      mMessage := 'Opravdu chcete změnit datum objednání skla u  '  + IntToStr(mBusIDList.Count) + ' zakázek? (pouze podzakázky)';
      if NxMessageBox('Dotaz',mMessage, mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
       mBusBO := mSite.BaseObjectSpace.CreateObject(cBusCLSID);
       try
         for i := 0 to mBusIDList.Count - 1 do begin

              mBusBO.Load(mBusIDList.Strings[i], nil);

                 //ShowMessage(mBusBO.GetFieldValueAsString('Name'));
                 //zmena datumu
                  try
                     if Length(mBusBO.GetFieldValueAsString('Code'))=8 then begin
                      Filename:= mBusBO.GetFieldValueAsString('Code')+'.OBJSKLO.G08';
                      Filename2:= mBusBO.GetFieldValueAsString('Code')+'.OBJSKLO.RTF';
                      datum:=FormatDateTime('dd.mm.yyyy',(mBusBO.GetFieldValueAsDateTime('PlannedEnddate$date')-2));
                      mDirectory:=cRootPath02+'klaes\vyroba\skla\objednat\';
                      mFile := TStringList.Create();
                      try
                      if fileexists(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName) then begin
                      mFile.LoadFromFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName);
                      mFile.strings[1]:=copy(mFile.strings[1],1,55)+datum+copy(mFile.strings[1],66,100);
                      mFile.SaveToFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName);
                      if DirectoryExists(mdirectory) then
                        NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);

                      if fileexists(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2) then begin;
                      mFile.LoadFromFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2);
                      for j :=0 to mFile.Count-1 do begin
                         k:=NxSearch(mFile.Strings[j],'|[',[srAll],1);
                         l:=NxSearch(mFile.Strings[j],']|',[srAll],1);
                         if k>0 then
                         mFile.strings[j]:=copy(mFile.strings[j],1,k+1)+datum+copy(mFile.strings[j],l,100);
                      end;
                      mFile.SaveToFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2);
                      if DirectoryExists(mdirectory) then NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2,mDirectory+FileName2);
                      end;
                      end;
                      finally
                      mFile.Free;
                     end;
                    end;
                 finally
                 end;
                 // konec zmeny datumu v G08

         end;
         NxShowSimpleMessage('Změna datumu u podzakázek dokončena',mSite);
       finally mBusBO.free;
       end;
      end;
     end;
    finally mBusIDList.free;
    end;
  end;
 end;
end;

begin
end.