uses 'eu.tomek.importfirms.fce', 'eu.tomek.importfirms.progress';

Procedure ImportFile(aFileName:String;AOS:TNxCustomObjectSpace; mSite:TSiteForm; aDirectory:String);
var
 mXMLHead :TNxScriptingXMLWrapper;
 i,j,k :integer;
 mbo: TNxCustomBusinessObject;
 mCreateFirm:Boolean;
 mFirm_ID:String;
begin
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(aFilename);
  j:=mXMLHead.getElementsCountInArray('table');
  try
   ProgressInit(mSite, 'Import firem...', j);
   for i:=0 to j-1 do begin
      mCreateFirm:=False;
      mFirm_ID:='';
      for k:=0 to mXMLHead.getElementsCountInArray('table['+inttostr(i)+'].column')-1 do begin
        if mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='n_family' then begin
         if (nxisblank(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'))) then mCreateFirm:=True;
        end;
        if mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='org_name' then begin
          if not(nxisblank(mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'))) then begin

            mFirm_ID:=GetFirm_ID(AOS,mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
            if not(NxIsEmptyOID(mFirm_ID)) then mCreateFirm:=false;
          end;
        end;
      end;
      if mCreateFirm then begin
        mbo:=aos.CreateObject(Class_Firm);
        mbo.new;
        mbo.prefill;
          for k:=0 to mXMLHead.getElementsCountInArray('table['+inttostr(i)+'].column')-1 do begin
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='org_name') then
               mBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='id') then
               mBO.SetFieldValueAsString('X_ID',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='adr_one_street') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.Street',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='adr_one_locality') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.City',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='adr_one_postalcode') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.PostCode',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='tel_fax') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.FaxNumber',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='tel_prefer') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.PhoneNumber1',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='tel_cell') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.PhoneNumber2',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='url') then
               mBO.SetFieldValueAsString('WWWAddress',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
             if (mXMLHead.getAttributeValue('table['+IntToStr(i)+'].column['+IntToStr(k)+']','name')='email') then
               mBO.SetFieldValueAsString('ResidenceAddress_id.email',mXMLHead.getElementAsString('table['+IntToStr(i)+'].column['+IntToStr(k)+']'));
          end;
        mbo.save;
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