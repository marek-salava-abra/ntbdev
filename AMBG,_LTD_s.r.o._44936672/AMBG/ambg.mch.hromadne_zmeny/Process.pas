uses 'ambg.mch.hromadne_zmeny.Process_00',
     'ambg.mch.hromadne_zmeny.Process_01',
     'ambg.mch.hromadne_zmeny.Process_02',
     'ambg.mch.hromadne_zmeny.Process_03',
     'ambg.mch.hromadne_zmeny.Process_04';

procedure AMBG_MCH_HromadneZmeny_Process_Run(mSiteForm: TSiteForm);
  var
    mFormular: TForm;
    mButton00: TButton;
    mButton01: TButton;
    mButton02: TButton;
    mButton03: TButton;
    mButton04: TButton;
    mButtonCancel: TButton;

  begin

    // formular
    mFormular:= TForm.Create(mSiteForm);

    mFormular.Name:= 'formularHromadnychUprav';
    mFormular.Caption:= 'Hromadné úpravy';
    mFormular.Width:= 700;
    mFormular.Height:= 460;
    mFormular.Position:= poScreenCenter;
    mFormular.BorderStyle:= bsSingle;

    // tlacitko StoreCard.EAN -> StoreCard.MainUnitCode.EAN
    mButton00:= TButton.Create(mFormular);
    mButton00.Parent:= mFormular;
    mButton00.Name:= 'button00';
    mButton00.Caption:= 'Jednorázový hromadný update Country,SkupProdeje (data jsou uložena v kódu)';
    mButton00.Left:= 10;
    mButton00.Width:= mFormular.Width - mButton00.Left - 25;
    mButton00.Top:= 10;
    mButton00.Height:= 25;
    mButton00.OnClick:= @FormButton00_Click;

    mButton01:= TButton.Create(mFormular);
    mButton01.Parent:= mFormular;
    mButton01.Name:= 'button01';
    mButton01.Caption:= 'Jednorázový hromadný update SC.Producer_ID, SC.X_NOVA_POLOZKA (data jsou uložena v kódu)';
    mButton01.Left:= 10;
    mButton01.Width:= mFormular.Width - mButton00.Left - 25;
    mButton01.Top:= 40;
    mButton01.Height:= 25;
    mButton01.OnClick:= @FormButton01_Click;

    mButton02:= TButton.Create(mFormular);
    mButton02.Parent:= mFormular;
    mButton02.Name:= 'button02';
    mButton02.Caption:= 'Jednorázový hromadný update Firms (data jsou uložena v kódu)';
    mButton02.Left:= 10;
    mButton02.Width:= mFormular.Width - mButton00.Left - 25;
    mButton02.Top:= 70;
    mButton02.Height:= 25;
    mButton02.OnClick:= @FormButton02_Click;

    mButton03:= TButton.Create(mFormular);
    mButton03.Parent:= mFormular;
    mButton03.Name:= 'button03';
    mButton03.Caption:= 'Jednorázový hromadný update Skladů (data jsou uložena v kódu)';
    mButton03.Left:= 10;
    mButton03.Width:= mFormular.Width - mButton00.Left - 25;
    mButton03.Top:= 100;
    mButton03.Height:= 25;
    mButton03.OnClick:= @FormButton03_Click;

    mButton04:= TButton.Create(mFormular);
    mButton04.Parent:= mFormular;
    mButton04.Name:= 'button04';
    mButton04.Caption:= 'Jednorázový hromadný update Názvů Provozoven - dle seznamu změna názvu bez entrů';
    mButton04.Left:= 10;
    mButton04.Width:= mFormular.Width - mButton00.Left - 25;
    mButton04.Top:= 130;
    mButton04.Height:= 25;
    mButton04.OnClick:= @FormButton04_Click;

    // tlacitko storno
    mButtonCancel:= TButton.Create(mFormular);
    mButtonCancel.Parent:= mFormular;
    mButtonCancel.Name:= 'buttonCancel';
    mButtonCancel.Caption:= 'Zavřít';
    mButtonCancel.Left:= mButton00.Left;
    mButtonCancel.Width:= mFormular.Width - mButton00.Left - 25;
    mButtonCancel.Top:= mFormular.Height - 75;
    mButtonCancel.Height:= 25;
    mButtonCancel.OnClick:= @FormCancel_Click;

    mFormular.ShowModal(mSiteForm);
    mFormular.Free();

  end;

// po stisknuti tlacitka Storno
procedure FormCancel_Click(Sender: TObjectList);
  begin
    TForm(TButton(Sender).Parent).Close;
  end;

procedure FormButton00_Click(Sender: TObjectList);
  var
    mObjectSpace: TNxCustomObjectSpace;
  begin
    mObjectSpace:= TComponent(Sender).Site.BaseObjectSpace;
    AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirm_00(mObjectSpace);
    ShowMessage('Hotovo');
  end;

procedure FormButton01_Click(Sender: TObjectList);
  var
    mObjectSpace: TNxCustomObjectSpace;
  begin
    mObjectSpace:= TComponent(Sender).Site.BaseObjectSpace;
    AMBG_MCH_HromadneZmeny_Process_Run_UpdateStoreCard_01(mObjectSpace);
    ShowMessage('Hotovo');
  end;

procedure FormButton02_Click(Sender: TObjectList);
  var
    mObjectSpace: TNxCustomObjectSpace;
  begin
    mObjectSpace:= TComponent(Sender).Site.BaseObjectSpace;
    AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirms_02(mObjectSpace);
    ShowMessage('Hotovo');
  end;

procedure FormButton03_Click(Sender: TObjectList);
  var
    mObjectSpace: TNxCustomObjectSpace;
  begin
    mObjectSpace:= TComponent(Sender).Site.BaseObjectSpace;
    AMBG_MCH_HromadneZmeny_Process_Run_UpdateStore_03(mObjectSpace);
    ShowMessage('Hotovo');
  end;

procedure FormButton04_Click(Sender: TObjectList);
  var
    mObjectSpace: TNxCustomObjectSpace;
  begin
    mObjectSpace:= TComponent(Sender).Site.BaseObjectSpace;
    AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirmOffice_04(mObjectSpace);
    ShowMessage('Hotovo');
  end;

begin
end.