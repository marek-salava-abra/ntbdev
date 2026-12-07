uses '.fce';

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mFileName:string;
 mPrintList:TStringList;
begin
 try
  if (self.GetFieldValueAsString('PMState_ID')='SDDEF00000') and not(self.GetFieldValueAsString('Firm_ID')='U960000101') and not(self.GetFieldValueAsBoolean('U_EmailSent')) then begin
    mFileName:=NxSearchReplace(self.DisplayName,'/','-',[srall])+'.pdf';
    mPrintList:=TStringList.create;
    mPrintList.add(self.OID);
    CFxReportManager.PrintByIDs(NxCreateContext_1(self), mPrintList,
                                GetDynSource(self.ObjectSpace,'3030000101'), '3030000101',
                                rtoFile, pekPDF, NxGetTempDir, mFileName);
    self.SetFieldValueAsBoolean('U_EmailSent',True);
    try
      SendInternalMail(Self.ObjectSpace, 'lubtrans@lubtrans.cz;uctarna@lubtrans.cz;veronika.hanzlikova@lubtrans.cz','sklad@lubtrans.cz',
                               'Přijemka '+self.DisplayName+' přijato','Bylo přijato.',
                               '',NxGetTempDir+'\'+ mFileName,self.GetFieldValueAsString('Firm_ID'),'1000000101','', '');
      except
       self.SetFieldValueAsBoolean('U_EmailSent',False);
      end;

  end;
  except
   CFxLog.SaveLog(NxCreateContext_1(self),'LS',self.DisplayName,ExceptionMessage,2,Now);
  end;
end;

begin
end.