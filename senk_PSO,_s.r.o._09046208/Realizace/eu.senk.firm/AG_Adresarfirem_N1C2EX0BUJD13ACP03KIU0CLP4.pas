uses 'eu.senk.firm.ParseData', 'eu.senk.firm.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Import firem ##';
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
 mUnits:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mMaster_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mEmployee_id, mWL_ID:string;
 mHours:Extended;
 {'puv_cislo','nove_produktu','vyrobce','sortimen','nazev','popis','mj','dph','obj_cis'}
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName,TEncoding.utf8);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import firem...', j);
           {'UNIKUM','KLIC','TYP','NAZEV','NAZEV2','NAZEV3','JMENO',
                      'ULICE','PSC','POSTA','TELFAX','OSOBA','ICO','DIC','PLATCE_DPH',
                      'PASIVNI','DPHKODZEME','INTRA_STAT','BANKA','CIS_UCTU','SLEVA',
                      'FINANCE','FINANCEPRI','OBRAT','OBRATPRI','DLUH','DLUH_POSP',
                      'DLUHPRI','KREDIT','KATEGORIE','SKUPINA','DEALER','CENIK',
                      'CEN_KAT','SPLATNOST','UHR_FAK','BRADA','DOD_POD','MENA',
                      'POCET_FAKT','POCET_NEUH','ZDRZENI','POZNAMKA','KLIC_FAKT',
                      'TELFAX1','E_MAIL','MAILOVAT','WWW','STAT','ZEME','TEXT1',
                      'TEXT_INFO','JAZYK','PRIORITA','VOLBY','NEUPOM','ZAPOCET',
                      'ISDOC','CC_STAV','CC_DATUM','PR_FORMA','PENALE','ZALOHY_D',
                      'ZALOHY_O','OBJ_PRIJ','OBJ_VYST','SKLAD_PRI','SKLAD_VYD',
                      'DAT_POHYBU','SBDOK','UCET_KO','UCET_ZA','KZ_VZNIK','KOD_ZAM','ZNA'}
           for i := 1 to j - 1 do begin
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i)); //mParRow.ParamByName('amount').AsString

            mSMBO:=mos.CreateObject(Class_Firm);
            mSMBO.new;
            msmbo.prefill;
            msmbo.SetFieldValueAsString('Name',mParRow.ParamByName('NAZEV').AsString);
            msmbo.SetFieldValueAsString('X_klic',mParRow.ParamByName('KLIC').AsString);
            msmbo.SetFieldValueAsString('OrgIdentNumber',mParRow.ParamByName('ICO').AsString);
            msmbo.SetFieldValueAsString('VATIdentNumber',mParRow.ParamByName('DIC').AsString);
            msmbo.SetFieldValueAsString('ResidenceAddress_ID.Street',mParRow.ParamByName('ULICE').AsString);
            msmbo.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mParRow.ParamByName('PSC').AsString);
            msmbo.SetFieldValueAsString('ResidenceAddress_ID.City',mParRow.ParamByName('POSTA').AsString);
            msmbo.SetFieldValueAsString('ResidenceAddress_ID.Email',mParRow.ParamByName('E_MAIL').AsString);
            mSMBO.save;
            mSMBO.free;

           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();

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