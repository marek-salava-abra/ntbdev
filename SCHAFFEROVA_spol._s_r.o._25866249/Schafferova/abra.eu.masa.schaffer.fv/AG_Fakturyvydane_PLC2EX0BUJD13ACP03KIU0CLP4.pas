Var
  gModalResult : integer;
{
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'PPL DATA';
    mAction.Hint := 'Doplní data pro PPL';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ImportOnExecute;
    mAction.OnUpdate := @ImportOnUpdate;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'DPD DATA';
    mAction.Hint := 'Doplní data pro DPD';
    mAction.Category := 'tabList';
    mAction.OnExecute := @GEISDATA;
    mAction.OnUpdate := @ImportOnUpdate;
  end;
}

procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;

procedure GEISDATA(Sender: TObject);
var
mSite: TSiteForm;
mPPLNumber: String;
mPPLDate: TDateTime;
mFV: TNxCustomBusinessObject;
mTo, mFileName, mFileName2, mBTTo, mCCTo, mLink, mPPLstring:String;
mPrintForm_ID, aBody, ASubject:String;
mPrintList :TStringList;
i, d:integer;
begin
mBTTo:='';
mCCTo:='';
mTo:='';
if Sender is TComponent then begin
    mSite := TComponent(Sender).DynSite;
    if Assigned(mSite) and (mSite is TDynSiteForm) then begin
      mfv := TDynSiteForm(mSite).CurrentObject;
      mPPLNumber:=mfv.GetFieldValueAsString('U_geis');
      mPPLDate:=mFV.GetFieldValueAsDateTime('U_datum_geis');
                  PPLData(mPPLDate,mPPLNumber,mSite,'DPD');

                mfv.SetFieldValueAsString('U_geis',mpplnumber);
                mFV.SetFieldValueAsDateTime('U_datum_geis',mPPLDate);
                mBTTo:=mfv.GetLoadedCollectionMonikerForFieldCode(mfv.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('BusTransaction_ID.U_Email');
  mfv.Save;

  if not(NxIsBlank(mPPLNumber)) then begin
    if NxMessageBox('Dotaz', 'Přejete si odeslat DPD email?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
       mTo:= mfv.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
       if NxIsBlank(mTo) then mTo:='bezemailu@odonto.cz';
       if not(NxIsBlank(mBTTo)) then mCCTo:='koval@odonto.cz;'+mBTTo else mCCTo:='koval@odonto.cz';
       mPrintForm_ID:='3Q10000101';
       ASubject:='Zakázka byla předána přepravci DPD';
       if NxSearch(mPPLNumber,',',[srAll],0)=0 then
      aBody:='<span style="font-family:calibri,serif;"><span style="color:#1F497D;">Vážený zákazníku,<br />'+
              '<br />Vaše zásilka byla předána přepravní společnosti DPD k doručení.<br />'+
              '<br />Aktuální stav Vaší zásilky s číslem '+mPPLNumber+' si můžete kdykoliv zkontrolovat na níže uvedeném odkazu. Mějte však prosím na paměti, že po obdržení tohoto e-mailu může trvat 2 hodiny, než se tato informace v systému zobrazí.<br />'+
              '<br />Odkaz pro sledování zásilky: &nbsp;</span><a href="https://tracking.dpd.de/status/cs_CZ/parcel/'+mPPLNumber+'"><span style="color:#1F497D;">'+mPPLNumber+'</span></a><br />'+
              '<span style="color:#1F497D;"><br />'+
              'V příloze tohoto emailu zasíláme fakturu na zasílané zboží, celková částka zásilky činí: '+FormatFloat('0.00,',mfv.GetFieldValueAsFloat('Amount'))+' CZK<br />'+
              '<br />Děkujeme za Vaši objednávku a těšíme se na další spolupráci.<br /><br />'+
              'Váš tým SCHAFFEROVÁ spol. s r.o.</span><br />'+
              '<br /><br /><br />'+
              '<img alt="logo do pospisu" height="35" src="http://www.odonto.cz/documents/logoSchafferova.jpg" style=" height:35px;  width:180px; " width="180" /><br />'+
              '<span style="color:#1F497D;">Andělská 29 | 779 00 Olomouc | Česká republika<br />'+
              'Tel: +420 585&nbsp;757&nbsp;200 | +420 585&nbsp;757&nbsp;201</span><br />'+
              '<a href="mailto:info@odonto.cz">info@odonto.cz</a>&nbsp;|&nbsp;<a href="http://www.odonto.cz">www.odonto.cz</a><br />'+
              '<br /><br />'+
              '<img alt="special care do podpisu" height="61" src="http://www.odonto.cz/documents/logoSpecialCare.jpg" style=" height:61px;  width:129px; " width="129" />&nbsp;<br />'+
              '<span style="color:#1F497D;">Special Care</span><br />'+
              '<a href="mailto:info@specialcare.cz">info@specialcare.cz</a><br />'+
              '<a href="http://www.specialcare.cz">www.specialcare.cz</a></span><br />';
       if NxSearch(mPPLNumber,',',[srAll],0)>0 then begin
        mlink:='';
       d:=NxTokenCount(mPPLNumber,',')-1;
       for i:=0 to d do begin
        mPPLstring:=NxToken(mPPLNumber,',');
        mLink:=mlink+'<a href="https://tracking.dpd.de/status/cs_CZ/parcel/'+mPPLstring+'"><span style="color:#1F497D;">'+mPPLstring+'</span></a><br />';


       end;
       aBody:='<span style="font-family:calibri,serif;"><span style="color:#1F497D;">Vážený zákazníku,<br />'+
              '<br />Vaše zásilka byla předána přepravní společnosti k doručení.<br />'+
              '<br />Aktuální stav Vaší zásilky s číslem '+mPPLNumber+' si můžete kdykoliv zkontrolovat na níže uvedeném odkazu. Mějte však prosím na paměti, že po obdržení tohoto e-mailu může trvat 2 hodiny, než se tato informace v systému zobrazí.<br />'+
              '<br />Odkaz pro sledování zásilky: &nbsp;</span>'+mLink+
              '<span style="color:#1F497D;"><br />'+
              'V příloze tohoto emailu zasíláme fakturu na zasílané zboží, celková částka zásilky činí: '+FormatFloat('0.00,',mfv.GetFieldValueAsFloat('Amount'))+' CZK<br />'+
              '<br />Děkujeme za Vaši objednávku a těšíme se na další spolupráci.<br /><br />'+
              'Váš tým SCHAFFEROVÁ spol. s r.o.</span><br />'+
              '<br /><br /><br />'+
              '<img alt="logo do pospisu" height="35" src="http://www.schafferova.cz/documents/logoSchafferova.jpg" style=" height:35px;  width:180px; " width="180" /><br />'+
              '<span style="color:#1F497D;">Andělská 29 | 779 00 Olomouc | Česká republika<br />'+
              'Tel: +420 585&nbsp;757&nbsp;200 | +420 585&nbsp;757&nbsp;201</span><br />'+
              '<a href="mailto:info@odonto.cz">info@odonto.cz</a>&nbsp;|&nbsp;<a href="http://www.odonto.cz">www.odonto.cz</a><br />'+
              '<br /><br />'+
              '<img alt="special care do podpisu" height="61" src="http://www.schafferova.cz/documents/logoSpecialCare.jpg" style=" height:61px;  width:129px; " width="129" />&nbsp;<br />'+
              '<span style="color:#1F497D;">Special Care</span><br />'+
              '<a href="mailto:info@specialcare.cz">info@specialcare.cz</a><br />'+
              '<a href="http://www.specialcare.cz">www.specialcare.cz</a></span><br />';
       end;

       if NxIsValidEMail(mto,False) then begin
         mPrintList:=TStringList.Create;
         mPrintList.Add(mfv.OID);
         if not(NxIsEmptyOID(mfv.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID'))) then mPrintForm_ID:=mfv.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
         mFileName:=NxSearchReplace(mFV.DisplayName,'/','_',[srAll])+'.pdf';
         CFxReportManager.PrintByIDs(NxCreateContext_1(mFV),mPrintList,'LAU2DTO4ZPS4FCUZEVOL3S3GN4',mPrintForm_ID,rtoFile,pekPDF,NxGetTempDir,mFileName);
         mFileName2:=NxGetTempDir+mFileName;
         CFxInternet.SMTPSendMailWithMoreFiles(csOpenSSL,'info@odonto.cz','Tug06787','smtp.office365.com',587,'info@odonto.cz',mTO,'',mCCTo,ASubject,aBody,commAsHtml,mFileName2);
         DeleteFile(mFileName2);
        end;

    end;
  end;
  mfv.Free;
 end;
end;
end;


procedure ImportOnExecute(Sender: TObject);
var
mSite: TSiteForm;
mPPLNumber: String;
mPPLDate: TDateTime;
mFV: TNxCustomBusinessObject;
mTo, mFileName, mFileName2, mBTTo, mCCTo, mLink, mPPLstring:String;
mPrintForm_ID, aBody, ASubject:String;
mPrintList :TStringList;
i, d:integer;
begin
mBTTo:='';
mCCTo:='';
mTo:='';
if Sender is TComponent then begin
    mSite := TComponent(Sender).DynSite;
    if Assigned(mSite) and (mSite is TDynSiteForm) then begin
      mfv := TDynSiteForm(mSite).CurrentObject;
      mPPLNumber:=mfv.GetFieldValueAsString('U_ppl');
      mPPLDate:=mFV.GetFieldValueAsDateTime('U_datum_ppl');
                  PPLData(mPPLDate,mPPLNumber,mSite,'PPL');

                mfv.SetFieldValueAsString('U_ppl',mpplnumber);
                mFV.SetFieldValueAsDateTime('U_datum_ppl',mPPLDate);
                mBTTo:=mfv.GetLoadedCollectionMonikerForFieldCode(mfv.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('BusTransaction_ID.U_Email');
  mfv.Save;

  if not(NxIsBlank(mPPLNumber)) then begin
    if NxMessageBox('Dotaz', 'Přejete si odeslat PPL email?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
       mTo:= mfv.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
       if NxIsBlank(mTo) then mTo:='bezemailu@odonto.cz';
       if not(NxIsBlank(mBTTo)) then mCCTo:='koval@odonto.cz;'+mBTTo else mCCTo:='koval@odonto.cz';
       mPrintForm_ID:='3Q10000101';
       ASubject:='Zakázka byla předána přepravci PPL';
       if NxSearch(mPPLNumber,',',[srAll],0)=0 then
      aBody:='<span style="font-family:calibri,serif;"><span style="color:#1F497D;">Vážený zákazníku,<br />'+
              '<br />Vaše zásilka byla předána přepravní společnosti k doručení.<br />'+
              '<br />Aktuální stav Vaší zásilky s číslem '+mPPLNumber+' si můžete kdykoliv zkontrolovat na níže uvedeném odkazu. Mějte však prosím na paměti, že po obdržení tohoto e-mailu může trvat 2 hodiny, než se tato informace v systému zobrazí.<br />'+
              '<br />Odkaz pro sledování zásilky: &nbsp;</span><a href="http://www.ppl.cz/main2.aspx?cls=Package&amp;idSearch='+mPPLNumber+'"><span style="color:#1F497D;">'+mPPLNumber+'</span></a><br />'+
              '<span style="color:#1F497D;"><br />'+
              'V příloze tohoto emailu zasíláme fakturu na zasílané zboží, celková částka zásilky činí: '+FormatFloat('0.00,',mfv.GetFieldValueAsFloat('Amount'))+' CZK<br />'+
              '<br />Děkujeme za Vaši objednávku a těšíme se na další spolupráci.<br /><br />'+
              'Váš tým SCHAFFEROVÁ spol. s r.o.</span><br />'+
              '<br /><br /><br />'+
              '<img alt="logo do pospisu" height="35" src="http://www.odonto.cz/documents/logoSchafferova.jpg" style=" height:35px;  width:180px; " width="180" /><br />'+
              '<span style="color:#1F497D;">Andělská 29 | 779 00 Olomouc | Česká republika<br />'+
              'Tel: +420 585&nbsp;757&nbsp;200 | +420 585&nbsp;757&nbsp;201</span><br />'+
              '<a href="mailto:info@odonto.cz">info@odonto.cz</a>&nbsp;|&nbsp;<a href="http://www.odonto.cz">www.odonto.cz</a><br />'+
              '<br /><br />'+
              '<img alt="special care do podpisu" height="61" src="http://www.odonto.cz/documents/logoSpecialCare.jpg" style=" height:61px;  width:129px; " width="129" />&nbsp;<br />'+
              '<span style="color:#1F497D;">Special Care</span><br />'+
              '<a href="mailto:info@specialcare.cz">info@specialcare.cz</a><br />'+
              '<a href="http://www.specialcare.cz">www.specialcare.cz</a></span><br />';
       if NxSearch(mPPLNumber,',',[srAll],0)>0 then begin
        mlink:='';
       d:=NxTokenCount(mPPLNumber,',')-1;
       for i:=0 to d do begin
        mPPLstring:=NxToken(mPPLNumber,',');
        mLink:=mlink+'<a href="http://www.ppl.cz/main2.aspx?cls=Package&amp;idSearch='+mPPLstring+'"><span style="color:#1F497D;">'+mPPLstring+'</span></a><br />';


       end;
       aBody:='<span style="font-family:calibri,serif;"><span style="color:#1F497D;">Vážený zákazníku,<br />'+
              '<br />Vaše zásilka byla předána přepravní společnosti k doručení.<br />'+
              '<br />Aktuální stav Vaší zásilky s číslem '+mPPLNumber+' si můžete kdykoliv zkontrolovat na níže uvedeném odkazu. Mějte však prosím na paměti, že po obdržení tohoto e-mailu může trvat 2 hodiny, než se tato informace v systému zobrazí.<br />'+
              '<br />Odkaz pro sledování zásilky: &nbsp;</span>'+mLink+
              '<span style="color:#1F497D;"><br />'+
              'V příloze tohoto emailu zasíláme fakturu na zasílané zboží, celková částka zásilky činí: '+FormatFloat('0.00,',mfv.GetFieldValueAsFloat('Amount'))+' CZK<br />'+
              '<br />Děkujeme za Vaši objednávku a těšíme se na další spolupráci.<br /><br />'+
              'Váš tým SCHAFFEROVÁ spol. s r.o.</span><br />'+
              '<br /><br /><br />'+
              '<img alt="logo do pospisu" height="35" src="http://www.odonto.cz/documents/logoSchafferova.jpg" style=" height:35px;  width:180px; " width="180" /><br />'+
              '<span style="color:#1F497D;">Andělská 29 | 779 00 Olomouc | Česká republika<br />'+
              'Tel: +420 585&nbsp;757&nbsp;200 | +420 585&nbsp;757&nbsp;201</span><br />'+
              '<a href="mailto:info@odonto.cz">info@odonto.cz</a>&nbsp;|&nbsp;<a href="http://www.odonto.cz">www.odonto.cz</a><br />'+
              '<br /><br />'+
              '<img alt="special care do podpisu" height="61" src="http://www.odonto.cz/documents/logoSpecialCare.jpg" style=" height:61px;  width:129px; " width="129" />&nbsp;<br />'+
              '<span style="color:#1F497D;">Special Care</span><br />'+
              '<a href="mailto:info@specialcare.cz">info@specialcare.cz</a><br />'+
              '<a href="http://www.specialcare.cz">www.specialcare.cz</a></span><br />';
       end;

       if NxIsValidEMail(mto,False) then begin
         mPrintList:=TStringList.Create;
         mPrintList.Add(mfv.OID);
         if not(NxIsEmptyOID(mfv.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID'))) then mPrintForm_ID:=mfv.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
         mFileName:=NxSearchReplace(mFV.DisplayName,'/','_',[srAll])+'.pdf';
         CFxReportManager.PrintByIDs(NxCreateContext_1(mFV),mPrintList,'LAU2DTO4ZPS4FCUZEVOL3S3GN4',mPrintForm_ID,rtoFile,pekPDF,NxGetTempDir,mFileName);
         mFileName2:=NxGetTempDir+mFileName;
         CFxInternet.SMTPSendMailWithMoreFiles(csOpenSSL,'info@odonto.cz','Tug06787','smtp.office365.com',587,'info@odonto.cz',mTO,'',mCCTo,ASubject,aBody,commAsHtml,mFileName2);
         DeleteFile(mFileName2);
        end;

    end;
  end;
  mfv.Free;
 end;
end;
end;

Function PPLData(var aPPLdate:TDateTime; var aPPlNumber: string; var Asite:TSiteForm; var aName:string):boolean;

 var
  mForm: TForm;
  mLab: TLabel;
  mEd1: TEdit;
  mEd2: TDateEdit;
  mResult: integer;
  mBut: TButton;
begin
  mForm := TForm.Create(Nil);
  try
    mForm.Caption := 'Zadejte údaje pro '+aName;
    mForm.FormStyle := fsStayOnTop;
    mForm.BorderStyle := bsDialog;
    mForm.Width := 350;
    mForm.Height := 120;
    mForm.Scaled := False;
    mForm.Position := poScreenCenter;
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 10;
    mLab.Caption := 'Číslo zásilky';
    mLab.Parent := mForm;
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 35;
    mLab.Caption := 'Datum odeslání:';
    mLab.Parent := mForm;
    mEd1 := TEdit.Create(mForm);
    mEd1.Left := 110;
    mEd1.Top := 6;
    mEd1.Width := 200;
    mEd1.Text := aPPlNumber;
    mEd1.Parent := mForm;
    mEd2 := TDateEdit.Create(mForm);
    mEd2.Left := 110;
    mEd2.Top := 31;
    mEd2.Width := 80;
    mEd2.Date := date;
    mEd2.Parent := mForm;
    CreateButton(mForm, mForm, 60, 20, 70, 25, 'Cancel', 2);
    CreateButton(mForm, mForm, 60, 120, 70, 25, 'OK', 1);
    mResult := mForm.Showmodal(Asite);
    if mResult = 1 then
      //ShowMessage('Řádně jste zadal:' + Chr(13) + Chr(10) + mEd1.Text + Chr(13) + Chr(10) + mEd2.Text);
      aPPLdate:= mEd2.Date;
      aPPlNumber:=mEd1.Text;
  finally
    mForm.Free;
  end;
end;


function CreateButton(AOwner: TComponent; AParent: TWinControl; ATop, ALeft, AWidth, AHeight: integer; ACaption: string; AModalResult: integer): TButton;
begin
  Result := TButton.Create(AOwner);
  Result.Top := ATop;
  Result.Left := ALeft;
  Result.Width := AWidth;
  Result.Height := AHeight;
  Result.Caption := ACaption;
  Result.ModalResult := AModalResult;
  Result.Parent := AParent;
end;

begin
end.