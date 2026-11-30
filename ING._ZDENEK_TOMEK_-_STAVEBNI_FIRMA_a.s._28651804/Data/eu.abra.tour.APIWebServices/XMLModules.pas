uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.XMLLogon';

procedure XMLModules (aOS: TNxCustomObjectSpace; aXML, aErrorXML :TNxScriptingXMLWrapper;
    );
var mData : TMemoryDataset;
    i : integer;
    mHAveAcces : boolean;
    mSQL : string;
 var mList, mSpecList : TStringList;
 var j,k : integer;
// const  cAction = '<action><name>%s</name><active>%s</active><caption>%s</caption></action>';
 function FunctionAllowed(aDAta: TMemoryDataSet; index: integer): boolean;
 var mModule, mUser : string;
     mDiff : integer;
 begin
   mModule := NxRight( NxLeft(aData.FieldByName('ModuleFunctions').AsString, index +1),1);
   mUser := NxRight( NxLeft( aData.FieldByName('UserNotFunctions').AsString, index +1),1);
   mDiff := StrToIntDef(mModule,0) - StrToIntDef(mUser,0);
   result := (mDiff = 1);
 end;
begin
   if CFxNxRuntime.NxGetDatabaseCode  = 'MSSQL' then
     mSQL := format(cSQLModuleListForUser_MS,[Class_WebServiceModuleBusinessObject,
                                   NxGetActualUserID(aOS),
                                   NxGetActualUserID(aOS),
                                   QuotedStr('%'),QuotedStr('%')])
   else
     mSQL := format(cSQLModuleListForUser,[Class_WebServiceModuleBusinessObject,
                                   NxGetActualUserID(aOS),
                                   NxGetActualUserID(aOS),
                                   QuotedStr('%'),QuotedStr('%')]);


  mData := TMemoryDataset.Create(nil);
  try
    aOS.SQLSelect2(mSQL,mData);
    if mData.RecordCount > 0 then
    begin
      mData.First;
      i := 0;
      while not mData.Eof do
      try
        mSpecList := TStringList.Create();
        try
          aXML.AddElement('data.module');
          aXML.SetElementAsString('data.module['+inttostr(I)+'].name',mData.FieldByName('ModuleCode').AsString);
          aXML.SetElementAsString('data.module['+inttostr(I)+'].caption',mData.FieldByName('ModuleName').AsString);
          aXML.SetElementAsString('data.module['+inttostr(I)+'].description',mData.FieldByName('ModuleDescription').AsString);
          mSpecList.Text := mData.FieldByName('ModuleSpec').AsString;
          mSpecList.Sort;
          aXML.AddElement('data.module['+inttostr(I)+'].actions');
          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',0,'form',
                                          FunctionAllowed(mData,0) ,'Schválit',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',1,'massform',
                                           FunctionAllowed(mData,1),'Schválit hromadně',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',2,'delete',
                                           FunctionAllowed(mData,2),'Smazat',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',3,'massdelete',
                                           FunctionAllowed(mData,3),'Smazat hromadně',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',4,'add',
                                           FunctionAllowed(mData,4),'Nový',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',5,'print',
                                           FunctionAllowed(mData,5),'Tisk',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',6,'view',
                                           FunctionAllowed(mData,6) ,'Náhled',
                                          '','',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',7,'addattachment',
                                           FunctionAllowed(mData,7),'Přidat přílohu',
                                          mData.FieldByName('Fc_Names').AsString,'TNxAddAttachment',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',8,'addactivity',
                                           FunctionAllowed(mData,8),'Přidat komentář',
                                          mData.FieldByName('Fc_Names').AsString,'TNxAddActivity',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',9,'copy',
                                           FunctionAllowed(mData,9),'Kopie',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',10,'filteredit',
                                           FunctionAllowed(mData,10),'Upravit Filtr',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',11,'filterglobaledit',
                                           FunctionAllowed(mData,11),'Upravit globální Filtr',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',12,'massprint',
                                           FunctionAllowed(mData,12),'Tisk reportu',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          ModuleFunction(aXML,'data.module['+inttostr(I)+'].actions',13,'export',
                                           FunctionAllowed(mData,13),'Export',
                                          mData.FieldByName('Fc_Names').AsString,'',
                                          mSpecList);

          mList := TstringList.Create();
          try
            aXML.AddElement('data.module['+inttostr(I)+'].collections');
            aOS.SQLSelect(Format(cSQLModuleCollectionList,[Class_WebServiceDescriptionBusinessObject,mData.FieldByName('ModuleCode').AsString]),mList);
            if mList.Count > 0 then
            for j := 0 to mList.Count - 1 do
            begin
              aXML.AddElement('data.module['+inttostr(I)+'].collections.collection');
              aXML.SetElementAsString('data.module['+inttostr(I)+'].collections.collection['+inttostr(j)+']',mList[j]);
            end;
          finally
            mList.Free;
          end;

          mList := TstringList.Create();
          try
            aXML.AddElement('data.module['+inttostr(I)+'].styles');
            k:=0;
            if mSpecList.Count > 0 then
            for j := 0 to mSpecList.Count - 1 do
            if NxLeft(mSpeclist[j],5) = 'style' then
            begin
              NxTrapStrToStrings(mSpecList[j],';', mList);
              aXML.AddElement('data.module['+inttostr(I)+'].styles.style');
              if mlist.Values('style') <> '' then
                aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].name',mList.Values('style'));
              if mList.Values('condition') <> '' then
              begin
                if mlist.IndexOfName('conditionnot') > -1 then
                begin
                  aXML.AddElement('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter');
                  aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter.name',mlist.Values('conditionnot'));
                  aXML.SetElementAsBoolean('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter.value',true);
                  aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter.operator','!=');
                end
                else
                  if mlist.IndexOfName('condition') > -1 then
                  begin
                    aXML.AddElement('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter');
                    aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter.name',mlist.Values('condition'));
                    aXML.SetElementAsBoolean('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter.value',true);
                    aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].filters.filter-and.filter.operator','=');
                  end;
              end;
              if mList.Values('color') <> '' then
                aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].color',mList.Values('color'));

              if mList.Values('background-color') <> '' then
                aXML.SetElementAsString('data.module['+inttostr(I)+'].styles.style['+inttostr(k)+'].background-color',mList.Values('background-color'));
              k := k+1;
            end;
          finally
            mList.Free;
          end;



           i := i + 1;
        except
           ErrorPost(aErrorXML,10,'Module error' + ExceptionMessage,'eu.abra.tour.UserWebServices.XMLModules.XMLModules');
        end;
      finally
        mSpecList.Free;
        mData.Next;
      end;
    end;
   finally
     mData.Free;
   end;
end;
procedure ModuleFunction (aXML : TNxScriptingXMLWrapper;aPath: string; aOrder:Integer; aName : string; aActive :boolean; aCaption, aNames, aObject: string; aSpec : TStringList );
var mCaption, mXMLPartPath: string;
    mSpeci : TStringList;
    i : integer;
begin
  try
    mSpeci := TStringList.Create();

    aXML.AddElement(aPath+'.action');
    mXMLPartPath := aPath+'.action['+IntToStr(aOrder)+'].';
    mCaption :=  GetFunctionName(aNames,aCaption,aOrder);
    aXML.SetElementAsString(mXMLPartPath+'name',aName);
    aXML.SetElementAsBoolean(mXMLPartPath+'active',aActive);

    for i := 0 to aSpec.Count - 1 do
    if  NxLeft(aSpec[i],Length('action='+aName))= ('action='+aName)  then
    begin
      NxTrapStrToStrings(aSpec[i],';', mSpeci);
      if mSpeci.IndexOfName('description') > -1 then
        mCaption := mSpeci.Values('description');
      if mSpeci.IndexOfName('conditionnot') > -1 then
      begin
        aXML.AddElement(mXMLPartPath + 'filters.filter-and.filter');
        aXML.SetElementAsString(mXMLPartPath + 'filters.filter-and.filter.name',mSpeci.Values('conditionnot'));
        aXML.SetElementAsBoolean(mXMLPartPath + 'filters.filter-and.filter.value',true);
        aXML.SetElementAsString(mXMLPartPath + 'filters.filter-and.filter.operator','!=');
      end
      else
        if mSpeci.IndexOfName('condition') > -1 then
        begin
          aXML.AddElement(mXMLPartPath + 'filters.filter-and.filter');
          aXML.SetElementAsString(mXMLPartPath + 'filters.filter-and.filter.name',mSpeci.Values('condition'));
          aXML.SetElementAsBoolean(mXMLPartPath + 'filters.filter-and.filter.value',true);
          aXML.SetElementAsString(mXMLPartPath + 'filters.filter-and.filter.operator','=');
        end;
      if mSpeci.IndexOfName('warning') > -1 then
        aXML.SetElementAsString(mXMLPartPath + 'warningmessage',mSpeci.Values('warning'));

    end;


    aXML.SetElementAsString(mXMLPartPath+'caption',mCaption);

    if aObject <> '' then
      aXML.SetElementAsString(mXMLPartPath+'object',aObject);
  finally
    mSpeci.Free;
  end;
end;

function GetFunctionName(aNames, aDefault : string; aPoradi : integer): string;
var mList : TStringList;
begin
  mList := TStringList.Create();
  try
    result := '';
    mList.Text := aNames;
//    mList.Add(aNames);
    if(( mList.Count - 1 >= aPoradi) and (mList.Count >1)) then
      result := mList[aPoradi];
    if result = '' then result := aDefault;
  finally
    mList.Free;
  end;
end;


begin
end.
