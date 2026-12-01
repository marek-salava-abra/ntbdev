uses 'abra.eu.ropa.zamena_DOC.lib';

var
xSite: TDynSiteForm;
mDBGrid : TDBGrid;
mTabList: TTabSheet;
mBookmark : TBookmarkList;
mbo,mBO_SL,mBONew_SL:TNxCustomBusinessObject;

mRows_ML,mRows_ML1: TNxCustomBusinessMonikerCollection;



procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction,mMAction1: TMultiAction;
  mUserFilter: Boolean;
  mUser: TNxCustomBusinessObject;
begin
  mUserFilter:=false;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');            // přihlášený uživatel
  try
      mUser.Load(Self.CompanyCache.GetUserID, nil);
            if mUser.GetFieldValueAsString('Name')='Supervisor' then mUserFilter:= true;
  finally
    mUser.Free;
  end;

  mMAction1 := Self.GetNewMultiAction;
  mMAction1.ShowControl := True;
  mMAction1.ShowMenuItem := True;
  mMAction1.Caption := 'Záměny';
  mMAction1.Hint := 'Práce s dokladem';
  mMAction1.Category := 'tabList';
  mMAction1.OnExecuteItem := @EDITSLExecuteItem;
  mMAction1.Items.Add('Běžná záměna');
  mMAction1.Items.Add('Inventura záměna');

end;




procedure EDITSLExecuteItem(Sender: Tcomponent; Index: integer);
var
mMon,mMon_Manko,mMon_Prebytek:TNxCustomBusinessMonikerCollection;
i,j,k:integer;
mresult:Boolean;
msource,mtarget,mBO_manko,mBO_prebytek:TNxCustomBusinessObject;
mi:integer;
mpokracovat,mB_manko,mB_Prebytek:boolean;
mzustatek:double;

 begin

    xSite := TComponent(Sender).DynSite;
    mBO:=TDynSiteForm(xSite).CurrentObject;
    mTabList := TTabSheet(NxFindChildControl(xSite.MainPanel, 'tabList'));
    if mTabList = nil then RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    if mbo.GetFieldValueAsString('Docqueue_ID')='1F30000101' then begin
      if mbo.GetFieldValueAsBoolean('Closed')=False then begin

      if index=1 then begin
            if  nxisblank(mbo.GetFieldValueAsString('U_Inv_manko')) or nxisblank(mbo.GetFieldValueAsString('U_Inv_prebytek')) then begin
                 NxShowSimpleMessage('Nejsou definovány doklady inventury',nil);
                 exit;
            end else begin
                 mBO_manko:= xsite.BaseObjectSpace.CreateObject('2T0I5SAOS3DL3ACU03KIU0CLP4');
                 mBO_prebytek:= xsite.BaseObjectSpace.CreateObject('2D0I5SAOS3DL3ACU03KIU0CLP4');

                     mbo_manko.load(mbo.GetFieldValueAsString('U_Inv_manko'),nil);
                      mBO_prebytek.load(mbo.GetFieldValueAsString('U_Inv_prebytek'),nil);
                      mMon_manko := mbo_manko.GetLoadedCollectionMonikerForFieldCode(mbo_manko.GetFieldCode('ROWS'));
                      mMon_prebytek := mBO_prebytek.GetLoadedCollectionMonikerForFieldCode(mBO_prebytek.GetFieldCode('ROWS'));
             end;
       end;


           mMon := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('ROWS'));
           for i := 0 to mMon.Count-1 do begin
              if not nxisemptyoid((mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'))) then begin
                    if not nxisemptyoid((mMon.BusinessObject[i].GetFieldValueAsString('X_SC_zamena_ID'))) then begin
                        if index=1 then begin

                                mzustatek:=mMon.BusinessObject[i].GetFieldValueAsfloat('Quantity');
                                                   mB_Prebytek:=false;
                                                   for j := 0 to mMon_prebytek.Count-1 do begin
                                                         if mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_ID')= mMon_prebytek.BusinessObject[j].GetFieldValueAsString('StoreCard_ID') then begin

                                                               ;
                                                                  if mzustatek>=mMon_prebytek.BusinessObject[j].GetFieldValueAsfloat('Quantity') then begin
                                                                        mMon_prebytek.BusinessObject[j].setFieldValueAsfloat('Quantity', mMon_prebytek.BusinessObject[j].getFieldValueAsfloat('Quantity')-mzustatek);
                                                                        mB_Prebytek:=true;
                                                                  end else begin
                                                                         NxShowSimpleMessage('Na přebytku není dostatečné množství',nil);
                                                                  end;


                                                         end else begin


                                                         end;
                                                   end;
                                                   if not mB_Prebytek then NxShowSimpleMessage('Přebytek nedohledán',nil);
                                                   mB_Manko:=false;
                                                   for k := 0 to mMon_manko.Count-1 do begin
                                                         if mMon.BusinessObject[i].GetFieldValueAsString('X_sc_zamena_id')= mMon_manko.BusinessObject[k].GetFieldValueAsString('StoreCard_ID') then begin

                                                                   if mzustatek>=mMon_manko.BusinessObject[k].GetFieldValueAsfloat('Quantity') then begin
                                                                        mMon_manko.BusinessObject[k].setFieldValueAsfloat('Quantity', mMon_manko.BusinessObject[k].getFieldValueAsfloat('Quantity')-mzustatek);
                                                                        mB_Manko:=true;
                                                                  end else begin
                                                                         NxShowSimpleMessage('Na manku není dostatečné množství',nil);
                                                                  end;
                                                         end else begin


                                                         end;
                                                   end;
                                                   if not mB_Manko then NxShowSimpleMessage('Manko nedohledán',nil);
                            end;

                         if index=0 then begin

                                   if (mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'))<> (mMon.BusinessObject[i].GetFieldValueAsString('X_SC_zamena_ID'))  then begin
                                        msource := xsite.BaseObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                                        mtarget := xsite.BaseObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                                        try
                                        msource.load(mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'),nil);
                                        mtarget.load(mMon.BusinessObject[i].GetFieldValueAsString('X_SC_zamena_ID'),nil);


                                               mresult:= DoProduction(msource, mMon.BusinessObject[i].GetFieldValueAsfloat('Quantity'), mMon.BusinessObject[i].GetFieldValueAsString('QUnit'),
                                                              mtarget, mMon.BusinessObject[i].GetFieldValueAsfloat('Quantity'), mMon.BusinessObject[i].GetFieldValueAsString('X_SC_zamena_ID.Mainunitcode'),
                                                            mMon.BusinessObject[i].GetFieldValueAsString('Store_ID'),
                                                             mMon.BusinessObject[i].GetFieldValueAsString('Division_ID') ,
                                                              mbo.GetFieldValueAsDateTime('Docdate$date'),mbo,mMon.BusinessObject[i]);
                                               if mresult then mMon.BusinessObject[i].setFieldValueAsfloat('DeliveredQuantity',mMon.BusinessObject[i].getFieldValueAsfloat('Quantity'));
                                         finally
                                              msource.free;
                                              mtarget.free;
                                         end;


                                   end else begin
                                       NxShowSimpleMessage('Záměna není možná, zdrojová a cílová karta jsou si shodné',xsite);
                                   end;
                           end;

                     end else begin
                         NxShowSimpleMessage('Záměna není možná, není uvedena cílová karta',nil);
                     end;
              end;


              mi:= xSite.BaseObjectSpace.SQLExecute('update receivedorders set Closed=' +quotedstr('A')+ ' where id= ' + quotedstr(TDynSiteForm(xSite).CurrentObject.oid) );
              if index=1 then begin
                  //mBO_prebytek.save;
                 // mBO_manko.save;
              end;
              //TDynSiteForm(xSite).CurrentObject.SetFieldValueAsBoolean('Closed',true);
              //TDynSiteForm(xSite).CurrentObject.save;
              if mresult then
                   NxShowSimpleMessage('Záměna byla provedena',nil) else  NxShowSimpleMessage('Pozor, záměna není provedena.',nil)  ;
              xsite.Refresh;


           end;

     // end;
        end else begin
            NxShowSimpleMessage('Jen pro nevyřízené záměny',nil);
        end;
     end else begin
         NxShowSimpleMessage('Je umožněno pouze pro řadu záměn',nil);
     end;
 end;





begin
end.