procedure InitSite_Hook(Self: TSiteForm);
var
  mAction:TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Pošle SMS';
  mAction.Items.Add('Pošle SMS');
  mAction.Items.Add('Ověří stav SMS');
  mAction.Hint := 'Posílání a ověřování stavu SMS';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @SendSMS;
end;

Procedure SendSMS(Sender:TComponent; aIndex:integer);
var
 mSite:TSiteForm;
 mCMD:String;
 mResponseFile, mIDMessage, mMessage, mNumber, mDisplayName, mOrderDN:string;
 mResponseJSON:TJSONSuperObject;
 mList, mOrderList:TStringList;
 mResult,i:integer;
 mCurrBO, mOrderBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
 mOrderDN:='';
 mDisplayName:='';
 mResult:=0;
 mSite:=TComponent(sender).DynSite;
 if not(FileExists('c:\cURL\curl.exe')) then begin
   NxShowSimpleMessage('Neexistuje soubor C:\cURL\curl.exe, zprávy nepůjde odeslat ani ověřit jejich stav, ukončuji.',msite);
   exit;
 end;
 mCurrBO:=TDynSiteForm(mSite).CurrentObject;

 if Assigned(mCurrBO) then begin
  if aIndex=0 then begin
    if NxMessageBox('Dotaz','Přejete si odeslat SMS?', mdConfirm, mdbYesNo, 0, 0, False, mSite)= mrYes then begin
         mDisplayName:=mCurrBO.DisplayName;
         mRows:=mCurrBO.GetLoadedCollectionMonikerForFieldCode(mCurrBO.GetFieldCode('Rows'));
         for i:=0 to mRows.Count-1 do begin
          if mRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then begin
           if mRows.BusinessObject[i].GetFieldValueAsString('Store_ID.Code')='22' then begin
             if not(NxIsEmptyOID(mrows.BusinessObject[i].GetFieldValueAsString('Provide_ID'))) then begin
                if NxIsBlank(mOrderDN) then begin
                  mOrderBO:=msite.BaseObjectSpace.CreateObject(Class_ReceivedOrder);
                  mORderBO.Load(mrows.BusinessObject[i].GetFieldValueAsString('Provide_ID'),nil);
                  mOrderDN:=mOrderBO.DisplayName;
                end;
             end;
           end;
          end;
         end;
         if not(NxIsBlank(mOrderDN)) then mDisplayName:=mOrderDN;
         mMessage:='Vážený zákazníku, Vaše zakázka '+NxSearchReplace(mDisplayName,'/','-',[srall])+' je připravena k vyzvednutí. Objednávku je nutné vyzvednout do 10dní. ZJP, s.r.o. Zábřeh.';
         mNumber:=mCurrBO.GetFieldValueAsString('U_SMSNotifikace');
         GetData(msite,mNumber,mMessage,mResult);
          if mResult=1 then begin
                 mNumber:=NxSearchReplace(mNumber,' ','',[srAll]);
                 mNumber:=NxSearchReplace(mNumber,'+','',[srAll]);
                 mMessage:=NxRemoveDiacritics(mMessage);
                 mMessage:=NxSearchReplace(mMessage,' ','%20',[srAll]);
                 mResponseJSON := TJSONSuperObject.CreateByDataType(jtObject);
                 mResponseFile:='c:\cURL\Response.json';
                 mCMD:='c:\cURL\curl.exe -X GET -k -H "Auth: 06452fc88f04913a4a60039310093650" "https://sms.services.viaaurea.eu/sms/send/'+mNumber+'/'+mMessage+'" -o "'+mResponseFile+'"';
                 NxExecFile(mCMD,true,true);
                 if FileExists(mResponseFile) then begin
                            mList:=TStringList.create;
                            mlist.LoadFromFile(mResponseFile);
                            mIDMessage:=Copy(mList.strings[0],57,36);
                            mResponseJSON := TJSONSuperObject.ParseFile(mResponseFile,true);
                            mCurrBO.SetFieldValueAsString('U_SMS_ID',mIDMessage);
                            mCurrBO.SetFieldValueAsString('U_status_sms',mResponseJSON.S['items.'+mIDMessage+'.status']);
                            mCurrBO.save;
                            TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
                            NxShowSimpleMessage(mResponseJSON.S['items.'+mIDMessage+'.status'],msite);
                end;
         end;
    end;
   end;
  if aIndex=1 then begin
    if NxIsBlank(mCurrBO.GetFieldValueAsString('U_SMS_ID')) then NxShowSimpleMessage('Doklad nemá odeslanou SMS.',mSite);
    if not(NxIsBlank(mCurrBO.GetFieldValueAsString('U_SMS_ID'))) then begin
                 mResponseFile:='c:\cURL\ResponseTest.json';
                 mCMD:='c:\cURL\curl.exe -X GET -k -H "Auth: 06452fc88f04913a4a60039310093650" "https://sms.services.viaaurea.eu/sms/find/id:'+mCurrBO.GetFieldValueAsString('U_SMS_ID')+'" -o "'+mResponseFile+'"';
                 //NxShowSimpleMessage(mCMD,mSite);
                 NxExecFile(mCMD,True,true);
                 mResponseJSON := TJSONSuperObject.CreateByDataType(jtObject);
                 mResponseJSON := TJSONSuperObject.ParseFile(mResponseFile,true);
                 NxShowSimpleMessage('zpráva byla odeslána '+ mResponseJSON.S['items[0].sent.date'],msite);
    end;
  end;
 end;
end;

function GetData(var aSite:TSiteForm; var aNumber,aMessage:string; var aResult:integer):boolean;
var
  mLabel1:TLabel;
  mEd1:TEdit;
  mEd2:TMemo;
  mButOk, mButCancel : TButton;
  mResult : integer;
  mForm : TForm;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 290;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro SMS';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Telefon:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd1:= TEdit.Create(mForm);
    med1.Parent := mForm;
    mEd1.Top := 10;
    mEd1.Left := 75;
    mEd1.Width := 300;
    mEd1.Text:=aNumber;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Zpráva:';
    mLabel1.Top := 35;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd2 := TMemo.Create(mForm);
    mEd2.Left := 75;
    mEd2.Top := 35;
    mEd2.Width := 380;
    med2.Height:= 120;
    mEd2.Text := aMessage;
    mEd2.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 195;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 195;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then begin
       aNumber:=mEd1.Text;
       aMessage:=mEd2.text;
       Result:=True;
    end;
 end;

end;

begin
end.