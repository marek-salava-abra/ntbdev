uses 'MATL_functions.fcs','eu.ambg.GetMorel.progress', 'eu.ambg.GetMorel.fce', 'eu.ambg.GetMorel.SavePic', 'eu.ambg.GetMorel.odberatel';

const
  cRowDescription = ['refart', 'desart', 'eanart', 'collection', 'gamme', 'concept', 'codmod', 'codcol', 'calibre_ecart', 'longbr', 'coteA', 'coteB', 'coteED', 'target', 'forme',
                     'optsol', 'csav', 'codsal', 'matface', 'matbranche', 'colface', 'colbranche', 'datedispo', 'img', 'imgfront'];
  cSeparator = ';';
  errStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';
  cStoreCardCategory_ID='1001000000';
  cPath = '\\SERVERDB.ambg.local\ABRA-DOKUMENTY\FOTO';
{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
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

    {mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Morel';
    mAction.Hint := 'Nahraje data z FTP';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ImportData;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Odběratelé';
    mAction.Hint := 'Doplní odběratele';
    mAction.Category := 'tabList';
    mAction.OnExecute := @InsertSubscriber;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Odeber odb.';
    mAction.Hint := 'Vymaže odběratele';
    mAction.Category := 'tabList';
    mAction.OnExecute := @RemoveSubscriber;}
     mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := '# Obrázky #';
    mAction.Hint := 'Nahraje obrázky';
    mAction.Category := 'tabList';
    mAction.OnExecute := @AddPicture;
  //end;
end;

procedure AddPicture(sender:TComponent); // upraveno MATL
var
 mSite:TSiteForm;
 mList:TStringList;
 mOpenDlg:TOpenDialog;
 i,j:integer;
 mImageFile, mFileName, mStoreCard_ID, mShortName, mTempString, mExt, mPrefix, mSuffix, mCode:String;
 mFoundCode:String; // NOVÁ proměnná - kód reálně nalezené karty, aby se nepřepisoval mCode
 mFolderName:String;
 mOS:TNxCustomObjectSpace;
 mStoreCardBO, mPicBO, mSCPicBO:TNxCustomBusinessObject;
 mErrLog, mNewCards, mSplitName: TStringList;
 mFirstGroup: TDataSet;
 mPictures: TNxCustomBusinessMonikerCollection;
 mBrandType, mPos: Integer;
 mDoNotSave: Boolean;
 mTargetDirectory: String;
 mTargetFile: String;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mopenDLG.Options :=  [ofHideReadOnly, ofAllowMultiSelect, ofEnableSizing];
 mNewCards:=TStringList.Create;
 mFirstGroup:=nil; // NOVÉ - explicitní inicializace, jinak obsahuje garbage pointer
  try
    if mOpenDlg.Execute then begin
      ProgressInit(mSite, 'Přidávám obrázky...', mopenDLG.Files.Count);
      mErrLog:=TStringList.Create;
      mBrandType:= SelectBrandType(mSite, mOS, mCode);
      //NxShowSimpleMessage(mCode, nil);
      if ((NxIsBlank(mCode)) and (mBrandType = -1)) then exit;
      for i:=0 to mopenDLG.Files.Count-1 do begin
        mImageFile:=mOpenDlg.files.Strings[i];
        mFileName:=ExtractFileName(mImageFile);
        mExt:=ExtractFileExt(mImageFile);

        mFileName:=NxSearchReplace(mFileName,mExt,'',[srAll]);

        if NxIsBlank(mCode) then begin
          if mBrandType = 0 then begin
            mSplitName:=TStringList.Create;
            mSplitName.Delimiter:='_';
            mSplitName.StrictDelimiter:=True;
            mSplitName.DelimitedText:=mFileName;

            mStoreCard_ID := mOS.SQLSelectFirstAsString(
              'select id from storecards where code like ' +
              QuotedStr(mSplitName[0] + '[0-9][0-9]' + mSplitName[1])+' '+
              'and hidden = ''N'''
            ,'');

            mSplitName.Free;
          end
          else if mBrandType = 1 then begin
            mTempString:=NxSearchReplace(mFileName,'_','/',[srAll]);
            mStoreCard_ID:=mOS.SQLSelectFirstAsString(
              'select id from storecards where hidden = ''N'' and code = '+QuotedStr(mTempString),'');
          end
          else if mBrandType = 2 then begin
            mTempString := mFileName;
            mPrefix := Copy(mTempString, 1, Pos('_', mTempString) - 1);
            mSuffix := Copy(mTempString, Length(mTempString) - 2, 3);

            mStoreCard_ID := mOS.SQLSelectFirstAsString(
              'select id from storecards sc ' +
              'where sc.hidden = ''N'' and ' +
              'sc.producer_id = ''2D52000101'''+' and '+
              'sc.code LIKE ' + QuotedStr(mPrefix + '%' + mSuffix)
            ,'');
          end
          else if mBrandType = 3 then begin
            mTempString:=NxSearchReplace(mFileName,'_',' ',[srAll]);
            mStoreCard_ID:=mOS.SQLSelectFirstAsString(
              'select id from storecards where hidden = ''N'' and code = '+QuotedStr(mTempString),'');
          end
          else if mBrandType = 4 then begin
            mTempString:=mFileName;
            mStoreCard_ID:=mOS.SQLSelectFirstAsString(
              'select id from storecards where hidden = ''N'' and code = '+QuotedStr(mTempString),'');
          end;
        end
        else begin
          mStoreCard_ID:=mOS.SQLSelectFirstAsString(
            'select id from storecards where hidden = ''N'' and code = '+QuotedStr(AnsiLowerCase(mCode))
          ,'');

          //NxShowSimpleMessage(mStoreCard_ID, nil);
        end;

        if not NxIsEmptyOID(mStoreCard_ID) then begin
          mNewCards.Add(mStoreCard_ID);

          mStoreCardBO:=mOS.CreateObject(Class_StoreCard);
          mStoreCardBO.Load(mStoreCard_ID, nil);

          mFoundCode:=mStoreCardBO.GetFieldValueAsString('code');
          mFolderName:=CharReplacement(mFoundCode);

          mTargetDirectory:=
            cPath+'\'+mFolderName+'_'+mStoreCardBO.OID;

          mTargetFile:=
            mTargetDirectory+'\'+ExtractFileName(mImageFile);

          mPictures:=
            mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(
              mStoreCardBO.GetFieldCode('Pictures')
            );

          mDoNotSave:=False;

          if mPictures.Count > 0 then begin
            for j:=0 to mPictures.Count - 1 do begin
              if mPictures.BusinessObject[j]
                   .GetFieldValueAsString('Picture_ID.PictureTitle') = mFileName then begin

                mDoNotSave:=True;

                mErrLog.Add(
                  'Obrázek s názvem '+';'+QuotedStr(mFileName)+','+';'+
                  ' pro skladovou kartu '+';'+
                  QuotedStr(mStoreCardBO.GetFieldValueAsString('code'))+','+';'+
                  ' již existuje. Soubor ani vazba nebyly změněny.'
                );

                Break;
              end;
            end;
          end;

          if (not mDoNotSave) and FileExists(mTargetFile) then begin
            mDoNotSave:=True;

            mErrLog.Add(
              'Soubor '+mTargetFile+
              ' již v úložišti existuje. Nebyl přepsán a nová vazba nebyla vytvořena.'
            );
          end;

          if not mDoNotSave then begin
            if not DirectoryExists(mTargetDirectory) then begin
              NxCreateDir(mTargetDirectory);
            end;

            mPicBO:=mOS.CreateObject(Class_Picture);
            mPicBO.New;
            mPicBO.Prefill;

            mPicBO.SetFieldValueAsString('PictureTitle',mFileName);

            NxCopyFile(
              mImageFile,
              mTargetFile
            );

            mPicBO.SetFieldValueAsString(
              'pathandfilename',
              mTargetFile
            );

            mPicBO.SetFieldValueAsBoolean(
              'externalfile',
              True
            );

            mPicBO.Save;

            mSCPicBO:=mPictures.AddNewObject;
            mSCPicBO.SetFieldValueAsString(
              'Picture_ID',
              mPicBO.OID
            );

            mSCPicBO.Save;

            mStoreCardBO.SetFieldValueAsString(
              'X_ImagesPath',
              mFolderName+'_'+mStoreCardBO.OID
            );
          end;

          //if mStoreCardBO.NeedSave then begin
            mStoreCardBO.Save;
          //end;

          try
            mPicBO.Free;
          except
          end;

          mStoreCardBO.Free;
        end
        else begin
          mErrLog.Add(
            'Skladová karta pro soubor '+mFileName+' nebyla nalezena.'
          );
        end;

        ProgressSetPos(i+1);
      end;
      ProgressDispose();
      if mNewCards.Count > 0 then begin
        mSite.ShowSite(Site_StoreCards, True, 'FilterByUserDynSQLCondition; A.ID in('+ListToSQLIn(mNewCards)+')');
      end;
    end;
  finally
    if mErrLog.Count > 0 then begin
      NxShowEditorSite(mSite.SiteContext,mErrLog.Text, True);
    end
    else begin
      NxShowSimpleMessage('Fotky nahrány bez chyb', mSite);
    end;

    mNewCards.Free;
  end;
  //NxShowSimpleMessage('Tato funkcionalita je dočasně mimo provoz z důvodu její úpravy. M. Tlolka', nil);
end;


procedure importdata(Sender:Tcomponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 mOS:TNxCustomObjectSpace;
 mFileName, mDestFile, mImageFile,mstorecard_id:String;
 mUnits:TNxCustomBusinessMonikerCollection;
 i:Integer;
 mStoreCardBO:TNxCustomBusinessObject;
 mParams, mParRow : TNxParameters;
 mOpenDlg:TOpenDialog;
 AStream: TMemoryStream;
 mFTP:TFTP;
 mURLImage:String;
 mbool:Boolean;
begin
  mSite:=TComponent(Sender).BusRollSite;
  mbool:=true;
  mOS:=TBusRollSiteForm(mSite).CurrentObject.ObjectSpace;
  {mFileName:='10610004_CATALOG_'+FormatDateTime('DDMMYYYY',Now-1)+'_.csv';
  mDestFile:=NxGetTempDir+'list.csv';
  if DayOfWeek(Now)=1 then mFileName:='10610004_CATALOG_'+FormatDateTime('DDMMYYYY',Now-2)+'_.csv';
  if DayOfWeek(Now)=2 then mFileName:='10610004_CATALOG_'+FormatDateTime('DDMMYYYY',Now-3)+'_.csv'; }
  mList:=TStringList.Create;
  if Assigned(mSite) and Assigned(mOS) then begin
    try
       mOpenDlg := TOpenDialog.Create(TComponent(Sender));
       if mOpenDlg.Execute then begin
       //NxShowSimpleMessage('test',mSite);
       mList.LoadFromFile(mOpenDlg.FileName);
      // if CFxInternet.FTPGetFile('ftp.morelonline.com','21','/OUT/CSV/CATALOG/'+mfilename, mDestFile,'10610004','ambg') then begin
      //  mlist.LoadFromFile(mDestFile,nil);
      {if FileExists(mDestFile) then DeleteFile(mDestFile);
      mFTP:= TFTP.Create;
      mFTP.Host:='ftp.morelonline.com';
      mFTP.Port:=21;
      mftp.UserName:='10610004';
      mFTP.Password:='ambg';
      mftp.Connect;
      mFTP.Passive:=true;
      mftp.Get('/OUT/CSV/CATALOG/'+mfilename, mDestFile);
      //mftp.Get('/OUT/CSV/CATALOG/10610004_CATALOG_01012018_.csv', mDestFile); }
      //if FileExists(mDestFile) then begin
        //mlist.LoadFromFile(mDestFile,nil);
       //NxShowSimpleMessage(IntToStr(mlist.count),msite);
        mParams := ParseData(mList);

         if mList.count>0 then begin
          ProgressInit(mSite, 'Přidávám karty...', mlist.Count);
          for i:=1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count-1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
              mstorecard_id:=GetParent_ID(mOS,mParRow.ParamByName('eanart').AsString);
              if not(NxIsEmptyOID(mstorecard_id)) then begin
               mStoreCardBO:=mOS.CreateObject(Class_StoreCard);
               mStoreCardBO.Load(mstorecard_id,nil);
               if mStoreCardBO.GetFieldValueAsDateTime('CreatedAt$Date')>43480 then begin
               mStoreCardBO.SetFieldValueAsFloat('U_size',NxIBStrToFloat(mParRow.ParamByName('coteA').AsString));
               mStoreCardBO.SetFieldValueAsFloat('U_delka_stranice',NxIBStrToFloat(mParRow.ParamByName('longbr').AsString));
               if(NxSearch('.',mParRow.ParamByName('calibre_ecart').AsString,[srall],0)>0) then begin
                mStoreCardBO.SetFieldValueAsFloat('U_nosnik',NxIBStrToFloat(AnsiRightStr(mParRow.ParamByName('calibre_ecart').AsString,2)));
               end;
               mURLImage:=NxSearchReplace(mParRow.ParamByName('img').AsString,'http','https',[srall]);
               mStoreCardBO.SetFieldValueAsString('U_urlimage',mUrlImage);
               mStoreCardBO.Save;
               AStream := TMemoryStream.Create;
               Try
                 CFxInternet.HTTPGetBinary(mURLImage,'',AStream);
                 mImageFile:='D:\AbraG4\images\'+mParRow.ParamByName('eanart').AsString+'.jpg';
                 AStream.SaveToFile(mImageFile);
                 SavePicture(mOS,mStoreCardBO.OID,mImageFile, mStoreCardbo.GetFieldValueAsString('Name'));
                 //DeleteFile(mImageFile);
               except
                 //NxShowSimpleMessage(mURLImage+#13#10+ExceptionMessage,mSite);
                 //exit;
               end;
               AStream.Free;
               end;
               mStoreCardBO.free;
              end;

              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCardBO:=mOS.CreateObject(Class_StoreCard);
              mStoreCardBO.New;
              mStoreCardBO.Prefill;
              mStoreCardBO.SetFieldValueAsString('Name',mParRow.ParamByName('desart').AsString+'R.V. '+AnsiRightStr(IntToStr(NxExtractYear(Date)),2));
              mStoreCardBo.SetFieldValueAsString('Code','CO'+ mParRow.ParamByName('codmod').AsString+'/'+mParRow.ParamByName('codcol').AsString);
              mStoreCardBO.SetFieldValueAsString('EAN',mParRow.ParamByName('eanart').AsString);
              mStoreCardBO.SetFieldValueAsFloat('U_size',NxIBStrToFloat(mParRow.ParamByName('coteA').AsString));
              mStoreCardBO.SetFieldValueAsFloat('U_delka_stranice',NxIBStrToFloat(mParRow.ParamByName('longbr').AsString));
              mStorecardBO.SetFieldValueAsString('U_collection',mParRow.ParamByName('collection').AsString);
              mStorecardBO.SetFieldValueAsString('U_matface',mParRow.ParamByName('matface').AsString);
              mStorecardBO.SetFieldValueAsString('U_matbranche',mParRow.ParamByName('matbranche').AsString);
              mStorecardBO.SetFieldValueAsString('U_colface',mParRow.ParamByName('colface').AsString);
              mStorecardBO.SetFieldValueAsString('U_colbranche',mParRow.ParamByName('colbranche').AsString);
              mStoreCardBO.SetFieldValueAsString('Country_ID','00000FR000');
              mStoreCArdbo.SetFieldValueAsString('Producer_ID','WV10000101');
              mStoreCardBO.SetFieldValueAsString('U_optsol',mParRow.ParamByName('optsol').AsString);
              if(NxSearch('.',mParRow.ParamByName('calibre_ecart').AsString,[srall],0)>0) then begin
                mStoreCardBO.SetFieldValueAsFloat('U_nosnik',NxIBStrToFloat(AnsiRightStr(mParRow.ParamByName('calibre_ecart').AsString,2)));
              end;
              mStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID',cStoreCardCategory_ID);
              if (mParRow.ParamByName('optsol').AsString='OPTICAL FRAMES') then
               mStoreCardBO.SetFieldValueAsString('VatRate_ID','01500X0000')
              else
               mStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
               if (mParRow.ParamByName('optsol').AsString='OPTICAL FRAMES') then
               mStoreCardBO.SetFieldValueAsFloat('IntrastatWeight',0.03)
              else
               mStoreCardBO.SetFieldValueAsFloat('IntrastatWeight',0.02);
              mStoreCardBO.SetFieldValueAsString('IntrastatExtraType_ID','A000000000');
              mStoreCardBO.SetFieldValueAsString('IntrastatRegion_ID','H000000000');
               mURLImage:=NxSearchReplace(mParRow.ParamByName('img').AsString,'http','https',[srall]);
               mStoreCardBO.SetFieldValueAsString('U_urlimage',mUrlImage);

              mUnits:=mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mStoreCardBO.GetFieldCode('StoreUnits'));
              munits.BusinessObject[0].SetFieldValueAsString('EAN',mParRow.ParamByName('eanart').AsString);
              mStoreCardBO.Save;
               AStream := TMemoryStream.Create;
               Try
                 CFxInternet.HTTPGetBinary(mURLImage,'',AStream);
                 mImageFile:=NxGetTempDir+mParRow.ParamByName('eanart').AsString+'.jpg';
                 AStream.SaveToFile(mImageFile);
                 SavePicture(mOS,mStoreCardBO.OID,mImageFile, mStoreCardbo.GetFieldValueAsString('Name'));
                 DeleteFile(mImageFile);
               except
                if mbool then begin
                   NxShowSimpleMessage(ExceptionMessage+ ' '+mURLImage,mSite);
                   mbool:=False;
                end;
               end;
               AStream.Free;
              mStoreCardBO.free;
              end;
             ProgressSetPos(i+1);
          end;
          ProgressDispose();
          TBusRollSiteForm(mSite).RefreshData;
          DeleteFile(mDestFile);
        end;
      end;
    finally
      mlist.Free;
      NxShowSimpleMessage('Hotovo',mSite);
    end;
  end;
end;

begin
end.