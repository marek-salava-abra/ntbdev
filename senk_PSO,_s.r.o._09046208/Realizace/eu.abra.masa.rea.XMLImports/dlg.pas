



Function GetDataForInvoice(var ASite : TSiteform; var aDocQueue_ID,aAccount_ID, aDivision_ID,aExpenseType_ID, aDescription:string; var aResult, aImportType:Integer ):Boolean;
var
    mLabel, mCbCCDocQueue, mCbCCAccount, mCbCCDivision, mCbCCExpensetype: TLabel;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCbDocQueue, mCbAccount, mCbDivision, mCBExpensetype: TRollComboEdit;
    mCBImporType:TComboBox;
    mImportType, mInvoiceList, mAccountList:TStringList;
    mName:string;
    mCbOperation:TRollComboEdit;
    mEd1:TEdit;
    mOS:TNxCustomObjectSpace;
 begin
 if ASite <> nil then begin
    mOS:=ASite.BaseObjectSpace;
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro import dokladu:';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mInvoiceList:=TStringList.Create;
    mOS.SQLSelect('Select id from docqueues where documenttype=''04'' and hidden=''N'' ',mInvoiceList);

    mAccountList:=TStringList.Create;
    mOS.SQLSelect('select id from accounts where AccountType = ''C'' AND Hidden = ''N'' AND IsIncomplete = ''N'' ',mAccountList);

    mImportType:=TStringList.Create;
    mImportType.add('řádky');
    mImportType.add('jen souhrn');

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Řada dokladu:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCDocQueue:= TLabel.Create(mForm);
    mCbCCDocQueue.Parent:= mForm;
    mCbCCDocQueue.Left:= 236;
    mCbCCDocQueue.Top:= (mCount*25)+12;
    mCbCCDocQueue.Width:= 255;

    mCbDocQueue:= TRollComboEdit.Create(mForm);
    mCbDocQueue.Parent:= mForm;
    mCbDocQueue.ClassID:= Roll_DocQueues;
    mCbDocQueue.Complete:= True;
    mCbDocQueue.Prefilling:= pmNone;
    mCbDocQueue.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbDocQueue.Top:= (mCount*25)+10;
    mCbDocQueue.Left:= 140;
    mCbDocQueue.Width:= 80;
    mCbDocQueue.ConnectedControl:= mCbCCDocQueue;
    mCbDocQueue.ConnectedControlField:= 'Name';
    mCbDocQueue.Parameters.Clear;
    mCbDocQueue.Parameters.Add('_Allowed='+mInvoiceList.DelimitedText);

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Středisko:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCDivision:= TLabel.Create(mForm);
    mCbCCDivision.Parent:= mForm;
    mCbCCDivision.Left:= 236;
    mCbCCDivision.Top:= (mCount*25)+12;
    mCbCCDivision.Width:= 255;

    mCbDivision:= TRollComboEdit.Create(mForm);
    mCbDivision.Parent:= mForm;
    mCbDivision.ClassID:= Roll_Divisions;
    mCbDivision.Complete:= True;
    mCbDivision.Prefilling:= pmNone;
    mCbDivision.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbDivision.Top:= (mCount*25)+10;
    mCbDivision.Left:= 140;
    mCbDivision.Width:= 80;
    mCbDivision.ConnectedControl:= mCbCCDivision;
    mCbDivision.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Účet:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCAccount:= TLabel.Create(mForm);
    mCbCCAccount.Parent:= mForm;
    mCbCCAccount.Left:= 236;
    mCbCCAccount.Top:= (mCount*25)+12;
    mCbCCAccount.Width:= 255;

    mCbAccount:= TRollComboEdit.Create(mForm);
    mCbAccount.Parent:= mForm;
    mCbAccount.ClassID:= Roll_Accounts;
    mCbAccount.Complete:= True;
    mCbAccount.Prefilling:= pmNone;
    mCbAccount.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbAccount.Top:= (mCount*25)+10;
    mCbAccount.Left:= 140;
    mCbAccount.Width:= 80;
    mCbAccount.ConnectedControl:= mCbCCAccount;
    mCbAccount.ConnectedControlField:= 'Name';
    mCbAccount.Parameters.Clear;
    mCbAccount.Parameters.Add('_Allowed='+mAccountList.DelimitedText);

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Typ výdaje:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCExpensetype:= TLabel.Create(mForm);
    mCbCCExpensetype.Parent:= mForm;
    mCbCCExpensetype.Left:= 236;
    mCbCCExpensetype.Top:= (mCount*25)+12;
    mCbCCExpensetype.Width:= 255;

    mCBExpensetype:= TRollComboEdit.Create(mForm);
    mCBExpensetype.Parent:= mForm;
    mCBExpensetype.ClassID:= Roll_ExpenseTypes;
    mCBExpensetype.Complete:= True;
    mCBExpensetype.Prefilling:= pmNone;
    mCBExpensetype.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCBExpensetype.Top:= (mCount*25)+10;
    mCBExpensetype.Left:= 140;
    mCBExpensetype.Width:= 80;
    mCBExpensetype.ConnectedControl:= mCbCCExpensetype;
    mCBExpensetype.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Popis:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd1 := TEdit.Create(mForm);
    mEd1.Left := 140;
    mEd1.Top := (mCount*25)+10;
    mEd1.Width := 300;
    mEd1.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Importovat:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCBImporType:= TComboBox.Create(mForm);
    mCBImporType.Parent:=mForm;
    mCBImporType.Left := 140;
    mCBImporType.Top := (mCount*25)+10;
    mCBImporType.Width := 80;
    mCBImporType.Text := '';
    mCBImporType.Items:=mImportType;
    mCBImporType.ItemIndex:=0;

    mCount:= mCount+1;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aResult:=1;
         Result:=True;
         aDocQueue_ID:=mCbDocQueue.DataText;
         aDivision_ID:=mCbDivision.DataText;
         aAccount_ID:=mCbAccount.DataText;
         aExpenseType_ID:=mCBExpensetype.DataText;
         aDescription:=mEd1.Text;
         aImportType:=mCBImporType.ItemIndex;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;



begin
end.