uses 'eu.abra.tour.ProjectManagement.Lib';


procedure AddDocument(aSite :TSiteForm ; aBO : TNxCustomBusinessObject;aCategoryID : string; aType, aRelDef :integer);
var  mOID, mFileName,mdir ,mSQL : string;
     mDialog : TOpenDialog;
     i : integer;
     mDataTest : TMemoryDataSet;
begin
  if not Assigned(aBO) then exit;
  if  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') = '' then
  begin
    showmessage('Firma dodavatele nemá zkrácený název, nelze pokračovat.');
    exit;
  end;

  // dohledame strediska, zakazku,

  mdir := GetFirstSQLResult('select x_sourcedir from documentcategories where id = ' + QuotedStr(aCategoryID),aSite.BaseObjectSpace,'c:\');

  mDialog := TOpenDialog.Create(nil);
  try
    SetCurrentDir(mdir);
    chdir(mdir);
    mDialog.InitialDir := mdir;
    mDialog.Title := 'Výběr příloh k dokladu';
    mDialog.FileEditStyle:= fsComboBox;
    mDialog.Options := [ofAllowMultiSelect,ofDontAddToRecent];
    if mDialog.Execute then
    if mDialog.Files.Count > 0 then
      for i := 0 to mDialog.Files.Count - 1 do
        AddDocumentForFileName(aBO, mDialog.Files[i], aType, aRelDef, aSite );
  finally
    mDialog.Free;
  end;
end;

procedure AddDocumentForFileName(aBO : TNxCustomBusinessObject; aFileName : string;aType, aRelDef :integer; aSite : TSiteForm);
var  mBODoc, mBODocContent, mBOBusOrder,mBoBusOrderPrep, mBOBusOrderRoot : TNxCustomBusinessObject;
     mDocContents : TNxCustomBusinessMonikerCollection;
     mPArs : TNxParameters;
     mPar : TNxRawParameter;
     mProcList: TStringList;
     mFileName, mSQL, mCategoryID : string;
     mForm : TForm;
     medFileName, medExternalNumber, mEdDescription,medPrefix, mEdNote : TEdit;
     medDate : TDateEdit;
     mEdQuantity : TNumEdit;
     mBusOrderList : TStringList;
     mDataList : TMemoryDataset;
     i,mErrorCount : integer;
begin
  if not FileExists(aFileName) then exit;
  mBODoc := aBO.ObjectSpace.CreateObject(Class_Document);
  try
    mForm := CreateFileform(aSite, aFileName, medFileName,medExternalNumber, medDescription,medPrefix,mEdnote, medDate,mEdQuantity);
    case aType of
      1 :  medPrefix.Text :=  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') +   ' - DL';
      2 :  medPrefix.Text :=  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') +   ' - FP';
      3 :  medPrefix.Text :=  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') +   ' - SM';
      4 :  medPrefix.Text :=  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') +   ' - SO';
      5 :  medPrefix.Text :=  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') +   ' - FV';
    else
      medPrefix.Text :=  aBO.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika') +   ' - 00';
    end;

    if aBO.HasField('Description') then
       medDescription.Text := aBO.GetFieldValueAsString('Description');

    if  ((aBO.CLSID =  Class_ReceivedInvoice) or (aBO.CLSID = Class_IssuedInvoice )) then
    begin
      medExternalNumber.Text :=  aBO.GetFieldValueAsString('VarSymbol');
      medDate.Date := round( aBO.GetFieldValueAsDateTime('DocDate$DATE'));
      medQuantity.Enabled := false;
    end
    else
    begin
      medExternalNumber.Text :=  '';
      medDate.Date := round( date());
    end;

    OnChange(medDate);
    if mForm.ShowModal(aSite) <> mrOK then exit;

    mSQL :='' ;
    case aType of
      1: mSQL := 'select distinct b.division_id, a.X_OrderBusOrder_ID as busorder_id, case when ((b.code like ''%00000%'') or (b.code=''50000'') or (b.code=''60000'')) then ''A'' else ''N'' end as rootbusorder '+
              'from issuedorders a join busorders b on a.X_OrderBusOrder_ID = b.id where a.id = ' + quotedStr(aBO.OID);

      2: mSQL := 'select distinct a.division_id, a.busorder_id, case when  ((b.code like ''%00000%'') or (b.code=''50000'') or (b.code=''60000''))  then ''A'' else ''N'' end as rootbusorder '+
                 'from receivedinvoices2 a join busorders b on a.busorder_id = b.id where a.parent_id = ' + quotedStr(aBO.OID);

      3: mSQL := 'select distinct a.division_id, a.ID as busorder_id, case when ((a.code like ''%00000%'') or (a.code=''50000'') or (a.code=''60000''))   then ''A'' else ''N'' end as rootbusorder '+
            'from busorders a where a.id = ' + quotedStr(aBO.OID);

      4: mSQL := 'select distinct b.division_id, a.X_OrderBusOrder_ID as busorder_id, case when ((b.code like ''%00000%'') or (b.code=''50000'') or (b.code=''60000''))  then ''A'' else ''N'' end as rootbusorder '+
              'from issuedorders a join busorders b on a.X_OrderBusOrder_ID = b.id where a.id = ' + quotedStr(aBO.OID);


      5: mSQL := 'select distinct a.division_id, a.busorder_id, case when ((b.code like ''%00000%'') ) then ''A'' else ''N'' end as rootbusorder '+
            'from issuedinvoices2 a join busorders b on a.busorder_id = b.id where a.parent_id = ' + quotedStr(aBO.OID);
    end;
    //or (b.code=''50000'') or (b.code=''60000'')
    mDataList := TMemoryDataset.Create(nil);
    aBO.ObjectSpace.SQLSelect2(mSQL, mDatalist);
    if not mDataList.Eof then
    begin
      mDataList.first;
      while not mDataList.Eof do
      try
        try
         // cyklus za zakazky
          mBODoc.New;
          mBODoc.Prefill;
          //urceni category
          mFileName := '';
          mCategoryID := GetFirstSQLResult('select first 1 id from documentcategories where x_ContentType = ' + inttostr(aType) +
                     ' and division_id = ' + QuotedStr(mDataList.FieldByName('Division_ID').AsString  ) +
                     ' and x_baseorder = ' + quotedStr(mDataList.FieldByName('rootbusorder').AsString)
                     ,  aBO.ObjectSpace,'0000000000');

          mBODoc.SetFieldValueAsString('Category_ID',mCategoryID);
          mBODoc.SetFieldValueAsString('Firm_ID',aBO.GetFieldValueAsString('Firm_ID'));
          mBODoc.SetFieldValueAsString('Description',medPrefix.Text + ' - ' + medExternalNumber.Text + ' - '+ medDescription.Text);
          mBODoc.SetFieldValueAsDateTime('DocDate$DATE', medDate.Date);
          mBODoc.SetFieldValueAsString('X_Shortnote', Trim(AnsiLeftStr(mEdNote.Text,100)));
          mBODoc.SetFieldValueAsFloat('X_Quantity',mEdQuantity.Value);
          mBODoc.SetFieldValueAsString('BusOrder_ID', mDataList.FieldByName('BusOrder_ID').AsString);
          mBODoc.SetFieldValueAsString('Division_ID', mDataList.FieldByName('Division_ID').AsString);
          if NxIsEmptyOID(mCategoryID) then
          begin
            showmessage('Přesun souboru ' + aFileName + ' nelze dokončit.'+
                        ' Pro středisko '+ mBODoc.GetFieldValueAsString('Division_ID.Code') + ' a typ dokladu není kategorie dokumentů! ', aSite);
            raiseexception('category not set');
          end;

          if mBODoc.GetfieldValueAsInteger('BusOrder_ID.X_type') >3 then
          begin
            mBoBusOrderPrep := mBODoc.GetMonikerForFieldCode(mBODoc.GetFieldCode('BusOrder_ID')).BusinessObject;
            mBOBusOrder := mBoBusOrderPrep.GetMonikerForFieldCode(mBoBusOrderPrep.GetFieldCode('Parent_ID')).BusinessObject;
            mBOBusOrderRoot := mBOBusOrder.GetMonikerForFieldCode(mBOBusOrder.GetFieldCode('Parent_ID')).BusinessObject;
          end
          else
          if mBODoc.GetfieldValueAsInteger('BusOrder_ID.X_type') >0 then
          begin
            mBoBusOrderPrep := mBODoc.GetMonikerForFieldCode(mBODoc.GetFieldCode('BusOrder_ID')).BusinessObject;
            mBOBusOrderRoot := mBoBusOrderPrep.GetMonikerForFieldCode(mBoBusOrderPrep.GetFieldCode('Parent_ID')).BusinessObject;
          end
          else
            mBOBusOrderRoot := mBODoc.GetMonikerForFieldCode(mBODoc.GetFieldCode('BusOrder_ID')).BusinessObject;

          mFileName := mBODoc.GetFieldValueAsString('Category_ID.X_DirEvaluate');


          if NxAt('{firma}',mFileName) then
            mFileName :=NxSearchReplace(mFileName,'{firma}' , mBODoc.GetFieldValueAsString('Firm_ID.X_zkraceny_nazev_zakaznika')+'\',[srAll] );

          if mDataList.FieldByName('rootbusorder').AsString = 'A' then
           mFileName := NxEvalObjectExprAsStringDef(mBODoc,mFileName,'')
          else
           mFileName := NxEvalObjectExprAsStringDef(mBOBusOrderRoot,mFileName,'');

          if not DirectoryExists(mFileName) then
            if not NxCreatedir(mFileName) then RaiseException('Nepodařilo se založit adresář ' + mFileName);


          mFileName := mFileName +medFileName.Text;

          if not FileExists(mFileName) then
            NxCopyFile(aFileName, mFileName);

          if FileExists(mFileName) then
          begin
            mDocContents:= mBODoc.GetCollectionMonikerForFieldCode(mBODoc.GetFieldCode('Contents'));
            mBODocContent := mDocContents.AddNewObject;
            mBODocContent.SetFieldValueAsBoolean('ExternalFile', true);
            mBODocContent.SetFieldValueAsString('Description',aBO.DisplayName + ' - '+medDescription.Text);
            mBODocContent.SetFieldValueAsString('FileName',ExtractFileName(mFileName));
            mBODocContent.SetFieldValueAsString('PathAndFileName',mFileName);
            mBODoc.Save;
            NewRelation(aBO.ObjectSpace,aRelDef,aBO.OID,mBODoc.OID);
            if  aType = 4 then
            try
              mBOBusOrderRoot := mBODoc.GetMonikerForFieldCode(mBODoc.GetFieldCode('BusOrder_ID')).BusinessObject;
              mBOBusOrderRoot.SetFieldValueAsString('U_Uloz_SOD',mFileName );
              mBOBusOrderRoot.Save;
              mBOBusOrderRoot.Refresh;
            finally
              mBOBusOrderRoot.Free;
            end;
          end
          else
            raiseexception(mFileName);
        except
          if mFileName <> '' then
            showmessage('Přesun souboru ' + aFileName + ' do ' + mFileName + ' se nezdařil.', aSite);
          mErrorCount := mErrorCount + 1;
        end
      finally
        mDataList.Next;
      end;
    end;
  finally
    if (mErrorCount = 0) then
      deletefile(aFileName);
    try
      mBODoc.Free;
      mForm.Free;
      mDataList.Free;

      if assigned(mBoBusOrderPrep) then mBoBusOrderPrep.Free;
      if Assigned(mBOBusOrderRoot) then  mBOBusOrderRoot.Free;
      if Assigned(mBOBusOrder) then  mBOBusOrder.Free;
    except
      // protože  se stalo, že mBOBusOrder je prý přiřazen, ale přitom nejde uvolnit. Což je mega blbost.

    end ;
  end;
end;


function CreateFileform(aSite :TSiteForm;  aFileName : string;
  var edFileName, edExternalNumber, edDescription, edPrefix, edNote:TEdit;
     var  edDate :TDateEdit; var edQuantity : TNumEdit) : tForm;

var
    pnMain,pnButton  : TPanel;
begin


  Result := TForm.Create(aSite);
  try
    with Result do begin
      Name := 'frmFilter';
      AutoSize := false;
      BorderStyle := bsSingle;
      Caption := 'Pojmenování souboru '+ ExtractFileName(aFileName);
      ClientWidth := 550;
      ClientHeight := 300;
      Width := 550;
      Height := 300;
      Color := clBtnFace;
      Font.Color := clWindowText;
      Font.Height := -11;
      Font.Name := 'MS Sans Serif';
    //  Font.Style := [fsBold];
      FormStyle := fsNormal;
      OldCreateOrder := False;
      Position := poScreenCenter;
      PixelsPerInch := 96;
  //    OnKeyDown := @KeyDownFind;
    end;
    pnButton := TPanel.Create(Result);
    pnButton.Name := 'pnButton';
    pnButton.Align := alBottom;
    pnButton.Parent := Result;
    pnButton.Height := 50;
    pnButton.Caption := '';
    pnButton.BevelInner := bvNone;
    pnButton.BevelOuter := bvNone;

    pnMain := TPanel.Create(Result);
    pnMain.Name := 'pnMain';
    pnMain.Top := 100;
    pnMain.Align := alClient;
    pnMain.Parent := Result;
//    pnMain.Width := 400;
    pnMain.Caption := '';
    pnMain.BevelInner := bvNone;
    pnMain.BevelOuter := bvNone;
    edDate := CreateDateEdit('DocDate','Datum',date(),10,10,300,100,pnMain);
    edPrefix := CreateEdit('Prefix','Prefix','',10,40,300,100,pnMain);
    edPrefix.ReadOnly := true;

    edExternalNumber := CreateEdit('ExternalNumber','Ext. číslo','',10,70,300,100,pnMain);
    edQuantity := CreateNumEdit('Quantity','Množství',0,10,100,200,100,pnMain);
    edDescription := CreateEdit('Description','Popis','',10,130,300,100,pnMain);
    edNote := CreateEdit('Note','Poznámka',' ',10,160,400,100,pnMain);
    edFileName := CreateEdit('FileName','Soubor','',10,190,400,100,pnMain);
    edFileName.ReadOnly := true;
    edDate.OnExit := @OnChange;
    edExternalNumber.OnExit := @OnChange;
    edDescription.OnExit := @OnChange;


    with TButton.Create(Result)  do
    begin
      Name := 'btnOK';
      Caption := 'Uložit';
      Parent := pnButton;
      Left := 110;
      Top := 10;
      Width := 100;
      Height := 25;
      ModalResult := mrOK;
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnCancel';
      Caption := 'Zrušit';
      Parent := pnButton;
      Left := 250;
      Top := 10;
      Width := 100;
      Height := 25;
      ModalResult := mrCancel;
    end;


 except
    Result.Free;
    Result := nil;
    RaiseException(ExceptionMessage);
  end;
end;

procedure OnChange(sender:TComponent);
begin
  TEdit(Sender.owner.FindComponent('ed_FileName')).Text := CfxDate.DateToStr( TDateEdit(Sender.owner.FindComponent('ed_DocDate')).Date,'YYYY.MM.DD','.') + '. '+
     TEdit(Sender.owner.FindComponent('ed_Prefix')).Text + ' - '+ TEdit(Sender.owner.FindComponent('ed_ExternalNumber')).Text + ' - '+
      TEdit(Sender.owner.FindComponent('ed_Description')).Text +  ExtractFileExt(TForm(sender.Owner.Owner).Caption);




end;

begin
end.