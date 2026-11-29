procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mFakeFirmBO:TNxCustomBusinessObject;
 aErr:string;
begin
  if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
     if NxIsBlank(self.GetFieldValueAsString('Firm_ID.VATIdentNumber')) and not(NxIsBlank(self.GetFieldValueAsString('Firm_ID.OrgIdentNumber'))) then begin
       try
         mFakeFirmBO:=self.ObjectSpace.CreateObject(Class_Firm);
         mFakeFirmBO.New;
         mFakeFirmBO.prefill;
         mFakeFirmBO.SetFieldValueAsString('OrgIdentNumber',self.GetFieldValueAsString('Firm_ID.OrgIdentNumber'));
         TNxFirm(mFakeFirmBO).GetARESCZData(aErr);
           if not(self.GetFieldValueAsString('Firm_ID.VATIdentNumber')=mFakeFirmBO.GetFieldValueAsString('VATIdentNumber')) then begin
             self.AddValidateError(self.GetFieldCode('Firm_ID'),'tady si dejte chybu');
             AResult:=false;
           end;
       finally
         if Assigned(mFakeFirmBO) then mFakeFirmBO.free;
       end;
    end;
  end;
end;


begin
end.