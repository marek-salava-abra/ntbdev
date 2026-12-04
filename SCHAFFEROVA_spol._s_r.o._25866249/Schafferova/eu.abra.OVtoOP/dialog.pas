function GetText(ASite : TSiteform; var aFirm_ID:String;var AStore_ID:String;var ADocQueue_ID:String;var ADivision_ID:String) : Boolean;

var mForm : TForm;
    mCb, mCb1, mCb2, mCb3: TRollComboEdit;
    mCbCc,mCbCc1,mCbCc2, mCbCc3: TLabel;
    mLabel1, mLabel2, mLabel3 : TLabel;
    mButOk, mButCancel : TButton;
    mResult : integer;
begin
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 509;
    mForm.Height:= 215;
    mForm.Caption := 'Data pro OP';
    mForm.Position := poScreenCenter;


    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Řada dokladu:';
    mLabel3.Top := 29;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 100;

    mCbCc:= Tlabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCc.Left:= 228;
    mCbCc.Top:= 29;
    mCbCc.Width:= 255;

    mCb:= TRollComboEdit.Create(mForm);
    mCb.Parent:= mForm;

    mCb.ClassID:= 'W2XNBCJK3ZD13ACL03KIU0CLP4';
    mCb.Complete:= True;
    mCb.ForcedField:= True;
    mCb.Prefilling:= pmNone;
    mCb.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb.Top:= 29;
    mCb.Left:= 117;
    mCb.Width:= 108;
    mcb.Parameters.Add('FilterDocumentType=RO');
    mCb.ConnectedControl:= mCbCc;
    mCb.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru
    
    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Sklad:';
    mLabel3.Top := 56;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 100;

    mCbCc1:= Tlabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc1.Parent:= mForm;
    //mCbCc1.BevelOuter:= bvLowered;
    mCbCc1.Left:= 228;
    mCbCc1.Top:= 56;
    mCbCc1.Width:= 255;

    mCb1:= TRollComboEdit.Create(mForm);
    mCb1.Parent:= mForm;

    mCb1.ClassID:= 'O3ZO2K155FDL3CL100C4RHECN0';
    mCb1.Complete:= True;
    mCb1.ForcedField:= True;
    mCb1.Prefilling:= pmNone;
    mCb1.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb1.Top:= 56;
    mCb1.Left:= 117;
    mCb1.Width:= 108;
    mCb1.ConnectedControl:= mCbCc1;
    mCb1.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru
    
    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Firma:';
    mLabel3.Top := 83;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 100;

    mCbCc2:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc2.Parent:= mForm;
    //mCbCc2.BevelOuter:= bvLowered;
    mCbCc2.Left:= 228;
    mCbCc2.Top:= 83;
    mCbCc2.Width:= 255;

    mCb2:= TRollComboEdit.Create(mForm);
    mCb2.Parent:= mForm;

    mCb2.ClassID:= 'O3OWQQYWYJCL3J0B01K0LEIOE0';
    mCb2.Complete:= True;
    mCb2.ForcedField:= True;
    mCb2.Prefilling:= pmNone;
    mcb2.DataText:=aFirm_ID;
    mCb2.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb2.Top:= 83;
    mCb2.Left:= 117;
    mCb2.Width:= 108;
    mCb2.ConnectedControl:= mCbCc2;
    mCb2.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru
    
    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Středisko:';
    mLabel3.Top := 110;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 100;

    mCbCc3:= Tlabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc3.Parent:= mForm;
    //mCbCc3.BevelOuter:= bvLowered;
    mCbCc3.Left:= 228;
    mCbCc3.Top:= 110;
    mCbCc3.Width:= 255;

    mCb3:= TRollComboEdit.Create(mForm);
    mCb3.Parent:= mForm;

    mCb3.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCb3.Complete:= True;
    mCb3.ForcedField:= True;
    mCb3.Prefilling:= pmNone;
    mCb3.DataText:=ADivision_ID;
    mCb3.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb3.Top:= 110;
    mCb3.Left:= 117;
    mCb3.Width:= 108;
    mCb3.ConnectedControl:= mCbCc3;
    mCb3.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 146;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 146;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
   // if mButCancel.OnC
    if mResult = 1 then begin
        AFirm_ID := mCb2.DataText;
        ADocQueue_ID:= mcb.DataText;
        AStore_ID:=mcb1.DataText;
        ADivision_ID:=mcb3.DataText;
        Result:=True;
        end;
    if not (mResult=1) then Result := False;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

begin
end.