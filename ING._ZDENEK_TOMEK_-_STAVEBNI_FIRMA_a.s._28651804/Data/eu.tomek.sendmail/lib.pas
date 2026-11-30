uses 'eu.tomek.commons.mail';


procedure CheckBusOrders (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mlist:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=tstringlist.Create;
  OS.SQLSelect(format('SELECT ID FROM BusOrders A '+
                      'WHERE X_RealDate_07=%s and X_Pripominat=''A'' ',[IntToStr(Trunc(Date+90)), IntToStr(Trunc(Date+91))]),mlist);
  if mlist.count>0 then begin
     for i:=0 to mlist.count-1 do begin
         mBO:=os.CreateObject(Class_BusOrder);
         mbo.Load(mlist.Strings[i],nil);
         if mbo.GetFieldValueAsBoolean('X_sm_DZS_DSP') then
          SendInternalMail(OS,'jtomek@zdenektomek.cz','projekce@zdenektomek.cz','',
                        'Propadne povolení '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name'),'V rámci zakázky '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name')+' propadne povolení DSP.'+'<br>'+'<br>'+'' ,'',
                        mbo.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Division_ID'),mbo.OID,1);
         if mbo.GetFieldValueAsBoolean('X_sm_VDS') then
          SendInternalMail(OS,'jtomek@zdenektomek.cz','projekce@zdenektomek.cz','',
                        'Propadne povolení '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name'),'V rámci zakázky '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name')+' propadne povolení DVZ.'+'<br>'+'<br>'+'' ,'',
                        mbo.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Division_ID'),mbo.OID,1);
         if mbo.GetFieldValueAsBoolean('X_sm_RDS') then
          SendInternalMail(OS,'jtomek@zdenektomek.cz','projekce@zdenektomek.cz','',
                        'Propadne povolení '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name'),'V rámci zakázky '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name')+' propadne povolení DPS.'+'<br>'+'<br>'+'' ,'',
                        mbo.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Division_ID'),mbo.OID,1);
         if mbo.GetFieldValueAsBoolean('X_demolice') then
          SendInternalMail(OS,'jtomek@zdenektomek.cz','projekce@zdenektomek.cz','',
                        'Propadne povolení '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name'),'V rámci zakázky '+mbo.GetFieldValueAsString('Code')+ ' '+mbo.GetFieldValueAsString('Name')+' propadne povolení demolice.'+'<br>'+'<br>'+'' ,'',
                        mbo.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Division_ID'),mbo.OID,1);
         mbo.free
     end;
  end;
  mlist.free;



  Success := True;
  LogInfoStr := '';
end;

begin
end.