uses 'eu.tomek.importpersons.fce', 'eu.tomek.importpersons.progress';

Procedure ImportFile(aFileName:String;AOS:TNxCustomObjectSpace; mSite:TSiteForm; aDirectory:String);
var
 mXMLHead :TNxScriptingXMLWrapper;
 i,j,k :integer;
 mbo, mBOFirmPerson: TNxCustomBusinessObject;
 mCreatePerson:Boolean;
 mFirm_ID:String;
begin
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(aFilename);
  j:=mXMLHead.getElementsCountInArray('table');
  try
   ProgressInit(mSite, 'Import osob...', j);
   for i:=0 to j-1 do begin
      mCreatePerson:=False;
      mFirm_ID:='';
      for k:=0 to mXMLHead.getElementsCountInArray('table['+inttostr(i)+'].column')-1 do begin
        if mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='n_family' then begin
         if not(nxisblank(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'))) then mCreatePerson:=True;
        end;
        if mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='org_name' then begin
          if not(nxisblank(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'))) then begin
            mFirm_ID:=GetFirm_ID(AOS,mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
          end;
        end;
      end;
      if mCreatePerson then begin
        mbo:=aos.CreateObject(Class_Person);
        mbo.new;
        mbo.prefill;
          for k:=0 to mXMLHead.getElementsCountInArray('table['+inttostr(i)+'].column')-1 do begin
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='org_name') then
               mBO.SetFieldValueAsString('X_tinyfirm',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='id') then
               mBO.SetFieldValueAsString('X_ID',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='n_family') then
               mBO.SetFieldValueAsString('LastName',AnsiLeftStr(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'),30));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='n_given') then
               mBO.SetFieldValueAsString('FirstName',AnsiLeftStr(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'),20));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='n_prefix') then
               mBO.SetFieldValueAsString('title',AnsiLeftStr(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'),20));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='n_suffix') then
               mBO.SetFieldValueAsString('Suffix',AnsiLeftStr(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'),20));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='adr_one_street') then
               mBO.SetFieldValueAsString('Address_id.Street',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='adr_one_locality') then
               mBO.SetFieldValueAsString('Address_id.City',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='adr_one_postalcode') then
               mBO.SetFieldValueAsString('Address_id.PostCode',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='tel_fax') then
               mBO.SetFieldValueAsString('Address_id.FaxNumber',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='tel_prefer') then
               mBO.SetFieldValueAsString('Address_id.PhoneNumber1',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='tel_cell') then
               mBO.SetFieldValueAsString('Address_id.PhoneNumber2',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='email') then
               mBO.SetFieldValueAsString('Address_id.email',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
          end;
        mbo.save;
        if not(NxIsEmptyOID(mFirm_ID)) then begin
          mBOFirmPerson:=AOS.CreateObject(Class_FirmPerson);
          mBOFirmPerson.New;
          mBOFirmPerson.SetFieldValueAsString('Parent_ID',mFirm_ID);
          mBOFirmPerson.SetFieldValueAsString('Person_ID',mbo.OID);
          mbofirmperson.SetFieldValueAsString('Address_ID.Email',mbo.GetFieldValueAsString('Address_ID.Email'));
          mbofirmperson.SetFieldValueAsString('Address_ID.PhoneNumber1',mbo.GetFieldValueAsString('Address_ID.PhoneNumber1'));
          mbofirmperson.SetFieldValueAsString('Address_ID.PhoneNumber2',mbo.GetFieldValueAsString('Address_ID.PhoneNumber2'));
          mbofirmperson.SetFieldValueAsString('Address_ID.FaxNumber',mbo.GetFieldValueAsString('Address_ID.FaxNumber'));
          mBOFirmPerson.save;
          mBOFirmPerson.free;
        end;
        mbo.free;

      end;
    ProgressSetPos(i+1);
     end;
    ProgressDispose();
  finally

  end;
end;

begin
end.