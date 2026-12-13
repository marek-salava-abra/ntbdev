uses 'eu.cyprian.StoreDocs.ParseData', 'eu.cyprian.StoreDocs.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Doplní ceny do příjemek';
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
 mSMBO, mSMMasterBO, mbankBO, mUnitBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mMaster_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mPrice:Extended;
 {'puv_cislo','nove_produktu','vyrobce','sortimen','nazev','popis','mj','dph','obj_cis'}
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  try
      try
        mList := TStringList.Create;
        TDynSiteForm(mSite).List.GetSelectedId(mList);
        try
           ProgressInit(mSite, 'doplnění cen...', mlist.Count);
           for i := 0 to mlist.Count - 1 do begin
           mSMBO:=mos.CreateObject(Class_ReceiptCardRow);
           msmbo.Load(mlist.strings[i],nil);
           mPrice:=GetPurchasePrice(mOS,msmbo.GetFieldValueAsString('StoreCard_ID'), msmbo.GetFieldValueAsString('Store_ID'));
            mSMMasterBO:=mOS.CreateObject(Class_ReceiptCard);
            mSMMasterBO.Load(msmbo.GetFieldValueAsString('Parent_ID'),nil);
            mRows:=mSMMasterBO.GetLoadedCollectionMonikerForFieldCode(mSMMasterBO.GetFieldCode('Rows'));
            for k:=0 to mrows.count-1 do begin
              if mRows.BusinessObject[k].OID=mlist.Strings[i] then begin
               mRows.BusinessObject[k].SetFieldValueAsFloat('UnitPrice',mPrice/mSMMasterBO.GetFieldValueAsFloat('CurrRate'));
               mrows.BusinessObject[k].SetFieldValueAsBoolean('CompletePrices',true);
              end;
            end;
            mSMMasterBO.Save;
            mSMMasterBO.free;
           mSMBO.free;
           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();

        end;
      finally
      end;
  finally
  end;
  end;

end;
begin
end.