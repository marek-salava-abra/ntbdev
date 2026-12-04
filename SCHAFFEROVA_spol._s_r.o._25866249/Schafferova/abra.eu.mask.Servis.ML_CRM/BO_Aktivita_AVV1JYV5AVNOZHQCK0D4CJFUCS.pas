  uses 'abra.eu.mask.Servis.ML_CRM.const',
       'abra.eu.mask.Servis.ML_CRM.funkce';

       {
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
    mheaderBO,mDocQueue:TNxCustomBusinessObject;
    mR:tstringlist;
    mID:String;
    zapis,mresult:boolean;
      mRows:TNxCustomBusinessMonikerCollection;
      mTechnik:string;
      moriginaltechnik:string;
      i:integer;
begin
      zapis:=false;
      if not NxIsBlank(self.GetFieldValueAsString('X_parent_id')) then begin
      mr:=TStringList.create;
      self.ObjectSpace.SQLSelect('select id from ServiceAssemblyForms2 where id=' + quotedstr(self.GetFieldValueAsString('X_Parent_ID')),mr);
        if mr.Count>0 then begin


          try
              mheaderBO:=self.ObjectSpace.CreateObject('T3S00IN35IV4D0M3AQ0Y10CDFC');
              mheaderBO.load(self.GetFieldValueAsString('X_parent_id'),nil);
              if self.GetFieldValueAsString('SolverRole_ID')<>mheaderBO.GetFieldValueAsString('WorkerRole_ID') then begin
                 zapis:=true;
                 mheaderBO.setFieldValueAsString('WorkerRole_ID',self.GetFieldValueAsString('SolverRole_ID')) ;
              end;
              if self.GetFieldValueAsDateTime('RealEnd$Date')<> mheaderBO.GetFieldValueAsDateTime('parent_id.EndDate$DATE') then begin
                 zapis:=true;
                 mheaderBO.SetFieldValueAsDateTime('parent_id.EndDate$DATE',self.GetFieldValueAsDateTime('Realend$Date')) ;
              end;
              if self.GetFieldValueAsDateTime('RealStart$Date')<> mheaderBO.GetFieldValueAsDateTime('parent_id.StartDate$DATE') then begin
                 zapis:=true;
                 mheaderBO.SetFieldValueAsDateTime('parent_id.StartDate$DATE',self.GetFieldValueAsDateTime('RealSTart$Date')) ;
              end;

              if zapis then begin
                 mheaderBO.Save;
              end;
          finally
             mheaderBO.free;
          end;
          end;
      mr.free;
      end;
 end;


begin
end.

