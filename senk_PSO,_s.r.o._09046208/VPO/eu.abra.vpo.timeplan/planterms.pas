


uses 'eu.abra.vpo.timeplan.fce', 'eu.vpo.constants.const';
function GetValidUser(Self: TNxWebServicesHelper;Login: String;Password: String):TStringDynArray;
const
  cSQL = 'select id, name, x_role  from SecurityUsers where id=''%s'' ';

  cRowFormatData = 'DATA|%s|%s|%s';
  cRowFormatError = 'ERR|%s';
var
  mR : TMemoryDataset;
  mID:string;
begin
  NxScriptingLog.EnterSection('Users', logNotice);
  mid:=NxVerifyUser(Self.ObjectSpace,login,Password);
  if NxIsEmptyOID(mid) then begin
      SetLength(Result, 1);
      Result[0] := 'ERR|není platné heslo';
    end;
  if not(NxIsEmptyOID(mid)) then begin
  try
    try
      SetLength(Result, 1);
      Result[0] := Format(cRowFormatError, ['Nenalezen žádný záznam']);
      mR := TMemoryDataset.Create(nil);
      try
        Self.ObjectSpace.SQLSelect2(format(cSQL,[mid]), mR);
        if not mR.EOF then begin
          SetLength(Result, 0);
          mR.First;
          while not mR.EOF do begin
            SetLength(Result, Length(Result) + 1);
            Result[Length(Result)-1] := format(cRowFormatData , [mR.FieldByName('ID').AsString,
                                                                 mr.fieldbyname('name').AsString,
                                                                 mr.FieldByName('x_role').AsString]);
            mR.Next;
          end;
        end;
      finally
        mR.Free;
      end;
    except
      SetLength(Result, 1);
      Result[0] := 'ERR|' + ExceptionMessage;
    end;
  finally
    NxScriptingLog.LeaveSection('Users', logNotice);
  end;
  end;
end;


function GetUsers(Self: TNxWebServicesHelper;input: Integer):TStringDynArray;
const
  cSQL = 'select loginname, name, id from SecurityUsers where x_timeplan=''A''  order by name';

  cRowFormatData = 'DATA|%s|%s|%s';
  cRowFormatError = 'ERR|%s';
var
  mR : TMemoryDataset;
begin
  NxScriptingLog.EnterSection('Users', logNotice);
  try
    try
      SetLength(Result, 1);
      Result[0] := Format(cRowFormatError, ['Nenalezen žádný záznam']);
      mR := TMemoryDataset.Create(nil);
      try
        Self.ObjectSpace.SQLSelect2(format(cSQL,[input]), mR);
        if not mR.EOF then begin
          SetLength(Result, 0);
          mR.First;
          while not mR.EOF do begin
            SetLength(Result, Length(Result) + 1);
            Result[Length(Result)-1] := format(cRowFormatData , [mR.FieldByName('loginname').AsString,
                                                                 mR.FieldByName('Name').AsString,
                                                                 mR.FieldByName('ID').AsString]);
            mR.Next;
          end;
        end;
      finally
        mR.Free;
      end;
    except
      SetLength(Result, 1);
      Result[0] := 'ERR|' + ExceptionMessage;
    end;
  finally
    NxScriptingLog.LeaveSection('Users', logNotice);
  end;
end;

function Print(Self: TNxWebServicesHelper;Auth: String;CLSID: String;Report_ID: String;OID: String):String;
var
mExportFileName, mPrint_Path : string;
mIDs : TStrings;
T: TDateTime;
begin
Result := '';
try
NxScriptingLog.EnterSection('Print', logNotice);
T := Now;
try
mPrint_Path := NxGetTempDir + '\';
// mPrint_Path := 'c:\abra\tmp\';
//mExportFileName := MakeTempFileName;
try
mIDs := TStringList.Create;
try
CLSID:='O14VRUVAAKFOTAA5NAI1YWYM0K';
mIDs.Add(OID);
NxPrintByIDs(Self.Context, mIDs, CLSID, Report_ID, rtoPrint, pekARP, 'HP LaserJet 1320 - dispečer', '');
//Result := MakeOutputStreamFromFile(NxAddPathDelimiter(mPrint_Path) + mExportFileName, False);
finally
mIDs.Free;
end;
finally
if FileExists(mPrint_Path + mExportFileName) then
DeleteFile(mPrint_Path + mExportFileName);
end;
finally
NxScriptingLog.LeaveSection_1('Print (tmpFile=%s) (%d ms)', [mExportFileName, MilliSecondsBetween(now, T)], logNotice);
end;
except
NxScriptingLog.WriteEvent(logError, 'Print: ' + ExceptionMessage);
Result := 'Err|' + ExceptionMessage;
end;
end;



function InsertSubOrder(Self: TNxWebServicesHelper;Code: String):Integer;
var
mBusOrder, mParent_busOrder: TNxCustomBusinessObject;
shortcode, mBusorder_ID,mParent_BusOrder_ID: String;
mOS:TNxCustomObjectSpace;
FileExist:boolean;

begin

  mOS:=Self.ObjectSpace;
  shortcode:=NxLeft(code, Length(code)-1);
  mParent_BusOrder_id:=scrGetBusOrder_ID(mOS,'code',shortcode);
  mBusorder_ID:=scrGetBusOrder_ID(mOS,'code',Code);
  if mBusorder_ID='' then begin
     mBusOrder:=mOS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.New;
        mBusOrder.Prefill;
        mBusOrder.SetFieldValueAsString('Code',Code);
        if not (mParent_BusOrder_ID='') then begin
          mParent_BusOrder:=mOS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
          mParent_busOrder.Load(mParent_BusOrder_ID,nil);
          mBusOrder.SetFieldValueAsString('Firm_id',mParent_busOrder.GetFieldValueAsString('Firm_ID'));
          mBusOrder.SetFieldValueAsString('Name',mParent_busOrder.GetFieldValueAsString('Name'));
          mBusOrder.SetFieldValueAsString('Division_id',mParent_busOrder.GetFieldValueAsString('Division_ID'));
          mBusOrder.SetFieldValueAsString('Parent_id',mParent_BusOrder_ID);
          mBusOrder.SetFieldValueAsDateTime('Plannedenddate$date',mParent_busOrder.GetFieldValueAsDateTime('Plannedenddate$date'));
          mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',2);
        end;
        mBusOrder.Save;
        mBusOrder.free;
        FileExist:=FileExists('\\Term01\fen68-v_auf\'+Code+'.AUF');
        if FileExist=false then begin
         NxCopyFile(cRootPath01+'vpo\A_zakazky\'+NxLeft(shortcode,2)+'\20'+NxRight(NxLeft(shortcode,4),2)+'\'+NxLeft(shortcode,7)+'\'+shortcode+'.AUF','\\Term01\fen68-v_auf\'+Code+'.AUF');

        end;
        if fileexist=true then Result:=2


  end;
  if Result<2 then Result:=1;



end;












function SetBusORder(Self: TNxWebServicesHelper;OID: String;Planned_Date: String; Vyrobeno: String; Odvezeno: String; Smena:string; Jednotky_std:string; Jednotky_atyp:string):Integer;
Var
 mBusOrder, mparentbusorder: TNxCustomBusinessObject;
 mString: String;
begin
// dispečer v prvnímm kole mění pouze datum výroby a směnu plannedenddate a smena, informace o kapacitach jsou z KAP souboru
// vyroba na dokonceni, nabidnout soubory ktere maji datum vyroby dnes a nizsi a nejsou vyrobené
//  první volný týden pondělí, neuzamčený, nepřekročena kapacita z Obchodu a z výroby současně
//
// expedovani, nabidnout zakazky ktere maji prizank Vyrobeno
 Try
  mBusOrder:=Self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
  mBusOrder.Load(OID,Nil);
      mBusOrder.SetFieldValueAsDateTime('plannedenddate$date', StrToDate(Planned_Date));
      mBusOrder.SetFieldValueAsFloat('X_kap_vyr_atyp',StrToFloat(Jednotky_atyp));
      mBusOrder.SetFieldValueAsFloat('X_kap_vyr_std',StrToFloat(Jednotky_std));
      if Vyrobeno='1' then begin
      mBusOrder.SetFieldValueAsDateTime('X_vyrobeno_dne',date);
      mBusOrder.SetFieldValueAsBoolean('X_vyrobeno', true);
      end;
      if Odvezeno='1' then begin
      mBusOrder.SetFieldValueAsDateTime('X_odvezeno_dne',date);
      mBusOrder.SetFieldValueAsBoolean('X_odvezeno', true);
      end;

      mbusorder.SetFieldValueAsInteger('X_smena', StrToInt(Smena));
      if strtoint(smena)>0 then begin
      mBusOrder.SetFieldValueAsBoolean('X_NotInPlan',true);
      mparentbusorder:=Self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mparentbusorder.Load(mbusorder.GetFieldValueAsString('Parent_id'),Nil);
      mstring:=scrGetBusOrder_ID(Self.ObjectSpace,'Parent_id',mparentbusorder.OID);
      if mString='A' then begin
      mparentbusorder.SetFieldValueAsBoolean('X_NotInPlan',true);
      mparentbusorder.save;
      mparentbusorder.free;
      end;



      end;
      mBusOrder.save;
 finally

 mBusOrder.Free;
 Result:=1;
 end;
end;

function GetBusOrdersByDate(Self: TNxWebServicesHelper;Date_From: String;Date_To: String; Druh:string):TStringDynArray;

const
  cSQL0 = 'select bo.id as id, bo.code as code, bo.name as name, bo.x_colour as x_colour, bo.x_kap_ob_std as x_kap_ob_std, bo.x_kap_ob_atyp as x_kap_ob_atyp, '+
  'bo.x_kap_vyr_std as x_kap_vyr_std, bo.x_kap_vyr_atyp as x_kap_vyr_atyp, bo.plannedenddate$date as plannedenddate$date, bo.x_profil as x_profil, bo.x_express as x_express, '+
  'bo.parent_id as parent_id, bo.x_datummontaze as x_datummontaze, bo.x_vyrobeno as x_vyrobeno, bo.x_vyrobenodne as x_vyrobenodne, bo.x_odvezeno as x_odvezeno, '+
  'bo.x_odvezenodne as x_odvezenodne, bo.x_vyrobeno_ok as x_vyrobeno_ok, bo.x_smena as x_smena, a.street as street, a.city as city, bo.x_notinplan as x_notinplan, bo.x_uvolneno as x_uvolneno from BusOrders bo join firms f on f.id=bo.firm_id'+
  ' join addresses a on a.id=f.residenceaddress_id'+
  ' where ((bo.x_kap_vyr_std+bo.x_kap_vyr_atyp+bo.x_kap_ob_std+bo.x_kap_ob_atyp)>0 or x_typ_zakazky>0) and bo.plannedenddate$date > (%d-1) and bo.plannedenddate$date < (%d+1) order by bo.plannedenddate$date, bo.x_smena';
  cSQL1 = 'select bo.id as id, bo.code as code, bo.name as name, bo.x_colour as x_colour, bo.x_kap_ob_std as x_kap_ob_std, bo.x_kap_ob_atyp as x_kap_ob_atyp, '+
  'bo.x_kap_vyr_std as x_kap_vyr_std, bo.x_kap_vyr_atyp as x_kap_vyr_atyp, bo.plannedenddate$date as plannedenddate$date, bo.x_profil as x_profil, bo.x_express as x_express, '+
  'bo.parent_id as parent_id, bo.x_datummontaze as x_datummontaze, bo.x_vyrobeno as x_vyrobeno, bo.x_vyrobenodne as x_vyrobenodne, bo.x_odvezeno as x_odvezeno, '+
  'bo.x_odvezenodne as x_odvezenodne, bo.x_vyrobeno_ok as x_vyrobeno_ok, bo.x_smena as x_smena, a.street as street, a.city as city, bo.x_notinplan as x_notinplan, bo.x_uvolneno as x_uvolneno from BusOrders bo join firms f on f.id=bo.firm_id'+
  ' join addresses a on a.id=f.residenceaddress_id'+
  ' where ((bo.x_kap_vyr_std+bo.x_kap_vyr_atyp+bo.x_kap_ob_std+bo.x_kap_ob_atyp)>0 or x_typ_zakazky>0) and bo.plannedenddate$date > (%d-1) and bo.plannedenddate$date < (%d+1) and parent_id is null order by bo.plannedenddate$date, bo.x_smena';
  cSQL2 = 'select bo.id as id, bo.code as code, bo.name as name, bo.x_colour as x_colour, bo.x_kap_ob_std as x_kap_ob_std, bo.x_kap_ob_atyp as x_kap_ob_atyp, '+
  'bo.x_kap_vyr_std as x_kap_vyr_std, bo.x_kap_vyr_atyp as x_kap_vyr_atyp, bo.plannedenddate$date as plannedenddate$date, bo.x_profil as x_profil, bo.x_express as x_express, '+
  'bo.parent_id as parent_id, bo.x_datummontaze as x_datummontaze, bo.x_vyrobeno as x_vyrobeno, bo.x_vyrobenodne as x_vyrobenodne, bo.x_odvezeno as x_odvezeno, '+
  'bo.x_odvezenodne as x_odvezenodne, bo.x_vyrobeno_ok as x_vyrobeno_ok, bo.x_smena as x_smena, a.street as street, a.city as city, bo.x_notinplan as x_notinplan, bo.x_uvolneno as x_uvolneno from BusOrders bo join firms f on f.id=bo.firm_id'+
  ' join addresses a on a.id=f.residenceaddress_id'+
  ' where ((bo.x_kap_vyr_std+bo.x_kap_vyr_atyp+bo.x_kap_ob_std+bo.x_kap_ob_atyp)>0 or x_typ_zakazky>0) and bo.plannedenddate$date > (%d-1) and bo.plannedenddate$date < (%d+1) and parent_id is not null order by bo.plannedenddate$date, bo.x_smena';

  cRowFormatData = 'DATA|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s';
  cRowFormatError = 'ERR|%s';
var
  mR : TMemoryDataset;
begin
 NxScriptingLog.EnterSection('busorders', logNotice);
  try
    try
      SetLength(Result, 1);
      Result[0] := Format(cRowFormatError, ['Nenalezen žádný záznam']);
      mR := TMemoryDataset.Create(nil);
      try
       if druh='0' then Self.ObjectSpace.SQLSelect2(format(cSQL0, [strtoint(Date_From), strtoint(Date_To)]), mR);
       if druh='1' then Self.ObjectSpace.SQLSelect2(format(cSQL1, [strtoint(Date_From), strtoint(Date_To)]), mR);
       if druh='2' then Self.ObjectSpace.SQLSelect2(format(cSQL2, [strtoint(Date_From), strtoint(Date_To)]), mR);
        if not mR.EOF then begin
          SetLength(Result, 0);
          mR.First;
          while not mR.EOF do begin
            SetLength(Result, Length(Result) + 1);
            Result[Length(Result)-1] := format(cRowFormatData , [mR.FieldByName('id').AsString,
                                                                 mR.FieldByName('code').asstring,
                                                                 mR.FieldByName('name').AsString,
                                                                 mR.FieldByName('x_colour').Asstring,
                                                                 mr.FieldByName('x_kap_ob_std').asstring,
                                                                 mr.fieldbyname('x_kap_ob_atyp').AsString,
                                                                 mr.FieldByName('x_kap_vyr_std').AsString,
                                                                 mr.FieldByNAme('x_kap_vyr_atyp').asstring,
                                                                 mr.fieldbyname('plannedenddate$date').AsString,
                                                                 mr.fieldbyname('x_profil').asstring,
                                                                 mr.fieldbyname('x_express').asstring,
                                                                 mr.fieldbyname('parent_id').asstring,
                                                                 mr.fieldbyname('x_datummontaze').asstring,
                                                                 mr.fieldbyname('x_vyrobeno').asstring,
                                                                 mr.fieldbyname('x_vyrobenodne').asstring,
                                                                 mr.fieldbyname('x_odvezeno').asstring,
                                                                 mr.fieldbyname('x_odvezenodne').asstring,
                                                                 mr.fieldbyname('x_vyrobeno_ok').asstring,
                                                                 mr.fieldbyname('x_smena').asstring,
                                                                 mR.FieldByName('street').AsString,
                                                                 mR.FieldByName('city').AsString,
                                                                 mR.FieldByName('x_notinplan').asstring,
                                                                 mR.FieldByName('x_uvolneno').asstring]);
            mR.Next;
          end;
        end;


      finally
        mR.Free;
      end;
    except
      SetLength(Result, 1);
      Result[0] := 'ERR|' + ExceptionMessage;
    end;
  finally
    NxScriptingLog.LeaveSection('busorders', logNotice);
  end;

end;


function getTerms(Self: TNxWebServicesHelper;input: Integer):TStringDynArray;
const
  cSQL = 'select dd.id as id, dd.x_datefrom as x_datefrom, dd.x_dateto as x_dateto, dd.x_capacity as x_capacity, dd.x_capacity_atyp as x_capacity_atyp, '+
  'dd.x_freeforreservation as x_freeforreservation, (select sum(bo.x_kap_ob_std) from busorders bo where bo.plannedenddate$date>dd.x_datefrom-1 and bo.plannedenddate$date<dd.x_dateto+1) as x_kap_ob_std, '+
  '(select sum(bo.x_kap_ob_atyp) from busorders bo where bo.plannedenddate$date>dd.x_datefrom-1 and bo.plannedenddate$date<dd.x_dateto+1) as x_kap_ob_atyp, '+
  '(select sum(bo.x_kap_vyr_std) from busorders bo where bo.plannedenddate$date>dd.x_datefrom-1 and bo.plannedenddate$date<dd.x_dateto+1) as x_kap_vyr_std, '+
  '(select sum(bo.x_kap_vyr_atyp) from busorders bo where bo.plannedenddate$date>dd.x_datefrom-1 and bo.plannedenddate$date<dd.x_dateto+1) as x_kap_vyr_atyp,  dd.x_KT as x_KT, '+
  '(select sum(bo.x_kap_vyr_std) from busorders bo where bo.plannedenddate$date>dd.x_datefrom-1 and bo.plannedenddate$date<dd.x_dateto+1 and bo.x_vyrobeno=''A'') as x_kap_vyr_stdhotovo, '+
  '(select sum(bo.x_kap_vyr_atyp) from busorders bo where bo.plannedenddate$date>dd.x_datefrom-1 and bo.plannedenddate$date<dd.x_dateto+1 and bo.x_vyrobeno=''A'') as x_kap_vyr_atyphotovo from defrolldata dd  '+
  'where clsid=''3QC0BBFEEZQOPBKRXHTNICM4IG'' and x_datefrom > %d order by x_datefrom';

  cRowFormatData = 'DATA|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s';
  cRowFormatError = 'ERR|%s';
var
  mR : TMemoryDataset;
  intdate: Integer;
begin
  NxScriptingLog.EnterSection('terms', logNotice);
  intdate:=DateTimeToInt(date);
  try
    try
      SetLength(Result, 1);
      Result[0] := Format(cRowFormatError, ['Nenalezen žádný záznam']);
      mR := TMemoryDataset.Create(nil);
      try
        Self.ObjectSpace.SQLSelect2(Format(cSQL,[40974]), mR);
        if not mR.EOF then begin
          SetLength(Result, 0);
          mR.First;
          while not mR.EOF do begin
            SetLength(Result, Length(Result) + 1);
            Result[Length(Result)-1] := format(cRowFormatData , [mR.FieldByName('id').AsString,
                                                                 mR.FieldByName('x_datefrom').asstring,
                                                                 mR.FieldByName('x_dateto').AsString,
                                                                 mR.FieldByName('x_capacity').Asstring,
                                                                 mr.FieldByName('x_capacity_atyp').asstring,
                                                                 mr.fieldbyname('x_freeforreservation').AsString,
                                                                 mR.FieldByName('x_kap_ob_std').AsString,
                                                                 mR.FieldByName('x_kap_ob_atyp').AsString,
                                                                 mR.FieldByName('x_kap_vyr_std').AsString,
                                                                 mR.FieldByName('x_kap_vyr_atyp').AsString,
                                                                 mR.FieldByName('x_KT').asstring,
                                                                 mr.FieldByName('x_kap_vyr_stdhotovo').AsString,
                                                                 mR.FieldByName('x_kap_vyr_atyphotovo').AsString]);
            mR.Next;
          end;
        end;
      finally
        mR.Free;
      end;
    except
      SetLength(Result, 1);
      Result[0] := 'ERR|' + ExceptionMessage;
    end;
  finally
    NxScriptingLog.LeaveSection('terms', logNotice);
  end;
end;

function setTimePlanTerm(Self: TNxWebServicesHelper;OID: String;standart: String;atyp: String;free: String):Integer;
var
mCal: TNxCustomBusinessObject;

begin
 //NxScriptingLog.EnterSection('terms', logNotice);
// try

  // logovani vstupnich parametru
  NxScriptingLog.WriteEvent(logError,'OID: '+ OID+'; standart: '+ (standart)+'; atyp: '+ (atyp)+'; free: '+ (free));
  mcal:= self.ObjectSpace.CreateObject('3QC0BBFEEZQOPBKRXHTNICM4IG');
  mcal.Load(OID,Nil);
   try
    begin
    mcal.SetFieldValueAsString('Name',OID);
    //showmessage(mcal.GetFieldValueAsString('Code'));
    mCal.SetFieldValueAsInteger('X_capacity',strtoint(standart));
    mcal.SetFieldValueAsInteger('X_capacity_atyp',strtoint(atyp));
    if free='1' then mcal.setFieldValueasBoolean('X_freeforreservation',true)
    else mcal.setFieldValueasBoolean('X_freeforreservation',false);
    end;
  mcal.save;
  mcal.free;
  finally
  result:=1;
  end;
end;

function getTerm(Self: TNxWebServicesHelper;OID: String):TStringDynArray;
const
  cSQL = 'select id, x_datefrom, x_dateto, x_capacity, x_capacity_atyp, '+
  'x_freeforreservation from defrolldata where clsid=''3QC0BBFEEZQOPBKRXHTNICM4IG'' '+
  'and id=''%s'' ';

  cRowFormatData = 'DATA|%s|%s|%s|%s|%s|%s';
  cRowFormatError = 'ERR|%s';
var
  mR : TMemoryDataset;
begin
  NxScriptingLog.EnterSection('terms', logNotice);
  try
    try
      SetLength(Result, 1);
      Result[0] := Format(cRowFormatError, ['Nenalezen žádný záznam']);
      mR := TMemoryDataset.Create(nil);
      try
        Self.ObjectSpace.SQLSelect2(format(cSQL,[OID]), mR);
        if not mR.EOF then begin
          SetLength(Result, 0);
          mR.First;
          while not mR.EOF do begin
            SetLength(Result, Length(Result) + 1);
            Result[Length(Result)-1] := format(cRowFormatData , [mR.FieldByName('id').AsString,
                                                                 mR.FieldByName('x_datefrom').asstring,
                                                                 mR.FieldByName('x_dateto').AsString,
                                                                 mR.FieldByName('x_capacity').Asstring,
                                                                 mr.FieldByName('x_capacity_atyp').asstring,
                                                                 mr.fieldbyname('x_freeforreservation').AsString]);
            mR.Next;
          end;
        end;
      finally
        mR.Free;
      end;
    except
      SetLength(Result, 1);
      Result[0] := 'ERR|' + ExceptionMessage;
    end;
  finally
    NxScriptingLog.LeaveSection('terms', logNotice);
  end;
end;


function getDat(Self: TNxWebServicesHelper;OID: String):TStringDynArray;
begin
        Result[0] := 'teeest';
end;
function DateTimeToInt(value : TDateTime) : integer;
 begin
   Result := trunc(value) - 31662;
 end;

begin
end.