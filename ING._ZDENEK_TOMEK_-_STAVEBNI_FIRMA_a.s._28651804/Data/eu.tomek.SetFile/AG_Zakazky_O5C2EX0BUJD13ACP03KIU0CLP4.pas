procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2, mAction3, mAction4, mAction5, mAction6: TMultiAction;
begin

  mAction6 := Self.GetNewMultiAction;
  mAction6.ShowControl := True;
  mAction6.ShowMenuItem := True;
  mAction6.Caption := 'Smlouva o dílo';
  mAction6.Items.Add('Otevřít');
  mAction6.Items.Add('Uložit');
  mAction6.Items.Add('Smazat');
  //mAction.Items.Add('Revize');
  mAction6.Hint := 'SOD';
  mAction6.Category := 'tabDetail';
  mAction6.OnExecuteItem := @SetFile6;
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Žádost na  SÚ';
  mAction.Items.Add('Otevřít');
  mAction.Items.Add('Uložit');
  mAction.Items.Add('Smazat');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'SÚ';
  mAction.Category := 'tabDetail';
  mAction.OnExecuteItem := @SetFile;
  mAction2 := Self.GetNewMultiAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Zahájení řízení';
  mAction2.Items.Add('Otevřít');
  mAction2.Items.Add('Uložit');
  mAction2.Items.Add('Smazat');
  //mAction.Items.Add('Revize');
  mAction2.Hint := 'Zahájení řízení';
  mAction2.Category := 'tabDetail';
  mAction2.OnExecuteItem := @SetFile2;
  mAction3 := Self.GetNewMultiAction;
  mAction3.ShowControl := True;
  mAction3.ShowMenuItem := True;
  mAction3.Caption := 'Vydání povolení';
  mAction3.Items.Add('Otevřít');
  mAction3.Items.Add('Uložit');
  mAction3.Items.Add('Smazat');
  //mAction.Items.Add('Revize');
  mAction3.Hint := 'Vydání povolení';
  mAction3.Category := 'tabDetail';
  mAction3.OnExecuteItem := @SetFile3;
  mAction4 := Self.GetNewMultiAction;
  mAction4.ShowControl := True;
  mAction4.ShowMenuItem := True;
  mAction4.Caption := 'Právní moc';
  mAction4.Items.Add('Otevřít');
  mAction4.Items.Add('Uložit');
  mAction4.Items.Add('Smazat');
  //mAction.Items.Add('Revize');
  mAction4.Hint := 'Právní moc';
  mAction4.Category := 'tabDetail';
  mAction4.OnExecuteItem := @SetFile4;
  mAction5 := Self.GetNewMultiAction;
  mAction5.ShowControl := True;
  mAction5.ShowMenuItem := True;
  mAction5.Caption := 'Předávací protokol';
  mAction5.Items.Add('Otevřít');
  mAction5.Items.Add('Uložit');
  mAction5.Items.Add('Smazat');
  //mAction.Items.Add('Revize');
  mAction5.Hint := 'Předáváací protokol';
  mAction5.Category := 'tabDetail';
  mAction5.OnExecuteItem := @SetFile5;

end;

procedure SetFile5(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 mOpenDlg := TOpenDialog.Create(Sender);
 if Assigned(mBO) then begin
   if Index=0 then begin
      if  mbo.GetFieldValueAsBoolean('X_sm_PS') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_demolice') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_vds') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_rds') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_OstatniO') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR'));
   end;
   if Index=1 then begin
     if mbo.getFieldValueAsBoolean('X_sm_PS') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_demolice') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DUR') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DZS_DSP') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_vds') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_rds') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_OstatniO') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
   end;
   if Index=2 then begin
      if  mbo.GetFieldValueAsBoolean('X_sm_PS') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_Demolice') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_vds') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_rds') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_OstatniO') then begin
       mbo.SetFieldValueAsString('X_PREDAVACI_PROTOKOL_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
   end;

 end;
end;


procedure SetFile(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 mOpenDlg := TOpenDialog.Create(Sender);
 if Assigned(mBO) then begin
   if Index=0 then begin
      if  mbo.GetFieldValueAsBoolean('X_sm_PS') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_demolice') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZADOST_URAD_SOUBOR'));
   end;
   if Index=1 then begin
     if mbo.getFieldValueAsBoolean('X_sm_PS') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_demolice') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DUR') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DZS_DSP') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
   end;
   if Index=2 then begin
      if  mbo.GetFieldValueAsBoolean('X_sm_PS') then begin
       mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_Demolice') then begin
       mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') then begin
       mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') then begin
       mbo.SetFieldValueAsString('X_ZADOST_URAD_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
   end;

 end;
end;

procedure SetFile2(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 mOpenDlg := TOpenDialog.Create(Sender);
 if Assigned(mBO) then begin
   if Index=0 then begin
      if  mbo.GetFieldValueAsBoolean('X_demolice') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZAH_RIZENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZAH_RIZENI_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZAH_RIZENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZAH_RIZENI_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') and not(NxIsBlank(mbo.GetFieldValueAsString('X_ZAH_RIZENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_ZAH_RIZENI_SOUBOR'));
   end;
   if Index=1 then begin
     if mbo.getFieldValueAsBoolean('X_demolice') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZAH_RIZENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DUR') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZAH_RIZENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DZS_DSP') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_ZAH_RIZENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
   end;
   if Index=2 then begin
      if  mbo.GetFieldValueAsBoolean('X_Demolice') then begin
       mbo.SetFieldValueAsString('X_ZAH_RIZENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') then begin
       mbo.SetFieldValueAsString('X_ZAH_RIZENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') then begin
       mbo.SetFieldValueAsString('X_ZAH_RIZENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
   end;

 end;
end;

procedure SetFile3(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 mOpenDlg := TOpenDialog.Create(Sender);
 if Assigned(mBO) then begin
   if Index=0 then begin
      if  mbo.GetFieldValueAsBoolean('X_sm_PS') and not(NxIsBlank(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_demolice') and not(NxIsBlank(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') and not(NxIsBlank(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') and not(NxIsBlank(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR'));
   end;
   if Index=1 then begin
     if mbo.getFieldValueAsBoolean('X_sm_PS') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_demolice') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DUR') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DZS_DSP') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
   end;
   if Index=2 then begin
      if  mbo.GetFieldValueAsBoolean('X_sm_PS') then begin
       mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_Demolice') then begin
       mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') then begin
       mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') then begin
       mbo.SetFieldValueAsString('X_VYDANI_POVOLENI_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
   end;

 end;
end;

procedure SetFile4(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 mOpenDlg := TOpenDialog.Create(Sender);
 if Assigned(mBO) then begin
   if Index=0 then begin
      if  mbo.GetFieldValueAsBoolean('X_demolice') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PRAVNI_MOC_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PRAVNI_MOC_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PRAVNI_MOC_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PRAVNI_MOC_SOUBOR'));
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') and not(NxIsBlank(mbo.GetFieldValueAsString('X_PRAVNI_MOC_SOUBOR'))) then NxShellOpenFile(mbo.GetFieldValueAsString('X_PRAVNI_MOC_SOUBOR'));
   end;
   if Index=1 then begin
     if mbo.getFieldValueAsBoolean('X_demolice') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PRAVNI_MOC_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DUR') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PRAVNI_MOC_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
     if mbo.getFieldValueAsBoolean('X_sm_DZS_DSP') then begin
      if mOpenDlg.Execute then  mbo.SetFieldValueAsString('X_PRAVNI_MOC_SOUBOR',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
   end;
   if Index=2 then begin
      if  mbo.GetFieldValueAsBoolean('X_Demolice') then begin
       mbo.SetFieldValueAsString('X_PRAVNI_MOC_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DUR') then begin
       mbo.SetFieldValueAsString('X_PRAVNI_MOC_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
      if  mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') then begin
       mbo.SetFieldValueAsString('X_PRAVNI_MOC_SOUBOR','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
      end;
   end;

 end;
end;

procedure SetFile6(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 mOpenDlg := TOpenDialog.Create(Sender);
 if Assigned(mBO) then begin
   if Index=0 then begin
      if not(NxIsBlank(mbo.GetFieldValueAsString('U_uloz_SOD'))) then NxShellOpenFile(mbo.GetFieldValueAsString('U_uloz_SOD'));
   end;
   if Index=1 then begin
     if mOpenDlg.Execute then begin
      mbo.SetFieldValueAsString('U_uloz_SOD',mOpenDlg.Files[0]);
      mbo.save;
      TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;;
     end;
   end;
   if Index=2 then begin

       mbo.SetFieldValueAsString('U_uloz_SOD','');

       mbo.save;
       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
   end;


 end;
end;

begin
end.