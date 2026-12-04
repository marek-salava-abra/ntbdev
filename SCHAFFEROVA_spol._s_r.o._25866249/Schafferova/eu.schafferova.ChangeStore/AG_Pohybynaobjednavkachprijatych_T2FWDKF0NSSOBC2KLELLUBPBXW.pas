procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'Změní sklad';
  mBut.Category := 'tabList';
  mBut.OnExecute := @ChangeStore;
end;

Procedure ChangeStore(Sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mStore_ID:string;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mList);
 if mlist.Count>0 then begin
   if NxMessageBox('Dotaz','Přejete změnit sklad?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
       mStore_ID := GetStore_ID(mList.count,mSite);
       if not(NxIsEmptyOID(mStore_ID)) then begin
          WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
            for i:=1 to mlist.count-1 do begin
               try
                mBO:=mOS.CreateObject(Class_ReceivedOrderRow);
                mbo.Load(mlist.Strings[i],nil);
                mBO.SetFieldValueAsString('Store_ID',mStore_ID);
                mBO.Save;
                mBO.Free;
               except
                NxShowSimpleMessage(ExceptionMessage,mSite);
               end;
               WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
               WaitWin.StepIt;
            end;
           WaitWin.Stop;
       end;
   end;
 end;
end;

function GetStore_ID(ACount : Integer; ASite : TSiteform) : string;
var mForm : TForm;
    mCb: TRollComboEdit;
    mCbCc: TLabel;
    mLabel1, mLabel2, mLabel3 : TLabel;
    mButOk, mButCancel : TButton;
    mResult : integer;
begin
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 409;
    mForm.Height:= 148;
    mForm.Caption := 'Výběr skladu';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Počet označených řádků:';
    mLabel1.Top := 8;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 128;

    mLabel2 := TLabel.Create(mForm);
    mLabel2.Parent := mForm;
    mLabel2.Caption := IntToStr(ACount);
    mLabel2.Top := 8;
    mLabel2.Left := 150;
    mLabel2.Height := 13;
    mLabel2.Width := 20;
    mLabel2.Font.Style := [fsBold];

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Vyběr skladu:';
    mLabel3.Top := 29;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 200;
    mLabel3.Font.Size := 10;
    mLabel3.Font.Style := [fsUnderline];

    mCbCc:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCc.Left:= 128;
    mCbCc.Top:= 52;
    mCbCc.Width:= 255;

    mCb:= TRollComboEdit.Create(mForm);
    mCb.Parent:= mForm;

    mCb.ClassID:= 'O3ZO2K155FDL3CL100C4RHECN0';
    mCb.Complete:= True;
    mCb.ForcedField:= True;
    mCb.Prefilling:= pmNone;
    mCb.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb.Top:= 52;
    mCb.Left:= 17;
    mCb.Width:= 108;
    mCb.ConnectedControl:= mCbCc;
    mCb.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 79;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 79;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
   // if mButCancel.OnC
    if mResult = 1 then
        Result := mCb.DataText
    else Result := '';
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

begin
end.