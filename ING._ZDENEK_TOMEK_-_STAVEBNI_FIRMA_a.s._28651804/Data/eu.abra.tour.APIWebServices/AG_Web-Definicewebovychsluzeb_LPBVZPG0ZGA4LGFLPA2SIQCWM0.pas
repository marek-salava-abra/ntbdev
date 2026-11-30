uses 'eu.abra.tour.APIWebServices.XMLDescription',
     'eu.abra.tour.APIWebServices.Lib';


procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mSepAction : TSeparatorAction;

begin
  mSepAction := Self.GetNewSeparatorAction()  ;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'XML Test';
  mAction.Hint := 'Vygeneruje testovací XML pro zadanou službu';
  mAction.Category := ' tabList';
  mAction.OnExecute := @XMLTest;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;

  mAction.ShowMenuItem := True;
  mAction.Caption := 'Insert Object';
  mAction.Hint := 'Vygeneruje definici zadaného objektu dle CLSID pod zadaným ClassName';
  mAction.Category := ' tabList';
  mAction.OnExecute := @InsertCLSID;


  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Export';
  mAction.Hint := 'Export označených polí  včetně odkazovaných podobjektů včetně modulů (bez filtrů a DYNSQL)';
  mAction.Category := ' tabList';
  mAction.OnExecute := @XMLExportSelectedFields;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import';
  mAction.Hint := 'Import dat ze souboru XML, update a insert metody, odstraneni puvodnich udaju je na uzivateli.';
  mAction.Category := ' tabList';
  mAction.OnExecute := @XMLImport;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Mass Copy';
  mAction.Hint := 'Hromadná kopie pod jiný Objekt';
  mAction.Category := ' tabList';
  mAction.OnExecute := @MassCopy;
end;

procedure InsertCLSID (Sender : Tobject);
var    mCLSID : string;
       mOS : TNxCustomObjectSpace;
begin
  mOS :=  TComponent(Sender).Site.BaseObjectSpace;
  if InputQuery('CLSID pro generovaný objekt ','BusinessObject CLSID',mCLSID) then
  if not WebObjectExist(mOS, mCLSID) then
    GenerateObjectForCLSID(mOS, mCLSID,2);

end;

procedure GenerateObjectForCLSID( aOS :TNxCustomObjectSpace; aCLSID : string;aNode:integer);
var mBO, mBOWeb , mBO2 :TNxCustomBusinessObject;
    mColl : TNxCustomBusinessMonikerCollection;
    mCLSID,mKind, mClassName,mRefClassName, mRefCLSID : string;
    mList, mUserList : TStringList;
    mDesc : TNxParameters;
    i : integer;
    mName : string;
begin

    try
      try
        mList := TStringList.Create();
        mUserList := TStringList.Create();
        mDesc := TNxParameters.Create();
        mBO := aOS.CreateObject(aCLSID);
        mClassName := mBO.ClassName;
        mBOWeb := aOS.CreateObject(Class_WebServiceDescriptionBusinessObject);
        mBO.GetFieldNames(mList);
        mBO.GetUserFieldNames(mUserList,true);
        mList.AddStrings(mUserList);
        aNode := aNode -1 ;
//        mList.Sort;
        mBO.GetFieldDescriptions(mList,mDesc);
        for i := 0 to mDesc.Count - 1 do
        if GetValue(mDesc.PArams[i],'Name') <> 'ClassID' then
        begin
          mBOWeb.New;
          mBOWeb.Prefill;
          mBOWeb.SetFieldValueAsString('X_FieldCaption',NxLeft( GetValue(mDesc.PArams[i],'DisplayLabel'),50) );
          mName :=GetValue(mDesc.PArams[i],'Name');
          if ( NxRight(mName ,5) = '$DATE' ) then
            mName := NxLeft(mName, Length(mName)-5);

          mBOWeb.SetFieldValueAsString('X_FieldName',NxLeft(mName,30 ));
          mBOWeb.SetFieldValueAsString('X_FieldObjectValue',GetValue(mDesc.PArams[i],'Name') );
          mBOWeb.SetFieldValueAsString('X_FieldClass',mBO.ClassName) ;
          mBOWeb.SetFieldValueAsString('X_FieldCLSID',aCLSID);
          mBOWeb.SetFieldValueAsBoolean('X_FieldForObject',true) ;
          if  GetValue(mDesc.PArams[i],'Name')<>'ID' then
          begin
            mBOWeb.SetFieldValueAsBoolean('X_FieldForList',true) ;
            mBOWeb.SetFieldValueAsBoolean('X_FieldForForm',true) ;
            mBOWeb.SetFieldValueAsInteger('X_FieldColPosition',1) ;
            mBOWeb.SetFieldValueAsInteger('X_FieldRowPosition',1) ;
            mBOWeb.SetFieldValueAsInteger('X_FieldSectPosition',1) ;
            mBOWeb.SetFieldValueAsInteger('X_FieldFormPosIndex',i+1) ;
            mBOWeb.SetFieldValueAsInteger('X_FieldListPosIndex',i+1) ;
            if GetValue(mDesc.PArams[i],'Name')='Code' then
                mBOWeb.SetFieldValueAsBoolean('X_FieldReferenceVisible',true) ;
          end
          else
          begin
            mBOWeb.SetFieldValueAsBoolean('X_FieldForList',true) ;
            mBOWeb.SetFieldValueAsBoolean('X_FieldISID',true);
          end;

          mBOWeb.SetFieldValueAsFloat('X_FieldSize',NxStrToFloat(GetValue(mDesc.PArams[i],'Size') +'.'+GetValue(mDesc.PArams[i],'Precision'),'.')) ;
          mKind := mDesc.PArams[i].Text;

          case StrToInt( GetValue(mDesc.PArams[i],'DataType')) of
            0,8,12,13,14   :mBOWeb.SetFieldValueAsInteger('X_FieldType',0 ); // 0dtUnknown,8dtBCD,12dtBytes,13dtVarBytes,14dtAutoInc, - > dtString
            1     :mBOWeb.SetFieldValueAsInteger('X_FieldType',0 ); // 1dtstring - > dtString
            2,3,4 :mBOWeb.SetFieldValueAsInteger('X_FieldType',2 ); //2dtSmallint,3dtInteger,4dtWord, -> dtInteger
            5     :mBOWeb.SetFieldValueAsInteger('X_FieldType',3 ); //   5dtBoolean ->dtBoolean
            6,7   :mBOWeb.SetFieldValueAsInteger('X_FieldType',1 ); //6dtFloat,7dtCurrency -> dtFloat
            9     :mBOWeb.SetFieldValueAsInteger('X_FieldType',5 ); //9dtDate
            10    :mBOWeb.SetFieldValueAsInteger('X_FieldType',6 ); // 10dtTime,
            11    :mBOWeb.SetFieldValueAsInteger('X_FieldType',7 ); //11dtDateTime,
            15,18,19,20,21    :mBOWeb.SetFieldValueAsInteger('X_FieldType',11 ); //15dtBlob,dtFmtMemo,19dtTypedBinary,20dtCursor,21dtGuid
            16    :mBOWeb.SetFieldValueAsInteger('X_FieldType',4 ); //dtMemo -> Note
            17    :mBOWeb.SetFieldValueAsInteger('X_FieldType',12 ); //17dtGraphic,
            22    :mBOWeb.SetFieldValueAsInteger('X_FieldType',8 ); //22dtList
           end;
           OutputDebugString(mKind);
           OutputDebugString(inttostr(NxAt('fkObjectLink=A',mKind)));
           mRefCLSID := GetValue(mDesc.PArams[i],'CLSID');
          if ((mRefCLSID <> '00000000000000000000000000') and (mRefCLSID <> '')) then
          begin
            mBO2 := aOS.CreateObject(mRefCLSID);
            mRefClassName := mBO2.ClassName;
            mBO2.FRee;
            if NxAt('fkObjectLink=A',mKind) > 1 then
            begin
              mBOWeb.SetFieldValueAsInteger('X_FieldType',9 );
              mBOWeb.SetFieldValueAsString('X_FieldReference',mRefClassName);

              mBOWeb.SetFieldValueAsString('X_FieldSQLJoin',
                  ' join '+ NxGetTableNameForPersistCLSID(NxGetCLSIDForBOCLSID(mRefCLSID))+
                  ' as {reference} on {linked} = {reference}.ID');

              if NxAt('fkOwned=A',mKind) > 1 then
                mBOWeb.SetFieldValueAsInteger('X_FieldType',14 );
            end;
            if NxAt('fkObjectCollection=A',mKind) > 1 then
            begin
              mBOWeb.SetFieldValueAsInteger('X_FieldType',13 );
              mBOWeb.SetFieldValueAsString('X_FieldCOLLECTION',mRefClassName);
            end;
            if (not WebObjectExist(aOS, mRefCLSID) and (aNode >0)) then
              GenerateObjectForCLSID( aOS, mRefCLSID,aNode);
          end;



          if NxAt('fkPersistent=N',mKind)> 1 then
          begin
             mBOWeb.SetFieldValueAsInteger('X_FieldFormDisplay',2 );
             mBOWeb.SetFieldValueAsBoolean('X_FieldForList',false) ;
          end
          else
          begin
            mBOWeb.SetFieldValueAsString('X_FieldSQLValue','{alias}.'+GetValue(mDesc.PArams[i],'Name') );
            mBOWeb.SetFieldValueAsString('X_FieldSQLTable', NxGetTableNameForPersistCLSID(NxGetCLSIDForBOCLSID(mRefCLSID)) );
          end ;



          mBOWeb.Save;


        end;
      except
        ShowMessage( 'Třída '+mClassName + ' pro CLSID = '+mCLSID + ' nebyla založena z důvodu chyby '#13#10+ ExceptionMessage);
      end;
    finally
      if (mBO <> nil) then mBO.FRee;
      if (mDesc <> nil) then mDesc.FRee;
      mList.Free;
      mUserList.FRee;
    end;
end;

function GetValue (aParam :TNxParameter;aParamName : string) : string;
begin
  try
    if aPAram.AsList.ParamExist(aParamName) then
    begin
      result := aParam.AsList.ParamByName(aPAramName).AsString;
    end
    else
      result := aParamName +' not exist';
  except
    result := aParamName+ ' have mistake';
  end;
end;

procedure XMLTest (Sender : Tobject);
var mXML, mErrorXML :TNxscriptingXMLWrapper;
    mServiceURL : string;
    mContext : TNxContext;
    mErrorList : TStringList;
    mBytes : TBytes;
begin
  mContext :=  TComponent(Sender).Site.SiteContext;
//  showmessage (EncodeBase64('anetka') + chr(13)+chr(10)+DecodeBase64('anetka')+ chr(13)+chr(10)+
//            DecodeBase64(encodeBase64('anetka')));
  if InputQuery('Cvičení XML Description pro objekt a akci','Objekt/Akce',mServiceURL) then
  try
    mXML := GetXMLRoot();
    mErrorXML := GetXMLRoot();
    mErrorXML.AddElement('errors');
    XMLHeaderDescription (mContext.GetObjectSpace,mXML,mErrorXML,'',NxToken(mServiceURL,'/'), NxToken(mServiceURL,'/'));
    mXML.saveToBytes(mBytes,'utf-8');

    NxShowEditorSite(mContext, TEncoding.UTF8.GetString(mBytes)  , true);
  finally
    if (mXML <> nil) then
    mXML.Free;
    mXML := nil;
    if mErrorXML.GetElementsCountInArray('errors.error') > 0 then
    begin
      mErrorXML.saveToBytes(mBytes,'utf-8');
      NxShowEditorSite(mContext,  TEncoding.UTF8.GetString(mBytes), true);
    end;
    mErrorXML.Free;

  end;
end;

procedure MASSCopy (Sender:TObject);
var
    mBO, mBO2 : TNxCustomBusinessObject;
    i : integer;
    mObjectName : string;
    mList : TStringList;
    mOS : TNxCustomObjectSpace;
    mGrid : TDBGrid;
begin
  mObjectName := '';
  if not InputQuery('Hromadná kopie', 'Nový objekt',mObjectName,TComponent(Sender).site ) then exit;
  mList := TStringList.Create();
  mOS :=  TComponent(Sender).site.BaseObjectSpace;
  mBO := mOS.CreateObject(Class_WebServiceDescriptionBusinessObject);
  mGrid := TDBGrid( TComponent(Sender).Site.FindChildControl('pnList.grdList'));
  try
    If not (mGrid <> nil) then exit;
    mGrid.FillListFromSelectedRows_1(mList);
    for i:=0 to mList.Count-1 do
    begin
      mBO.Load(mList[i],nil);
      mBO2 := mBO.Clone;
      mBO2.SetFieldValueAsString('X_FieldClass',mObjectName );
      mBO2.Save;
      mBO2.Free;
    end;

  finally
    ShowMessage('Kopie dokončena');
    mList.Free;
    mBO.Free;
  end;
end;




begin
end.