var
 mSQL2,mParam2, mSQL3,mParam3:String;
 dSite:TSiteForm;
 mForm:tform;
 mCbMaterial, mCbStoreBatch: TRollComboEdit;


function GetPiecelist_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID : string) : string;
const
  cSQL = 'SELECT ID FROM PLMPIECELISTS where StoreCard_ID=''%s'' and revided_id is null ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetRoutine_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID : string) : string;
const
  cSQL = 'SELECT ID FROM PLMROUTINES where StoreCard_ID=''%s'' and revided_id=''0000000000'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function CreateJobOrder(AOS: TNxCustomObjectSpace; AID: string): string;
var
  mOleApp: Variant;
  mGenReqObject: Variant;
  mDts: TDataset;
  mSQL, mPeriod_ID: string;

begin
  result := '';

  //nejprve si nagenerujeme požadavek - normy
  mOLEApp := GetAbraOLEApplication;
  mGenReqObject := mOleApp.CreateObject('@PLMProduceRequest');

  //vytvoření VYP
if true then begin
    mSQL := Format('Select P1.DocQueueForJO_ID, P1.TariffForJO_ID, P2.DocQueueForAWT_ID, P2.AccPresetDef_ID ' +
      ' from PLMPQParams P1 JOIN PLMJOSetParsQueues P2 ON P2.DocQueue_ID=P1.DocQueueForJO_ID where P1.DocQueue_ID=' +
      ' (Select max(DocQueue_ID) from PLMProduceRequests where id=%s)', [QuotedStr(AID)]);
    mDts := TMemoryDataset.Create(nil);
    try
      AOS.SQLSelect2(mSQL, mDts);
      if mDts.Active then begin
        mPeriod_ID := GetPeriodID(AOS, Date);
        mGenReqObject := mOleApp.CreateObject('@PLMProduceRequest');
        if mGenReqObject.GenerateJobOrder2(AID, mDts.FieldByName('DocQueueForJO_ID').AsString,
          mPeriod_ID, mDts.FieldByName('TariffForJO_ID').AsString, mDts.FieldByName('DocQueueForAWT_ID').AsString,
          mDts.FieldByName('AccPresetDef_ID').AsString) then
          result := mGenReqObject.Evaluate(AID, 'JobOrder_ID');
      end;
    finally
      mDts.free;
      mOleApp := nil;
      mGenReqObject := nil;
    end;
  end;
end;

function GetPeriodID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  mSQL: string;
  mStr: TStrings;
begin
  result := '0000000000';
  mSQL := Format('SELECT RPeriod_ID FROM GetFirstPeriodByDates(%s, %s, %s)', [FloatToStr(Date), FloatToStr(Date), QuotedStr('0000000000')]);
  mStr := TStringList.Create;
  try
    AOS.SQLSelect(mSQL, mStr);
    if mStr.Count > 0 then
      result := mStr.Strings[0];
  finally
    mStr.Free;
  end;
end;

Function GetMaterial_ID(var ASite : TSiteform; var aStoreCard_ID : string):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Vyberte materiál pro výrobu';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Skladová karta:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 10;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;

    mCbMaterialComposition.ClassID:= 'S3WZQKDB5FDL342M01C0CX3FCC';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 125;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aStoreCard_ID;
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aStoreCard_ID:=mCbMaterialComposition.DataText;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

Function GetDavka_ID(var ASite : TSiteform; var aDavka_ID : string):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Vyberte dávku';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Dávka:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 10;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;

    mCbMaterialComposition.ClassID:= 'MTNRLPWLT5YONAFCXETP2Q3C1G';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 125;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aDavka_ID;
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aDavka_ID:=mCbMaterialComposition.DataText;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

Function GetAddDavka_ID(var ASite : TSiteform; var aDavka_ID : string):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
    mSQL, mParam:string;
    mAllowed:TstringList;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Vyberte dávku';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Dávka:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 10;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;
    mAllowed:=TStringList.create;
    mSQL:='Select a.id from defrolldata a WHERE (A.Hidden = ''N'' ) AND (A.CLSID = ''2OW0D2JQZH441AE0FA0A0GKZ4K'' ) AND (A.X_PLExists LIKE ''N'' OR (A.X_PLExists is Null)) AND (A.X_VMVExists LIKE ''N'' OR (A.X_VMVExists is Null)) ';
    aSite.BaseObjectSpace.SQLSelect(mSQL,mAllowed);
    mParam:=mAllowed.DelimitedText;
    mCbMaterialComposition.ClassID:= 'MTNRLPWLT5YONAFCXETP2Q3C1G';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 125;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aDavka_ID;
    mCbMaterialComposition.Parameters.clear;
    mCbMaterialComposition.Parameters.Add('_Allowed='+mParam);
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aDavka_ID:=mCbMaterialComposition.DataText;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

Function GetVMVQuantity(var ASite : TSiteform; var aStoreCard_ID, aStoreBatch_ID : string; var aQuantity:Extended):Boolean;
var
    mLabel1,mCbCCMaterial: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbCcStoreBatch: TLabel;

begin
 Result:=False;
 if ASite <> nil then begin
    dsite:=ASite;
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 240;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Vyberte Skutečný materiál';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Skladová karta:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterial:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterial.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCCMaterial.Left:= 236;
    mCbCCMaterial.Top:= 12;
    mCbCCMaterial.Width:= 255;

    mCbMaterial:= TRollComboEdit.Create(mForm);
    mCbMaterial.Parent:= mForm;

    mCbMaterial.ClassID:= 'S3WZQKDB5FDL342M01C0CX3FCC';
    mCbMaterial.Complete:= True;
    mCbMaterial.Prefilling:= pmNone;
    mCbMaterial.TextField:= 'Code';  // položka podle které se bude vyhledávat
    mCbMaterial.Top:= 10;
    mCbMaterial.Left:= 125;
    mCbMaterial.Width:= 108;
    mCbMaterial.DataText:=aStoreCard_ID;
    mCbMaterial.OnExit:=@SetFilterBatch;
    mCbMaterial.ConnectedControl:= mCbCCMaterial;
    mCbMaterial.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Šarže:';
    mLabel1.Top := 35;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcStoreBatch:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcStoreBatch.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcStoreBatch.Left:= 236;
    mCbCcStoreBatch.Top:= 37;
    mCbCcStoreBatch.Width:= 255;

    mCbStoreBatch:= TRollComboEdit.Create(mForm);
    mCbStoreBatch.Parent:= mForm;

    mCbStoreBatch.ClassID:= 'C2BQY04KTVDL342W01C0CX3FCC';
    mCbStoreBatch.Complete:= True;
    mCbStoreBatch.Prefilling:= pmNone;
    mCbStoreBatch.TextField:= 'Name';  // položka podle které se bude vyhledávat středisko
    mCbStoreBatch.Top:= 35;
    mCbStoreBatch.Left:= 125;
    mCbStoreBatch.Width:= 108;
    mCbStoreBatch.DataText:=aStoreBatch_ID;
    mCbStoreBatch.ConnectedControl:= mCbCcStoreBatch;
    mCbStoreBatch.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Množství:';
    mLabel1.Top := 60;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNumEd:= TNumEdit.Create(mForm);
    mNumEd.Left := 125;
    mNumEd.Top := 60;
    mNumEd.Width := 120;
    mNumEd.Value := aQuantity;
    mNumEd.Parent := mForm;
    mNumEd.DecimalPlaces:=6;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 145;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 145;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then begin
      aStoreCard_ID:=mCbMaterial.DataText;
      aStoreBatch_id:=mCbStoreBatch.DataText;
      aQuantity:=mNumEd.value;
      Result:=True;
    end;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;



Function GetSplitQuantity(var ASite : TSiteform; var aQuantity : Extended):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte vyráběné množství';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Množství:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNumEd:= TNumEdit.Create(mForm);
    mNumEd.Left := 125;
    mNumEd.Top := 10;
    mNumEd.Width := 80;
    mNumEd.Value := aQuantity;
    mNumEd.Parent := mForm;



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aQuantity:=mNumEd.Value;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;


Function GetSplitQuantity2(var ASite : TSiteform; var aQuantity : Extended):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte počet zmetků';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Množství:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNumEd:= TNumEdit.Create(mForm);
    mNumEd.Left := 125;
    mNumEd.Top := 10;
    mNumEd.Width := 80;
    mNumEd.Value := aQuantity;
    mNumEd.Parent := mForm;



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aQuantity:=mNumEd.Value;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

Function GetTime(var ASite : TSiteform; var aTime : Extended):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd1:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte odpracovaný čas.';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Celkový čas (h):';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNumEd1:= TNumEdit.Create(mForm);
    mNumEd1.Left := 125;
    mNumEd1.Top := 10;
    mNumEd1.Width := 80;
    mNumEd1.Value := aTime;
    mNumEd1.Parent := mForm;



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aTime:=mNumEd1.Value;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

Procedure SetFilterBatch(Sender:TRollComboEdit);
var

 mAllowed:TstringList;
begin
    if not(NxIsEmptyOID(mcBMaterial.datatext)) then begin
    mAllowed:=TStringList.create;
    mSQL3 := 'select sb.id from StoreBatches sb left join storesubbatches ssb on sb.id=ssb.storebatch_id where ssb.quantity>0 and sb.StoreCard_ID=' + QuotedStr(mCbMaterial.datatext)+' and sb.hidden=''N'' ';
    dSite.BaseObjectSpace.SQLSelect(mSQL3,mAllowed);
    mParam3:=mAllowed.DelimitedText;
    mCbStoreBatch.Parameters.Clear;
    mCbStoreBatch.Parameters.Add('_Allowed='+mParam3);
    mAllowed.Free;
    end;
    if NxIsEmptyOID(mCbMaterial.datatext) then begin
    mAllowed:=TStringList.create;
    mSQL3 := 'select id from StoreBatches where hidden=''N'' ';
    dSite.BaseObjectSpace.SQLSelect(mSQL3,mAllowed);
    mParam3:=mAllowed.DelimitedText;
    mCbStoreBatch.Parameters.Clear;
    mCbStoreBatch.Parameters.Add('_Allowed='+mParam3);
    mAllowed.Free;


    end;
end;

begin
end.