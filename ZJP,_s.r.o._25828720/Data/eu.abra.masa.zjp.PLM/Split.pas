uses 'eu.abra.masa.zjp.PLM.lib';

procedure SplitRow(Sender:TObject);
var
 mSite:TSiteForm;
 aOS:TNxCustomObjectSpace;
 mBO, mVypBO:TNxCustomBusinessObject;
 mQuantity, mRestQuantity:Extended;
 mROBO,mRoRowBO, mNewRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j, k: integer;
 mVypList:TStringList;
 mStoreCard_ID, mDavka_ID, mVypName:String;
begin
 mSite:=TComponent(sender).DynSite;
 aOS:=msite.BaseObjectSpace;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 mQuantity:=0;
 if assigned(mBO) then begin
   if NxMessageBox('Dotaz', 'Přejete si rozdělit řádek na 2?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       if GetSplitQuantity(mSite,mQuantity) then begin
         if mQuantity=0 then begin
           NxShowSimpleMessage('Není zadáno množství', mSite);
           exit;
         end;
         if mQuantity>mbo.GetFieldValueAsFloat('Quantity') then begin
           NxShowSimpleMessage('Nejde rozdělit větší množství.', mSite);
           exit;
         end;
         mDavka_ID:=mbo.GetFieldValueAsString('X_davka_ID');
         mStoreCard_ID:=mBO.GetfieldValueAsString('StoreCard_ID');
         mROBO:=aos.CreateObject(Class_ReceivedOrder);
         mROBO.Load(mbo.GetFieldValueAsString('Parent_ID'),nil);
         mRows:=mROBO.GetLoadedCollectionMonikerForFieldCode(mROBO.GetFieldCode('Rows'));
         for i:=0 to mRows.count-1 do begin
           if mbo.oid=mrows.BusinessObject[i].oid then begin
             mRoRowBO:=mrows.BusinessObject[i];
             mRestQuantity:=mRoRowBO.GetFieldValueAsFloat('Quantity')-mQuantity;
             mRoRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
             mNewRowBO:=mrows.AddNewObject;
             mNewRowBO.SetFieldValueAsInteger('RowType', mRoRowBO.GetFieldValueAsInteger('RowType'));
             mNewRowBO.SetFieldValueAsString('Store_ID', mRoRowBO.GetFieldValueAsString('Store_ID'));
             mNewRowBO.SetFieldValueAsString('StoreCard_ID', mRoRowBO.GetFieldValueAsString('StoreCard_ID'));
             mNewRowBo.SetFieldValueAsFloat('Quantity',mRestQuantity);
             mNewRowBO.SetFieldValueAsFloat('UnitPrice',mRoRowBO.GetFieldValueAsFloat('UnitPrice'));
             mNewRowBO.SetFieldValueAsString('Division_ID', mRoRowBO.GetFieldValueAsString('Division_ID'));
             mNewRowBO.SetFieldValueAsFloat('U_delka_rezu',mroRowbo.GetFieldValueAsFloat('U_delka_rezu'));
             mNewRowBO.SetFieldValueAsFloat('U_sazba_rez',mroRowbo.GetFieldValueAsFloat('U_sazba_rez'));
             mNewRowBO.SetFieldValueAsFloat('U_sazba_kg',mroRowbo.GetFieldValueAsFloat('U_sazba_kg'));
             mNewRowBO.SetFieldValueAsFloat('U_pocet_ohybu',mroRowbo.GetFieldValueAsFloat('U_pocet_ohybu'));
             mNewRowBO.SetFieldValueAsFloat('U_sazba_ohyb',mroRowbo.GetFieldValueAsFloat('U_sazba_ohyb'));
             //mNewRowBO.SetFieldValueAsFloat('U_jine',mroRowbo.GetFieldValueAsFloat('U_jine'));
             mNewRowBO.SetFieldValueAsFloat('U_marze_rez',mroRowbo.GetFieldValueAsFloat('U_marze_rez'));
             mNewRowBO.SetFieldValueAsFloat('U_marze_kg',mroRowbo.GetFieldValueAsFloat('U_marze_kg'));
             mNewRowBO.SetFieldValueAsFloat('U_marze_ohyb',mroRowbo.GetFieldValueAsFloat('U_marze_ohyb'));
             mNewRowBO.SetFieldValueAsFloat('U_marze_jine',mroRowbo.GetFieldValueAsFloat('U_marze_jine'));
             mNewRowBO.SetFieldValueAsFloat('U_tloustka',mroRowbo.GetFieldValueAsFloat('U_tloustka'));
             mNewRowBO.SetFieldValueAsFloat('U_procento',mroRowbo.GetFieldValueAsFloat('U_procento'));
             mNewRowBO.SetFieldValueAsFloat('U_hmotnost_vyrobek',mroRowbo.GetFieldValueAsFloat('U_hmotnost_vyrobek'));
             mNewRowBO.SetFieldValueAsString('U_poznamka',mroRowbo.GetFieldValueAsString('U_poznamka'));
             mNewRowBO.SetFieldValueAsString('X_norma',mroRowbo.GetFieldValueAsString('X_norma'));
           end;
         end;
         mrobo.save;
         mrobo.free;
         try
           mVypList:=TStringList.Create;
           aOS.SQLSelect(format('Select id from plmjoborders where X_davka_id=''%s'' and StoreCard_ID=''%s'' ',[mDavka_ID, mStoreCard_ID]), mVypList);
           if mVypList.count>0 then begin
            mvypbo:=aos.createobject(Class_PLMJobOrder);
            mVypBO.load(mVypList.strings[0],nil);
            mVypName:=mvypbo.DisplayName;
            mvypbo.SetFieldValueAsFloat('Quantity',mQuantity);
            mvypbo.save;
            mvypbo.free;
           end;
         except
           NxShowSimpleMessage('Nepovedlo se opravit '+mVypName+'. Proveďte opravu ručně.',msite);
         end;


         NxShowSimpleMessage('Provedeno.',msite);
       end;
   end;
 end;
end;

begin
end.