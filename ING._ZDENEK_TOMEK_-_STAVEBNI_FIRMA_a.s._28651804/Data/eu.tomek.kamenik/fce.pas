

function CreateStoreCard(var ASite:TSiteForm; var aQuantity, aUnitPrice :Extended):String;
var
 i:integer;
 mOS:TNxCustomObjectSpace;
 mNazev_ID, mTloustka_ID, mPovrch_ID, mDruhKamene_ID, mSarzeText:string;
 mRozmerA, mRozmerB, mJakost, tmpRes:integer;
 mBO:TNxCustomBusinessObject;
 mUnitPrice:Extended;
 mUnits:TNxCustomBusinessMonikerCollection;
begin
  mDruhKamene_ID:='';
  mNazev_ID:='';
  mPovrch_ID:='';
  mJakost:=0;
  mRozmerB:=0;
  mrozmera:=0;
  tmpRes:=0;
  mTloustka_ID:='';
  mSarzeText:='';
  Result:='';
  mUnitPrice:=0;

  GetDialogData(ASite, mDruhKamene_ID, mNazev_ID,mPovrch_ID, mTloustka_ID, mSarzeText,mRozmerA, mRozmerB, mJakost, tmpRes, mUnitPrice);
  if tmpRes=1 then begin
     if NxIsEmptyOID(mDruhKamene_ID) then begin
       NxShowSimpleMessage('Není vyplněn druh kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsEmptyOID(mNazev_ID) then begin
       NxShowSimpleMessage('Není vyplněn název kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsEmptyOID(mPovrch_ID) then begin
       NxShowSimpleMessage('Není vyplněn druh povrchu. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsEmptyOID(mTloustka_ID) then begin
       NxShowSimpleMessage('Není vyplněna tloušťka kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if mJakost=0 then begin
       NxShowSimpleMessage('Není vyplněna jakost kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if mRozmerA=0 then begin
       NxShowSimpleMessage('Není vyplněn rozměr A. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if mRozmerB=0 then begin
       NxShowSimpleMessage('Není vyplněn rozměr B. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsBlank(mSarzeText) then begin
       NxShowSimpleMessage('Není vyplněna šarže. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     try
       mBO:=ASite.BaseObjectSpace.CreateObject(Class_StoreCard);
       mBO.New;
       mbo.Prefill;
        mBO.SetFieldValueAsString('X_Povrch_ID',mPovrch_ID);
        mBO.SetFieldValueAsString('X_Kamen_ID', mDruhKamene_ID);
        mBO.SetFieldValueAsString('X_Tloustka_ID', mTloustka_ID);
        mBO.SetFieldValueAsString('X_Nazev_ID', mNazev_ID);
        mBO.SetFieldValueAsInteger('X_Jakost', mJakost);
        mBO.SetFieldValueAsInteger('X_rozmer_A',mRozmerA);
        mBO.SetFieldValueAsInteger('X_rozmer_B',mRozmerB);
        mBO.SetFieldValueAsString('X_sarze',mSarzeText);
        mBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
        mBO.SetFieldValueAsString('Code',
         AnsiLeftStr(Format('%s-%s-%s-%s-%s-%s-%s-%s',
          [mBO.GetFieldValueAsString('X_Kamen_ID.code'),
           mBO.GetFieldValueAsString('X_nazev_ID.code'),
           mBO.GetFieldValueAsString('X_povrch_ID.code'),
           mBO.GetFieldValueAsString('X_tloustka_ID.code'),
           IntToStr(mJakost),
           AnsiRightStr('000'+IntToStr(mRozmerA),4),
           AnsiRightStr('000'+IntToStr(mRozmerB),4),
           mSarzeText]),40));
         mBO.SetFieldValueAsString('Name',
         Format('%s %s %s šarže: %s ',
          [mBO.GetFieldValueAsString('X_nazev_ID.name'),
           mBO.GetFieldValueAsString('X_povrch_ID.name'),
           mBO.GetFieldValueAsString('X_tloustka_ID.name'),
           mSarzeText]));
         mbo.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
         mbo.SetFieldValueAsString('VatRate_ID','02100X0000');
         mUnits:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits'));
         mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
         mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mbo.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
         mBO.SetFieldValueAsString('MainUnitCode','m2');
       mbo.save;
       aUnitPrice:=mUnitPrice;
       aQuantity:=NxRoundByValue((mRozmerA/1000)*(mRozmerB/1000),ctArithmetic,0.0001);
       Result:=mBO.OID;
       mbo.Free;
     Except
      NxShowSimpleMessage('Něco se nepovedlo: '+ExceptionMessage,ASite);
     end;
  end;
 // Result:='1100000101';
end;


function CorrectStoreCard(var ASite:TSiteForm;var aStoreCard_ID:string; var aQuantity, aUnitPrice :Extended):String;
var
 i:integer;
 mOS:TNxCustomObjectSpace;
 mNazev_ID, mTloustka_ID, mPovrch_ID, mDruhKamene_ID, mSarzeText:string;
 mRozmerA, mRozmerB, mJakost, tmpRes:integer;
 mBO:TNxCustomBusinessObject;
 mUnitPrice:Extended;
 mUnits:TNxCustomBusinessMonikerCollection;
begin
  mBO:=ASite.BaseObjectSpace.CreateObject(Class_StoreCard);
  mBO.Load(aStoreCard_ID,nil);
  mDruhKamene_ID:=mBO.GetFieldValueAsString('X_Kamen_ID');
  mNazev_ID:=mBO.GetFieldValueAsString('X_Nazev_ID');
  mPovrch_ID:=mBO.GetFieldValueAsString('X_Povrch_ID');
  mJakost:=mBO.GetFieldValueAsInteger('X_Jakost');
  mRozmerB:=mBO.GetFieldValueAsInteger('X_Rozmer_B');
  mrozmerA:=mBO.GetFieldValueAsInteger('X_Rozmer_A');
  tmpRes:=0;
  mTloustka_ID:=mBO.GetFieldValueAsString('X_Tloustka_ID');
  Result:='';
  mUnitPrice:=aUnitPrice;
  mSarzeText:=mBO.getFieldValueAsString('X_sarze');
  GetDialogData(ASite, mDruhKamene_ID, mNazev_ID,mPovrch_ID, mTloustka_ID, mSarzeText,mRozmerA, mRozmerB, mJakost, tmpRes, mUnitPrice);
  if tmpRes=1 then begin
     if NxIsEmptyOID(mDruhKamene_ID) then begin
       NxShowSimpleMessage('Není vyplněn druh kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsEmptyOID(mNazev_ID) then begin
       NxShowSimpleMessage('Není vyplněn název kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsEmptyOID(mPovrch_ID) then begin
       NxShowSimpleMessage('Není vyplněn druh povrchu. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsEmptyOID(mTloustka_ID) then begin
       NxShowSimpleMessage('Není vyplněna tloušťka kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if mJakost=0 then begin
       NxShowSimpleMessage('Není vyplněna jakost kamene. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if mRozmerA=0 then begin
       NxShowSimpleMessage('Není vyplněn rozměr A. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if mRozmerB=0 then begin
       NxShowSimpleMessage('Není vyplněn rozměr B. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     if NxIsBlank(mSarzeText) then begin
       NxShowSimpleMessage('Není vyplněna šarže. Ukončuji zakládání karty.',ASite);
       exit;
     end;
     try

        mBO.SetFieldValueAsString('X_Povrch_ID',mPovrch_ID);
        mBO.SetFieldValueAsString('X_Kamen_ID', mDruhKamene_ID);
        mBO.SetFieldValueAsString('X_Tloustka_ID', mTloustka_ID);
        mBO.SetFieldValueAsString('X_Nazev_ID', mNazev_ID);
        mBO.SetFieldValueAsInteger('X_Jakost', mJakost);
        mBO.SetFieldValueAsInteger('X_rozmer_A',mRozmerA);
        mBO.SetFieldValueAsInteger('X_rozmer_B',mRozmerB);
        mBO.SetFieldValueAsString('X_sarze',mSarzeText);
        mBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
        mBO.SetFieldValueAsString('Code',
         AnsiLeftStr(Format('%s-%s-%s-%s-%s-%s-%s-%s',
          [mBO.GetFieldValueAsString('X_Kamen_ID.code'),
           mBO.GetFieldValueAsString('X_nazev_ID.code'),
           mBO.GetFieldValueAsString('X_povrch_ID.code'),
           mBO.GetFieldValueAsString('X_tloustka_ID.code'),
           IntToStr(mJakost),
           AnsiRightStr('000'+IntToStr(mRozmerA),4),
           AnsiRightStr('000'+IntToStr(mRozmerB),4),
           mSarzeText]),40));
         mBO.SetFieldValueAsString('Name',
         Format('%s %s %s šarže: %s ',
          [mBO.GetFieldValueAsString('X_nazev_ID.name'),
           mBO.GetFieldValueAsString('X_povrch_ID.name'),
           mBO.GetFieldValueAsString('X_tloustka_ID.name'),
           mSarzeText]));

       mbo.save;
       aUnitPrice:=mUnitPrice;
       aQuantity:=NxRoundByValue((mRozmerA/1000)*(mRozmerB/1000),ctArithmetic,0.0001);
       Result:=mBO.OID;
       mbo.Free;
     Except
      NxShowSimpleMessage('Něco se nepovedlo: '+ExceptionMessage,ASite);
     end;
  end;
 // Result:='1100000101';
end;

function GetDialogData(var bSite:TSiteForm; var aDruhKamene_ID, aNazevKamene_ID, aPovrch_ID, aTloustka_ID, aSarze:string;
                       var aRozmerA, aRozmerB, aJakost, aResult:Integer; var dUnitPrice:Extended):Boolean;
var
 mCbNazev, mCbTloustka, mCbPovrch, mCbDruhKamene:TRollComboEdit;
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
 mCbCcDruhKamene, mCbCcNazevKamene, mCbCcPovrch, mCbCcTloustka:TLabel;
 mEd:TEdit;
 mNumEd1, mNumEd2, mNumEd3, mNumEd4:TNumEdit;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro kartu:';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Druh kamene:';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcDruhKamene:= TLabel.Create(mForm);
    mCbCcDruhKamene.Parent:= mForm;
    mCbCcDruhKamene.Left:= 236;
    mCbCcDruhKamene.Top:= 11;
    mCbCcDruhKamene.Width:= 255;

    mCbDruhKamene:= TRollComboEdit.Create(mForm);
    mCbDruhKamene.Parent:= mForm;

    mCbDruhKamene.ClassID:= 'AE1PFJGAHK24V5F2OPNBX3L3C0';
    mCbDruhKamene.Complete:= True;
    mCbDruhKamene.Prefilling:= pmNone;
    mCbDruhKamene.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbDruhKamene.Top:= 10;
    mCbDruhKamene.Left:= 125;
    mCbDruhKamene.Width:= 108;
    mCbDruhKamene.DataText:=aDruhKamene_ID;
    mCbDruhKamene.ConnectedControl:= mCbCcDruhKamene;
    mCbDruhKamene.ConnectedControlField:= 'Name';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Název kamene:';
    mLabel.Top := 36;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcNazevKamene:= TLabel.Create(mForm);
    mCbCcNazevKamene.Parent:= mForm;
    mCbCcNazevKamene.Left:= 236;
    mCbCcNazevKamene.Top:= 36;
    mCbCcNazevKamene.Width:= 255;

    mCbNazev:= TRollComboEdit.Create(mForm);
    mCbNazev.Parent:= mForm;

    mCbNazev.ClassID:= '5DMXFQIEO3RO51NHKZJBQXQRH0';
    mCbNazev.Complete:= True;
    mCbNazev.Prefilling:= pmNone;
    mCbNazev.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbNazev.Top:= 35;
    mCbNazev.Left:= 125;
    mCbNazev.Width:= 108;
    mCbNazev.DataText:=aNazevKamene_ID;
    mCbNazev.ConnectedControl:= mCbCcNazevKamene;
    mCbNazev.ConnectedControlField:= 'Name';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Povrch:';
    mLabel.Top := 61;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcPovrch:= TLabel.Create(mForm);
    mCbCcPovrch.Parent:= mForm;
    mCbCcPovrch.Left:= 236;
    mCbCcPovrch.Top:= 61;
    mCbCcPovrch.Width:= 255;

    mCbPovrch:= TRollComboEdit.Create(mForm);
    mCbPovrch.Parent:= mForm;

    mCbPovrch.ClassID:= '0OTSUOYQW1T4R5UETUQHCSPUXW';
    mCbPovrch.Complete:= True;
    mCbPovrch.Prefilling:= pmNone;
    mCbPovrch.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbPovrch.Top:= 61;
    mCbPovrch.Left:= 125;
    mCbPovrch.Width:= 108;
    mCbPovrch.DataText:=aPovrch_ID;
    mCbPovrch.ConnectedControl:= mCbCcPovrch;
    mCbPovrch.ConnectedControlField:= 'Name';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Tloušťka:';
    mLabel.Top := 86;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcTloustka:= TLabel.Create(mForm);
    mCbCcTloustka.Parent:= mForm;
    mCbCcTloustka.Left:= 236;
    mCbCcTloustka.Top:= 86;
    mCbCcTloustka.Width:= 255;

    mCbTloustka:= TRollComboEdit.Create(mForm);
    mCbTloustka.Parent:= mForm;

    mCbTloustka.ClassID:= 'FJMRHH5VA5LOV0OA305QEHBF4W';
    mCbTloustka.Complete:= True;
    mCbTloustka.Prefilling:= pmNone;
    mCbTloustka.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbTloustka.Top:= 86;
    mCbTloustka.Left:= 125;
    mCbTloustka.Width:= 108;
    mCbTloustka.DataText:=aTloustka_ID;
    mCbTloustka.ConnectedControl:= mCbCcTloustka;
    mCbTloustka.ConnectedControlField:= 'Name';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Jakost:';
    mLabel.Top := 111;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd1 := TNumEdit.Create(mForm);
    mNumEd1.Left := 125;
    mNumEd1.Top := 111;
    mNumEd1.Width := 80;
    mNumed1.DecimalPlaces:=0;
    mNumEd1.Value := aJakost;
    mNumEd1.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr A v mm:';
    mLabel.Top := 136;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd2 := TNumEdit.Create(mForm);
    mNumEd2.Left := 125;
    mNumEd2.Top := 136;
    mNumEd2.Width := 80;
    mNumed2.DecimalPlaces:=0;
    mNumEd2.Value := aRozmerA;
    mNumEd2.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr B v mm:';
    mLabel.Top := 161;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd3 := TNumEdit.Create(mForm);
    mNumEd3.Left := 125;
    mNumEd3.Top := 161;
    mNumEd3.Width := 80;
    mNumed3.DecimalPlaces:=0;
    mNumEd3.Value := aRozmerB;
    mNumEd3.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Šarže:';
    mLabel.Top := 186;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd := TEdit.Create(mForm);
    mEd.Left := 125;
    mEd.Top := 185;
    mEd.Width := 400;
    mEd.Text := aSarze;
    mEd.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Cena za jednotku:';
    mLabel.Top := 211;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd4:= TNumEdit.Create(mForm);
    mNumEd4.Left := 125;
    mNumEd4.Top := 211;
    mNumEd4.Width := 80;
    mNumEd4.DecimalPlaces:=2;
    mNumEd4.Value := dUnitPrice;
    mNumEd4.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 230;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 230;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    aResult:=mResult;
    if mResult = 1 then begin
        aDruhKamene_ID:=mCbDruhKamene.DataText;
        aNazevKamene_ID:=mCbNazev.DataText;
        aPovrch_ID:=mCbPovrch.DataText;
        aTloustka_ID:=mCbTloustka.DataText;
        aJakost:=Trunc(mNumEd1.value);
        aRozmerA:=Trunc(mNumEd2.value);
        aRozmerB:=Trunc(mNumEd3.value);
        dUnitPrice:=mNumEd4.value;
        aSarze:=mEd.Text;
        Result:=true;
    end;
  end;
end;

function GetMaterial_ID(var bSite:TSiteForm; var aStoreCard_ID, aTloustka, aRozmerA, aRozmerB, aKamen_ID, aPovrch_ID:string;
                       var  aResult:Integer):Boolean;
var
 mCbNazev, mCbTloustka, mCbPovrch, mCbDruhKamene:TRollComboEdit;
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
 mCbCcDruhKamene, mCbCcNazevKamene, mCbCcPovrch, mCbCcTloustka:TLabel;
 mEd:TEdit;
 mNumEd1, mNumEd2, mNumEd3:TNumEdit;
 mAllowed, mAllowed1, mAllowed2:TStringList;
 mSQL, mSQL1, mSQL2:string;
 mParam, mParam1, mParam2:string;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 115;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro výrobu:';
    mAllowed:=TStringList.create;
    mAllowed1:=TStringList.create;
    mAllowed2:=TStringList.create;
    mSQL:='Select sc.id from storecards sc where sc.storecardcategory_id=''2000000101'' ';
    mSQL1:='Select sc.id from storecards sc left join defrolldata drd on drd.id=sc.X_Tloustka_ID '+
           ' where sc.storecardcategory_id=''2000000101'' and drd.clsid=''X2BCQHQNGHJOZ41YDZ3AGVFAZ0'' and drd.code='+QuotedStr(aTloustka)+' and sc.X_Rozmer_A>'+aRozmerA+' and sc.X_rozmer_B>'+aRozmerB;
    mSQL2:='Select sc.id from storecards sc left join storesubcards ssc on ssc.storecard_id=sc.id left join defrolldata drd on drd.id=sc.X_Tloustka_ID '+
           ' where ssc.quantity>0 and sc.storecardcategory_id=''2000000101'' and drd.clsid=''X2BCQHQNGHJOZ41YDZ3AGVFAZ0'' and sc.X_Kamen_ID='+Quotedstr(aKamen_ID)+
           ' and sc.X_Povrch_ID='+Quotedstr(aPovrch_ID)+' and drd.code='+QuotedStr(aTloustka)+' and sc.X_Rozmer_A>='+aRozmerA+' and sc.X_rozmer_B>='+aRozmerB;

    bSite.BaseObjectSpace.SQLSelect(mSQL,mAllowed);
    bSite.BaseObjectSpace.SQLSelect(mSQL1,mAllowed1);
    bSite.BaseObjectSpace.SQLSelect(mSQL2,mAllowed2);
    mParam:=mAllowed.DelimitedText;
    mParam1:=mAllowed1.DelimitedText;
    mParam2:=mAllowed2.DelimitedText;
    mAllowed.free;
    mallowed1.free;
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Materiál:';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcDruhKamene:= TLabel.Create(mForm);
    mCbCcDruhKamene.Parent:= mForm;
    mCbCcDruhKamene.Left:= 236;
    mCbCcDruhKamene.Top:= 11;
    mCbCcDruhKamene.Width:= 255;

    mCbDruhKamene:= TRollComboEdit.Create(mForm);
    mCbDruhKamene.Parent:= mForm;

    mCbDruhKamene.ClassID:= 'S3WZQKDB5FDL342M01C0CX3FCC';
    mCbDruhKamene.Complete:= True;
    mCbDruhKamene.Prefilling:= pmNone;
    mCbDruhKamene.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbDruhKamene.Top:= 10;
    mCbDruhKamene.Left:= 125;
    mCbDruhKamene.Width:= 108;
    mCbDruhKamene.DataText:=aStoreCard_ID;
    if not(NxIsBlank(aTloustka)) and not(NxIsEmptyOID(aKamen_ID)) and not(NxIsEmptyOID(aPovrch_ID)) then mCbDruhKamene.Parameters.Add('_Allowed='+mParam2);
    if not(NxIsBlank(aTloustka)) and NxIsEmptyOID(aKamen_ID) and NxIsEmptyOID(aPovrch_ID) then mCbDruhKamene.Parameters.Add('_Allowed='+mParam1);
    if NxIsBlank(aTloustka) and NxIsEmptyOID(aKamen_ID) and NxIsEmptyOID(aPovrch_ID) then mCbDruhKamene.Parameters.Add('_Allowed='+mParam);
    mCbDruhKamene.ConnectedControl:= mCbCcDruhKamene;
    mCbDruhKamene.ConnectedControlField:= 'Name';

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 50;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 50;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    aResult:=mResult;
    if mResult = 1 then begin
        aStoreCard_ID:=mCbDruhKamene.DataText;

        Result:=true;
    end;
  end;
end;

function GetQuantity(AOS : TNxCustomObjectSpace; aStoreCard_ID : string) : Extended;
const
  cSQL = 'SELECT Sum(quantity) FROM StoreSubcards WHERE StoreCard_ID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetProducedQuantity(AOS : TNxCustomObjectSpace; aStoreCard_ID : string) : Extended;
const
  cSQL = 'SELECT Sum(sd2.quantity) FROM storedocuments sd left join storedocuments2 sd2 on sd.id =sd2.parent_id WHERE sd.documenttype=''39'' and sd2.StoreCard_ID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetTloustka_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM defrolldata where clsid=''X2BCQHQNGHJOZ41YDZ3AGVFAZ0'' and Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='Q751000101'
  finally
    mList.Free;
  end;
end;


begin
end.