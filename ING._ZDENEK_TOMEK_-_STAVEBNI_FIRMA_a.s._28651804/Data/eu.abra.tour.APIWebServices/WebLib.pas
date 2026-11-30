uses 'eu.abra.tour.APIWebServices.XMLDescription',
     'eu.abra.tour.APIWebServices.XMLLogon',
     'eu.abra.tour.APIWebServices.XMLModules',
     'eu.abra.tour.APIWebServices.XMLData',
     'eu.abra.tour.APIWebServices.XMLDataSet',
     'eu.abra.tour.APIWebServices.XMLDataDelete',
     'eu.abra.tour.APIWebServices.XMLPrint',
     'eu.abra.tour.APIWebServices.XMLExport',
     'eu.abra.tour.APIWebServices.RawData';

{APIPost}


function APIPost(AReportHelper:TNxQRScriptHelper;aFunction:String;aObject:String;aAction:String;aID:String;aBody:String):String;
var     mOS : TNxCustomObjectSpace;
begin
  result := HelperPost( AReportHelper.ObjectSpace,aFunction,aObject,aAction,aID,aBody);
end;

function HelperPost(aOS:TNxCustomObjectSpace;aFunction:String;aObject:String;aAction:String;aID:String;aBody:String):String;
var mXML, mBodyXML, mErrorXML :TNxscriptingXMLWrapper;
    i: integer;
    mBytes : TBytes;
    mStream : TMemoryStream;
    mResponse :string;
    mLogRequestFileName, mLogResponseFileName, mTransactionGUID : string;
begin
  mLogRequestFileName := '';
  mLogResponseFileName := '';
  mTransactionGUID := '';
  if NxAt( NxGetActualUserID(aOS), cLogUsers ) > 0 then
  begin
    if not DirectoryExists('c:\ABRA\WebAPI\'+ NxGetActualUserID(aOS)) then
      CreateDir('c:\ABRA\WebAPI\'+ NxGetActualUserID(aOS));

    mLogRequestFileName := 'c:\ABRA\WebAPI\'+ NxGetActualUserID(aOS)+'\' + aFunction + '_' + aObject +'_' + aAction + '_' + aID + '_' + CfxGuid.CreateNew ;
    mLogResponseFileName := mLogRequestFileName + '_output.txt';
    mLogRequestFileName := mLogRequestFileName + '_input.txt';
    try
      mStream := TMemoryStream.Create();
      mStream.Clear;
      mStream.SetBytes(TEncoding.UTF8.GetBytes(aBody));
      mStream.saveToFile(mLogRequestFileName);
    finally
      mStream.Free;
    end;
  end;

  mErrorXML := GetXMLRoot();
  mErrorXML.AddElement('errors');
  mBodyXML := GetXMLRoot();

  try

    try
      mXML := GetXMLRoot();

      if aBody <>'' then
      begin
        try
          mBodyXML.LoadFromBytes(TEncoding.UTF8.GetBytes(aBody));
        except
          ErrorPost(mErrorXML,99,'Načítání Body XML ' +ExceptionClassName + ' - '+ ExceptionMessage, 'eu.abra.tour.UserAPIServices.WebLib.APIPost');
        end;
        try
          mTransactionGUID := mBodyXML.GetElementAsString('guid') ;
          mXML.SetElementAsString('guid',mTransactionGUID) ;
        except
          ErrorPost(mErrorXML,99,'Načítání Body XML  - neplatný GUID transakce', 'eu.abra.tour.UserAPIServices.WebLib.APIPost');
        end;
      end;


      case aFunction  of
        'description':  XMLHeaderDescription (aOS,mXML,mErrorXML,'',aObject, aAction);
        'login' : XMLLogon(aOS, mXML, mErrorXML);
        'changepasw' : ChangePassword(aOS, mBodyXML, mXML, mErrorXML );
        'resetpasw'  : ResetPassword(aOS, mXML, mErrorXML );
        'modules' : XMLModules (aOS,mXML, mErrorXML);
        'data' :
          case aAction of
            'read' :
               begin
                 if aID <> '' then
                    GetDataObject(aOS,mXML, mErrorXML,mBodyXML,'data', aObject, 'object', aID,0,false,false,nil)
                 else
                   GetDataList(aOS,mXML,mErrorXML,mBodyXML,'data',aObject,'list','');
               end;
            'roll'      : GetDataList(aOS,mXML,mErrorXML,mBodyXML,'data',aObject, aAction,'');
            'update'    : SetDataObject(aOS,mXML, mErrorXML,mBodyXML,'data',aObject, aID,true);
            'validate'  : SetDataObject(aOS,mXML, mErrorXML,mBodyXML,'data',aObject, aID, false);
            'delete'    : DeleteDataObject(aOS,mXML, mErrorXML,mBodyXML,'data', aObject, aID);
            'print'     : PrintID (aOS,mXML, mErrorXML,mBodyXML,'data', aObject, aID);
            'export'    : ExportID (aOS,mXML, mErrorXML,mBodyXML,'data', aObject, aID);
            'massprint' : WebPrint (aOS,mXML, mErrorXML,mBodyXML,'data', aObject, aID);
          end;
       'raw' :
         case aObject of
           'logo' : GetLogo(aOS,mXML, mErrorXML);
           'documentcontent':
             case aAction of
               'read' :   GetDocumentContent(aOS,mXML, mErrorXML,aID);
               'delete' : DeleteDocumentContent(aOS,mXML, mErrorXML,aID);
             else
               mXML.SetElementAsString('data.'+aObject,'Funkce neexistuje ' + aFunction);
             end;
         end;
        else
          mXML.SetElementAsString('data.'+aObject,'Funkce neexistuje ' + aFunction);
      end;
      if( mErrorXML.GetElementsCountInArray('errors.error') = 0 ) then
      begin
        mXML.setElementAsString('guid', mTransactionGuid);
        mXML.SaveToBytes(mBytes, 'utf-8');
        mResponse := TEncoding.UTF8.GetString(mBytes);
      end;
    except
      ErrorPost(mErrorXML,99,ExceptionClassName + ' - '+ ExceptionMessage, 'eu.abra.tour.UserAPIServices.WebLib.APIPost');
    end;
  finally
    mBodyXML.FRee;
    if mXML <> nil then
    begin
      mXML.Free;
      mXML := nil;
    end;

    if mErrorXML <> nil then
    begin
      if( mErrorXML.GetElementsCountInArray('errors.error') > 0 ) then
      begin
        mErrorXML.setElementAsString('guid', mTransactionGuid);
        mErrorXML.saveToBytes(mBytes, 'utf-8');
        mResponse := TEncoding.UTF8.GetString(mBytes);
      end;
      mErrorXML.Free;
      mErrorXML := nil;
    end;

    if Length(mResponse) < 10 then
    begin
       mXML := GetXMLRoot();
       mXML.setElementAsString('guid', mTransactionGuid);
       mXML.SaveToBytes(mBytes,'utf-8');
       mResponse := TEncoding.UTF8.GetString(mBytes);
       mXML.FRee;
       mXML := nil;
    end;

    if  mLogResponseFileName <> '' then
    try
      mStream := TMemoryStream.Create();
      mStream.Clear;
      mStream.SetBytes(TEncoding.UTF8.GetBytes(mResponse));
      mStream.saveToFile(mLogResponseFileName);
    finally
      mStream.Free;
    end;


    result := mResponse;

  end;

end;


begin
end.