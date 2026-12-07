procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '##XML import##';
  mAction.Items.Add('##Import cena 3##');
  //mAction.Items.Add('##komplexní import##');
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @XMLImport;
end;

Procedure XMLImport(sender:TComponent;index:integer);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mURL, mFileName, mStoreCard_ID, mPrice_ID:string;
 mResult:integer;
 i,j, mCount: Integer;
 mXML, EntryNode, currNode, mCurrElement: Variant;
 mBO, mPriceRowBO:TNxCustomBusinessObject;
 mPriceRows:TNxCustomBusinessMonikerCollection;
begin
 mURL:='https://olejspol.cz/modules/mergado/xml/0/mergado_feed_cs-CZK_27a6f7cf13f.xml';
 mSite:=TComponent(sender).BusRollSite;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 mResult:=0;
 mfileName:='D:\abragen\data.xml';
 if GetDataForXML(msite, mResult, mURL) then begin
    if mResult=1 then begin
      if getXMLFile(mFileName, mURL) then begin
          if FileExists(mFileName) then begin
              mXML := CreateOleObject('Msxml2.DOMDocument');
              try
                mXML.async := false;
                mXML.load(mFileName);
                EntryNode := mXML.getElementsByTagName('ITEM');
                mCount := min(2000000,EntryNode.Length);
                WaitWin.StartProgress('Čekejte, importuji ...', '', mCount);
                for i := 0 to  mCount- 1 do begin
                  currNode := EntryNode.Item(i);
                  //currNode.selectSingleNode('PRODUCTNO').text;
                  if index=0 then begin
                    mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden=''N'' and code='+QuotedStr(currNode.selectSingleNode('PRODUCTNO').text),'');
                    if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                      mPrice_ID:=mOS.SQLSelectFirstAsString('Select id from storeprices where storecard_id='+QuotedStr(mStoreCard_ID)+' and PriceList_id='+QuotedStr('1000000101'),'');
                      if not(NxIsEmptyOID(mPrice_ID)) then begin
                         mBO:=mOS.CreateObject(Class_StorePrice);
                         mBO.Load(mPrice_ID,nil);
                         mPriceRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('PriceRows'));
                         for j:=0 to mPriceRows.CountOfNotDeleted-1 do begin
                           mPriceRowBO:=mPriceRows.BusinessObject[j];
                           if mPriceRowBO.GetFieldValueAsString('Price_ID')='4000000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(currNode.SelectSingleNode('PRICE_VAT').text));
                         end;
                         if mBO.NeedSave then mbo.Save;
                         mbo.Free;
                      end;
                    end;
                  end;
                  WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mCount));
                  WaitWin.StepIt;
                end;
               WaitWin.stop;
              except
               NxShowSimpleMessage('Něco se nepovedlo:'+#13#10+ExceptionMessage,mSite);
              end;
          end;
      end;
    end;
 end;
end;


Function GetDataForXML(var ASite : TSiteform; var aResult:integer; var aURL:String):Boolean;
var
    mLabel: TLabel;
    mEd1:TEdit;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 610;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro stažení XML:';
    mForm.OnCloseQuery:= @OnFormCloseAction;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'URL:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 40;
    mLabel.Font.Size := 10;

    mEd1 := TEdit.Create(mForm);
    mEd1.Left := 60;
    mEd1.Top := (mCount*25)+10;
    mEd1.Width := 440;
    mEd1.Text := aURL;
    mEd1.Parent := mForm;

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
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
         aURL:=mEd1.Text;
         Result:=True;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

function getXMLFile(mFileName, mURL: String): Boolean;
var
  mWinHTTP:Variant;
  mStream:TMemoryStream;
begin
  Result := False;
  mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
  mStream:=TMemoryStream.Create;
  try
    mWinHTTP.Open('GET',mURL);
    //mWinHTTP.SetRequestHeader('Authorization','Basic '+EncodeBase64(TEncoding.UTF8.GetBytes( 'FeProdukt:FP2531')));
    mWinHTTP.SetRequestHeader('Content-Type','application/xml');
    mWinHTTP.Send();
    if VarToStr(mWinHTTP.Status) = '200' then begin
      mStream.SetBytes(mWinHTTP.ResponseBody);
      mStream.saveToFile(mFileName);
      Result := True;
    end;
  finally
    mStream.Free;
    mWinHTTP := Null;
  end;
end;

begin
end.