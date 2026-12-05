uses 'eu.ambg.getmorel.fce';

Const
 cDivision_ID='1000000101';
 cStore_ID='1000000101';
 cRowDescription = ['NoExpedition','DateSysteme','CodeClient','ClientPayeur','Transporteur','Transitaire','ModeLivraison','Incoterm','NbCarton','PoidsBrut','PoidsNet',
                    'NomLivraison','RueLivraison','ComplementLivraison','CPLivraison','CommuneLivraison','PaysLivraison','NomClient','RueClient','Complement1Client',
                    'Complement2Client','CPClient','CommuneClient','PaysClient','NumeroCommande','RangCommande','LibelleCommande','CodeArticle','DesignationArticle',
                    'NomenclatureDouaniere','QteExpedieUT','PUBrut','PUNet','MontantBrut','MontantNet','TauxRemise1','FlagMonture','NumeroColis','PoidsBrutColis',
                    'PoidsNetColis','NumeroBoite','QteDansColis','EAN13','CommentLigne'];
 cSeparator = ';';
 errStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';
 cStoreCardCategory_ID='1100000101';

function ParseData(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescription) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;


procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Nahrát CSV';
    mAction.Hint := 'Nahraje doklad z CSV';
    mAction.Category := 'tabDetail';
    mAction.OnExecute := @ImportCSV;
  //end;
end;

procedure ImportCSV(Sender:TComponent);
var
 mSite:TSiteForm;
 mZipFile:TZipFile;
 mZipFileName:String;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 i,j,k:Integer;
 mStream:TMemoryStream;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mGRows : TMultiGrid;
 mFileList, mList: TStringList;
 mStoreCard_ID:String;
 mPrice:Extended;
 mParams, mParRow : TNxParameters;

begin
 mSite:=TComponent(Sender).DynSite;
 if Assigned(msite) then begin
 mBO:=TComponent(Sender).DynSite.CurrentObject;
 mOS:=mbo.ObjectSpace;
  if osNew in mBO.State then begin
   mbo.SetFieldValueAsInteger('TradeType',2);
   mbo.SetFieldValueAsString('Firm_ID','8X10000101');
   mbo.SetFieldValueAsString('Country_ID','00000FR000');
   mbo.SetFieldValueAsString('Currency_ID','0000EUR000');
   mbo.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
   mbo.SetFieldValueAsString('IntrastatTransactionType_ID','1001000000');
   mbo.SetFieldValueAsString('IntrastatTransportationType_ID','4000000000');
   mRows:=mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
   mOpenDlg := TOpenDialog.Create(TComponent(Sender));
   mOpenDlg.Options:=([ofAllowMultiSelect]);
   mOpenDlg.DefaultExt:='csv';
       if mOpenDlg.Execute then begin
        mFileList := Tstringlist.Create;
        mFileList.AddStrings (mOpenDlg.files);
        for k:=0 to mFileList.count-1 do begin
          mlist:=TStringList.Create;
          mlist.LoadFromFile(mFileList.Strings[k],nil);
          mParams := ParseData(mList);
          if mList.count>0 then begin
          for i:=1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count-1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
              mStoreCard_ID:=GetParent_ID(mOS,mParRow.ParamByName('EAN13').AsString);
              if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                 mRowBO:=mRows.AddNewObject;
                 mRowBO.SetFieldValueAsInteger('RowType',3);
                 mRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                 mrowbo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                 mrowbo.SetFieldValueAsFloat('Quantity',mParRow.ParamByName('QteDansColis').AsFloat);
                 mRowBO.SetFieldValueAsFloat('UnitPrice',mParRow.ParamByName('PUNet').AsFloat);
                 mrowbo.SetFieldValueAsString('Division_ID',cDivision_ID);

              end;
          end;
          mlist.free;
         end;
        end;
       mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
       if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
       end;
  end;
 end;
end;

begin
end.