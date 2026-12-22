procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Přidá EAN';
  mAction.Hint := 'Přidá k vybrané jednotce nový EAN';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ChangeEAN;
end;

Procedure ChangeEAN(sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mUnitBO, mEANBO:TNxCustomBusinessObject;
 mUnits, mEans:TNxCustomBusinessMonikerCollection;
 i, mResult:integer;
 mEAN, mUnitCode:String;
 mEanList:tstringlist;
begin
 mEAN:='';
 mUnitCode:='';
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
    if GetDataForChangeEAN(mSite,mBO.OID, mUnitCode,mEAN,mResult) then begin
      if mResult=1 then begin
       if not(NxIsBlank(mEAN)) then begin
         mEanList:=TStringList.Create;
         mBO.ObjectSpace.SQLSelect(format('Select id from storeeans where ean=''%s'' ',[mEAN]),mEanList);
         if mEanList.count>0 then begin
           NxShowSimpleMessage('EAN již existuje. Ukončuji.',msite);
           exit;
         end;
         mUnits:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.getFieldCode('StoreUnits'));
         for i:=0 to mUnits.count-1 do begin
           mUnitBO:=mUnits.BusinessObject[i];
           if mUnitBO.GetFieldValueAsString('code')=mUnitCode then begin
             mEans:=mUnitBO.GetLoadedCollectionMonikerForFieldCode(mUnitBO.GetFieldCode('StoreEANs'));
             mEANBO:=means.AddNewObject;
             mEANBO.Prefill;
             mEANBO.SetFieldValueAsString('EAN',mEAN);
           end;
         end;
         if mBO.NeedSave then mbo.save;
       end;
      end;
    end;
 end;
 TBusRollSiteForm(mSite).Refresh;
end;

Function GetDataForChangeEAN(var ASite:TSiteForm; var aOID, aUnitCode, aEan:string;var aResult:Integer):Boolean;
var
    mLabel1: TLabel;
    mEd1: TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mAllowed:TStringList;
    mSQL:String;
    cbUnits:TComboBox;
    mListUnits:TStringList;
begin


if ASite <> nil then begin

    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 410;
    mForm.Height:= 170;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro změnu EAN';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Jednotka:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'EAN:';
    mLabel1.Top := 35;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    cbUnits:= TComboBox.Create(mForm);

    cbUnits.Left := 117;
    cbUnits.Top := 10;
    cbUnits.Width := 80;
    //cbFirmOffice.OnEnter=@ListFirmOffices2;
    mForm.InsertControl(cbUnits);
    mListUnits:=TStringList.create;
    mSql:='Select code from storeunits where parent_ID=''%s'' ';
    ASite.BaseObjectSpace.SQLSelect(Format(mSql,[aOID]),mListUnits);
    cbUnits.Items:=mListUnits;
    if cbUnits.Items.Count >= 0 then begin
       cbUnits.ItemIndex := 0;
    end;

    mEd1 := TEdit.Create(mForm);
    mEd1.Left := 117;
    mEd1.Top := 35;
    mEd1.Width := 200;
    mEd1.Text := aEan;
    mEd1.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 100;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 100;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;

    Result:=False;
    mResult := mForm.ShowModal(ASite);
    aResult:= mResult;
    if mResult = 1 then
        aUnitCode:=cbUnits.Text;
        aEan:=mEd1.Text;
        Result:=true;
    mForm.free;
  end;
end;

begin
end.