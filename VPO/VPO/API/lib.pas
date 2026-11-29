uses 'eu.vpo.constants.const';

procedure POST_Demand(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mHeaders: TStringList;
  mInputJSON, mOutputJSON:TJSONSuperObject;
  i: Integer;
  mBO:TNxCustomBusinessObject;
  mStream:TMemoryStream;
  mBase64Data, mFileName, mMessage:string;
begin
  mHeaders := TStringList.Create;
  mInputJSON:=TJSONSuperObject.Create;
  mOutputJSON:=TJSONSuperObject.Create;
  mInputJSON:=TJSONSuperObject.ParseString(ARequest.Body,True);
  mInputJSON.SaveToFile('c:\json\'+FormatDateTime('yyyymmddhhnnss',Now)+'.json');
  mMessage:='';
    try
      mBO:=AContext.GetObjectSpace.CreateObject(Class_BO_Demands);
      mBO.New;
      mbo.Prefill;
      mbo.SetFieldValueAsString('U_FirstName',mInputJSON.S['FirstName']);
      mbo.SetFieldValueAsString('U_LastName',mInputJSON.S['LastName']);
      mbo.SetFieldValueAsString('U_Street',mInputJSON.S['HomeStreet']);
      mbo.SetFieldValueAsString('U_City',mInputJSON.S['HomeCity']);
      mbo.SetFieldValueAsString('U_PostCode',mInputJSON.S['HomePostCode']);
      mbo.SetFieldValueAsString('U_email',mInputJSON.S['Email']);
      mBO.SetFieldValueAsInteger('U_FormType', StrToInt(mInputJSON.S['FormName']));
      mBO.SetFieldValueAsString('U_OrgIdentNumber', mInputJSON.S['ICO']);
      mBO.SetFieldValueAsString('U_CompanyName', mInputJSON.S['Company']);
      mBO.SetFieldValueAsString('U_JobTitle', mInputJSON.S['JobTitle']);
      if not(NxIsBlank(mInputJSON.S['Parcela'])) then mbo.SetFieldValueAsString('U_StreetBuildingSite',mInputJSON.S['Parcela'])
       else
      mBO.SetFieldValueAsString('U_StreetBuildingSite', mInputJSON.S['Street']);
      if not(NxIsBlank(mInputJSON.S['Katastr'])) then mbo.SetFieldValueAsString('U_CityBuildingSite',mInputJSON.S['Katastr'])
       else
      mBO.SetFieldValueAsString('U_CityBuildingSite',mInputJSON.S['City']);
      if not(NxIsBlank(mInputJSON.S['ParcelaPostCode'])) then mbo.SetFieldValueAsString('U_PostCodeBuildingSite',mInputJSON.S['ParcelaPostCode'])
       else
      mBO.SetFieldValueAsString('U_PostCodeBuildingSite',mInputJSON.S['PostCode']);
      mBO.SetFieldValueAsString('U_Contractor', mInputJSON.S['SmlouvaCislo']);
      if mInputJSON.N['CreationDate'].DataType<> jtNull then
       mBO.SetFieldValueAsDateTime('U_CreationDate', mInputJSON.DT8601['CreationDate']) else
       mBO.SetFieldValueAsDateTime('U_CreationDate',Now);
      mBO.SetFieldValueAsString('U_Phone',mInputJSON.S['Phone']);
      mbo.SetFieldValueAsString('X_Note',mInputJSON.S['Note']);
      mBO.SetFieldValueAsDateTime('X_Date_change',now);
      mBO.SetFieldValueAsBoolean('U_WindowProducts',mInputJSON.B['Okna']);
      mBO.SetFieldValueAsBoolean('U_DoorProducts',mInputJSON.B['Dvere']);
      mBO.SetFieldValueAsBoolean('U_GarageDoorProducts',mInputJSON.B['Vrata']);
      mBO.SetFieldValueAsBoolean('U_ExternalShadingProducts',mInputJSON.B['Stineni']);
      mBO.SetFieldValueAsBoolean('U_OtherProducts',mInputJSON.B['Ostatni']);
      mBO.SetFieldValueAsString('U_Construction_Type',mInputJSON.S['Stavba']);
      mBO.SetFieldValueAsString('U_OrderNumber',mInputJSON.S['SmlouvaCislo']);
      mbo.SetFieldValueAsString('Name', AnsiLeftStr(mInputJSON.S['FirstName']+' '+mInputJSON.S['LastName'],100));
      if mInputJSON.S['Zdroj']='Od někoho známého' then mBO.SetFieldValueAsInteger('U_Referral',1);
      if mInputJSON.S['Zdroj']='Ze sociálních sítí' then mBO.SetFieldValueAsInteger('U_Referral',2);
      if mInputJSON.S['Zdroj']='Z reklamy na internetu' then mBO.SetFieldValueAsInteger('U_Referral',3);
      if mInputJSON.S['Zdroj']='Z rádia' then mBO.SetFieldValueAsInteger('U_Referral',4);
      if mInputJSON.S['Zdroj']='Odjinud' then mBO.SetFieldValueAsInteger('U_Referral',5);
      mbo.SetFieldValueAsString('U_Referral_Other',mInputJSON.S['Detail']);
      mbo.save;
      mOutputJSON.S['Code']:=mbo.GetFieldValueAsString('Code');
      mOutputJSON.S['Name']:=mbo.GetFieldValueAsString('Name');
      mOutputJSON.S['ID']:=mBO.oid;
      mOutputJSON.S['Status']:='OK';
      mOutputJSON.S['Reason']:='';
      if mInputJSON.N['Attachments'].DataType<> jtnull then begin
        if mInputJSON.A['Attachments'].Length>0 then begin
          for i:=0 to mInputJSON.A['Attachments'].Length-1 do begin
             if mInputJSON.A['Attachments'].O[i].N['FileName'].DataType <> jtString then continue;
             mFileName := mInputJSON.A['Attachments'].O[i].S['FileName'];
             if Trim(mFileName) = '' then continue;
             mBase64Data := mInputJSON.A['Attachments'].O[i].S['Base64'];
             if Trim(mBase64Data) = '' then continue;
             mFileName:=cRootPath01+'vpo\B_abra\WWW\'+mbo.GetFieldValueAsString('Code')+'\'+mInputJSON.A['Attachments'].O[i].S['FileName'];
             SaveBase64ToFile(mBase64Data,mFileName);
          end;
        end;
      end;
      mbo.free;
    except
      mOutputJSON.S['Code']:='';
      mOutputJSON.S['Name']:='';
      mOutputJSON.S['ID']:='';
      mOutputJSON.S['Status']:='Error';
      mOutputJSON.S['Reason']:=ExceptionMessage;
    end;
  try
        AResponse.Body:=mOutputJSON.AsString;
        AResponse.SetHeader('Content-Type','application/json');
        AResponse.Status := 200;
  finally
    mHeaders.Free;
  end;
end;

procedure SaveBase64ToFile(const aBase64Data, aFileName: string);
var
  mBytes: TBytes;
  mMS: TMemoryStream;
begin
  // 1) Base64 → TBytes
  mBytes := DecodeBase64(aBase64Data);

  // 2) Naplnění streamu jediným příkazem
  mMS := TMemoryStream.Create;
  try
    mMS.SetBytes(mBytes);      // ← MAGIE, kterou jsme hledali!

    // 3) Uložení na disk
    mMS.SaveToFile(aFileName);
  finally
    mMS.Free;
  end;
end;



begin
end.