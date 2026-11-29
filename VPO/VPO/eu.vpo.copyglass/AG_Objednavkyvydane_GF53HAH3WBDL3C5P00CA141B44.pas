uses 'eu.vpo.constants.const';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Export skel RTF,G08';
mBut.Hint := 'Provede export skel do cesty';
mBut.Category := 'tabList';
mBut.OnExecute := @CopyGlass;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Export Purenit';
mBut.Category := 'tabList';
mbut.Hint := 'export purenit';
mBut.OnExecute := @Purenit;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Export Parapety';
mBut.Category := 'tabList';
mbut.Hint := 'export Parapety';
mBut.OnExecute := @Parapety;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Export SPH';
mBut.Category := 'tabList';
mbut.Hint := 'export SPH';
mBut.OnExecute := @SPH;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Export Žaluzie';
mBut.Category := 'tabList';
mbut.Hint := 'export Žaluzie';
mBut.OnExecute := @Zaluzie;



end;

Procedure CopyGlass(Sender:TComponent);
var
 mSite:TSiteForm;
 mOVList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDirectory, Filename, Filename2:String;
 mOV, mBusBO, mRow:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOVList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mOVList);
 mDirectory:=cRootPath02+'klaes\vyroba\skla\objednat\';
  if mOVList.count>0 then begin
   if NxMessageBox('Dotaz','Přejete si nakopírovat podklady pro objednávku skel?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      for i:=0 to mOVList.Count-1 do begin
      mOV:=mos.CreateObject(Class_IssuedOrder);
      mOV.Load(mOVList.strings[i],nil);
      mrows:=mOV.GetLoadedCollectionMonikerForFieldCode(mOV.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := mOS.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);

                    Filename:= mBusBO.GetFieldValueAsString('Code')+'-OBJSKLO.G08_U';
                    Filename2:= mBusBO.GetFieldValueAsString('Code')+'-OBJSKLO.RTF';
                    //NxShowSimpleMessage(Filename+' '+Filename2,mSite);
                    if DirectoryExists(mdirectory) then
                    begin
                        NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;
                    if DirectoryExists(mdirectory) then NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2,mDirectory+FileName2);

                 end;


          end;
       end;
     NxShowSimpleMessage('Hotovo',mSite);
   end;
  end;
end;

Procedure Purenit(Sender:TComponent);
var
 mSite:TSiteForm;
 mOVList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDirectory, Filename, Filename2:String;
 mOV, mBusBO, mRow:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOVList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mOVList);
 mDirectory:=cRootPath02+'klaes\vyroba\purenity\objednat\';
  if mOVList.count>0 then begin
   if NxMessageBox('Dotaz','Přejete si nakopírovat podklady pro objednávku purenitu?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      for i:=0 to mOVList.Count-1 do begin
      mOV:=mos.CreateObject(Class_IssuedOrder);
      mOV.Load(mOVList.strings[i],nil);
      mrows:=mOV.GetLoadedCollectionMonikerForFieldCode(mOV.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := mOS.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);

                    Filename:= mBusBO.GetFieldValueAsString('Code')+'-OBJPURENIT.TXT';
                    //NxShowSimpleMessage(Filename+' '+Filename2,mSite);
                    if DirectoryExists(mdirectory) then
                    begin
                        NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;


                 end;


          end;
       end;
     NxShowSimpleMessage('Hotovo',mSite);
   end;
  end;
end;

Procedure Parapety(Sender:TComponent);
var
 mSite:TSiteForm;
 mOVList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDirectory, Filename, Filename2:String;
 mOV, mBusBO, mRow:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOVList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mOVList);
 mDirectory:=cRootPath02+'klaes\vyroba\parapety\objednat\';
  if mOVList.count>0 then begin
   if NxMessageBox('Dotaz','Přejete si nakopírovat podklady pro objednávku parapetů?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      for i:=0 to mOVList.Count-1 do begin
      mOV:=mos.CreateObject(Class_IssuedOrder);
      mOV.Load(mOVList.strings[i],nil);
      mrows:=mOV.GetLoadedCollectionMonikerForFieldCode(mOV.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := mOS.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);

                    Filename:= mBusBO.GetFieldValueAsString('Code')+'-OBJPARAPETYPRM.CSV';
                    //NxShowSimpleMessage(Filename+' '+Filename2,mSite);
                    if DirectoryExists(mdirectory) then
                    begin
                        NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;


                 end;


          end;
       end;
     NxShowSimpleMessage('Hotovo',mSite);
   end;
  end;
end;

Procedure SPH(Sender:TComponent);
var
 mSite:TSiteForm;
 mOVList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDirectory, Filename, Filename2:String;
 mOV, mBusBO, mRow:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOVList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mOVList);
 mDirectory:=cRootPath02+'klaes\vyroba\sph\objednat\';
  if mOVList.count>0 then begin
   if NxMessageBox('Dotaz','Přejete si nakopírovat podklady pro objednávku sítí proti hmyzu?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      for i:=0 to mOVList.Count-1 do begin
      mOV:=mos.CreateObject(Class_IssuedOrder);
      mOV.Load(mOVList.strings[i],nil);
      mrows:=mOV.GetLoadedCollectionMonikerForFieldCode(mOV.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := mOS.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);

                    Filename:= mBusBO.GetFieldValueAsString('Code')+'-OBJSPH.TXT';
                    //NxShowSimpleMessage(Filename+' '+Filename2,mSite);
                    if DirectoryExists(mdirectory) then
                    begin
                        NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;


                 end;


          end;
       end;
     NxShowSimpleMessage('Hotovo',mSite);
   end;
  end;
end;

Procedure Zaluzie(Sender:TComponent);
var
 mSite:TSiteForm;
 mOVList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDirectory, Filename, Filename2:String;
 mOV, mBusBO, mRow:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOVList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mOVList);
 mDirectory:=cRootPath02+'klaes\vyroba\zaluzie\objednat\';
  if mOVList.count>0 then begin
   if NxMessageBox('Dotaz','Přejete si nakopírovat podklady pro objednávku žaluzií?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      for i:=0 to mOVList.Count-1 do begin
      mOV:=mos.CreateObject(Class_IssuedOrder);
      mOV.Load(mOVList.strings[i],nil);
      mrows:=mOV.GetLoadedCollectionMonikerForFieldCode(mOV.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := mOS.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);

                    Filename:= mBusBO.GetFieldValueAsString('Code')+'-OBJZALUZIE.TXT';
                    //NxShowSimpleMessage(Filename+' '+Filename2,mSite);
                    if DirectoryExists(mdirectory) then
                    begin
                        NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;


                 end;


          end;
       end;
     NxShowSimpleMessage('Hotovo',mSite);
   end;
  end;
end;


begin
end.