function GetDataDialog(var aSite:TSiteForm; var aSTore_id:string; var aDivision_ID:String):Boolean;
var
    mForm : TForm;
    mCbStore, mCbDivision: TRollComboEdit;
    mCbCcStore, mCbCcDivision: TLabel;
    mLabel3 : TLabel;
    mEd1: TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
begin
    Result:=False;
    mForm:= TForm.Create(asite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Width:= 370;
    mForm.Height:= 140;
    mForm.Caption := 'Zadejte údaje pro změnu';
    mForm.Position := poScreenCenter;

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Sklad:';
    mLabel3.Top := 17;
    mLabel3.Left := 17;
    mLabel3.Height := 13;

    mCbCcStore:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcStore.Parent:= mForm;
    //mCbCcStore.BevelOuter:= bvLowered;
    mCbCcStore.Left:= 228;
    mCbCcStore.Top:= 15;
    mCbCcStore.Width:= 255;

    mCbStore:= TRollComboEdit.Create(mForm);
    mCbStore.Parent:= mForm;

    mCbStore.ClassID:= 'O3ZO2K155FDL3CL100C4RHECN0';
    mCbStore.Complete:= True;
    mCbStore.ForcedField:= True;
    mCbStore.Prefilling:= pmNone;
    mCbStore.TextField:= 'Name';  // položka podle které se bude vyhledávat
    mCbStore.Top:= 15;
    mCbStore.Left:= 107;
    mCbStore.Width:= 108;
    mCbStore.ConnectedControl:= mCbCcStore;
    mCbStore.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Středisko';
    mLabel3.Top := 37;
    mLabel3.Left := 17;
    mLabel3.Height := 13;

    mCbCcDivision:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcDivision.Parent:= mForm;
    //mCbCcStore.BevelOuter:= bvLowered;
    mCbCcDivision.Left:= 228;
    mCbCcDivision.Top:= 35;
    mCbCcDivision.Width:= 255;

    mCbDivision:= TRollComboEdit.Create(mForm);
    mCbDivision.Parent:= mForm;

    mCbDivision.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCbDivision.Complete:= True;
    mCbDivision.ForcedField:= True;
    mCbDivision.Prefilling:= pmNone;
    mCbDivision.TextField:= 'Name';  // položka podle které se bude vyhledávat
    mCbDivision.Top:= 35;
    mCbDivision.Left:= 107;
    mCbDivision.Width:= 108;
    mCbDivision.ConnectedControl:= mCbCcDivision;
    mCbDivision.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 59;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 59;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(asite);
   // if mButCancel.OnC
    if mResult = 1 then begin
        aStore_id:= mCbStore.DataText;
        aDivision_ID:= mCbDivision.DataText;
        Result:=True;
        end;
    if mResult=2 then Result:=False;

    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;

end;

begin
end.