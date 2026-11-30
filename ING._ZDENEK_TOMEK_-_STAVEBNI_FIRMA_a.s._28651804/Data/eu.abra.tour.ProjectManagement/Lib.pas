
var fSite : TDynSiteForm;


function NewRelation(aOS: TNxCustomObjectSpace; aRelType : integer; aLeftID, aRightID : string):boolean;
var mBORel : TNxCustomBusinessObject;
var mList : TStringList;

begin
  result := false;
  mList := TStringList.Create();
  try
    aOS.SQLSelect('select ID from relations where rel_def ='+IntToStr(aRelType)+
           ' and LEFTSIDE_ID = '+QuotedStr(ALeftId)+
           ' and RIGHTSIDE_ID = '+QuotedStr(aRightID),mList);
    If (mList.Count = 0) then
    begin
      mBORel := aOS.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
      try
        mBORel.New;
        mBORel.Prefill;
        mBORel.SetFieldValueAsInteger('REL_DEF',aRelType);
        mBORel.SetFieldValueAsString('LEFTSIDE_ID', aLeftID);
        mBORel.SetFieldValueAsString('RIGHTSIDE_ID', aRightID);
        mBORel.Save;
        result := true;
      finally
        mBORel.Free;
        mBORel := nil;
      end;
    end
    else
      result := true;
  finally
    mList.Free;
    mList := nil;
  end;
end;





{BusProjectComparePrices}

procedure SetOrder(ABO: TNxCustomBusinessObject);
var mBusOrderID, mDivisionID : string;
    mAgenda, mOle : Variant;
    mb : boolean;
    mList : TStringList;
    mBOUser : TNxCustomBusinessObject;
begin
  mBusOrderID := '';
  try
    mBOUser := ABO.ObjectSpace.CreateObject(Class_SecurityUser);
    mBOUser.Load(NxGetActualUserID_1(ABO),nil);
    mDivisionID := mBOUser.GetFieldValueAsString('X_BaseDivision_ID');
  finally
    mBOUser.Free;
  end;

  mOle :=  GetAbraOLEApplication;
  mAgenda:=mOLE.GetAgenda('O5C2EX0BUJD13ACP03KIU0CLP4'); //Zakázky
  try
    if NxIsEmptyOID(mDivisionID) then
      mBusOrderID := mAgenda.SingleSelect2('FilterByUserDynSQLCondition;A.X_Type in (1,2,3);Zakázky','')
    else
      mBusOrderID := mAgenda.SingleSelect2('FilterByUserDynSQLCondition;(a.division_id = ''' + mDivisionID+''' and (A.X_Type in (1,2,3));Zakázky pro středisko','');

    if mBusOrderID <> '' then
      ABO.SetfieldValueAsString('X_MasterBusOrder_ID', mBusOrderID);
  finally
    mAgenda := nil;
  end;

  if ( mBusOrderID = '') then
  begin
    MessageDlg('Nebyla vybrána zakázka správného typu, založení záznamu bylo ukončeno.',mtInformation,[mbOK],nil);
    abort;
  end;


  if not NxIsEmptyOID(ABO.GetFieldValueAsString('DocQueue_ID')) then SetLocalLimitPrice(ABO);


end;


procedure SetLocalLimitPrice (Self : TNxCustomBusinessObject);
var mDocQuePrice, mUserPrice, mPrice : real;
    mBOUser: TNxCustomBusinessObject;
    mBOUserID : string;
begin

  if Self.GetFieldValueAsInteger('DocQueue_ID.X_OrderType') > 0 then
  begin
    Self.SetFieldValueAsBoolean('X_SupplementBillOfDelivery', true);
    Self.SetFieldValueAsBoolean('X_SupplementProtocol', true);
    Self.SetFieldValueAsBoolean('X_SupplementServiceList', true);
  end;


  // nastaveni limitni ceny
  mDocQuePrice := NxEvalObjectExprAsFloatDef(Self,'DocQueue_ID.X_LocalLimitPriceWithoutVAT',0) ;
  mBOUser := Self.ObjectSPace.CreateObject(Class_SecurityUser);
  try
    mBOUser.Load(NxGetActualUserID_1(Self),nil);
    mUserPrice := mBOUser.GetFieldValueAsFloat('X_LocalLimitPriceWithoutVAT');
    if mUSerPrice > 0 then
    begin
      mPrice := mUserPrice;
      if ((mPrice > mDocquePrice) and  (mDocQuePrice <> 0)) then mPrice := mDocQuePrice;
    end
    else
      mPrice := mDocQuePrice;

    Self.SetFieldValueAsFloat('X_LocalLimitPriceWithoutVAT', mPrice);
  finally
    mBOUser.Free;
    mBOUser := nil;
  end;
  OutputDebugString('DocQueue_ID =' + FloatToStr(mDocQuePrice)+' , UserPrice ='+ FloatToStr(mUserPrice)+' , MPrice = '+FloatToStr(mPrice))
end;


procedure PrefillRow(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsInteger('RowType',2);
  Self.SetFieldValueAsString('VatRate_ID','02100X0000') ;
  Self.SetFieldValueAsString('Qunit','ks');
  Self.SetFieldValueAsString('Division_ID',
  NxEvalObjectExprAsStringDef(Self,'Parent_ID.X_MasterBusOrder_ID.Division_ID',''));
  if NxIsEmptyOID(NxEvalObjectExprAsString(Self,'Parent_ID.X_OrderBusOrder_ID')) then
    Self.SetFieldValueAsString('BusOrder_ID',NxEvalObjectExprAsStringDef(Self,'Parent_ID.X_MasterBusOrder_ID',''))
  else
    Self.SetFieldValueAsString('BusOrder_ID',NxEvalObjectExprAsStringDef(Self,'Parent_ID.X_OrderBusOrder_ID',''));

end;


function GetDocQqueueId(aBaseObjectSpace :TNxCustomObjectSpace; aDocQueue, aDoctype: string ): string;
var mLists : TStringlist;
begin
  result := '';
  mLists := TStringList.Create;
  try
    aBaseObjectSpace.SQLSelect('Select id from docqueues where cODE =  upper('+''''+ aDocQueue +''') and hidden =''N'' and DocumentType = ' + QuotedStr(aDoctype) , mLists);
    case mLists.Count of
      1 : result := mLists[0];
    else
      result := '';
    end;
  finally
    mLists.Free;
  end;
end ;


function GetIncomeTypeId(aBaseObjectSpace :TNxCustomObjectSpace; aCode: string ): string;
var mLists : TStringlist;
begin
  result := '';
  mLists := TStringList.Create;
  try
    aBaseObjectSpace.SQLSelect('Select id from incometypes where cODE =  upper('+''''+ aCode +''') and hidden =''N'''  , mLists);
    case mLists.Count of
      1 : result := mLists[0];
    else
      result := '';
    end;
  finally
    mLists.Free;
  end;
end ;


function GetKrosCategory(aOS : TNxCustomObjectSpace; aCode, aName, aSpec : string):string;
var mList : tStringList;
     mBOKrosCat : TNxCustomBusinessObject;
begin
  mList := TStringList.Create();
  result := '0000000000';
  try
    aOS.SQLSelect('select id from defrolldata where hidden = ''N'' and clsid = '''+Class_KrossCategories+ ''' and code = ''' + aCode+'''',mList);
    if mList.Count > 0 then
      result := mList[0]
    else
    try
      mBOKrosCat := aOS.Createobject(Class_KrossCategories);
      mBOKrosCat.New;
      mBOKrosCat.Prefill;
      mBOKrosCat.SetFieldValueAsString('Code', aCode);
      mBOKrosCat.SetFieldValueAsString('Name', aName);
      mBOKrosCat.SetFieldValueAsString('X_GroupCode', aSpec);
      mBOKrosCat.Save;
      result := mBOKrosCat.OID;
    finally
      mBOKrosCat.Free;
    end;
  finally
    mList.free;
  end;
end;

function GetBuildingID(aOS : TNxCustomObjectSpace;aCode, aName, aBusOrderID : string;aCostValue:real):string;
var mList : tStringList;
    mCode, mName : string;
    mBOBuilding : TNxCustomBusinessObject;
begin
  mList := TStringList.Create();
  mBOBuilding := aOS.CreateObject(Class_Buildings);
  result := '0000000000';
  try

    mName := NxLeft(aName,50);
    aOS.SQLSelect('select id from defrolldata where hidden = ''N'' and clsid = '''+Class_Buildings+ ''' and code = ''' + aCode+''' and x_busorder_id =''' + aBusOrderID + '''',mList);
    if mList.Count > 0 then
      mBOBuilding.Load(mList[0],nil)
    else
    begin
      mBOBuilding.New;
      mBOBuilding.Prefill;
    end;
    mBOBuilding.SetFieldValueAsString('Code', aCode);
    mBOBuilding.SetFieldValueAsString('Name', mName);
    mBOBuilding.SetFieldvalueAsString('X_BusOrder_ID', aBusOrderID);
    mBOBuilding.SetFieldValueAsFloat('X_GroupValue', aCostValue);
    mBOBuilding.Save;
    result := mBoBuilding.OID;
  finally
    mList.free;
    mBOBuilding.Free
  end;
end;





{
procedure XNewAttachmentExec(Sender : TObject);
var mForm : TBusRollSiteForm;
    mDialog : TOpenDialog;
    mFile : string;
begin
  mForm :=  TComponent(Sender).BusRollSite;
  if (mForm.CurrentObject.GetFieldValueAsString('X_Path') <> '') then
    if NxMessageBox('Projekt','Projekt má již přiřazený soubor:'+#13#10 +
                  '  "'+ mForm.CurrentObject.GetFieldValueAsString('X_Path') +'" .'+ #13#10 +
                  'Chcete soubor přepsat novým výběrem souboru?', mdWarning,mdbYesNo,0,nil,false,TComponent(Sender).Site) = mrNo then exit;

  if mForm.CurrentObject.GetFieldValueAsInteger('X_Type') = 0 then
  begin
    NxMessageBox('Projekt','Projekt typu Investorská zakázka nemá povolenu přílohu, musíte ji nastavit na smlouvě.'
     ,mdWarning,mdbOK,0,nil,false,TComponent(Sender).Site);
    exit;
  end;

  mFile := mForm.CurrentObject.GetFieldValueAsString('X_Path');
  mDialog := TOpenDialog.Create(nil);
  try
    mDialog.Options := [ofPathMustExist,ofFileMustExist,ofNoDereferenceLinks, ofDontAddToRecent];
    mDialog.FileEditStyle  := fsEdit;
    if mFile <> '' then
    begin
      if DirectoryExists(ExtractFileDir (mFile)) then
        mDialog.InitialDir := ExtractFileDir (mFile);
      if FileExists(mFile) then
        mDialog.FileName := ExtractFileName(mFile);
    end;
    mDialog.Execute;
    if mDialog.Files.Count = 1  then
      mFile := mDialog.Files[0];
    if not FileExists(mFile) then mFile := '';
    OutputDebugString('Soubor "'+ mFile+'" , '+mForm.CurrentObject.DisplayName + ' '+ mForm.CurrentObject.OID);
    mForm.CurrentObject.SetFieldValueAsString('X_Path',mFile);
    if not MForm.Edit then
    begin
      mForm.CurrentObject.Save;
      mForm.RefreshData;
      mForm.Refresh;
    end;

  finally
    mDialog.Free;
    mDialog := nil;
  end;
end;


procedure XShowAttachmentExec(Sender : TObject);
var mForm : TBusRollSiteForm;
    mFile : string;
begin
  mForm :=TComponent(Sender).BusRollSite;
  mFile := mForm.CurrentObject.GetFieldValueAsString('X_Path');
  if ((mFile <> '') and FileExists (mFile)) then
    NxShellOpenFile(mFile);
end;



}


procedure ImportRozpocetKros(sender:TComponent;aBOOffer, aBOBusOrder:TNxCustomBusinessobject;aOLEExcel:variant);
var
     i,j,k,l,m, mRowPos : integer;
     mBORow : TNxCustombusinessobject;
     mKrosCategoryID  : String;
     mNote , mLog: TStringList;
     mfileName, mBuildingName,mBuildingID , mPartText: String;
     mPartialValue, mBuildingValue, mAddiValue,mPArtValue : real;
     mRows : TNxCustomBusinessMonikerCollection;
     mForm: TForm;
     mLabelList, mLabelDetail : TLabel;
     mListBar, mDetailBar:TProgressBar;
begin
  try
    mRows := aBOOffer.GetLoadedCollectionMonikerForFieldCode(aBOOffer.GetFieldCode('Rows'));
    mForm := ShowProgress(Sender.site,mLabelList, mLabelDetail ,mListBar,mDetailBar);

    mNote := TStringList.Create();
    mLog := TStringList.Create();
    // nacist seznam listů
    mLabelList.Caption := 'Smazání původních řádků nabídky.' ;
    Application.ProcessMessages;
    mRows.MarkForDeleteAll;
    // v cyklu je projit
    mPartialValue := 0;
    mLabelList.Caption := 'Import staveb z XLS.' ;
    Application.ProcessMessages;

    mListBar.Max := aOLEExcel.WorkSheets.count ;
    mListBar.Position := 0 ;
    for i := 1 to aOLEExcel.WorkSheets.count  do
    begin

    if NxLeft(aOLEExcel.WorkSheets(i).Name,3) = 'TOM' then
    begin
      mLabelDetail.Caption := vartostrDef( aOLEExcel.WorkSheets(i).Cells(9,5).Value,'');
      mDetailBar.Position := 0 ;
      mDetailBar.Max :=  300;
      Application.ProcessMessages;

      // kontrola na dokonceni predchoziho objektu
      if abs(mPartialValue) > 0.1 then
        mLog.Add(mBuildingName + 'má rozdíl v rozpočtu '+ FormatFloat('0.00,',mPartialValue)+' Kč .');

      // dohledame nazev noveho objektu
      mBuildingName := Copy( vartostrDef( aOLEExcel.WorkSheets(i).Cells(9,5).Value,''),12,50);

      // dohledame celkovou cenu bez DPH
      mBuildingValue := 0 ;
      for j := 1 to 100 do
      if vartostrDef(aOLEExcel.WorkSheets(i).Cells(j,4).Value,'') = 'Cena bez DPH' then
        break;
      mRowpos := j;
      mDetailBar.Position := mRowpos;
      Application.ProcessMessages;
      mBuildingValue := CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,10).Value,'0')),0,',');
      if mBuildingValue = 0 then
        mBuildingValue := CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,10).Value,'0')),0,'.');

      mBuildingID := GetBuildingID(aBOOffer.ObjectSpace,  NxLeft(aOLEExcel.WorkSheets(i).Name,8), mBuildingName,aBOBusOrder.OID, mBuildingValue);
      // zalozime radek stavby
      mBORow := mRows.AddnewObject;
      mBORow.SetFieldValueAsString('Text',mBuildingName);
      mBORow.SetfieldValueAsInteger('RowType',0);
      mBORow.SetFieldValueAsString('BusOrder_ID', aBOBusOrder.OID);
      mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
      mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
      mnote.Clear;
      // dohledame naklady z rozpoctu
      mPartialValue := 0;
      for j := 1 to 100 do
      if vartostrDef(aOLEExcel.WorkSheets(i).Cells(j,4).Value,'') = 'Náklady z rozpočtu' then
        break;
      mRowpos := j;
      mDetailBar.Position := mRowpos;
      Application.ProcessMessages;

      mPartialValue := 0;
      mPartialValue := CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,10).Value,'0')),0,',');
      if mPartialValue = 0 then
        mPartialValue := CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,10).Value,'0')),0,'.');

      mRowpos := mRowpos +1;
      mAddiValue := 0;



      while (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowpos,4).Value,'')  <> 'Cena bez DPH') do
      begin
        mDetailBar.Position := mRowpos;
        Application.ProcessMessages;
        mKrosCategoryID := GetKrosCategory(aBOBusOrder.ObjectSpace,'OST', 'Ostatní','XX');
        mBORow := mRows.AddnewObject;
        mBORow.SetfieldValueAsInteger('RowType',2);
        mBORow.SetFieldValueAsString('Text',vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowpos,4).Value,''));
        mBORow.SetFieldValueAsString('BusOrder_ID',aBOBusOrder.OID);
        mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
        mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
        mBORow.SetFieldvalueAsString('X_KrosCategory_Id', mKrosCategoryID);
        mBORow.SetFieldValueAsString('VatRate_ID', aBOBusOrder.GetFieldValueAsString('X_VatRate_ID'));
        mBORow.SetFieldValueAsString('QUnit','%');
        mBORow.SetFieldValueAsFloat('Quantity',100);
        mBORow.SetFieldValueAsFloat('UnitPrice',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,10).Value,'0')),0,',')/100);

        if mBORow.GetFieldValueAsFloat('UnitPrice')  = 0 then
          mBORow.SetFieldValueAsFloat('UnitPrice',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,10).Value,'0')),0,'.')/100);
        if aBOBusOrder.GetFieldValueAsBoolean('X_TransferedVAT') then
        begin
          mBORow.SetFieldValueAsInteger('VATMode',1);
          mBORow.SetFieldValueAsString('DRCArticle_ID','1100000000')
        end;

        mRowPos := mRowpos + 1 ;
        mAddiValue := mAddiValue + mBORow.GetFieldValueAsFloat('TotalPrice');
      end;
      if mAddiValue + mPartialValue <> mBuildingValue then
      begin
        mBORow := mRows.AddnewObject;
        mBORow.SetfieldValueAsInteger('RowType',2);
        mBORow.SetFieldValueAsString('Text',' !!!!!!! DOROVNAVACI RADEK !!!!!!!!!');
        mBORow.SetFieldValueAsString('BusOrder_ID', aBOBusOrder.OID);
        mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
        mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
        mBORow.SetFieldValueAsString('QUnit','%');
        mBORow.SetFieldValueAsFloat('Quantity',100);
        mBORow.SetFieldValueAsFloat('UnitPrice',(mBuildingValue - (mAddiValue + mPartialValue))/100);
        mBORow.SetFieldValueAsString('VatRate_ID',  aBOBusOrder.GetFieldValueAsString('X_VatRate_ID'));
        if aBOBusOrder.GetFieldValueAsBoolean('X_TransferedVAT') then
        begin
          mBORow.SetFieldValueAsInteger('VATMode',1);
          mBORow.SetFieldValueAsString('DRCArticle_ID','1100000000')
        end;

      end;
      // dohledani textu rozpočet
      for j := 1 to 500 do
      if vartostrDef(aOLEExcel.WorkSheets(i).Cells(j,3).Value,'') = 'SOUPIS PRACÍ' then
        break;

      mRowpos := j;
      mDetailBar.Position := mRowpos;
      Application.ProcessMessages;

      // dohleda prvniho řadku se skupinou
      for j := mRowPos to mRowPos + 30 do
      if vartostrDef(aOLEExcel.WorkSheets(i).Cells(j,4).Value,'') = 'Typ' then
        break;

      mRowpos := j+2;


      while (((vartostrDef(aOLEExcel.WorkSheets(i).Cells(j+2,4).Value,'') <> '') or
              (vartostrDef(aOLEExcel.WorkSheets(i).Cells(j+2,6).Value,'') <> '')
             ) and (j+2 < 5000)) do
               j:= j + 1;
      mDetailBar.Max := j + 2;




      while  (((vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,4).Value,'') <> '') or
              (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'') <> '')
             ) and (mRowpos < 5000)) do
      begin
        mDetailBar.Position := mRowpos;
        Application.ProcessMessages;

         // jedna se o hlavicku = text typu 0 = nema pocet
        if ((vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'') = '') and
            (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'') <> ''))
        then
        begin
          if assigned(mBORow) then
          begin
            mBORow.SetFieldValueAsString('X_PoznamkaVelkaN',mNote.Text);
            mnote.Clear;
          end;
          mBORow := mRows.AddNewObject;
          mBORow.Prefill;
          mBORow.SetfieldValueAsInteger('RowType',0);
          mBORow.SetFieldValueAsString('Text',trim( vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'')) + ' - ' + trim( vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'')) );
          mKrosCategoryID := GetKrosCategory(aBOBusOrder.ObjectSpace,
             trim( vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'')),
             trim( vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'')),'XX');

          mBORow.SetFieldValueAsString('BusOrder_ID',aBOBusOrder.OID);
          mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
          mBORow.SetFieldvalueAsString('X_KrosCategory_Id', mKrosCategoryID);
          mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
        end
        else
        begin
       // jedna se o radek = text typu 2
          if (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'') <> '') then
          begin
            if assigned(mBORow) then
            begin
              mBORow.SetFieldValueAsString('X_PoznamkaVelkaN',mNote.Text);
              mnote.Clear;
            end;
            mBORow := mRows.AddNewObject;
            mBORow.Prefill;
            mBORow.SetfieldValueAsInteger('RowType',2);
            mBORow.SetFieldValueAsString('X_Code',NxPadl(vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,3).Value,'0'),4,'0') + '.'+
                                                  trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'')));
            mBORow.SetFieldValueAsString('Text',NxLeft( '        '+trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'')),160));
            mBORow.SetFieldValueAsString('QUnit',NxLeft(  trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,7).Value,'')),4));
            mBORow.SetFieldValueAsFloat('Quantity',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0')),0,','));
            if mBORow.GetFieldValueAsFloat('Quantity') = 0 then
              mBORow.SetFieldValueAsFloat('Quantity',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0')),0,'.'));
           // celkova cena
            if mBORow.GetFieldValueAsFloat('Quantity') = 0 then
              mBORow.SetfieldValueAsInteger('RowType',0)
            else
            begin
              mBORow.SetFieldValueAsFloat('UnitPrice',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,9).Value,'0')),0,','));
              if mBORow.GetFieldValueAsFloat('UnitPrice') = 0 then
                mBORow.SetFieldValueAsFloat('UnitPrice',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,9).Value,'0')),0,'.'));
            end;
            mBORow.SetFieldValueAsString('BusOrder_ID', aBOBusOrder.OID);
            mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
            mBORow.SetFieldvalueAsString('X_KrosCategory_Id', mKrosCategoryID);
            mBORow.SetFieldValueAsString('VatRate_ID', aBOBusOrder.GetFieldValueAsString('X_VatRate_ID'));
            mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
            if aBOBusOrder.GetFieldValueAsBoolean('X_TransferedVAT') then
            begin
              mBORow.SetFieldValueAsInteger('VATMode',1);
              mBORow.SetFieldValueAsString('DRCArticle_ID','1100000000')
            end;
            mPartialValue := mPartialValue - mBORow.GetFieldValueAsFloat('TotalPrice');
          End
          else
          begin
            if lowercase( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,''))) <> 'součet' then
            begin
               mPartValue := CfxFloat.StrToFloatDef(vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0'),0,',');
               if mPartValue = 0 then
                 CfxFloat.StrToFloatDef(vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0'),0,'.');
                mPartText := trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,''));
               m :=  Length(mPartText)+1;
               if mPArtValue <> 0 then
               begin
                 if Length(mPartText) <= 60 then
                 begin
                   while m <= 60 do
                   begin
                     mPartText := mPartText + #9 ;
                     m := m + 8;
                   end;
                 end;
                 mPartText := mPArtText + #9 + NxPadl(FormatFloat('0.000,',mPArtValue),20,' ')
               end;
              mNote.Add(mPartText);
            end;
          end;
        end;
       // poslednir adek a poznamka

        mRowpos := mRowpos + 1;
      end;
      if assigned(mBORow) then
      begin
        mBORow.SetFieldValueAsString('X_PoznamkaVelkaN',mNote.Text);
        mnote.Clear;
      end;

    end;
    mListBar.Position := i + 1;
    Application.ProcessMessages;
    end;
    if abs(mPartialValue) > 0.1 then
      mLog.Add(mBuildingName + 'má rozdíl v rozpočtu '+ FormatFloat('0.00,',mPartialValue)+' Kč .');
  finally
    mNote.Free;
    if mLog.Count > 0 then
      ShowMessage(mLog.Text, Sender.Site);
    mLog.Free;
    mForm.Close;
    mForm.Free;
  end;
end;


procedure ImportRozpocet(sender:TComponent;aBOOffer, aBOBusOrder:TNxCustomBusinessobject;aOLEExcel:variant);
var
     i,j,k,l,m, mRowPos : integer;
     mBORow : TNxCustombusinessobject;
     mKrosCategoryID  : String;
     mNote , mLog: TStringList;
     mfileName, mBuildingName,mBuildingID , mPartText: String;
     mPartialValue, mBuildingValue, mAddiValue,mPArtValue : real;
     mRows : TNxCustomBusinessMonikerCollection;
     mForm: TForm;
     mLabelList, mLabelDetail : TLabel;
     mListBar, mDetailBar:TProgressBar;
begin
  try
    mRows := aBOOffer.GetLoadedCollectionMonikerForFieldCode(aBOOffer.GetFieldCode('Rows'));
    mForm := ShowProgress(Sender.site,mLabelList, mLabelDetail ,mListBar,mDetailBar);

    mNote := TStringList.Create();
    mLog := TStringList.Create();
    // nacist seznam listů
    mLabelList.Caption := 'Smazání původních řádků nabídky.' ;
    Application.ProcessMessages;
    mRows.MarkForDeleteAll;
    // v cyklu je projit
    mPartialValue := 0;
    mLabelList.Caption := 'Import staveb z XLS.' ;
    Application.ProcessMessages;

    mListBar.Max := aOLEExcel.WorkSheets.count ;
    mListBar.Position := 0 ;
    for i := 1 to aOLEExcel.WorkSheets.count  do
    begin

    if NxLeft(aOLEExcel.WorkSheets(i).Name,3) = 'TOM' then
    begin
      mLabelDetail.Caption := vartostrDef( aOLEExcel.WorkSheets(i).Cells(1,6).Value,'');
      mDetailBar.Position := 0 ;
      mDetailBar.Max :=  300;
      Application.ProcessMessages;


      // dohledame nazev noveho objektu
      mBuildingName := vartostrDef( aOLEExcel.WorkSheets(i).Cells(1,6).Value,'');

      // dohledame celkovou cenu bez DPH

      mBuildingValue := CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(1,10).Value,'0')),0,',');
      if mBuildingValue = 0 then
        mBuildingValue := CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(1,10).Value,'0')),0,'.');

      mBuildingID := GetBuildingID(aBOOffer.ObjectSpace, NxLeft(aOLEExcel.WorkSheets(i).Name,6), mBuildingName,aBOBusOrder.OID, mBuildingValue);
      // zalozime radek stavby
      mBORow := mRows.AddnewObject;
      mBORow.SetFieldValueAsString('Text',mBuildingName);
      mBORow.SetfieldValueAsInteger('RowType',0);
      mBORow.SetFieldValueAsString('BusOrder_ID', aBOBusOrder.OID);
      mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
      mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
      mnote.Clear;
      // dohledame naklady z rozpoctu


      mAddiValue := 0;

        mRowpos := 4;
      while (((vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowpos,4).Value,'') <> '') or
              (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowpos,6).Value,'') <> '')
             ) and (mRowpos < 5000)) do
               mRowpos:= mRowpos + 1;
      mDetailBar.Max := mRowpos;
      mRowpos := 4;

      while  (((vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,4).Value,'') <> '') or
              (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'') <> '')
             ) and (mRowpos < 5000)) do
      begin
        mDetailBar.Position := mRowpos;
        Application.ProcessMessages;

         // jedna se o hlavicku = text typu 0
        if (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'') = '') then
        begin
          if assigned(mBORow) then
          begin
            mBORow.SetFieldValueAsString('X_PoznamkaVelkaN',mNote.Text);
            mnote.Clear;
          end;
          mBORow := mRows.AddNewObject;
          mBORow.Prefill;
          mBORow.SetfieldValueAsInteger('RowType',0);
          mBORow.SetFieldValueAsString('Text',trim( vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,4).Value,'')));
          mKrosCategoryID := GetKrosCategory(aBOBusOrder.ObjectSpace,
            Copy( mBORow.GetFieldValueAsString('Text'),1, NxAt(' ',mBORow.GetFieldValueAsString('Text'))-1),
            Copy( mBORow.GetFieldValueAsString('Text'), NxAt(' ',mBORow.GetFieldValueAsString('Text'))+1,200),'XX');
          mBORow.SetFieldValueAsString('BusOrder_ID',aBOBusOrder.OID);
          mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
          mBORow.SetFieldvalueAsString('X_KrosCategory_Id', mKrosCategoryID);
          mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
        end
        else
        begin
       // jedna se o radek = text typu 2
          if (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'') <> '') then
          begin
            if assigned(mBORow) then
            begin
              mBORow.SetFieldValueAsString('X_PoznamkaVelkaN',mNote.Text);
              mnote.Clear;
            end;
            mBORow := mRows.AddNewObject;
            mBORow.Prefill;
            mBORow.SetfieldValueAsInteger('RowType',2);
            mBORow.SetFieldValueAsString('X_Code',NxPadl(vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,3).Value,'0'),4,'0') + '.'+
                                                  trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,5).Value,'')));
            mBORow.SetFieldValueAsString('Text',NxLeft( '        '+trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,'')),160));
            mBORow.SetFieldValueAsString('QUnit',NxLeft(  trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,7).Value,'')),4));
            mBORow.SetFieldValueAsFloat('Quantity',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0')),0,','));
            if mBORow.GetFieldValueAsFloat('Quantity') = 0 then
              mBORow.SetFieldValueAsFloat('Quantity',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0')),0,'.'));
           // celkova cena
            if mBORow.GetFieldValueAsFloat('Quantity') = 0 then
              mBORow.SetfieldValueAsInteger('RowType',0)
            else
            begin
              mBORow.SetFieldValueAsFloat('UnitPrice',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,9).Value,'0')),0,','));
              if mBORow.GetFieldValueAsFloat('UnitPrice') = 0 then
                mBORow.SetFieldValueAsFloat('UnitPrice',CfxFloat.StrToFloatDef( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,9).Value,'0')),0,'.'));
            end;
            mBORow.SetFieldValueAsString('BusOrder_ID', aBOBusOrder.OID);
            mBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('BusOrder_ID.Division_ID'));
            mBORow.SetFieldvalueAsString('X_KrosCategory_Id', mKrosCategoryID);
            mBORow.SetFieldValueAsString('VatRate_ID', aBOBusOrder.GetFieldValueAsString('X_VatRate_ID'));
            mBORow.SetFieldValueAsString('X_Building_ID', mBuildingID);
            if aBOBusOrder.GetFieldValueAsBoolean('X_TransferedVAT') then
            begin
              mBORow.SetFieldValueAsInteger('VATMode',1);
              mBORow.SetFieldValueAsString('DRCArticle_ID','1100000000')
            end;
            mPartialValue := mPartialValue - mBORow.GetFieldValueAsFloat('TotalPrice');
          End
          else
          begin
            if lowercase( trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,''))) <> 'součet' then
            begin
               mPartValue := CfxFloat.StrToFloatDef(vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0'),0,',');
               if mPartValue = 0 then
                 CfxFloat.StrToFloatDef(vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,8).Value,'0'),0,'.');
                mPartText := trim (vartostrDef(aOLEExcel.WorkSheets(i).Cells(mRowPos,6).Value,''));
               m :=  Length(mPartText)+1;
               if mPArtValue <> 0 then
               begin
                 if Length(mPartText) <= 60 then
                 begin
                   while m <= 60 do
                   begin
                     mPartText := mPartText + #9 ;
                     m := m + 8;
                   end;
                 end;
                 mPartText := mPArtText + #9 + NxPadl(FormatFloat('0.000,',mPArtValue),20,' ')
               end;
              mNote.Add(mPartText);
            end;
          end;
        end;
       // poslednir adek a poznamka

        mRowpos := mRowpos + 1;
      end;
      if assigned(mBORow) then
      begin
        mBORow.SetFieldValueAsString('X_PoznamkaVelkaN',mNote.Text);
        mnote.Clear;
      end;

    end;
    mListBar.Position := i + 1;
    Application.ProcessMessages;
    end;
    if abs(mPartialValue) > 0.1 then
      mLog.Add(mBuildingName + 'má rozdíl v rozpočtu '+ FormatFloat('0.00,',mPartialValue)+' Kč .');
  finally
    mNote.Free;
    if mLog.Count > 0 then
      ShowMessage(mLog.Text, Sender.Site);
    mLog.Free;
    mForm.Close;
    mForm.Free;
  end;
end;




{ zobrazi formular s pruibehem importu }
function ShowProgress(aSite:TSiteForm;var aLabelList, aLabelDetail : TLabel;var aListBar, aDetailBar:TProgressBar) :TForm;
var mForm : TForm;

begin
  mForm := TForm.Create(aSite);
  aLabelList := TLabel.Create(mForm);
  aLabelDetail := TLabel.Create(mForm);
  aListBar := TProgressBar.Create(mForm);
  aDetailBar := TProgressBar.Create(mForm);
  with mForm do
  begin
    Name := 'ProgressForm';
    BorderIcons:= 0;
    Caption := 'Probíhá import dokumentu ';
    ClientHeight := 100;
    ClientWidth := 337;
    Left := (Screen.Width div 2)-(Width div 2);
    Top := (Screen.Height div 2)-(Height div 2);
    Color := clBtnFace;
    FormStyle := fsStayOnTop;
    OldCreateOrder := False;
    PixelsPerInch := 96;
  end;
  with aLabelList do
  begin
    Name := 'lList';
    Parent := mForm;
    Left := 8;
    Top := 8;
    Width := 74;
    Height := 13;
    Caption := 'Celkový průběh';
  end;

  with aListBar do
  begin
    Name := 'proglistBar';
    Parent := mForm;
    Left := 8;
    Top := 24;
    Width := 321;
    Height := 17;
    Position:= 0;
    TabOrder := 0;
  end;
  with aLabelDetail do
  begin
    Name := 'lDetail';
    Parent := mForm;
    Left := 8;
    Top := 50;
    Width := 74;
    Height := 13;
    Caption := 'Detail';
  end;
  with aDetailBar do
  begin
    Name := 'progDetailBar';
    Parent := mForm;
    Left := 8;
    Top := 74;
    Width := 321;
    Height := 17;
    Position:= 0;
    TabOrder := 1;
  end;


  mForm.Show;
  result := mForm;
end;


//povolene stavby
function GetAllowedBuildingValues(AOS: TNxCustomObjectSpace; aMasterBusOrder: string;): string;
var
  mList: TStringList;
  i: integer;
begin
  Result := '';
  mList:= TStringList.create;
  try
    AOS.SQLSelect('select a.id from defrolldata A where a.clsid = '''+Class_Buildings+''' and  a.X_BusOrder_ID =  ' +QuotedStr(aMasterBusOrder), mList);
    for i:= 0 to mList.Count - 1 do
      mList[i] := QuotedStr(mList[i]);
    mList.Delimiter := ';';
    Result := mList.DelimitedText;
  finally
    mList.Free;
  end;
end;

function GetFirstSQLResult(ASQL: String; AObjectSpace: TNxCustomObjectSpace; ADefaultValue: String = ''): String;
var
  mStrings: TStringList;
begin
  mStrings := TStringList.Create;
  try
    AObjectSpace.SQLSelect(ASQL, mStrings);
    if mStrings.Count > 0 then begin
      Result := mStrings.Strings[0];
    end else begin
      Result := ADefaultValue;
    end;
  finally
    mStrings.Free;
  end;
end;


function CreateEdit(AName, ACaption, aText: string;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TEdit;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TEdit.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.Text := aText;
  if AName <> '' then
    Result.Name:= 'ed_' + AName;
  Result.Width:= AWidth - ALblWidth;
end;


function CreateMemo(AName, ACaption, aText: string;
  ALeft, ATop, AWidth: Integer; ALblWidth, aHeight: Integer; AParent: TWinControl): TMemo;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TMemo.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.Text := aText;
  if AName <> '' then
    Result.Name:= 'ed_' + AName;
  Result.Width:= AWidth - ALblWidth;
  Result.Height := AHeight;
end;


function CreateDateEdit(AName, ACaption : string; aDate: TDate;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TDateEdit;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TDateEdit.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.Date := aDate;
  if AName <> '' then
    Result.Name:= 'ed_' + AName;
  Result.Width:= AWidth - ALblWidth;
end;




function CreateNumEdit(AName, ACaption : string; aValue: real;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TNumEdit;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TNumEdit.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.DecimalPlaces := 3;
  Result.ThousandSepar := true;
  Result.Value := aValue;
  if AName <> '' then
    Result.Name:= 'ed_' + AName;
  Result.Width:= AWidth - ALblWidth;
end;



function CreateBussRollEdit(AName, ACaption, AClass, aTextField, aDataText : string;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TRollComboEdit;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TRollComboEdit.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;

  Result.ClassID:= AClass;
  Result.ForcedField:= True;
  Result.Prefilling:= pmNone;
  result.TextField := aTextField ;
  result.DataText := aDataText;


  if AName <> '' then
    Result.Name:= 'ed_' + AName;
  Result.Width:= AWidth - ALblWidth;
end;
begin


end.