procedure _AfterCloneRec_Hook(Self: TRollSiteForm);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
  mRows:=TBusRollSiteForm(Self).CurrentObject.GetLoadedCollectionMonikerForFieldCode(TBusRollSiteForm(Self).CurrentObject.GetFieldCode('StoreUnits'));
  for i:=0 to mRows.count-1 do begin
    if mRows.BusinessObject[i].GetFieldValueAsString('Code')=TBusRollSiteForm(Self).CurrentObject.GetFieldValueAsString('MainUnitCode') then mrows.BusinessObject[i].SetFieldValueAsString('EAN','') else mrows.BusinessObject[i].MarkForDelete;
  end;
  //TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('Name','');
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_ToStore',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('U_presklBool',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('X_ZdravProstredek_ID','');
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsDateTime('U_Registrace_ZP_SUKL',0);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsInteger('U_bezList',0);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsInteger('U_Kat_pozice_I',0);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsInteger('U_Kat_pozice_II',0);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsInteger('U_Kat_pozice_III',0);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_Sync',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsInteger('X_Owner',0);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('X_SCState_ID','');
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('X_SynNote','');
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_zkontrolovano',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_zkontrolovano_foto',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_HOMEPAGE',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_SELLOUT',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_NEW',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_PRICE_ON_REQUEST',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsBoolean('X_MAIN_STORECARD',False);
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('X_NAZEV_CS','');
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('X_NAZEV_ENUS','');
  TBusRollSiteForm(Self).CurrentObject.SetFieldValueAsString('X_NAZEV_CS','');
  TBusRollSiteForm(Self).DataSet.RefreshCurrentItem;
end;

begin
end.