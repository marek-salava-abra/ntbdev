uses 'MATL_functions.fcs', '.progress';

const
  cPath = '\\SERVERDB.ambg.local\ABRA-DOKUMENTY\FOTO';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction:=self.GetNewAction;
  mAction.Name:='transferPic';
  mAction.Caption:='## Převést obrázky na externí uložiště ##';
  mAction.Category:='tabList';
  mAction.OnExecute:=@PicTransfer;
end;

procedure PicTransfer(sender: TComponent);
var
  msite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mList, mErrors: TStringList;
  i,j: Integer;
  mBO, mPic, mExtPic, mNewPic: TNxCustomBusinessObject;
  mSCPics: TNxCustomBusinessMonikerCollection;
  mStream: TMemoryStream;
  mPicture: TPicture;
  mFolderName, mFileName, mExt: String;
  mBytes: TBytes;
begin
  msite:=sender.Site;
  mOS:=msite.BaseObjectSpace;

  mList:=TStringList.Create;
  mErrors:=TStringList.Create;
  try
    mOS.SQLSelect(
      'select id from storecards '+
      'where hidden = ''N'' and (x_imagespath is null or x_imagespath = '''') '+
      'order by id'
    ,mList);

    WaitWin.StartProgress('Přenáším obrázky', '',mList.Count);
    //ProgressInit(mSite, 'Přesunuji obrázky...', mList.Count);
    try
      for i:=0 to mList.Count - 1 do begin
        //ProgressSetPos(i+1);
        WaitWin.StepIt;

        mBO:=mOS.CreateObject(Class_StoreCard);
        try
          try
            mBO.Load(mList[i], nil);

            mFolderName:=cPath+'\'+CharReplacement(mBO.GetFieldValueAsString('code'))+'_'+mBO.OID;

            mSCPics:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Pictures'));

            for j:=0 to mSCPics.Count - 1 do begin
              mPic:=mOS.CreateObject(Class_Picture);
              try
                try
                  mPic.Load(mSCPics.BusinessObject[j].GetFieldValueAsString('Picture_id'), nil);

                  if mPic.GetFieldValueAsBoolean('externalfile') = False then begin

                    if not DirectoryExists(mFolderName) then begin
                      NxCreateDir(mFolderName);
                    end;

                    mFileName:=mFolderName+'\'+CharReplacement(mPic.GetFieldValueAsString('PictureTitle'))+'.jpg';

                    mStream:=TMemoryStream.Create;
                    mPicture:=TPicture.Create;
                    try
                      mStream.SetBytes(mPic.GetFieldValueAsBytes('BlobData'));
                      mStream.Position:=0;

                      mPicture.LoadMultiFormatFromStream(mStream);
                      mPicture.SaveToFile(mFileName);
                    finally
                      mPicture.Free;
                      mStream.Free;
                    end;

                    mNewPic:=mOS.CreateObject(Class_Picture);
                    try
                      mNewPic.New;
                      mNewPic.Prefill;
                      mNewPic.SetFieldValueAsString('pathandfilename', mFileName);
                      mNewPic.SetFieldValueAsString('picturetitle', mPic.GetFieldValueAsString('PictureTitle'));
                      mNewPic.SetFieldValueAsBoolean('externalfile', True);
                      mNewPic.Save;

                      mExtPic:=mSCPics.AddNewObject;
                      mExtPic.SetFieldValueAsString('Picture_id',mNewPic.OID);
                    finally
                      mNewPic.Free;
                    end;
                  end;

                except
                  mErrors.Add(
                    'Chyba u obrázku na kartě ID '+mList[i]+
                    ', index '+IntToStr(j)
                  );
                end;
              finally
                mPic.Free;
              end;
            end;

            if DirectoryExists(mFolderName) then begin
              mBO.SetFieldValueAsString(
                'x_imagespath',
                CharReplacement(mBO.GetFieldValueAsString('code'))+'_'+mBO.OID
              );
            end;

            if mBO.NeedSave then begin
              mBO.Save;
            end;

          except
            mErrors.Add('Chyba u skladové karty ID '+mList[i]);
          end;
        finally
          mBO.Free;
        end;
      end;
    finally
      WaitWin.Stop;
    end;

    if mErrors.Count > 0 then begin
      NxShowEditorSite(mSite.SiteContext,mErrors.Text, True);
    end;

  finally
    mErrors.Free;
    mList.Free;
  end;
end;


begin
end.