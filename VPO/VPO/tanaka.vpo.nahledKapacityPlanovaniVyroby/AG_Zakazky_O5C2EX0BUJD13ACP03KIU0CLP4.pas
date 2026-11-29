uses
  'tanaka.vpo.nahledKapacityPlanovaniVyroby.common',
  'tanaka.vpo.nahledKapacityPlanovaniVyroby.basic';

procedure LogTime(str:string='';onlyStart:Boolean=false);
var
  aTime, oTime: TDateTime;
  i: integer;
begin
  aTime:=Now;
  if str='' then begin
    GlobParams.GetOrCreateParam(dtString,'gLogs').AsString:='';
    onlyStart:=true;
  end;
  oTime:=GlobParams.ParamAsDateTime('gLogsTime',0);
    GlobParams.GetOrCreateParam(dtDateTime,'gLogsTime').AsDateTime:=aTime;
  if onlyStart then exit;
  i:=Round((aTime-oTime)*86400*1000);
  GlobParams.GetOrCreateParam(dtString,'gLogs').AsString:=GlobParams.ParamAsString('gLogs','')
    +#13#10+Format('%d s %3d ms: %s',[i div 1000,i mod 1000,str]);
end;

const
  cMaxFloatErr = 0.00000000000001;
  cFldPosX=5;
  cFldPosX2=115;
  cFldW=90; // šířka date editu
  cRowH=25+5;
  cgroupH=10;
  
  ciCapColWidth = 150;
  
  cShownDaysInGrid = 6;
  cShownWeeksInGrid = 5;
  
  cIntMax = 4000000;
  
  ccSecUser_CLSID                         = '22AHIVDVAVE13C5S00CA141B44';
  ccGlobalniNastaveni_CLSID               = '54UQK50OEKGOJBINOV1U5OYSGK';

  //cDaysShort = ['', 'Ne', 'Po', 'Út', 'St', 'Čt', 'Pá', 'So'];
  cDays = ['', 'Neděle', 'Pondělí', 'Úterý', 'Středa', 'Čtvrtek', 'Pátek', 'Sobota'];
  
  // id stavů zakázek
  csS10id = '3100000101';      //  "S10"     "Zakázka v rezervaci neuvolněná do výroby" ok
  csS15id = '2100000101';      //  "S15"     "Zakázka uvolněna pro dispečera"    ok
  csS20id = '1Q10000101';      // "S20"     "Rozkopírována na podzakázky"
  csS22id = '1U10000101';     //  "S22"     "Podzakázka v přípravě"
  csS25id = '2Q10000101';      // "S25"     "Podzakázka v rezervaci"
  csS30id = '3Q10000101';       //"S30"     "Podzakázka zaplánována"
  csS35id = '1B00000101';      //  "S35"     "Podzakázka vyrobena"     ok
  csS40id = '1810000101';      //  "S40"     "Zakázka kompletně naskladněna"   ok
  csS45id = '2810000101';       // "S45"     "Naplánována montáž zakázky"  ok
  csS50id = '3810000101';       // "S50"     "Zakázka namotována"     ok
  csS55id = '4810000101';      //  "S55"     "Zakázka uzavřena"   ok
  csS80id = '2J10000101';       //  "S80"     "Neshoda" ok
  csS85id = '1S10000101';       // "S85"     "Reklamace"
  csS90id = '2S10000101';      //  "S90"     "Garanční servis"
  csS95id = '3S10000101';       // "S95"     "Placený servis"

  // barvy zakázek
  csS10color = clAqua;      //  "S10"     "Zakázka v rezervaci neuvolněná do výroby" ok světle modrá
  csS15color = $FFBF00; //clBlue;      //  "S15"     "Zakázka uvolněna pro dispečera"    ok  tmavě modrá
  csS20color = $9314FF;      // "S20"     "Rozkopírována na podzakázky"   růžová
  csS22color = $9314FF;     //  "S22"     "Podzakázka v přípravě"   růžová
  csS25color = $EE5FD1; // clPurple;      // "S25"     "Podzakázka v rezervaci" fialová
  csS30color = clYellow;       //"S30"     "Podzakázka zaplánována" žlutá
  csS35color = clLime;      //  "S35"     "Podzakázka vyrobena" zelená
  //csS40color = '1810000101';      //  "S40"     "Zakázka kompletně naskladněna"   ok
  //csS45color = '2810000101';       // "S45"     "Naplánována montáž zakázky"  ok
  //csS50color = '3810000101';       // "S50"     "Zakázka namotována"     ok
  //csS55color = '4810000101';      //  "S55"     "Zakázka uzavřena"   ok
  //csS80color = '2J10000101';       //  "S80"     "Neshoda" ok
  //csS85color = '1S10000101';       // "S85"     "Reklamace"
  //csS90color = '2S10000101';      //  "S90"     "Garanční servis"
  //csS95color = '3S10000101';       // "S95"     "Placený servis"
  
  csQuantityCondStd = #13#10'(bo.x_kap_ob_std > COALESCE((SELECT SUM(boc.x_kap_vyr_std)'
                            +#13#10'FROM BusOrders boc'
                              //+#13#10'JOIN defrolldata d ON bo.x_stav = d.id AND d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'WHERE boc.X_typ_zakazky = 2 and (boc.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                              //+#13#10'AND (boc.x_stav = ''3Q10000101'' OR boc.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                              +#13#10'AND boc.x_plan_id <> ''0000000000''' // --zaplánováno na směnu nebo vyrobeno
                              //+#13#10'AND boc.x_smena > 0 AND boc.x_smena <= 3' // -- směna je správně zadána
                              //+#13#10'AND boc.x_datummontaze > 0' // -- je správně zadáno
                              +#13#10'AND boc.parent_id=bo.id),0))';
  csQuantityCondAtyp = #13#10'(bo.x_kap_ob_atyp > COALESCE((SELECT SUM(boc.x_kap_vyr_atyp)'
                            +#13#10'FROM BusOrders boc'
                              //+#13#10'JOIN defrolldata d ON bo.x_stav = d.id AND d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'WHERE boc.X_typ_zakazky = 2' // -- 1=obchodní, 2=výrobní
                              //+#13#10'AND (boc.x_stav = ''3Q10000101'' OR boc.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                              +#13#10'AND boc.x_planAtyp_id <> ''0000000000''' // --zaplánováno na směnu nebo vyrobeno
                              //+#13#10'AND boc.x_smena > 0 AND boc.x_smena <= 3' // -- směna je správně zadána
                              //+#13#10'AND boc.x_datummontaze > 0' // -- je správně zadáno
                              +#13#10'AND boc.parent_id=bo.id),0))';

var
  gmContext: TNxContext;
  
  gaGridBussinessIDs, gaGridProductionIDs, gaGridProductionPlanIDs, gaGridProductionActPlanIDs,
    gaGridBussinessStateIDs, gaGridProductionStateIDs, gaGridProductionPlanStateIDs,
    gaGridProductionActPlanStateIDs: TStringList;
  
  giRowOfBusOrderToHighligt: integer; // řádek gridu výrobních zakázek, jehož odpovídající buňky se mají zobrazit v plánu
  //giLeftColDay: integer; // globální proměnná pro přenos levého sloupce denního gridu
  //giLeftColWeek: integer; // globální proměnná pro přenos levého sloupce týdenního gridu

  // náhražka pole struktur pro pole skutečného výrobního plánu s možným přetečením
  gaShowPlanBoId: TStringList;
  gaShowPlanCapCol, gaShowPlanCapRow: array of integer;
  gaShowPlanQuantity: array of extended;
  gaShowPlanDone: array of boolean;

  // velikost polí nahrazujících pole struktur
  giArraysSize,
    giFirstNotFilled, // index prvního prvku, který nebyl vložen do kapacitního gridu (v poli nahrazujícím pole struktur)
    giCountNotFilled: Integer; // počet prvků, které nebyly vloženy do kapacitního gridu (v poli nahrazujícím pole struktur)

// náhrada funkce min_1, která zaokrouhluje
function minFloat(pf1, pf2: extended): extended;
begin
  if pf1 < pf2 then Result := pf1
  else              Result := pf2;
end;

// náhrada funkce max_1, která zaokrouhluje
function maxFloat(pf1, pf2: extended): extended;
begin
  if pf1 > pf2 then Result := pf1
  else              Result := pf2;
end;

// pomocná funkce pro InsertSubOrder z eu.abra.vpo.timeplan.fce
// upraveno
function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

// opravená funkce z eu.abra.vpo.timeplan.planterms
// pmContext - kontext
// psParentID - zakázka, ze které se vytváří výrobní
// psTypeCode - kód typu podzakázky // A, B, C, D, H, L, S // viz def. číselník Typy podzakázek
// pbCopy - kopírovat soubor pro klaes
// psNameList - seznam kódů a názvů vytvořených podzakázek
// psNameList2 - seznam kódů a názvů podzakázek, které byly vytvořeny již dříve
// psNameList3 - seznam kódů a názvů podzakázek, pro nez existuje jiz soubor
// psNameList4 - seznam kódů a názvů podzakázek, pro které se nezdařilo vytvořit soubor
// VRACÍ - zatím vždy 1
function InsertSubOrder(mOS:TNxCustomObjectSpace; psParentId, psTypeCode: String; pbCopy: boolean;
  var psNameList: string; var psNameList2: string; var psNameList3: string; var psNameList4: string
):Integer;
var
  mBusOrder, mParent_busOrder: TNxCustomBusinessObject;
  mBusorder_ID, shortcode, (*mParent_BusOrder_ID*)
    srcFile, dstFile: String;
//  FileExist:boolean;
begin
  Result := 1;
  if not (NxIsEmptyOID(psParentId)) then
  begin
    mParent_BusOrder:=mOS.CreateObject(Class_BusOrder);
    mParent_busOrder.Load(psParentId,nil);
    shortcode:=mParent_busOrder.GetFieldValueAsString('Code');
    mBusorder_ID:=scrGetBusOrder_ID(mOS,'code', shortcode + psTypeCode);
    mBusOrder:= mOS.CreateObject(Class_BusOrder);
    try
      if not mBusOrder.Test(mBusorder_ID) then
      begin
        if pbCopy then
        begin
          dstFile:=trim(GetGlobalSettingsDef(mos,'DestBusPath'));
          if dstFile='' then dstFile:='\\Term01\fen68-v_auf\'
          else dstFile:=NxAddPathDelimiter(dstFile);

          srcFile:=trim(GetGlobalSettingsDef(mos,'SrcBusPath'));
          if srcFile='' then srcFile:='\\dom\vpo\A_zakazky\'
          else srcFile:=NxAddPathDelimiter(srcFile);

          dstFile:=dstFile+shortcode+psTypeCode+'.AUF';
          srcFile:=srcFile+copy(shortcode,1,2)+'\20'+copy(shortcode,3,2)+'\'+copy(shortcode,1,7)+'\'+
            shortcode+'.AUF';
          if FileExists(dstFile) then begin
            psNameList3 := psNameList3 + shortcode + psTypeCode
              + ' ' + mParent_busOrder.GetFieldValueAsString('Name') + #13#10;
            exit;
          end;
        end;

        mBusOrder.New;
        mBusOrder.Prefill;
        mBusOrder.SetFieldValueAsString('X_stav', csS22id);
        mBusOrder.SetFieldValueAsString('Code',shortcode + psTypeCode);
        mBusOrder.SetFieldValueAsString('Firm_id',mParent_busOrder.GetFieldValueAsString('Firm_ID'));
        mBusOrder.SetFieldValueAsString('Name',mParent_busOrder.GetFieldValueAsString('Name'));
        mBusOrder.SetFieldValueAsString('Division_id',mParent_busOrder.GetFieldValueAsString('Division_ID'));
        mBusOrder.SetFieldValueAsBoolean('X_Express',mParent_busOrder.GetFieldValueAsBoolean('X_Express'));
        mBusOrder.SetFieldValueAsString('Parent_id',psParentId);
        mBusOrder.SetFieldValueAsDateTime('date$date', Now);
        
        if Now < mParent_busOrder.GetFieldValueAsDateTime('Plannedenddate$date') then
          mBusOrder.SetFieldValueAsDateTime('Plannedenddate$date',mParent_busOrder.GetFieldValueAsDateTime('Plannedenddate$date'))
        else
          mBusOrder.SetFieldValueAsDateTime('Plannedenddate$date', Now);
          
        mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',2); // 2 - výrobní
        if pbCopy then
        begin
          NxCopyFile(srcFile,dstFile);
          if not FileExists(dstFile) then
          begin
            psNameList4 := psNameList4 + shortcode + psTypeCode
              + ' ' + mParent_busOrder.GetFieldValueAsString('Name') + #13#10;
            exit;
          end;
        end;
        mBusOrder.Save;
        psNameList := psNameList + mBusOrder.GetFieldValueAsString('Code')
          + ' ' + mBusOrder.GetFieldValueAsString('Name') + #13#10;
        if mParent_busOrder.GetFieldValueAsString('X_stav')<>csS20id then begin
          mParent_busOrder.SetFieldValueAsString('X_stav', csS20id);
          if mParent_busOrder.Validate then mParent_busOrder.Save;
        end;
      end
      else
      begin
        mBusOrder.Load(mBusorder_ID, nil);
        psNameList2 := psNameList2 + mBusOrder.GetFieldValueAsString('Code')
          + ' ' + mBusOrder.GetFieldValueAsString('Name') + #13#10;
      end;
    finally
      mBusOrder.free;
    end;
  end;
end;

// převzato z eu.abra.vpo.G08 a upraveno
Procedure MultiprintOnExecute(pfForm: TForm; psId: string; pdDate: TDate);
var
  i, j, k,l : integer;
  mMessage, mText,
    FileName, Filename2, mString, datum, mDirectory: String;
    FileName7, FileName72:string;
  mFile : TstringList;
  //mBusIDList : TStringList;
  mBusBO : TNxCustomBusinessObject;
  //mCollection : TNxCustomBusinessMonikerCollection;
  //mSite : TSiteForm;
  lcSQL: string;
  laPom: TStringList;
  lnPocetSkel: integer;
begin
//  mMessage := 'Chcete změnit datum objednání skla u nově zaplánované zakázky?';
//  if MessageDlg(mMessage,mtConfirmation,[mbOk,mbCancel],0) = mrOk then
//  begin
    lnPocetSkel:= Trunc(GetPocetSkel(psId));
    mBusBO := gmContext.GetObjectSpace.CreateObject(Class_BusOrder); //mSite.BaseObjectSpace.CreateObject(cBusCLSID);
    laPom:= TStringList.Create;
    try
      mBusBO.Load(psId, nil);

      //ShowMessage(mBusBO.GetFieldValueAsString('Name'));
      //zmena datumu
      if Length(mBusBO.GetFieldValueAsString('Code'))=8 then
      begin
        Filename:= mBusBO.GetFieldValueAsString('Code')+'.OBJSKLO.G08';
        Filename2:= mBusBO.GetFieldValueAsString('Code')+'.OBJSKLO.RTF';
        Filename7:= mBusBO.GetFieldValueAsString('Code')+'-OBJSKLO.G08_U';
        Filename72:= mBusBO.GetFieldValueAsString('Code')+'-OBJSKLO.RTF';

        //ldDate := mBusBO.GetFieldValueAsDateTime('PlannedEnddate$date');
        if CFxNxRuntime.NxGetDatabaseCode='MSSQL' then begin
          lcSQL :=   'select drdCap.x_dateFrom as DateFrom'
          + #13#10 + ' from defRollData drdCap'
          + #13#10 + ' where drdCap.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'''
          + #13#10 + '       and drdCap.x_dateFrom < ' + IntToStr(Trunc(pdDate))
          + #13#10 + ' group by drdCap.x_dateFrom'
          + #13#10 + ' having sum(drdCap.x_capacity) > 0'
          + #13#10 + ' order by drdCap.x_dateFrom desc'
          + #13#10 + ' OFFSET 1 ROWS FETCH NEXT 1 ROWS ONLY';
        end
        else begin
          lcSQL :=     'Select b.DateFrom'
            + #13#10 + ' from'
            + #13#10 + '  (Select a.DateFrom, RowNum as RNum'
            + #13#10 + '   from '
            + #13#10 + '    (select trunc(drdCap.x_dateFrom) as DateFrom'
            + #13#10 + '     from defRollData drdCap'
            + #13#10 + '     where drdCap.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'''
            + #13#10 + '          and drdCap.x_dateFrom < ' + IntToStr(Trunc(pdDate))
            + #13#10 + '     group by drdCap.x_dateFrom'
            + #13#10 + '     having sum(drdCap.x_capacity) > 0'
            + #13#10 + '     order by drdCap.x_dateFrom desc) a'
            + #13#10 + '   where RowNum<3) b'
            + #13#10 + ' where b.RNum>1';
        end;

        gmContext.SQLSelect(lcSQL, laPom);
        if laPom.Count>0 then datum:=FormatDateTime('dd.mm.yyyy', StrToInt(laPom[0]))
                         else datum:=FormatDateTime('dd.mm.yyyy',(pdDate-2));
        mDirectory:='D:\obj_sklo\';
        mFile := TStringList.Create();
        try
          if fileexists(
            '\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)
              +'\'+NxLeft(FileName,7)+'\'+FileName
          ) then
          begin
            mFile.LoadFromFile(
              '\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)
                +'\'+NxLeft(FileName,7)+'\'+FileName
            );
            mFile.strings[1]:=copy(mFile.strings[1],1,55)+datum+copy(mFile.strings[1],66,100);
            mFile.SaveToFile(
              '\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)
                +'\'+NxLeft(FileName,7)+'\'+FileName
            );
            if DirectoryExists(mdirectory) then
              NxCopyFile('\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)
                +'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName
              );

            if fileexists(
              '\\dom\vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)
                +'\'+NxLeft(FileName2,7)+'\'+FileName2
            ) then
            begin
              mFile.LoadFromFile(
                '\\dom\vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)
                  +'\'+NxLeft(FileName2,7)+'\'+FileName2
              );
              for j :=0 to mFile.Count-1 do begin
                k:=NxSearch(mFile.Strings[j],'|[',[srAll],1);
                l:=NxSearch(mFile.Strings[j],']|',[srAll],1);
                if k>0 then
                  mFile.strings[j]:=copy(mFile.strings[j],1,k+1)+datum+copy(mFile.strings[j],l,100);
              end;
              if lnPocetSkel>0 then begin
                for j:=0 to mFile.Count-1 do begin
                  k:=NxSearch(mFile.Strings[j],'|(',[srAll],1);
                  l:=NxSearch(mFile.Strings[j],')|',[srAll],1);
                  if k>0 then
                    mFile.strings[j]:=copy(mFile.strings[j],1,k+1)+IntToStr(lnPocetSkel)+copy(mFile.strings[j],l,100);
                end;
              end;
              mFile.SaveToFile(
                '\\dom\vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)
                  +'\'+NxLeft(FileName2,7)+'\'+FileName2
              );
              if DirectoryExists(mdirectory) then
                NxCopyFile(
                  '\\dom\vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)
                    +'\'+NxLeft(FileName2,7)+'\'+FileName2,mDirectory+FileName2
                );
            end;
          end;
          // klaes 7
          if fileexists(
            '\\dom\vpo\A_zakazky\'+NxLeft(filename7,2)+'\20'+NxRight(NxLeft(FileName7,4),2)
              +'\'+NxLeft(FileName7,7)+'\'+FileName7
          ) then
          begin
            mFile.LoadFromFile(
              '\\dom\vpo\A_zakazky\'+NxLeft(filename7,2)+'\20'+NxRight(NxLeft(FileName7,4),2)
                +'\'+NxLeft(FileName7,7)+'\'+FileName7
            );
            mFile.strings[1]:=copy(mFile.strings[1],1,55)+datum+copy(mFile.strings[1],66,100);
            mFile.SaveToFile(
              '\\dom\vpo\A_zakazky\'+NxLeft(filename7,2)+'\20'+NxRight(NxLeft(FileName7,4),2)
                +'\'+NxLeft(FileName7,7)+'\'+FileName7
            );
            if DirectoryExists(mdirectory) then
              NxCopyFile('\\dom\vpo\A_zakazky\'+NxLeft(filename7,2)+'\20'+NxRight(NxLeft(FileName7,4),2)
                +'\'+NxLeft(FileName7,7)+'\'+FileName7,mDirectory+FileName7
              );

            if fileexists(
              '\\dom\vpo\A_zakazky\'+NxLeft(filename72,2)+'\20'+NxRight(NxLeft(FileName72,4),2)
                +'\'+NxLeft(FileName72,7)+'\'+FileName72
            ) then
            begin
              mFile.LoadFromFile(
                '\\dom\vpo\A_zakazky\'+NxLeft(filename72,2)+'\20'+NxRight(NxLeft(FileName72,4),2)
                  +'\'+NxLeft(FileName72,7)+'\'+FileName72
              );
              for j :=0 to mFile.Count-1 do begin
                k:=NxSearch(mFile.Strings[j],'|[',[srAll],1);
                l:=NxSearch(mFile.Strings[j],']|',[srAll],1);
                if k>0 then
                  mFile.strings[j]:=copy(mFile.strings[j],1,k+1)+datum+copy(mFile.strings[j],l,100);
              end;
              if lnPocetSkel>0 then begin
                for j:=0 to mFile.Count-1 do begin
                  k:=NxSearch(mFile.Strings[j],'|(',[srAll],1);
                  l:=NxSearch(mFile.Strings[j],')|',[srAll],1);
                  if k>0 then
                    mFile.strings[j]:=copy(mFile.strings[j],1,k+1)+IntToStr(lnPocetSkel)+copy(mFile.strings[j],l,100);
                end;
              end;
              mFile.SaveToFile(
                '\\dom\vpo\A_zakazky\'+NxLeft(filename72,2)+'\20'+NxRight(NxLeft(FileName72,4),2)
                  +'\'+NxLeft(FileName72,7)+'\'+FileName72
              );
              if DirectoryExists(mdirectory) then
                NxCopyFile(
                  '\\dom\vpo\A_zakazky\'+NxLeft(filename72,2)+'\20'+NxRight(NxLeft(FileName72,4),2)
                    +'\'+NxLeft(FileName72,7)+'\'+FileName72,mDirectory+FileName72
                );
            end;
          end;
          // konec klaes 7
        finally
          mFile.Free;
        end;
      end;
      // konec zmeny datumu v G08
      NxShowSimpleMessage('Změna datumu dokončena.', pfForm);
    finally
      mBusBO.free;
      laPom.Free;
    end;
//  end;
end;

function GetPocetSkel(pcBusOrder_ID: string): extended;
var
  lcSQL: string;
  laPom: TStringList;
begin
  Result:= 0;
  laPom:= TStringList.Create;
  try
    lcSQL:= 'Select sum(RO2.Quantity)'
        +#13' from ReceivedOrders2 RO2'
        +#13' join ReceivedOrders RO on RO.ID=RO2.Parent_ID'
        +#13' join DocQueues DQ on DQ.ID=RO.DocQueue_ID'
        +#13' where DQ.Code=''OPS'''
        +#13'       and RO2.BusOrder_ID='+QuotedStr(pcBusOrder_ID);
    gmContext.GetObjectSpace.SQLSelect(lcSQL, laPom);
    if laPom.Count>0 then Result:= GetFloatDef(laPom[0]);
  finally
    laPom.Free;
  end;
end;

// získá kód a název stavu v řetězci
function getStateCodeName(pmContext: TNxContext; psStateID: string): string;
var
  laSqlResult: TStrings;
begin
  Result:='';
  laSqlResult:=TStringList.Create;
  try
    pmContext.SQLSelect('SELECT states.code || '' '' || states.name'
                    +#13#10'from defrolldata states'
                    +#13#10'where states.id = ''' + psStateID + ''''
                , laSqlResult);
    if laSqlResult.Count > 0 then
    begin
      Result := laSqlResult[0];
    end;
  finally
    TStringList.Free;
  end;
end;

// inicializace náhražky pole struktur showPlan
procedure initShowPlanArray(piLength: integer);
begin
  if Assigned(gaShowPlanBoId) then gaShowPlanBoId.Free;
  gaShowPlanBoId := TStringList.Create;

  giArraysSize := piLength;
  SetLength(gaShowPlanCapCol, giArraysSize);
  SetLength(gaShowPlanCapRow, giArraysSize);
  SetLength(gaShowPlanQuantity, giArraysSize);
  SetLength(gaShowPlanDone, giArraysSize);

  giCountNotFilled := 0;
  giFirstNotFilled := 0;
end;

// vložení položky do náhražky pole struktur showPlan
// v případě potřeby pole zvětší
procedure insertInShowPlanArray(psBoId: string; piCapCol, piCapRow: integer; pfQuantity: extended;
  pbDone, pbFilled: boolean);
begin
  if gaShowPlanBoId.Count >= giArraysSize then
  begin
    giArraysSize := giArraysSize * 2;
    SetLength(gaShowPlanCapCol, giArraysSize);
    SetLength(gaShowPlanCapRow, giArraysSize);
    SetLength(gaShowPlanQuantity, giArraysSize);
    SetLength(gaShowPlanDone, giArraysSize);
  end;
  
  gaShowPlanBoId.Add(psBoId);
  gaShowPlanCapCol[gaShowPlanBoId.Count-1] := piCapCol;
  gaShowPlanCapRow[gaShowPlanBoId.Count-1] := piCapRow;
  gaShowPlanQuantity[gaShowPlanBoId.Count-1] := pfQuantity;
  gaShowPlanDone[gaShowPlanBoId.Count-1] := pbDone;
  
  if not pbFilled then
  begin
    giCountNotFilled := giCountNotFilled + 1;
  end;
end;

// jsou dva odkazy na řádek kapacitního gridu na stejné lince?
// std linka = 2-4, atyp linka = 5-7
function sameLine(piRow1, piRow2: integer): boolean;
begin
  Result:=(piRow1 <= 5)=(piRow2 <= 5);
{  if piRow1 <= 4 then
  begin
    if piRow2 <= 4 then Result := true
    else Result := false;
  end
  else
  begin
    if piRow2 >= 5 then Result := True
    else Result := false;
  end; }
end;

// přidá dříve nezaplněné do kapacitního gridu
// vrací množství, které je možno přidat
procedure _AfterGroupChange_Hook(Self: TBusRollSiteForm);
begin

end;

function addPreviousNotFilled(piCol, piRow: integer; pfFree: extended; var pfDone: extended): extended;
var
  i: integer;
  lfInsert: extended;
begin
  Result := 0;
  pfDone := 0;
  if (giCountNotFilled = 0) or (pfFree < cMaxFloatErr) then exit;
  for i := 0 to gaShowPlanBoId.Count - 1 do
  begin
    if gaShowPlanCapCol[i] <> 0 then continue; // již vložené nás nezajímají
    if not sameLine(gaShowPlanCapRow[i], piRow) then continue; // neodpovídá linka
    
    lfInsert := minFloat(pfFree - Result, gaShowPlanQuantity[i]);
    Result := Result + lfInsert;
    if gaShowPlanDone[i] then pfDone := pfDone + lfInsert;
    if abs(lfInsert - gaShowPlanQuantity[i]) < cMaxFloatErr then // celé se vlezlo
    begin
      gaShowPlanCapCol[i] := piCol;
      gaShowPlanCapRow[i] := piRow;
      giCountNotFilled := giCountNotFilled - 1;
    end
    else if lfInsert < cMaxFloatErr then // nevlezlo se nic
    begin
      gaShowPlanQuantity[i] := gaShowPlanQuantity[i] - lfInsert;
      insertInShowPlanArray(gaShowPlanBoId[i], piCol, piRow, lfInsert, gaShowPlanDone[i], true);
    end
    else // vlezla se část
    begin
      gaShowPlanQuantity[i] := gaShowPlanQuantity[i] - lfInsert;
      insertInShowPlanArray(gaShowPlanBoId[i], piCol, piRow, lfInsert, gaShowPlanDone[i], true);
    end;
    
    // není co nebo kam vkládat -> konec
    if (giCountNotFilled = 0) or (pfFree - Result < cMaxFloatErr) then exit;
  end;
end;

// získá id kapacity o dané směně a datumu
function getCapacityID(pmContext: TNxContext;
                           piRelay: integer;
                           pdDate: TDate):string;
var
  laSqlResult: TStrings;
begin
  Result:='';
  laSqlResult:=TStringList.Create;
  try
    pmContext.SQLSelect('SELECT id'
                    +#13#10'from defrolldata planning'
                    +#13#10'where planning.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                      +#13#10'and planning.x_relayNr = ' + IntToStr(piRelay)
                      +#13#10'and planning.x_dateFrom = ' + FloatToStr(pdDate)
                , laSqlResult);
    if laSqlResult.Count > 0 then
    begin
      Result := laSqlResult[0];
    end;
  finally
    laSqlResult.Free;
  end;
end;

// získání globálního nastavení
function GetGlobalSettings(pmContext: TNxContext;
                           pcFieldName: string;
                           var pcStringFieldValue: string):boolean;
var
  laGlobalSettings: TStrings;
begin
  Result:=false;
  pcStringFieldValue:='';
  laGlobalSettings:=TStringList.Create; try
  pmContext.SQLSelect('Select UD.StringFieldValue from UserData UD '+
                        'inner join UserFieldDefs UFD on UFD.CLSID=UD.CLSID '+
                        'inner join UserFieldDefs2 UFD2 on (UFD2.Parent_ID=UFD.ID) and (UFD2.FieldCode=UD.FieldCode) '+
                        'where (UFD.CLSID='''+ccGlobalniNastaveni_CLSID+''') and '+
                              '(UFD2.FieldName='''+pcFieldName+''')', laGlobalSettings);
  if laGlobalSettings.Count=1 then begin
    laGlobalSettings.Delimiter := ';';
    laGlobalSettings.DelimitedText := laGlobalSettings[0];
    pcStringFieldValue:=laGlobalSettings[0];
    Result:=true;
  end;
  finally
    laGlobalSettings.Free;
  end;
end;

// zjistí, zda se má daná buňka zvýraznit
function isCellToHighlight(pgGrid: TStringGrid; piCol, piRow: integer): boolean;
var
  i: integer; // liRelay
  //lsCondLine, lsCondDate: string;
  lfForm: TForm;
  ldDate: TDate;
  //laSqlResult: TStringList;
  lgHelpDay: TStringGrid;
begin
  Result := false;
  
  if giRowOfBusOrderToHighligt = 0 then exit;
  
  if pgGrid.Name = 'GWeek' then
  begin
    lfForm:=FindForm(pgGrid);
    lgHelpDay := TStringGrid(lfForm.FindComponent('GDay'));
  end;

  // projdu všechny položky pomocného pole
  // a najdu odpovídající záznam
  for i := 0 to gaShowPlanBoId.Count - 1 do
  begin
    if gaShowPlanBoId[i] <> gaGridProductionIDs[giRowOfBusOrderToHighligt - 1] then continue;
    if gaShowPlanCapRow[i] <> piRow then continue;

    if pgGrid.Name = 'GWeek' then
    begin
      if gaShowPlanCapCol[i] < lgHelpDay.FixedCols then continue;
      ldDate := getDateFromGridCol(lgHelpDay, gaShowPlanCapCol[i]);
      if (ldDate < getDateFromGridWeekCol(pgGrid, piCol))
        or (ldDate > getDateFromGridWeekCol(pgGrid, piCol) + 6) then
        continue;
    end
    else // if pgGrid.Name = 'GDay' then
    begin
      if gaShowPlanCapCol[i] <> piCol then continue;
    end;

    // vše sedí, má se zvýraznit
    Result := true;
    exit;
  end;

(*
  lfForm:=FindForm(pgGrid);
  lgProduction := TStringGrid(lfForm.FindComponent('GProduction'));

  if piRow >= 5 then
  begin
    liRelay := piRow - 4;
    if liRelay <> getRelayFromProdGridCell(lgProduction, 7, giRowOfBusOrderToHighligt) then exit; // nesedí směna
    ldDate := getDateFromGridProdCol(lgProduction, 7, giRowOfBusOrderToHighligt);
  end
  else
  begin
    liRelay := piRow - 1;
    if liRelay <> getRelayFromProdGridCell(lgProduction, 6, giRowOfBusOrderToHighligt) then exit; // nesedí směna
    ldDate := getDateFromGridProdCol(lgProduction, 6, giRowOfBusOrderToHighligt);
  end;
  
  // získání data
  if pgGrid.Name = 'GDay' then
  begin
    if ldDate <> getDateFromGridCol(pgGrid, piCol) then exit; // nesedí datum
  end
  else
  begin
    if (ldDate < getDateFromGridWeekCol(pgGrid, piCol)) or (ldDate > getDateFromGridWeekCol(pgGrid, piCol) + 6) then exit; // nesedí datum
  end;

  Result := true; *)
end;

// nastaví levý sloupec denního gridu dle data
procedure setLeftColToDate(var pgGrid: TStringGrid; pdDate: TDate);
var
  i: integer;
begin
  // řešíme pouze kapacitní sloupce !!
  i := pgGrid.ColCount - 1;
  while i >= pgGrid.FixedCols do
  begin
    if getDateFromGridCol(pgGrid, i) < pdDate then break;
    i := i - 1;
  end;
  pgGrid.LeftCol := i + 1;
end;

// nastaví levý sloupec týdenního gridu na týden obsahující dané datum
procedure setLeftColToWeekContaining(var pgGrid: TStringGrid; pdDate: TDate);
var
  i: integer;
begin
  // řešíme pouze kapacitní sloupce !!
  i := pgGrid.ColCount - 1;
  while i > pgGrid.FixedCols do
  begin
    if getDateFromGridWeekCol(pgGrid, i) < pdDate then break; // !!! porovnáváme začátek - nemusíme se vracet
    i := i - 1;
  end;
  pgGrid.LeftCol := i;
end;

// získá kapacitu z buňky kapacitního gridu denního plánu
function getCapacityFromGridCell(pgGrid: TStringGrid; piCol, piRow: Integer): extended;
var
  lsCellContent: string;
  //liPos: integer;
begin
  //if (piCol mod 2) = 1 then piCol := piCol -1; // posun na sloupec kapacit
  lsCellContent := copy(pgGrid.Cells(piCol, piRow), pos('/', pgGrid.Cells(piCol, piRow)) + 1, 100);
  lsCellContent := copy(lsCellContent, pos('/', lsCellContent) + 1, 100);
  Result := StrToFloat(lsCellContent);
end;

// získá plán z buňky kapacitního gridu denního plánu
function getPlanFromGridCell(pgGrid: TStringGrid; piCol, piRow: Integer): extended;
var
  lsCellContent: string;
  liPos: integer;
begin
  //if (piCol mod 2) = 0 then piCol := piCol + 1; // posun na sloupec plánu
  lsCellContent := pgGrid.Cells(piCol, piRow);
  liPos := Pos('+', lsCellContent);
  lsCellContent := copy(lsCellContent, liPos + 1, 100);

  liPos := Pos('+', lsCellContent);
  Result := StrToFloat(Copy(lsCellContent, 0, liPos-1));
  lsCellContent := copy(lsCellContent, liPos + 1, 100);

  liPos := Pos(' ', lsCellContent);
  Result := Result + StrToFloat(Copy(lsCellContent, 0, liPos-1));
end;

// získá datum ze sloupce kapacitního gridu denního plánu
function getDateFromGridCol(pgGrid: TStringGrid; piCol: Integer): TDate;
var
  lsCellContent: string;
  liPos: integer;
begin
  (*lsCellContent := pgGrid.Cells(piCol, 0);
  liPos := Pos(' ', lsCellContent);
  Result := StrToDate(Copy(lsCellContent, liPos, Length(lsCellContent)-1));*)
  Result := StrToDate(pgGrid.Cells(piCol, 1));
end;

// získá první datum týdne ze sloupce kapacitního gridu týdenního plánu
function getDateFromGridWeekCol(pgGrid: TStringGrid; piCol: Integer): TDate;
var
  lsCellContent: string;
  liPos: integer;
begin
  (*lsCellContent := pgGrid.Cells(piCol, 0);
  liPos := Pos(' ', lsCellContent);
  Result := StrToDate(Copy(lsCellContent, 0, liPos-1)); *)
  //Result := StrToDate(pgGrid.Cells(piCol, 0));
  lsCellContent := pgGrid.Cells(piCol, 1);
  liPos := Pos(' ', lsCellContent);
  Result := StrToDate(Copy(lsCellContent, 0, liPos-1));
end;

// získá datum z buňky výrobního gridu
function getDateFromGridProdCol(pgGrid: TStringGrid; piCol, piRow: Integer): TDate;
var
  lsCellContent: string;
  liPos: integer;
begin
  lsCellContent := pgGrid.Cells(piCol, piRow);
  if lsCellContent = '' then
  begin
    Result := 1000000;
    exit;
  end;
  liPos := Pos(',', lsCellContent);
  Result := StrToDate(Copy(lsCellContent, 0, liPos-1));
end;

(*// získá směnu z buňky výrobního gridu
function getRelayFromProdGridCell(pgGrid: TStringGrid; piCol, piRow: Integer): integer;
var
  lsCellContent: string;
begin
  lsCellContent := pgGrid.Cells(piCol, piRow);
  if lsCellContent = '' then Result := 0
  else Result := StrToInt(Copy(lsCellContent, Length(lsCellContent), Length(lsCellContent)-1));
end;*)

// kontrola oprávnění dle x_položky na uživateli
function isNotAuthorized(psX_Authority: string): boolean;
var
  loSecUser: TNxCustomBusinessObject;
begin
  Result := true;
  // získání informace o oprávnění
  loSecUser := gmContext.GetObjectSpace.CreateObject(ccSecUser_CLSID);
  try
    loSecUser.Load(NxGetActualUserID(gmContext.GetObjectSpace), nil);
    if Assigned(loSecUser) then
    begin
      Result := loSecUser.GetFieldValueAsBoolean(psX_Authority);
    end;
  finally
      loSecUser.Free;
      //loSecUser:=nil;
  end;
end;

// získá std/atyp jednotky ze zakázky
function getBusOrderUnits(pmContext: TNxContext; psBusOrderID: string; pbAtyp: boolean): extended;
var
  laSqlResult: TStringList;
  lsField: string;
begin
  Result := 0;
  if pbAtyp then lsField := 'x_kap_vyr_atyp'
  else lsField := 'x_kap_vyr_std';
  laSqlResult := TStringList.Create;
  try
    pmContext.SQLSelect('select bo.' + lsField
                        +#13#10'from busorders bo'
                        +#13#10'where (bo.id = ''' + psBusOrderID + ''')' // -- a především odpovídá danému ID
                    ,laSqlResult);
    if laSqlResult.Count <= 0 then exit;
    Result := StrToFloat(laSqlResult[0]);
  finally
    laSqlResult.Free;
  end;
end;

// získá největší zakázku zaplánovanou na danou kapacitu
function getBiggestPlannedQuantity(pmContext: TNxContext; psCapacityID: string; pbAtyp: boolean): extended;
var
  laSqlResult: TStringList;
  lsField, lsIdSpecify: string;
begin
  Result := 0;
  if pbAtyp then
  begin
    lsField := 'x_kap_vyr_atyp';
    lsIdSpecify := 'x_planAtyp_id';
  end
  else
  begin
    lsField := 'x_kap_vyr_std';
    lsIdSpecify := 'x_plan_id';
  end;
  laSqlResult := TStringList.Create;
  try
    pmContext.SQLSelect('select bo.' + lsField
                        +#13#10'from busorders bo'
                        +#13#10'where (bo.' + lsIdSpecify + ' = ''' + psCapacityID + ''')'
                          +#13#10'and bo.hidden = ''N'''
                        +#13#10'where (bo.' + lsIdSpecify + ' = ''' + psCapacityID + ''')'
                    ,laSqlResult);
    if laSqlResult.Count <= 0 then exit;
    Result := StrToFloat(laSqlResult[0]);
  finally
    laSqlResult.Free;
  end;
end;

// zaplánuje zakázku
procedure planBusOrder(pmContext: TNxContext; psBusOrderID, psCapacityID: string; pbAbove, pbAtyp: boolean);
var
  lsAbove, lsLine: string;
  loObj: TNxCustomBusinessObject;
begin
  (*if pbAbove then lsAbove := 'A'
  else lsAbove := 'N';
  // nastavení přeplnění
  if pbAtyp then lsLine := #13#10'set x_nepretekatAtyp = ''' + lsAbove + ''''
  else lsLine := #13#10'set x_nepretekat = ''' + lsAbove + '''';
  pmContext.SQLExecute('update busorders'
                  +lsLine
                  +#13#10'where id = ''' + psBusOrderID +'''');

  // nastavení odkazu na kapacitu
  if pbAtyp then lsLine := #13#10'set x_planAtyp_id = ''' + psCapacityID + ''''
  else lsLine := #13#10'set x_plan_id = ''' + psCapacityID + '''';
  pmContext.SQLExecute('update busorders'
                  +lsLine
                  +#13#10'where id = ''' + psBusOrderID +'''');

  // nastavení stavu - S03 Zaplánováno na směnu
  pmContext.SQLExecute('update busorders'
                  +#13#10'set x_stav = ''3Q10000101'''
                  +#13#10'where id = ''' + psBusOrderID +''''); *)

  loObj := pmContext.GetObjectSpace.CreateObject(Class_BusOrder);
  try
    loObj.Load(psBusOrderID, nil);
    loObj.SetFieldValueAsBoolean('X_Nepretekat', pbAbove);
    
    if pbAtyp then lsLine := 'X_PlanAtyp_ID'
    else lsLine := 'X_Plan_ID';
    loObj.SetFieldValueAsString(lsLine, psCapacityID);

    loObj.SetFieldValueAsString('X_stav', '3Q10000101');

    if loObj.NeedSave then
      if loObj.Validate then
        loObj.Save;
  finally
    loObj.Free;
  end;

  loObj := pmContext.GetObjectSpace.CreateObject(Class_BusOrder);
  try
    loObj.Load(psBusOrderID, nil);
    sendEmailPlanInfo(pmContext, loObj, pbAtyp);
  finally
    loObj.Free;
  end;
end;

procedure sendEmailPlanInfo(pmContext: TNxContext; poObj: TNxCustomBusinessObject; pbAtyp: boolean);
var
  //liRelay: integer;
  ldDate: TDate;
  lsErr, lsAccId, lsToAddr, lsToAddr2, lsSubject, lsBody, lsCapField, lsSub: string;
  loCap: TNxCustomBusinessObject;
begin
  lsAccId := '';
  GetGlobalSettings(pmContext, 'EmailPlanBoFromAccount_ID', lsAccId);
  lsToAddr := getDivionEmail(pmContext, poObj.GetFieldValueAsString('Division_ID'));
  lsToAddr2 := '';
  GetGlobalSettings(pmContext, 'EmailPlanBoDefaultAddrAlways', lsToAddr2);
  if (lsToAddr = '') or (lsToAddr2 = 'A') then
  begin
    lsToAddr2 := '';
    GetGlobalSettings(pmContext, 'EmailPlanBoDefaultAddress', lsToAddr2)
  end
  else
  begin
    lsToAddr2 := '';
  end;

  lsSubject := '';
  GetGlobalSettings(pmContext, 'EmailPlanBoSubject', lsSubject);
  lsBody := '';
  GetGlobalSettings(pmContext, 'EmailPlanBoBody', lsBody);

  (*
    %CODE% - kód zakázky
    %NAME% - název zakázky
    %DATE% - datum, na které je zakázka zaplánována
    %RELAY% - směna, na kterou je zakázka zaplánována
    %DATESTORE% - datum naskladnění
  *)
  lsSubject:=ProvedSubstituci(lsSubject, 'CODE', poObj.GetFieldValueAsString('Code'));
  lsSubject:=ProvedSubstituci(lsSubject, 'NAME', poObj.GetFieldValueAsString('Name'));
  lsBody:=ProvedSubstituci(lsBody, 'CODE', poObj.GetFieldValueAsString('Code'));
  lsBody:=ProvedSubstituci(lsBody, 'NAME', poObj.GetFieldValueAsString('Name'));

  if pbAtyp then
  begin
    lsCapField := 'X_planAtyp_id';
  end
  else
  begin
    lsCapField := 'X_plan_id';
  end;
  loCap := poObj.GetMonikerForFieldCode(poObj.GetFieldCode(lsCapField)).BusinessObject;
  ldDate := loCap.GetFieldValueAsDateTime('X_datefrom');
  lsSubject:=ProvedSubstituci(lsSubject, 'DATE', DateToStr(ldDate));
  lsBody:=ProvedSubstituci(lsBody, 'DATE', DateToStr(ldDate));
  lsSubject:=ProvedSubstituci(lsSubject, 'RELAY', IntToStr(loCap.GetFieldValueAsInteger('X_RelayNr')));
  lsBody:=ProvedSubstituci(lsBody, 'RELAY', IntToStr(loCap.GetFieldValueAsInteger('X_RelayNr')));
  lsSub := getStoreDelaySub(pmContext, poObj.GetFieldValueAsString('Code'), ldDate, pbAtyp, poObj.GetFieldValueAsBoolean('X_express'));
  lsSubject:=ProvedSubstituci(lsSubject, 'DATESTORE', lsSub);
  lsBody:=ProvedSubstituci(lsBody, 'DATESTORE', lsSub);

  lsErr:=OdeslaniEmailu(pmContext,lsAccId,lsToAddr, lsToAddr2,lsSubject,lsBody);
  if (lsErr<>'') then
  begin
    ShowMessage('Upozornění:'#13#10'Došlo k validační chybě při odesílání informace o zaplánování:'+lsErr
      +#13#10'Zkontrolujte, zda máte správně vyplněny příslušné položky v globálním nastavení.'
    );
  end;
end;

function getDivionEmail(pmContext: TNxContext; psDivId: string): string;
var
  lsSql: string;
  laSql: TStringList;
begin
  Result := '';
  lsSql := 'select d.X_mail_notifikace_zak, a.email'
    + #13#10 + 'from addresses a'
      + #13#10 + 'join divisions d on d.address_id = a.id'
    + #13#10 + 'where d.id = ''' + psDivId + '''';
  laSql := TStringList.Create;
  try
    pmContext.SQLSelect(lsSql, laSql);
    if laSql.Count <= 0 then exit;
    laSql.Delimiter := ';';
    laSql.DelimitedText := laSql[0];
    Result := NxIifStr(Trim(laSql[0])<>'',trim(laSql[0]),trim(laSql[1]));
  finally
    laSql.Free;
  end;
end;

function OdeslaniEmailu(pmContext: TNxContext; pcEmailAccount_ID, pcTo, pcTo2, pcSubject, pcBody: String):string;
var
  laResult: TStrings;
  lmRecipients, lmAttachments: TNxCustomBusinessMonikerCollection;
  loEmailSent, loRecipient, loAttachment, loContent: TNxCustomBusinessObject;
  lcContent_ID: String;
  i: integer;
begin
  Result:='';
  laResult:=TStringList.Create;
  loEmailSent:=pmContext.GetObjectSpace.CreateObject(Class_EmailSent);
  try
    loEmailSent.New;
    loEmailSent.Prefill;
    //loEmailSent.SetFieldValueAsString('Firm_ID', pcFirm_ID);
    loEmailSent.SetFieldValueAsString('EmailAccount_ID', pcEmailAccount_ID);
    loEmailSent.SetFieldValueAsString('Subject', pcSubject);
    loEmailSent.SetFieldValueAsString('Body', pcBody);
    loEmailSent.SetFieldValueAsBoolean('AddSentIdent', false);

    lmRecipients:=loEmailSent.GetLoadedCollectionMonikerForFieldCode(loEmailSent.GetFieldCode('Recipients'));
    if pcTo <> '' then
    begin
      loRecipient:=lmRecipients.AddNewObject;
      loRecipient.SetFieldValueAsInteger('EmailType', 0);
      loRecipient.SetFieldValueAsString('Email', pcTo);
    end;
    if pcTo2 <> '' then
    begin
      loRecipient:=lmRecipients.AddNewObject;
      loRecipient.SetFieldValueAsInteger('EmailType', 0);
      loRecipient.SetFieldValueAsString('Email', pcTo2);
    end;

    loEmailSent.SetFieldValueAsInteger('SentState', 1);
    if not(loEmailSent.Validate) then begin
      loEmailSent.GetValidateErrors(laResult);
      for i:=0 to laResult.Count-1 do Result:=Result+#13#10+StringReplace(laResult[i],'=',': ',nil);
      exit;
    end;
    loEmailSent.Save;
  finally
    laResult.Free;
    loEmailSent.Free;
  end;
end;

function ProvedSubstituci(pcText, pcPromenna, pcHodnota: String): String;
begin
  Result:=StringReplace(pcText,'%'+pcPromenna+'%',pcHodnota,[rfReplaceAll,rfIgnoreCase]);
end;

procedure GridDayDblClick(Sender: TStringGrid);
var
  lbAtyp, lbFillAbove: boolean;
  liRelayNr: integer;
  lfPlan, lfCapacity, lfMaxRelayBOUnits, lfBusOrderUnits, lfCanAboveCapacity: extended;
  lsBusOrderID, lsCapacityID, lsGlobAbove, lsCondition: string;
  ldDate: TDate;
  lfForm, lfFormNew: TForm;
  lgProduction: TStringGrid;
  llLabel: TLabel;
  lbButtonStorno, lbButtonOK: TButton;
  lcCheck: TCheckBox;
begin
  lfForm:=FindForm(Sender);
  
  // zaplánování provádíme jen u výrobních zakázek
  if TPageControl(lfForm.FindComponent('Zakazky')).ActivePage.Name <> 'Vyr' then exit;

  if isNotAuthorized('X_NePlanujeZakazky') then
  begin
    NxShowSimpleMessage('Nemáte oprávnění plánovat zakázky!', lfForm);
    exit;
  end;

  lgProduction := TStringGrid(lfForm.FindComponent('GProduction'));
  if (gaGridProductionStateIDs[lgProduction.Row - lgProduction.FixedRows] <> csS25id)
    and (gaGridProductionStateIDs[lgProduction.Row - lgProduction.FixedRows] <> csS30id) then
  begin
    NxShowSimpleMessage('Zaplánovat/přeplánovat lze pouze zakázky ve stavech '
      + getStateCodeName (gmContext, csS25id) + ' nebo '
      + getStateCodeName (gmContext, csS30id) + '!', lfForm);
    exit;
  end;

  lfCapacity := getCapacityFromGridCell(Sender, Sender.Col, Sender.Row);
  if abs(lfCapacity) <= cMaxFloatErr then // nulová kapacita - nemusí mít id
  begin
    // nepovolím zaplánování
    NxShowSimpleMessage('Zvolená směna má nulovou kapacitu. Na směnu s nulovou kapacitou nelze nic zaplánovat.', lfForm);
    exit;
  end;

  liRelayNr := Sender.Row;
  if liRelayNr > 5 then
  begin
    liRelayNr := liRelayNr - 5;
    lbAtyp := true;
    if abs(StrToFloat(lgProduction.Cells(6, lgProduction.Row))) < cMaxFloatErr then
    begin
      NxShowSimpleMessage('Zakázka nelze na atypickou linku zaplánovat, protože pro tuto linku nemá výrobní kapacitu.', lfForm);
      exit;
    end;
  end
  else
  begin
    liRelayNr := liRelayNr - 2;
    lbAtyp := false;
    if abs(StrToFloat(lgProduction.Cells(5, lgProduction.Row))) < cMaxFloatErr then
    begin
      NxShowSimpleMessage('Zakázka nelze na standardní linku zaplánovat, protože pro tuto linku nemá výrobní kapacitu.', lfForm);
      exit;
    end;
  end;

  ldDate := getDateFromGridCol(Sender, Sender.Col);
  lsCapacityID := getCapacityID(gmContext, liRelayNr, ldDate); // id kapacity
  lsBusOrderID := gaGridProductionIDs[lgProduction.Row - lgProduction.FixedRows]; // id zakázky
  lfPlan := getPlanFromGridCell(Sender, Sender.Col, Sender.Row);
  lfBusOrderUnits := getBusOrderUnits(gmContext, lsBusOrderID, lbAtyp);
  
  if lfCapacity <= lfPlan then // kapacita je naplněna nebo přesažena
  begin
     // nejvyšší počet jednotek ze zakázak zaplánovaných na danou směnu
    lfMaxRelayBOUnits := getBiggestPlannedQuantity(gmContext, lsCapacityID, lbAtyp);
    if lfMaxRelayBOUnits < lfBusOrderUnits then // množství na nové zakázce je větší než množství na jakékoli zakázkce zaplánované na daný termín
    begin
      // nepovolím zaplánování
      NxShowSimpleMessage('Počet jednotek pro danou linku na zakázce, kterou chcete zaplánovat, je větší než množství na jakékoli zakázkce dříve zaplánované na danou směnu. Prosím zaplánujte zakázku jinam.', lfForm);
      exit;
    end;
  end;

  (* // ERR-76/2012, bod 3
  // zeptá se na zaplánování
  lfFormNew := TForm.Create(lfForm);
  with lfFormNew do
  begin
      ClientWidth:=cFldPosX2+cFldW+20+25;
      ClientHeight:=100;
      Width := 310;
      BorderStyle:=bsDialog;
      Left:=max(0,(Screen.Width-Width) div 2);
      Top := max(0, (Screen.Height - Height) div 2);
      Caption:='Zaplánování zakázky';
      BorderIcons:=nil;
      DoubleBuffered:=sDoubleBuff;
      Font.Name:=GetFormFont(Font.Name);
  end;
  
  llLabel := CreateLabelP(lfFormNew,lfFormNew,0,0,'Otazka',
    'Přejete si zaplánovat zakázku '
    + #13#10 + lgProduction.Cells(1, lgProduction.Row) + ' ' + lgProduction.Cells(2, lgProduction.Row)
    + #13#10 + ' na směnu ' + IntToStr(liRelayNr) + ' dne ' + DateToStr(ldDate) + '?');

  lbButtonStorno:=CreateButtonP(lfFormNew,lfFormNew,0,50,'BRozdelStorno','Ne','Zrušení zaplánování');
  lbButtonStorno.Width:=75;
  lbButtonStorno.Left := lfFormNew.ClientWidth div 2 + 5;
  lbButtonStorno.OnClick:=@BStornoClick;

  lbButtonOK:=CreateButtonP(lfFormNew,lfFormNew,0,50,'BRozdelOK','Ano','Potvrzení zaplánování');
  lbButtonOK.Width:=75;
  lbButtonOK.Left := lfFormNew.ClientWidth div 2 - 5 - lbButtonOK.Width;
  lbButtonOK.OnClick:=@BOKClick;

  if lfFormNew.ShowModal<>6 then exit;
  if Assigned(lfFormNew) then lfFormNew.Free; *)
  if NxMessageBox('Skutečně zaplánovat?',
    'Přejete si zaplánovat zakázku '
    + #13#10 + lgProduction.Cells(1, lgProduction.Row) + ' ' + lgProduction.Cells(2, lgProduction.Row)
    + #13#10 + ' na směnu ' + IntToStr(liRelayNr) + ' dne ' + DateToStr(ldDate) + '?',
    mdConfirm,mdbYesNo,0,0,false,FindForm(Sender))=mrNo then exit;

  // následující kód se provede po stisku ok
  lsGlobAbove := '';
  GetGlobalSettings(gmContext, 'PerCentMoreThanPlan', lsGlobAbove);
  lfCanAboveCapacity := 1 + StrToFloat(lsGlobAbove) * 0.01; // převod procent na jednotky
  lbFillAbove := false;  // příznak přeplnění
  if (lfCapacity < lfBusOrderUnits + lfPlan) // překročení kapacity
    and (lfCapacity * lfCanAboveCapacity > lfBusOrderUnits + lfPlan) then // nepřekročení maxima přeplnění
  begin
    (* // ERR-76/2012, bod 3
    lfFormNew := TForm.Create(lfForm);
    with lfFormNew do
    begin
        ClientWidth:=cFldPosX2+cFldW+20+25;
        ClientHeight:=100;
        Width := 310;
        BorderStyle:=bsDialog;
        Left:=max(0,(Screen.Width-Width) div 2);
        Top := max(0, (Screen.Height - Height) div 2);
        Caption:='Dotaz na přeplnění';
        BorderIcons:=nil;
        DoubleBuffered:=sDoubleBuff;
        Font.Name:=GetFormFont(Font.Name);
    end;

    llLabel := CreateLabelP(lfFormNew,lfFormNew,0,0,'OtazkaPreplneni',
      'Směnu je možno přeplnit.'
      + #13#10 + 'Přejete si směnu přeplnit?'
      + #13#10 + '(Pokud ne, zakázka se přelije na další směny.)');

    lbButtonStorno:=CreateButtonP(lfFormNew,lfFormNew,0,50,'BRozdelStorno','Ne','Přelití zakázky do dalších směn');
    lbButtonStorno.Width:=75;
    lbButtonStorno.Left := lfFormNew.ClientWidth div 2 + 5;
    lbButtonStorno.OnClick:=@BStornoClick;

    lbButtonOK:=CreateButtonP(lfFormNew,lfFormNew,0,50,'BRozdelOK','Ano','Přeplnění směny');
    lbButtonOK.Width:=75;
    lbButtonOK.Left := lfFormNew.ClientWidth div 2 - 5 - lbButtonOK.Width;
    lbButtonOK.OnClick:=@BOKClick;

    if lfFormNew.ShowModal = 6 then lbFillAbove := true;
    if Assigned(lfFormNew) then lfFormNew.Free;*)
    
    if NxMessageBox('Přeplnit směnu?',
      'Směnu je možno přeplnit.'
      + #13#10 + 'Přejete si směnu přeplnit?'
      + #13#10 + '(Pokud ne, zakázka se přelije na další směny.)',
      mdConfirm,mdbYesNo,0,0,false,FindForm(Sender)) = mrYes then lbFillAbove := true;
  end;
  
  TDateEdit(lfForm.FindComponent('DDateView')).Date := ldDate;

  planBusOrder(gmContext, lsBusOrderID, lsCapacityID, lbFillAbove, lbAtyp);
  MultiprintOnExecute(lfForm, lsBusOrderID, ldDate);

  fillCapacityGrids(gmContext, Sender, TStringGrid(lfForm.FindComponent('GWeek')));
  
  // znovunačtení gridů - aby zobrazily upravená data
  fillGridBusOrders(gmContext, TStringGrid(lfForm.FindComponent('GProduction')), false, createCondition(lfForm, TStringGrid(lfForm.FindComponent('GProduction'))));
end;

procedure GridDaySelect(Sender: TStringGrid; ACol, ARow: Longint; var CanSelect: Boolean);
var
  liRelayNr, i: integer;
  lsCondition, lsCondition2, lsCapacityID: string;
  ldDate: TDate;
  lfForm: TForm;
  lgProductionPlan: TStringGrid;
begin
  if Arow < Sender.FixedRows then exit;
  if ACol < Sender.FixedCols then exit;
  //if ACol mod 2 = 0 then ACol := ACol + 1;
  
  lfForm:=FindForm(Sender);
  
  // změna zobrazení záložky Zaplánováno na vybranou směnu
  lgProductionPlan := TStringGrid(lfForm.FindComponent('GProductionPlan'));
  lsCondition := '((bo.x_stav = ''3Q10000101'') or (bo.x_stav = ''1B00000101''))';
  liRelayNr := ARow;
  if liRelayNr > 5 then
  begin
    lsCondition := lsCondition + ' and (bo.x_kap_vyr_atyp > 0)'; // and (x_planAtyp_id';
    liRelayNr := liRelayNr - 5;
  end
  else
  begin
    lsCondition := lsCondition + ' and (bo.x_kap_vyr_std > 0)'; // and (x_plan_id';
    liRelayNr := liRelayNr - 2;
  end;
  //ldDate := getDateFromGridCol(Sender, ACol);
  //lsCapacityID := getCapacityID(gmContext, liRelayNr, ldDate); // id kapacity
  //lsCondition := lsCondition + ' = ''' + lsCapacityID + ''')';
  
  lsCondition2 := 'bo.id = ''''';
  for i := 0 to gaShowPlanBoId.Count - 1 do
  begin
    if gaShowPlanCapRow[i] <> ARow then continue;
    if gaShowPlanCapCol[i] <> ACol then continue;
    
    lsCondition2 := lsCondition2 + ' or bo.id = ''' + gaShowPlanBoId[i] + '''';
  end;
  
  lsCondition := lsCondition + ' and (' + lsCondition2 + ')';

  fillGridBusOrders(gmContext, lgProductionPlan, false, lsCondition);
  
  // změna zobrazení záložky Zakázky na zvolenou směnu
  lgProductionPlan := TStringGrid(lfForm.FindComponent('GProductionActPlan'));
  //lsCondition := '(bo.x_typ_zakazky = 2)';
  liRelayNr := ARow;
  if liRelayNr > 5 then
  begin
    liRelayNr := liRelayNr - 5;
    lsCondition := '((bo.x_typ_zakazky = 2 and dCapAtyp.x_dateFrom = '
      + IntToStr(trunc(getDateFromGridCol(Sender, ACol)))
      + ' and dCapAtyp.X_RelayNr = ' + IntToStr(liRelayNr)
      + ' and (bo.x_kap_vyr_atyp > 0)) or (bo.x_typ_zakazky = 1 and bo.PlannedEndDate$DATE = '
      + IntToStr(trunc(getDateFromGridCol(Sender, ACol)))
      + ' and bo.X_profil <> '' '' and not(bo.X_profil is null) and ' + csQuantityCondAtyp + '))'; // and (x_planAtyp_id';
  end
  else
  begin
    liRelayNr := liRelayNr - 2;
    lsCondition := '((bo.x_typ_zakazky = 2 and dCap.x_dateFrom = '
      + IntToStr(trunc(getDateFromGridCol(Sender, ACol)))
      + ' and dCap.X_RelayNr = ' + IntToStr(liRelayNr)
      + ' and (bo.x_kap_vyr_std > 0)) or (bo.x_typ_zakazky = 1 and bo.PlannedEndDate$DATE = '
      + IntToStr(trunc(getDateFromGridCol(Sender, ACol)))
      + ' and bo.X_profil <> '' '' and not(bo.X_profil is null) and ' + csQuantityCondStd + '))'; // and (x_plan_id';
  end;
  //ldDate := getDateFromGridCol(Sender, ACol);
  //lsCapacityID := getCapacityID(gmContext, liRelayNr, ldDate); // id kapacity
  //lsCondition := lsCondition + ' = ''' + lsCapacityID + ''')';

  fillGridBusOrders(gmContext, lgProductionPlan, false, lsCondition);
end;

procedure GridWeekSelect(Sender: TStringGrid; ACol, ARow: Longint; var CanSelect: Boolean);
var
  liRelayNr, i: integer;
  lsCondition, lsCondition2: string;
  ldDate: TDate;
  lfForm: TForm;
  lgProductionPlan, lgDay: TStringGrid;
begin
  if Arow < Sender.FixedRows then exit;
  if ACol < Sender.FixedCols then exit;

  lfForm:=FindForm(Sender);
  lgProductionPlan := TStringGrid(lfForm.FindComponent('GProductionPlan'));
  lgDay := TStringGrid(lfForm.FindComponent('GDay'));

  lsCondition := '((bo.x_stav = ''3Q10000101'') or (bo.x_stav = ''1B00000101''))';
  liRelayNr := ARow;
  if liRelayNr > 5 then
  begin
    liRelayNr := liRelayNr - 5;
    lsCondition := lsCondition + ' and (bo.x_kap_vyr_atyp > 0)';
      // and (dCapAtyp.x_RelayNr = ' + IntToStr(liRelayNr)
      // + ') and (dCapAtyp.X_datefrom >= '
      // + FloatToStr(getDateFromGridWeekCol(Sender, ACol))  // začátek týdne
      // + ') and (dCapAtyp.X_datefrom <= '
      // + FloatToStr(getDateFromGridWeekCol(Sender, ACol) + 6) + ')'; // konec týdne
  end
  else
  begin
    liRelayNr := liRelayNr - 2;
    lsCondition := lsCondition + ' and (bo.x_kap_vyr_std > 0)';
      // and (dCap.x_RelayNr = ' + IntToStr(liRelayNr)
      // + ')and (dCap.X_datefrom >= '
      // + FloatToStr(getDateFromGridWeekCol(Sender, ACol))  // začátek týdne
      // + ') and (dCap.X_datefrom <= ' + FloatToStr(getDateFromGridWeekCol(Sender, ACol) + 6) + ')'; // konec týdne
  end;
  
  lsCondition2 := 'bo.id = ''''';
  for i := 0 to gaShowPlanBoId.Count - 1 do
  begin
    if gaShowPlanCapRow[i] <> ARow then continue;
    
    // odkazy na neplatné sloupce
    //if gaShowPlanCapCol[i] <> ACol then continue;
    if (gaShowPlanCapCol[i] < Sender.FixedCols)
      or (gaShowPlanCapCol[i] >= Sender.ColCount) then
        continue;
      
    ldDate := getDateFromGridCol(lgDay, gaShowPlanCapCol[i]);
    if (ldDate < getDateFromGridWeekCol(Sender, ACol))
      or (ldDate > getDateFromGridWeekCol(Sender, ACol) + 6) then
      continue;

    lsCondition2 := lsCondition2 + ' or bo.id = ''' + gaShowPlanBoId[i] + '''';
  end;

  lsCondition := lsCondition + ' and (' + lsCondition2 + ')';

  fillGridBusOrders(gmContext, lgProductionPlan, false, lsCondition);
  
  lgProductionPlan := TStringGrid(lfForm.FindComponent('GProductionActPlan'));

  //lsCondition := '((bo.x_stav = ''3Q10000101'') or (bo.x_stav = ''1B00000101''))';
  liRelayNr := ARow;
  if liRelayNr > 5 then
  begin
    liRelayNr := liRelayNr - 5;
    lsCondition := '((bo.x_typ_zakazky = 2 and dCapAtyp.x_dateFrom >= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)))
      + ' and dCapAtyp.x_dateFrom <= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)) + 6)
      + ' and dCapAtyp.X_RelayNr = ' + IntToStr(liRelayNr)
      + ' and (bo.x_kap_vyr_atyp > 0)) or (bo.x_typ_zakazky = 1 and bo.PlannedEndDate$DATE >= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)))
      + ' and bo.PlannedEndDate$DATE <= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)) + 6)
      + ' and bo.X_profil <> '' '' and not(bo.X_profil is null) and ' + csQuantityCondAtyp + '))'; // and (x_planAtyp_id';
  end
  else
  begin
    liRelayNr := liRelayNr - 2;
    lsCondition := '((bo.x_typ_zakazky = 2 and dCap.x_dateFrom >= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)))
      + ' and dCap.x_dateFrom <= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)) + 6)
      + ' and dCap.X_RelayNr = ' + IntToStr(liRelayNr)
      + ' and (bo.x_kap_vyr_std > 0)) or (bo.x_typ_zakazky = 1 and bo.PlannedEndDate$DATE >= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)))
      + ' and bo.PlannedEndDate$DATE <= '
      + IntToStr(trunc(getDateFromGridWeekCol(Sender, ACol)) + 6)
      + ' and bo.X_profil <> '' '' and not(bo.X_profil is null) and ' + csQuantityCondStd + '))'; // and (x_planAtyp_id';
  end;

  fillGridBusOrders(gmContext, lgProductionPlan, false, lsCondition);
end;

(*// získá obsah číselníku stavů
function getAllStates(pmContext: TNxContext): TStringList;
begin
  Result := TStringList.Create;
  pmContext.SQLSelect('select code, name'
                        +#13#10'from defrolldata'
                        +#13#10'where clsid=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'order by code'
                  ,Result);
end;     *)

// získá obsah číselníku podtypů zakázek
function getSubBusOrderTypes(pmContext: TNxContext): TStringList;
begin
  Result := TStringList.Create;
  pmContext.SQLSelect('select code, name, X_CopyFile'
                        +#13#10'from defrolldata'
                        +#13#10'where clsid=''I4W1NZ3IIU5OZHRVFPGGXLOVJ4'''
                        +#13#10'order by code, name'
                  ,Result);
end;

// získá šířku nejdelšího textu ve sloupci gridu mimo ignorovaných řádků
function getGridColMaxTextWidth(pgGrid: TStringGrid; piColNr, piIgnoredFirstRows: integer): integer;
var
  i: integer;
begin
  Result := 0;
  for i := piIgnoredFirstRows to pgGrid.RowCount-1 do
  begin
    Result := Max(Result, pgGrid.Canvas.TextWidth(pgGrid.Cells[piColNr, i]));
  end;
end;

// nastaví šířku sloupců gridu
// každý sloupec bude mít takovou šířku podle seznamu psColWidths
// pokud bude v psColWidths chyba, aby se do něj vlezl jeho nejdelší text
procedure setGridColsWidth(var pgGrid: TStringGrid; psColWidths: string);
var
  i: integer;
  laList: TStringList;
begin
  laList := TStringList.Create;
  try
    laList.Delimiter := ';';
    laList.DelimitedText := psColWidths;
    for i := 0 to min(laList.Count, pgGrid.ColCount) - 1 do
    begin
      pgGrid.ColWidths[i] := StrToIntDef(laList[i], 0);
      if pgGrid.ColWidths[i] <= 0 then
        pgGrid.ColWidths[i] := getGridColMaxTextWidth(pgGrid, i, 0) + 10;
    end;
  finally
    laList.Free;
  end;

  for i := i + 1 to pgGrid.ColCount-1 do
  begin
    pgGrid.ColWidths[i] := getGridColMaxTextWidth(pgGrid, i, 0) + 10;
  end;
end;

(*// nastaví šířku sloupců gridu
// sloupce stejného určení budou mít stejnou šířku
procedure setCapacityGridColsWidth(var pgGrid: TStringGrid);
var
  i, liMaxGroupTextWidth: integer;
begin
  // první (fixní) sloupce řešíme samostatně
  for i := 0 to 1 do
  begin
    pgGrid.ColWidths[i] := getGridColMaxTextWidth(pgGrid, i, 1) + 10;
  end;
  
  // sloupce se sudým indexem řešíme samostatně
  i := 2; liMaxGroupTextWidth := 0;
  while i < pgGrid.ColCount do // nejprve získáme maximální šířku z celé skupiny sloupců
  begin
    liMaxGroupTextWidth := max(liMaxGroupTextWidth, getGridColMaxTextWidth(pgGrid, i, 1));
    i := i + 2;
  end;
  i := 2;
  while i < pgGrid.ColCount do // poté v jednotlivých sloupcích skupiny šířku nastavíme
  begin
    pgGrid.ColWidths[i] := liMaxGroupTextWidth + 10;
    i := i + 2;
  end;
  
  // sloupce s lichým indexem řešíme sapoOStatně
  i := 3; liMaxGroupTextWidth := 0;
  while i < pgGrid.ColCount do // nejprve získáme maximální šířku z celé skupiny sloupců
  begin
    liMaxGroupTextWidth := max(liMaxGroupTextWidth, getGridColMaxTextWidth(pgGrid, i, 1));
    i := i + 2;
  end;
  i := 3;
  while i < pgGrid.ColCount do // poté v jednotlivých sloupcích skupiny šířku nastavíme
  begin
    pgGrid.ColWidths[i] := liMaxGroupTextWidth + 10;
    i := i + 2;
  end;
end;*)

// nastaví šířku sloupců gridu
// sloupce stejného určení NEbudou mít stejnou šířku
procedure setCapacityGridColsWidth(var pgGrid: TStringGrid);
var
  i: integer;
begin
  pgGrid.DefaultColWidth := ciCapColWidth;

  for i := 0 to pgGrid.FixedCols - 1 do
  begin
    pgGrid.ColWidths[i] := getGridColMaxTextWidth(pgGrid, i, 0);
  end;
  
  (*for i := pgGrid.FixedCols to pgGrid.ColCount - 1 do
  begin
    pgGrid.ColWidths[i] := ciCapColWidth;
  end;*)
end;

// nastaví vykreslení buňky gridu
procedure GridDrawCell(Sender: TStringGrid; ACol, ARow: Longint; Left, Top, Right, Bottom: Integer; State: TGridDrawState);
var
  i, j, typ, POStyp, l, w, dataRow, dy, dx, x, y, aLeft, aRight, aTop, aBottom, rep, cType: integer;
  str, Value: string;
  lfPlan, lfReserve, lfFree, lfDone, lfTotal: extended;
  lcPlan, lcReserve, lcFree, lcDone, lcMore: TColor;
  laList: TStringList;
begin
  Sender.Canvas.Font.Style:=nil;
  Value:=Sender.Cells[ACol,ARow];

  Sender.Canvas.Pen.Style:=psSolid;
  Sender.Canvas.Font.Color:=clBlack;
  Sender.Canvas.Brush.Color:=clWhite;
  Sender.Canvas.Brush.Style:=bsSolid;
  
  if (ARow < Sender.FixedRows) or (ACol < Sender.FixedCols) then // hlavičkové řádky a sloupce
  begin
    aLeft:=Left;aRight:=Right;dy:=0;

    x:=aCol;y:=aRow;
    while x>=1 do
    begin
      if Sender.Cells[x-1,y]<>Value then break;
      x:=x-1;
      aLeft:=aLeft-Sender.ColWidths[x]-Sender.GridLineWidth;
    end;
    while (y>=1) and (Sender.Cells[x,y-1]=Value) do
    begin
      if Sender.Cells[x,y-1]<>Value then break;
      y:=y-1;
      dy:=dy-Sender.RowHeights[y]-Sender.GridLineWidth;
    end;

    x:=aCol;y:=aRow;
    while (x<(Sender.ColCount-1)) do
    begin
      if Sender.Cells[x+1,y]<>Value then break;
      x:=x+1;
      aRight:=aRight+Sender.ColWidths[x]+Sender.GridLineWidth;
    end;
    while y<(Sender.RowCount-1) do
    begin
      if Sender.Cells[x,y+1]<>Value then break;
      y:=y+1;
      dy:=dy+Sender.RowHeights[y]+Sender.GridLineWidth;
    end;

    w:=Sender.Canvas.TextWidth(Value);
    l:=(aRight-aLeft-1-w) div 2+aLeft;
    x:=Left;y:=Top;
    if ACol>=1 then if Sender.Cells[ACol-1,ARow]=Value then x:=x-2;
    if ARow>=1 then if Sender.Cells[ACol,ARow-1]=Value then y:=y-2;

    if dy<0 then dy:=dy-1;

    (*if Value = 'Standardní' then Sender.Canvas.Brush.Color:=clWhite
    else if Value = 'Atypická' then Sender.Canvas.Brush.Color:=clYellow
    else*) Sender.Canvas.Brush.Color:=Sender.FixedColor;
    
    Sender.Canvas.FillRect(x,y,Right,Bottom);
    Sender.Canvas.TextRect(x,y,Right,Bottom,l,Top+2+(dy div 2),Value);
  end
  else
  begin
    if   (Sender.Name = 'GProduction'    )
      or (Sender.Name = 'GProductionPlan')
      or (Sender.Name = 'GProductionActPlan')
      or (Sender.Name = 'GBussiness'     ) then
    begin
      if Sender.Name = 'GBussiness' then
      begin
        laList := gaGridBussinessStateIDs;
        if Sender.Cells[7, ARow] = 'Ano' then
          Sender.Canvas.Font.Style := [fsBold];
      end
      else if Sender.Name = 'GProduction' then
        laList := gaGridProductionStateIDs
      else if Sender.Name = 'GProductionPlan' then
        laList := gaGridProductionPlanStateIDs
      else //if Sender.Name = 'GProductionActPlan' then
        laList := gaGridProductionActPlanStateIDs;

      (*if Sender.Row = ARow then
        Sender.Canvas.Brush.Color:=$00FF4F4F
      else*)
      if laList.Count <= 0 then
        Sender.Canvas.Brush.Color:= clWhite
      else if laList[ARow - Sender.FixedRows] = csS35id then
        Sender.Canvas.Brush.Color:= csS35color
      else if laList[ARow - Sender.FixedRows] = csS30id then
        Sender.Canvas.Brush.Color:= csS30color
      else if laList[ARow - Sender.FixedRows] = csS25id then
        Sender.Canvas.Brush.Color:= csS25color
      else if laList[ARow - Sender.FixedRows] = csS22id then
        Sender.Canvas.Brush.Color:= csS22color
      else if laList[ARow - Sender.FixedRows] = csS20id then
        Sender.Canvas.Brush.Color:= csS20color
      else if laList[ARow - Sender.FixedRows] = csS15id then
        Sender.Canvas.Brush.Color:= csS15color
      else if laList[ARow - Sender.FixedRows] = csS10id then
        Sender.Canvas.Brush.Color:= csS10color;
      Sender.Canvas.FillRect(Left,Top,Right,Bottom);
      
      Sender.Canvas.Brush.Color := clBlack;
      if Sender.Row = ARow then
      begin
        Sender.Canvas.FillRect(Left, Bottom - 2, Right, Bottom);
        Sender.Canvas.FillRect(Left, Top, Right, Top + 2);
        Sender.Canvas.FillRect(Left, Top, Left + 2, Bottom);
        Sender.Canvas.FillRect(Right - 2, Top, Right, Bottom);
      end;
    end
    else // kapacitní gridy
    begin
      (*if (Sender.Row = ARow) and (Sender.Col = ACol) then
      begin
        Sender.Canvas.Brush.Color:=$00FF4F4F;
        Sender.Canvas.FillRect(Left,Top,Right,Bottom);
      end
      else if (ACol and 1) = 0 then
      begin
        //if Sender.Cells[0, ARow] = 'Atypická' then
        //  Sender.Canvas.Brush.Color:=clYellow;
        //Sender.Canvas.FillRect(Left,Top,Right,Bottom);
      end
      else
      begin*)
        if isCellToHighlight(Sender, ACol, Arow) then
        begin
          lcPlan := $00CDCD;
          lcReserve := $008B8B00;
          lcFree := $00a0a0a0;
          //lcFreeAtyp := $0000a0a0;
          lcDone := $008B00;
          lcMore := $001a1a8b;
          Sender.Canvas.Font.Style := [fsBold];
          //Sender.Canvas.Brush.Color:=clFuchsia;
          //Sender.LeftCol := ACol; // asi není dobrý nápad
          //Sender.Canvas.FillRect(Left,Top,Right,Bottom);
        end
        else
        begin
          lcPlan := csS30color; // clYellow   255 255 0 00ffff
          lcReserve := csS10color; // clAqua 	0 255 255 ffff00
          lcFree := $ffffff;
          //lcFreeAtyp := $0000ffff;
          lcDone := csS35color; // clLime  0 255 0 00ff00
          lcMore := $003F3FFF;
        end;
        
        i := Pos('+', Value);
        lfReserve := negativeToZero(StrToFloatDef(Copy(Value, 1, i-1), 0));
        
        str := Copy(Value, i+1, 100);
        i := Pos('+', str);
        lfPlan := negativeToZero(StrToFloatDef(Copy(str, 1, i-1), 0));
        
        str := Copy(str, i+1, 100);
        i := Pos(' ', str);
        lfDone := negativeToZero(StrToFloatDef(Copy(str, 1, i-1), 0));
        
        str := Copy(str, i+1, 100);
        str := StringReplace(str, ' ', '', [rfReplaceAll]);
        i := Pos('/', str);
        lfFree := StrToFloatDef(Copy(str, 1, i-1), 0);
        
        lfTotal := lfDone + lfPlan + lfReserve + abs(lfFree);
        if lfTotal <= cMaxFloatErr then
        begin
          lfFree := 1;
          lfTotal := 1;
        end;
        
        if lfDone > cMaxFloatErr then
        begin
          Sender.Canvas.Brush.Color := lcDone;
          Sender.Canvas.FillRect(Left,Top, Left + round((Right-Left) * lfDone/lfTotal),Bottom);
        end;

        if lfPlan > cMaxFloatErr then
        begin
          Sender.Canvas.Brush.Color := lcPlan;
          Sender.Canvas.FillRect(Left + round((Right-Left) * lfDone/lfTotal),Top,
                                 Left + round((Right-Left) * (lfDone + lfPlan)/lfTotal),Bottom);
        end;

        if lfReserve > cMaxFloatErr then
        begin
          Sender.Canvas.Brush.Color := lcReserve;
          Sender.Canvas.FillRect(Left + round((Right-Left) * (lfDone + lfPlan)/lfTotal),Top,
                                  Left + round((Right-Left) * (lfDone + lfPlan + lfReserve)/lfTotal),Bottom);
        end;

        if abs(lfFree) > cMaxFloatErr then
        begin
          if lfFree < 0 then Sender.Canvas.Brush.Color := lcMore
          //else if ARow >= 6 then Sender.Canvas.Brush.Color := lcFreeAtyp
          else Sender.Canvas.Brush.Color := lcFree;
          Sender.Canvas.FillRect(Left + round((Right-Left) * (lfDone + lfPlan + lfReserve)/lfTotal),Top,
                                  Right, Bottom);
        end;
      //end;
      
      Sender.Canvas.Brush.Color := clBlack;
      if (Sender.Row = ARow) and (Sender.Col = ACol) then
      begin
        Sender.Canvas.FillRect(Left, Bottom - 2, Right, Bottom);
        Sender.Canvas.FillRect(Left, Top, Right, Top + 2);
        Sender.Canvas.FillRect(Left, Top, Left + 2, Bottom);
        Sender.Canvas.FillRect(Right - 2, Top, Right, Bottom);
      end
      else if ARow = 5 then
      begin
        Sender.Canvas.FillRect(Left, Bottom-1, Right, Bottom);
      end
      else if ARow = 6 then
      begin
        Sender.Canvas.FillRect(Left, Top, Right, Top + 1);
      end;
    end;
    Sender.Canvas.Brush.Style := bsClear;
    Sender.Canvas.TextRect(Left,Top,Right,Bottom,Left+1,Top+2,Value);
    Sender.Canvas.Brush.Style := bsSolid;
  end;
end;

// převede záporné číslo na 0
function negativeToZero(pfNr: extended): extended;
begin // max(pfNr, 0)
  if pfNr < 0 then Result := 0
  else Result := pfNr;
end;

// pomocná funkce pro getMinDateOfSqlRecords
function getMinDateOfTwoRecords(psTempRes: string; paValue: TStringList): string;
begin
  if paValue.Count > 0 then
  begin // položka s datumem existuje
    if psTempRes <> '0' then
    begin // výsledkem již je konkrétní datum
      if StrToFloat(psTempRes) < StrToFloat(paValue[0]) then Result := psTempRes
      else Result := paValue[0];
    end // výsledek je prázdný
    else Result := paValue[0];
  end
  else Result := psTempRes; // chybí některé položky
end;

// pomocná funkce pro fillCapacityGrids
function getMinDateOfSqlRecords(pa1, pa2, pa3, pa4, pa5, pa6, pa7: TStringList): string;
begin
  Result := '0';
  Result := getMinDateOfTwoRecords(Result, pa1);
  Result := getMinDateOfTwoRecords(Result, pa2);
  Result := getMinDateOfTwoRecords(Result, pa3);
  Result := getMinDateOfTwoRecords(Result, pa4);
  Result := getMinDateOfTwoRecords(Result, pa5);
  Result := getMinDateOfTwoRecords(Result, pa6);
  Result := getMinDateOfTwoRecords(Result, pa7);
end;

// pomocná funkce pro fillCapacityGrids
// vrací odečítané položky od rezervy
function getReserveMinus(pmContext: TNxContext; psID: string): TStringList;
var
  laSqlResult: TStringList;
begin
  Result := TStringList.Create;
  laSqlResult := TStringList.Create;
  try
    pmContext.SQLSelect('select sum(bo.x_kap_vyr_std)'
                        +#13#10'from busorders bo'
                          //+#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (bo.X_typ_zakazky = 2) and (bo.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_stav = ''3Q10000101'' or bo.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                          +#13#10'and (bo.x_plan_id <> ''0000000000'')' // --zaplánováno na směnu nebo vyrobeno
                          //+#13#10'and (bo.x_smena > 0) and (bo.x_smena <= 3)' // -- směna je správně zadána
                          //+#13#10'and (bo.x_datummontaze > 0)' // -- je správně zadáno
                          +#13#10'and (bo.parent_id = ''' + psID + ''')'
                        +#13#10'group by bo.parent_id'
                    ,laSqlResult);
    if laSqlResult.Count < 1 then Result.Add('0')
    else Result.Add(laSqlResult[0]);
    
    pmContext.SQLSelect('select sum(bo.x_kap_vyr_atyp)'
                        +#13#10'from busorders bo'
                          //+#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (bo.X_typ_zakazky = 2) and (bo.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_stav = ''3Q10000101'' or bo.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                          +#13#10'and (bo.x_planAtyp_id <> ''0000000000'')' // --zaplánováno na směnu nebo vyrobeno
                          //+#13#10'and (bo.x_smena > 0) and (bo.x_smena <= 3)' // -- směna je správně zadána
                          //+#13#10'and (bo.x_datummontaze > 0)' // -- je správně zadáno
                          +#13#10'and (bo.parent_id = ''' + psID + ''')'
                        +#13#10'group by bo.parent_id'
                    ,laSqlResult);
    if laSqlResult.Count < 1 then Result.Add('0')
    else Result.Add(laSqlResult[0]);
  finally
    laSqlResult.Free;
  end;
end;

// zkontroluje paSqlResultRelay a podle nej prislusnym zpusobem nastavi paTemp
procedure setTemp(i: integer; paSqlResultRelay: TStringList; var paTemp: TStringList);
begin
  if (i < paSqlResultRelay.Count) and (i>=0) then
    paTemp.DelimitedText:=paSqlResultRelay[i]
  else
    paTemp.Clear;
end;

(*// naplní kapacitní denní grid z databáze
// původní verze
procedure fillCapacityGrids(pmContext: TNxContext; var pgGrid: TStringGrid; var pgGridWeek: TStringGrid);
var
  // proměnné končící na číslo se vážou ke směně s daným číslem
  i1, i2, i3, iPlan, iReserve, j, liActCol, liActColWeek: integer;
  lfReserveStd, lfReserveAtyp,
    lfFreeStd, lfFreeAtyp,
    lfInsertStd, lfInsertAtyp: extended;
  lsUvolneno, lsDate: string;
  laSqlResultRelay1, laSqlResultRelay2, laSqlResultRelay3,
    laSqlResultRelayPlan, laSqlResultRelayReserve, laSqlResultReserveMinus,
    laTemp1, laTemp2, laTemp3, laTempPlan, laTempReserve, laTempAct: TStringList;
  lcColor: TColor;
  ldDate, ldMonday, ldSunday: TDate;
  // pole pro týdenní součty - 3 směny * 2 linky, plněný grid má dva rezervované řádky
  laWeekSummary, // součet kapacit
    laWeekSummaryPlan, // součet plánů
    laWeekSummaryReserve: array[2..7] of extended; // součet rezerv
    // laWeekSummaryFree: array[2..7] of extended;// součet volných kapacit není třeba, snadnější je jej dopočíst
begin
  laSqlResultRelay1 := TStringList.Create;
  laSqlResultRelay2 := TStringList.Create;
  laSqlResultRelay3 := TStringList.Create;
  laSqlResultRelayPlan := TStringList.Create;
  laSqlResultRelayReserve := TStringList.Create;
  try
    // kapacity 1. směny
    pmContext.SQLSelect('SELECT x_dateFrom, x_capacity, x_capacity_atyp, x_relayNr'
                      +#13#10'FROM DefrollData'
                      +#13#10'WHERE (CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'')'
                        +#13#10'and (X_relayNr=1)'
                      +#13#10'order by x_dateFrom'
                  ,laSqlResultRelay1);

    // kapacity 2. směny
    pmContext.SQLSelect('SELECT x_dateFrom, x_capacity, x_capacity_atyp, x_relayNr'
                      +#13#10'FROM DefrollData'
                      +#13#10'WHERE (CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'')'
                        +#13#10'and (X_relayNr=2)'
                      +#13#10'order by x_dateFrom'
                  ,laSqlResultRelay2);
                  
    // kapacity 3. směny
    pmContext.SQLSelect('SELECT x_dateFrom, x_capacity, x_capacity_atyp, x_relayNr'
                      +#13#10'FROM DefrollData'
                      +#13#10'WHERE (CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'')'
                         +#13#10'and (X_relayNr=3)'
                      +#13#10'order by x_dateFrom'
                  ,laSqlResultRelay3);

    // správně zaplánované výrobní zakázky
    pmContext.SQLSelect('select bo.x_datummontaze, bo.x_smena, sum(bo.x_kap_vyr_std), sum(bo.x_kap_vyr_atyp)' //--, bo.code, bo.name, bo.date$DATE, bo.closingDate$DATE -- kód, název, datum zahájení, datum uzavření
                        +#13#10'from busorders bo'
                          +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (d.code = ''S03'' or d.code = ''S04'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_smena > 0) and (bo.x_smena <= 3)' //-- směna je správně zadána
                          +#13#10'and (bo.x_datummontaze > 0)' //-- datum správně zadáno
                        +#13#10'group by bo.x_datummontaze, bo.x_smena'
                        +#13#10'order by bo.x_datummontaze, bo.x_smena'
                  ,laSqlResultRelayPlan);

    // správně zadané obchodní zakázky
    pmContext.SQLSelect('select bo.x_datummontaze, bo.id, sum(bo.x_kap_vyr_std), sum(bo.x_kap_vyr_atyp)' //--, bo.code, bo.name, bo.date$DATE, bo.closingDate$DATE -- kód, název, datum zahájení, datum uzavření
                        +#13#10'from busorders bo'
                        +#13#10'where (bo.X_typ_zakazky = 1)' //-- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_datummontaze > 0)' //-- je správně zadáno
                        +#13#10'group by bo.x_datummontaze, bo.id'
                        +#13#10'having sum(bo.x_kap_vyr_std) > 0'
                          +#13#10'or sum(bo.x_kap_vyr_atyp) > 0'
                        +#13#10'order by bo.x_datummontaze, bo.id'
                  ,laSqlResultRelayReserve);

    with pgGridWeek do
    begin
      RowCount:=8;
      ColCount:=4; // 2 fixed + 2 prázdné
      FixedCols:=2;
      FixedRows:=2;

      Cells(0, 0) := 'Týden';
      Cells(1, 0) := 'Týden';

      Cells(0, 1) := 'Linka';
      Cells(1, 1) := 'Směna';

      for i1:= 2 to 4 do Cells(0, i1) := 'Standardní';
      for i1:= 5 to 7 do Cells(0, i1) := 'Atypická';
      Cells(1, 2) := '1';
      Cells(1, 3) := '2';
      Cells(1, 4) := '3';
      Cells(1, 5) := '1';
      Cells(1, 6) := '2';
      Cells(1, 7) := '3';
      
      Height := RowCount * (DefaultRowHeight+GridLineWidth) + 20;
    end;

    with pgGrid do
    begin
      FixedCols:=2;
      RowCount:=8;
      FixedRows:=2;
      ColCount := 4; // fixed sloupce + 2 prázdné
      
      Cells(0, 0) := 'Den';
      Cells(1, 0) := 'Den';
      Cells(0, 1) := 'Linka';
      Cells(1, 1) := 'Směna';
      
      for i1:= 2 to 4 do Cells(0, i1) := 'Standardní';
      for i1:= 5 to 7 do Cells(0, i1) := 'Atypická';
      Cells(1, 2) := '1';
      Cells(1, 3) := '2';
      Cells(1, 4) := '3';
      Cells(1, 5) := '1';
      Cells(1, 6) := '2';
      Cells(1, 7) := '3';

      laTemp1 := TStringList.Create;
      laTemp1.Delimiter:=';';
      laTemp2 := TStringList.Create;
      laTemp2.Delimiter:=';';
      laTemp3 := TStringList.Create;
      laTemp3.Delimiter:=';';
      laTempPlan := TStringList.Create;
      laTempPlan.Delimiter:=';';
      laTempReserve := TStringList.Create;
      laTempReserve.Delimiter:=';';
      try
        i1 := 0; i2 := 0; i3 := 0; iPlan := 0; iReserve := 0;
        liActCol := 2; liActColWeek := 2;
        ldMonday := 0; ldSunday := 0;
        
        // cyklus prochází všechna data v kapacitách a ukládá je do gridů
        while (i1 < laSqlResultRelay1.Count)
          or (i2 < laSqlResultRelay2.Count)
          or (i3 < laSqlResultRelay3.Count)
          or (iPlan < laSqlResultRelayPlan.Count)
          or (iReserve < laSqlResultRelayReserve.Count) do
        begin
          if liActCol > 2 then ColCount := ColCount + 2;

          setTemp(i1, laSqlResultRelay1, laTemp1);
          setTemp(i2, laSqlResultRelay2, laTemp2);
          setTemp(i3, laSqlResultRelay3, laTemp3);
          setTemp(iPlan, laSqlResultRelayPlan, laTempPlan);
          setTemp(iReserve, laSqlResultRelayReserve, laTempReserve);

          lsDate := getMinDateOfSqlRecords(laTemp1, laTemp2, laTemp3, laTempPlan, laTempReserve);

          ldDate := StrToFloat(lsDate);
          if (ldDate > ldSunday) then // jsme v dalším týdnu
          begin
            // uložíme předchozí týden
            if ldSunday > 0 then
            begin
              pgGridWeek.ColCount := pgGridWeek.ColCount + 2; // zvětšíme počet sloupců gridu
              pgGridWeek.Cells(liActColWeek, 0) := DateToStr(ldMonday) + ' - ' + DateToStr(ldSunday);
              pgGridWeek.Cells(liActColWeek + 1, 0) := pgGridWeek.Cells(liActColWeek, 0);
              pgGridWeek.Cells(liActColWeek, 1) := 'Kapacita';
              pgGridWeek.Cells(liActColWeek + 1, 1) := 'Plán';
              for j := 2 to 7 do
              begin
                pgGridWeek.Cells(liActColWeek, j) := FloatToStr(laWeekSummary[j]);
                pgGridWeek.Cells(liActColWeek + 1, j) :=
                  FloatToStr(laWeekSummaryPlan[j])
                  + '+' + FloatToStr(laWeekSummaryReserve[j])
                  + '/' + FloatToStr(laWeekSummary[j]-laWeekSummaryPlan[j]-laWeekSummaryReserve[j]);
              end;
              liActColWeek := liActColWeek + 2;
            end;

            // nastavíme hodnoty pro nový týden
            ldMonday := ldDate - (DayOfWeek(ldDate) - 2); // neděle = 1, pondělí = 2, ...
            ldSunday := ldMonday + 6;
            laWeekSummary := [0, 0, 0, 0, 0, 0, 0, 0];
            laWeekSummaryPlan := [0, 0, 0, 0, 0, 0, 0, 0];
            laWeekSummaryReserve := [0, 0, 0, 0, 0, 0, 0, 0];
          end;

          // vložení kapacit
          Cells(liActCol, 0) := cDays[DayOfWeek(ldDate)] + ' ' + DateToStr(ldDate);
          Cells(liActCol, 1) := 'Kapacita';

          // kapacita směny 1
          if laTemp1.Count < 3 then
          begin
            Cells(liActCol, 2) := '0'; // standardní linka
            Cells(liActCol, 5) := '0'; // atypická linka
          end
          else if lsDate = laTemp1[0] then
          begin
              Cells(liActCol, 2) := laTemp1[1]; // standardní linka
              Cells(liActCol, 5) := laTemp1[2]; // atypická linka
              laWeekSummary[2] := laWeekSummary[2] + StrToFloat(laTemp1[1]);
              laWeekSummary[5] := laWeekSummary[5] + StrToFloat(laTemp1[2]);
              i1 := i1 + 1;                       // posun v SQL výsledku
          end
          else
          begin
            Cells(liActCol, 2) := '0'; // standardní linka
            Cells(liActCol, 5) := '0'; // atypická linka
          end;
          
          // kapacita směny 2
          if laTemp2.Count < 3 then
          begin
            Cells(liActCol, 3) := '0'; // standardní linka
            Cells(liActCol, 6) := '0'; // atypická linka
          end
          else if lsDate = laTemp2[0] then
          begin
              Cells(liActCol, 3) := laTemp2[1]; // standardní linka
              Cells(liActCol, 6) := laTemp2[2]; // atypická linka
              laWeekSummary[3] := laWeekSummary[3] + StrToFloat(laTemp2[1]);
              laWeekSummary[6] := laWeekSummary[6] + StrToFloat(laTemp2[2]);
              i2 := i2 + 1;                       // posun v SQL výsledku
          end
          else
          begin
            Cells(liActCol, 3) := '0'; // standardní linka
            Cells(liActCol, 6) := '0'; // atypická linka
          end;

          // kapacita směny 3
          if laTemp3.Count < 3 then
          begin
            Cells(liActCol, 4) := '0'; // standardní linka
            Cells(liActCol, 7) := '0'; // atypická linka
          end
          else if lsDate = laTemp3[0] then
          begin
              Cells(liActCol, 4) := laTemp3[1]; // standardní linka
              Cells(liActCol, 7) := laTemp3[2]; // atypická linka
              laWeekSummary[4] := laWeekSummary[4] + StrToFloat(laTemp3[1]);
              laWeekSummary[7] := laWeekSummary[7] + StrToFloat(laTemp3[2]);
              i3 := i3 + 1;                       // posun v SQL výsledku
          end
          else
          begin
            Cells(liActCol, 4) := '0'; // standardní linka
            Cells(liActCol, 7) := '0'; // atypická linka
          end;
          
          // vložení plánovaných zakázek
          liActCol := liActCol + 1; // 1. inkrementace liActCol
          Cells(liActCol, 0) := Cells(liActCol-1, 0);
          Cells(liActCol, 1) := 'Plán';
          for j := 2 to 7 do Cells(liActCol, j) := '0';

          // vložení skutečně naplánovaných
          // může být více záznamů v jednom dni - pro každou směnu
          while laTempPlan.Count > 3 do
          begin
            if abs(StrToFloat(laTempPlan[0]) - ldDate) >= cMaxFloatErr then break;
            
            if laTempPlan[1] = '1' then
            begin // směna 1
              Cells(liActCol, 2) := laTempPlan[2]; // standardní linka
              Cells(liActCol, 5) := laTempPlan[3]; // atypická linka
              laWeekSummaryPlan[2] := laWeekSummaryPlan[2] + StrToFloat(laTempPlan[2]);
              laWeekSummaryPlan[5] := laWeekSummaryPlan[5] + StrToFloat(laTempPlan[3]);
            end
            else if laTempPlan[1] = '2' then
            begin // směna 2
              Cells(liActCol, 3) := laTempPlan[2]; // standardní linka
              Cells(liActCol, 6) := laTempPlan[3]; // atypická linka
              laWeekSummaryPlan[3] := laWeekSummaryPlan[3] + StrToFloat(laTempPlan[2]);
              laWeekSummaryPlan[6] := laWeekSummaryPlan[6] + StrToFloat(laTempPlan[3]);
            end
            else //if laTempPlan[1] = '3' then
            begin // směna 3
              Cells(liActCol, 4) := laTempPlan[2]; // standardní linka
              Cells(liActCol, 7) := laTempPlan[3]; // atypická linka
              laWeekSummaryPlan[4] := laWeekSummaryPlan[4] + StrToFloat(laTempPlan[2]);
              laWeekSummaryPlan[7] := laWeekSummaryPlan[7] + StrToFloat(laTempPlan[3]);
            end;
            iPlan := iPlan + 1;
            setTemp(iPlan, laSqlResultRelayPlan, laTempPlan);
          end;

          // výpočet rezervovaných
          lfReserveStd := 0; lfReserveAtyp := 0;
          while laTempReserve.Count > 3 do
          begin
            //ShowMessage(DateToStr(StrToFloat(laTempReserve[0])));
            if abs(StrToFloat(laTempReserve[0]) - ldDate) >= cMaxFloatErr then break;
            
            lfReserveStd := lfReserveStd + StrToFloat(laTempReserve[2]); // standardní linka
            lfReserveAtyp := lfReserveAtyp + StrToFloat(laTempReserve[3]); // atypická linka
            laTempAct := getReserveMinus(pmContext, laTempReserve[1]); // získání odečtů z rezervy podle ID zakázky
            lfReserveStd := negativeToZero(lfReserveStd - StrToFloat(laTempAct[0])); // při odečtech nejdeme do mínusu
            lfReserveAtyp := negativeToZero(lfReserveAtyp - StrToFloat(laTempAct[1])); // při odečtech nejdeme do mínusu

            iReserve := iReserve + 1;
            setTemp(iReserve, laSqlResultRelayReserve, laTempReserve);
          end;

          // zápis rezervy a volných kapacit
          for j := 2 to 4 do
          begin
            // volná kapacita := celková - skutečně plánovaná // jdeme do záporných
            lfFreeStd := StrToFloat(Cells(liActCol-1, j)) - StrToFloat(Cells(liActCol, j));
            lfFreeAtyp := StrToFloat(Cells(liActCol-1, j+3)) - StrToFloat(Cells(liActCol, j+3));
            
            if j < 4 then
            begin // do prvních dvou směn vložíme to z rezervy, co se vejde
              lfInsertStd := negativeToZero(minFloat(lfFreeStd, lfReserveStd));
              lfInsertAtyp := negativeToZero(minFloat(lfFreeAtyp, lfReserveAtyp));
              // výpočet nevložené části rezervy
              lfReserveStd := lfReserveStd - lfInsertStd;
              lfReserveAtyp := lfReserveAtyp - lfInsertAtyp;
            end
            else
            begin // do třetí směny celý zbytek rezervy, i pokud se nevejde
              lfInsertStd := lfReserveStd;
              lfInsertAtyp := lfReserveAtyp;
            end;

            // zápis vložené části rezervy
            Cells(liActCol, j) := Cells(liActCol, j) + '+' + FloatToStr(lfInsertStd); // standardní linka
            Cells(liActCol, j+3) := Cells(liActCol, j+3) + '+' + FloatToStr(lfInsertAtyp); // atypická linka

            // přičtení k týdennímu souhrnu
            laWeekSummaryReserve[j] := laWeekSummaryReserve[j] + lfInsertStd;
            laWeekSummaryReserve[j+3] := laWeekSummaryReserve[j+3] + lfInsertAtyp;

            // zápis zbylých volných kapacit (bez vložené rezervy)
            Cells(liActCol, j) := Cells(liActCol, j) + '/' + FloatToStr(lfFreeStd-lfInsertStd); // standardní linka
            Cells(liActCol, j+3) := Cells(liActCol, j+3) + '/' + FloatToStr(lfFreeAtyp-lfInsertAtyp); // atypická linka
          end;

          liActCol := liActCol + 1; // 2. inkrementace liActCol
        end;
        
        // uložení posledního týdne po konci cyklu ukládání dní
        pgGridWeek.Cells(liActColWeek, 0) := DateToStr(ldMonday) + ' - ' + DateToStr(ldSunday);
        pgGridWeek.Cells(liActColWeek, 1) := 'Kapacita';
        pgGridWeek.Cells(liActColWeek + 1, 0) := pgGridWeek.Cells(liActColWeek, 0);
        pgGridWeek.Cells(liActColWeek + 1, 1) := 'Plán';
        for j := 2 to 7 do
        begin
          pgGridWeek.Cells(liActColWeek, j) := FloatToStr(laWeekSummary[j]);
          pgGridWeek.Cells(liActColWeek + 1, j) :=
            FloatToStr(laWeekSummaryPlan[j])
            + '+' + FloatToStr(laWeekSummaryReserve[j])
            + '/' + FloatToStr(laWeekSummary[j]-laWeekSummaryPlan[j]-laWeekSummaryReserve[j]);
        end
      finally
        laTemp1.Free;
        laTemp2.Free;
        laTemp3.Free;
        laTempPlan.Free;
        laTempReserve.Free;
        laTempAct.Free; // chvíli to padalo, nevím proč, teď ne (?)
      end;
      Height := RowCount * (DefaultRowHeight+GridLineWidth) + 19;
      setLeftColToDate(pgGrid, now);
      setLeftColToWeekContaining(pgGridWeek, now);
    end;
  finally
    laSqlResultRelay1.Free;
    laSqlResultRelay2.Free;
    laSqlResultRelay3.Free;
    laSqlResultRelayPlan.Free;
    laSqlResultRelayReserve.Free;
  end;
end;*)

// naplní kapacitní denní grid z databáze
// nová verze - zakázky s odkazy na plánování
procedure fillCapacityGrids(pmContext: TNxContext; var pgGrid: TStringGrid; var pgGridWeek: TStringGrid);
var
  iSC, iAC, iSL, iAL, iSLM, iALM, iReserve, // indexy výsledků
    j, // pomocný index
    liRow, // pomocné číslo řádku
    liActCol, liActColWeek, liHelpCol,
    liColsDay: integer; // indexy sloupců gridů
  lfPlanNextStd, lfPlanNextAtyp,
    lfReserveStd, lfReserveAtyp,
    lfReserveStdMore, lfReserveAtypMore,
    lfFreeStd, lfFreeAtyp,
    lfInsert, lfInsertTotal, lfInsertStd, lfInsertAtyp, lfCapacity, f, lfDone, lfDoneTotal: extended;
  lsDate: string; // datum jako sql string
  laSqlResultStdCapacity, laSqlResultAtypCapacity, // kapacity
  laSqlResultStdLine, laSqlResultAtypLine, // plány (mohou přetékat)
  laSqlResultStdLineMore, laSqlResultAtypLineMore, // plány (nemohou přetékat)
  laSqlResultRelayReserve, laSqlResultReserveMinus, // rezerva a odečet z rezervy
    laTempSC, laTempAC, laTempSL, laTempAL, laTempSLM, laTempALM,
    laTempReserve, laTempAct: TStringList; // pomocné na rozsekání sql výsledku
  ldDate, ldMonday, ldSunday, ldMinDate, ldMaxDate: TDate;
  // pole pro týdenní součty - 3 směny * 2 linky, plněný grid má dva rezervované řádky
  laDayCap, laDayCapRes, laDayPlanAll, laDayPlanDone,
    laWeekSummary, // součet kapacit
    laWeekSummaryPlan, // součet plánů
    laWeekSummaryReserve, // součet rezerv
    laWeekSummaryDone: array[3..8] of extended; // součet vyrobených
    // laWeekSummaryFree: array[2..7] of extended;// součet volných kapacit není třeba, snadnější je jej dopočíst
begin
  laSqlResultStdCapacity := TStringList.Create;
  laSqlResultAtypCapacity := TStringList.Create;
  laSqlResultStdLine := TStringList.Create;
  laSqlResultAtypLine := TStringList.Create;
  laSqlResultStdLineMore := TStringList.Create;
  laSqlResultAtypLineMore := TStringList.Create;
  laSqlResultRelayReserve := TStringList.Create;
  try
    // std kapacity
    pmContext.SQLSelect(
      'select planStd.x_dateFrom, planStd.x_relayNr, sum(planStd.x_capacity)'
          +#13#10', sum(case planStd.x_freeForReservation when ''N'' then 0 else planStd.x_capacity end)'
        +#13#10'from defrolldata planStd'
        +#13#10'where (planStd.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'')'
          +#13#10'and (planStd.x_relayNr >= 1)'
          +#13#10'and (planStd.x_relayNr <= 3)'
          +#13#10'group by planStd.x_dateFrom, planStd.x_relayNr'
        +#13#10'order by planStd.x_dateFrom, planStd.x_relayNr'
      ,laSqlResultStdCapacity);

    // atyp kapacity
    pmContext.SQLSelect(
      'select planAtyp.x_dateFrom, planAtyp.x_relayNr, sum(planAtyp.x_capacity_atyp)'
          +#13#10', sum(case planAtyp.x_freeForReservation when ''N'' then 0 else planAtyp.x_capacity_atyp end)'
        +#13#10'from defrolldata planAtyp'
        +#13#10'where (planAtyp.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'')'
          +#13#10'and (planAtyp.x_relayNr >= 1)'
          +#13#10'and (planAtyp.x_relayNr <= 3)'
          +#13#10'group by planAtyp.x_dateFrom, planAtyp.x_relayNr'
        +#13#10'order by planAtyp.x_dateFrom, planAtyp.x_relayNr'
      ,laSqlResultAtypCapacity);

(*  // změna
    // std mohou přetékat
    pmContext.SQLSelect('select planStd.x_dateFrom, planStd.x_relayNr, sum(bo.x_kap_vyr_std)'
                        +#13#10'from defrolldata planStd'
                          +#13#10'join busorders bo on planStd.id = bo.x_plan_id and planStd.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                          +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (d.code = ''S03'' or d.code = ''S04'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_nepretekat=''N'')'
                          +#13#10'and (planStd.x_relayNr >= 1)'
                          +#13#10'and (planStd.x_relayNr <= 3)'
                          //--and (bo.x_smena > 0) and (bo.x_smena <= 3) -- směna je správně zadána -- nahrazeno odkazem na plánování
                          //--and (bo.x_datummontaze > 0) -- datum správně zadáno -- nahrazeno odkazem na plánování
                          +#13#10'group by planStd.x_dateFrom, planStd.x_relayNr'
                        +#13#10'order by planStd.x_dateFrom, planStd.x_relayNr'
                  ,laSqlResultStdLine);

    // atyp mohou přetékat
    pmContext.SQLSelect('select planAtyp.x_dateFrom, planAtyp.x_relayNr, sum(bo.x_kap_vyr_atyp)'
                        +#13#10'from defrolldata planAtyp'
                          +#13#10'left join busorders bo on planAtyp.id = bo.x_planAtyp_id and planAtyp.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                          +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (d.code = ''S03'' or d.code = ''S04'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_nepretekatAtyp=''N'')'
                          +#13#10'and (planAtyp.x_relayNr >= 1)'
                          +#13#10'and (planAtyp.x_relayNr <= 3)'
                          //--and (bo.x_smena > 0) and (bo.x_smena <= 3) -- směna je správně zadána -- nahrazeno odkazem na plánování
                          //--and (bo.x_datummontaze > 0) -- datum správně zadáno -- nahrazeno odkazem na plánování
                          +#13#10'group by planAtyp.x_dateFrom, planAtyp.x_relayNr'
                        +#13#10'order by planAtyp.x_dateFrom, planAtyp.x_relayNr'
                  ,laSqlResultAtypLine);
*)
    // std mohou přetékat
    pmContext.SQLSelect('select planStd.x_dateFrom, planStd.x_relayNr, bo.x_kap_vyr_std, bo.id, bo.x_stav'
                        +#13#10'from defrolldata planStd'
                          +#13#10'join busorders bo on planStd.id = bo.x_plan_id and planStd.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'' and (bo.hidden = ''N'')'
                          //+#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (bo.X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_stav = ''3Q10000101'' or bo.x_stav = ''1B00000101'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_nepretekat=''N'')'
                          +#13#10'and (bo.x_kap_vyr_std > 0)'
                          +#13#10'and (planStd.x_relayNr >= 1)'
                          +#13#10'and (planStd.x_relayNr <= 3)'
                          //--and (bo.x_smena > 0) and (bo.x_smena <= 3) -- směna je správně zadána -- nahrazeno odkazem na plánování
                          //--and (bo.x_datummontaze > 0) -- datum správně zadáno -- nahrazeno odkazem na plánování
                        +#13#10'order by planStd.x_dateFrom, planStd.x_relayNr, bo.x_kap_vyr_std'
                  ,laSqlResultStdLine);

    // atyp mohou přetékat
    pmContext.SQLSelect('select planAtyp.x_dateFrom, planAtyp.x_relayNr, bo.x_kap_vyr_atyp, bo.id, bo.x_stav'
                        +#13#10'from defrolldata planAtyp'
                          +#13#10'left join busorders bo on planAtyp.id = bo.x_planAtyp_id and planAtyp.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'' and (bo.hidden = ''N'')'
                          //+#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (bo.X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_stav = ''3Q10000101'' or bo.x_stav = ''1B00000101'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_nepretekatAtyp=''N'')'
                          +#13#10'and (bo.x_kap_vyr_atyp > 0)'
                          +#13#10'and (planAtyp.x_relayNr >= 1)'
                          +#13#10'and (planAtyp.x_relayNr <= 3)'
                          //--and (bo.x_smena > 0) and (bo.x_smena <= 3) -- směna je správně zadána -- nahrazeno odkazem na plánování
                          //--and (bo.x_datummontaze > 0) -- datum správně zadáno -- nahrazeno odkazem na plánování
                        +#13#10'order by planAtyp.x_dateFrom, planAtyp.x_relayNr, bo.x_kap_vyr_atyp'
                  ,laSqlResultAtypLine);

    // std nemohou přetékat
    pmContext.SQLSelect('select planStd.x_dateFrom, planStd.x_relayNr, bo.x_kap_vyr_std, bo.id, bo.x_stav'
                        +#13#10'from defrolldata planStd'
                          +#13#10'left join busorders bo on planStd.id = bo.x_plan_id and planStd.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'' and (bo.hidden = ''N'')'
                          // +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (bo.X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_stav = ''3Q10000101'' or bo.x_stav = ''1B00000101'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_nepretekat=''A'')'
                          +#13#10'and (planStd.x_relayNr >= 1)'
                          +#13#10'and (planStd.x_relayNr <= 3)'
                          //--and (bo.x_smena > 0) and (bo.x_smena <= 3) -- směna je správně zadána -- nahrazeno odkazem na plánování
                          //--and (bo.x_datummontaze > 0) -- datum správně zadáno -- nahrazeno odkazem na plánování
                          //+#13#10'group by planStd.x_dateFrom, planStd.x_relayNr'
                        +#13#10'order by planStd.x_dateFrom, planStd.x_relayNr'
                  ,laSqlResultStdLineMore);

    // atyp nemohou přetékat
    pmContext.SQLSelect('select planAtyp.x_dateFrom, planAtyp.x_relayNr, bo.x_kap_vyr_atyp, bo.id, bo.x_stav'
                        +#13#10'from defrolldata planAtyp'
                          +#13#10'left join busorders bo on planAtyp.id = bo.x_planAtyp_id and planAtyp.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'' and (bo.hidden = ''N'')'
                          //+#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                        +#13#10'where (bo.X_typ_zakazky = 2)' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.x_stav = ''3Q10000101'' or bo.x_stav = ''1B00000101'')' // --zaplánováno na směnu
                          +#13#10'and (bo.x_nepretekatAtyp=''A'')'
                          +#13#10'and (planAtyp.x_relayNr >= 1)'
                          +#13#10'and (planAtyp.x_relayNr <= 3)'
                          //--and (bo.x_smena > 0) and (bo.x_smena <= 3) -- směna je správně zadána -- nahrazeno odkazem na plánování
                          //--and (bo.x_datummontaze > 0) -- datum správně zadáno -- nahrazeno odkazem na plánování
                          //+#13#10'group by planAtyp.x_dateFrom, planAtyp.x_relayNr'
                        +#13#10'order by planAtyp.x_dateFrom, planAtyp.x_relayNr'
                  ,laSqlResultAtypLineMore);

    // správně zadané obchodní zakázky
    pmContext.SQLSelect('select bo.PlannedEndDate$DATE, bo.id, sum(bo.x_kap_ob_std), sum(bo.x_kap_ob_atyp)' //--, bo.code, bo.name, bo.date$DATE, bo.closingDate$DATE -- kód, název, datum zahájení, datum uzavření
                          +#13#10', COALESCE((SELECT SUM(boc.x_kap_vyr_std)'
                            +#13#10'FROM BusOrders boc'
                              //+#13#10'JOIN defrolldata d ON bo.x_stav = d.id AND d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'WHERE boc.X_typ_zakazky = 2 and (boc.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                              //+#13#10'AND (boc.x_stav = ''3Q10000101'' OR boc.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                              +#13#10'AND boc.x_plan_id <> ''0000000000''' // --zaplánováno na směnu nebo vyrobeno
                              //+#13#10'AND boc.x_smena > 0 AND boc.x_smena <= 3' // -- směna je správně zadána
                              //+#13#10'AND boc.x_datummontaze > 0' // -- je správně zadáno
                              +#13#10'AND boc.parent_id=bo.id),0)'
                          +#13#10', COALESCE((SELECT SUM(boc.x_kap_vyr_atyp)'
                            +#13#10'FROM BusOrders boc'
                              //+#13#10'JOIN defrolldata d ON bo.x_stav = d.id AND d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'WHERE boc.X_typ_zakazky = 2 and (boc.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                              //+#13#10'AND (boc.x_stav = ''3Q10000101'' OR boc.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                              +#13#10'AND boc.x_planAtyp_id <> ''0000000000''' // --zaplánováno na směnu nebo vyrobeno
                              //+#13#10'AND boc.x_smena > 0 AND boc.x_smena <= 3' // -- směna je správně zadána
                              //+#13#10'AND boc.x_datummontaze > 0' // -- je správně zadáno
                              +#13#10'AND boc.parent_id=bo.id),0)'
                        +#13#10'from busorders bo'
                        +#13#10'where (bo.X_typ_zakazky = 1) and (bo.hidden = ''N'')' //-- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.PlannedEndDate$DATE > 0)' //-- je správně zadáno
                          +#13#10'and (bo.X_profil <> '' '' and not(bo.X_profil is null))' //-- musí být vyplněno
                          +#13#10'and bo.x_stav in (''3100000101'', ''2100000101'', ''1Q10000101'')' // --zaplánováno na směnu
                        +#13#10'group by bo.PlannedEndDate$DATE, bo.id'
                        +#13#10'having sum(bo.x_kap_ob_std) > 0'
                          +#13#10'or sum(bo.x_kap_ob_atyp) > 0'
                        +#13#10'order by bo.PlannedEndDate$DATE, bo.id'
                  ,laSqlResultRelayReserve);

    with pgGridWeek do
    begin
      RowCount:=9;
      ColCount:=3; // 2 fixed + 1 prázdné
      FixedCols:=2;
      FixedRows:=3;
      for j:=FixedRows to RowCount-1 do Rows[j].BeginUpdate;

      Cells(0, 0) := 'Týden';
      Cells(1, 0) := 'Týden';
      Cells(0, 1) := 'Týden';
      Cells(1, 1) := 'Týden';

      Cells(0, 2) := 'Linka';
      Cells(1, 2) := 'Směna';

      for j:= 3 to 5 do Cells(0, j) := 'Standardní';
      for j:= 6 to 8 do Cells(0, j) := 'Atypická';
      Cells(1, 3) := '1';
      Cells(1, 4) := '2';
      Cells(1, 5) := '3';
      Cells(1, 6) := '1';
      Cells(1, 7) := '2';
      Cells(1, 8) := '3';

      Height := RowCount * (DefaultRowHeight+GridLineWidth) + 20;
    end;

    with pgGrid do
    begin
      FixedCols:=2;
      RowCount:=9;
      FixedRows:=3;
      liColsDay := 3;
      ColCount := cIntMax; // fixed sloupce + 2 prázdné

      Cells(0, 0) := 'Den';
      Cells(1, 0) := 'Den';
      Cells(0, 1) := 'Den';
      Cells(1, 1) := 'Den';
      Cells(0, 2) := 'Linka';
      Cells(1, 2) := 'Směna';

      for j:= 3 to 5 do Cells(0, j) := 'Standardní';
      for j:= 6 to 8 do Cells(0, j) := 'Atypická';
      Cells(1, 3) := '1';
      Cells(1, 4) := '2';
      Cells(1, 5) := '3';
      Cells(1, 6) := '1';
      Cells(1, 7) := '2';
      Cells(1, 8) := '3';

      laTempSC := TStringList.Create;
      laTempSC.Delimiter:=';';
      laTempAC := TStringList.Create;
      laTempAC.Delimiter:=';';
      laTempSL := TStringList.Create;
      laTempSL.Delimiter:=';';
      laTempAL := TStringList.Create;
      laTempAL.Delimiter:=';';
      laTempSLM := TStringList.Create;
      laTempSLM.Delimiter:=';';
      laTempALM := TStringList.Create;
      laTempALM.Delimiter:=';';
      laTempReserve := TStringList.Create;
      laTempReserve.Delimiter:=';';
      try
        iSC := 0; iAC := 0; iSL := 0; iAL := 0; iSLM := 0; iALM := 0; iReserve := 0;
        liActCol := 2; liActColWeek := 2;
        ldMonday := 0; ldSunday := 0;

        lfPlanNextStd := 0; lfPlanNextAtyp := 0; // přebytky plánu nad kapacitu
        
        // velikost pole nastavujeme na velikost zdrojových sql dotazů
        initShowPlanArray(laSqlResultStdLine.Count + laSqlResultAtypLine.Count);

        // najdeme max. datum
        setTemp(laSqlResultStdCapacity.Count-1, laSqlResultStdCapacity, laTempSC);
        setTemp(laSqlResultAtypCapacity.Count-1, laSqlResultAtypCapacity, laTempAC);
        setTemp(laSqlResultStdLine.Count-1, laSqlResultStdLine, laTempSL);
        setTemp(laSqlResultAtypLine.Count-1, laSqlResultAtypLine, laTempAL);
        setTemp(laSqlResultStdLineMore.Count-1, laSqlResultStdLineMore, laTempSLM);
        setTemp(laSqlResultAtypLineMore.Count-1, laSqlResultAtypLineMore, laTempALM);
        setTemp(laSqlResultRelayReserve.Count-1, laSqlResultRelayReserve, laTempReserve);
        ldMaxDate := GetFloatDef(getMinDateOfSqlRecords(laTempSC, laTempAC, laTempSL, laTempAL, laTempSLM, laTempALM, laTempReserve));

        // najdeme minimalni datum
        setTemp(0, laSqlResultStdCapacity, laTempSC);
        setTemp(0, laSqlResultAtypCapacity, laTempAC);
        setTemp(0, laSqlResultStdLine, laTempSL);
        setTemp(0, laSqlResultAtypLine, laTempAL);
        setTemp(0, laSqlResultStdLineMore, laTempSLM);
        setTemp(0, laSqlResultAtypLineMore, laTempALM);
        setTemp(0, laSqlResultRelayReserve, laTempReserve);
        ldMinDate := GetFloatDef(getMinDateOfSqlRecords(laTempSC, laTempAC, laTempSL, laTempAL, laTempSLM, laTempALM, laTempReserve));

        // zjistime pocet tydnu
        // pgGridWeek.ColCount:=2+2*(1+Round((ldMaxDate-DayOfTheWeek(ldMaxDate))-(ldMinDate-DayOfTheWeek(ldMinDate))) div 7);

        lfReserveStdMore:= 0; lfReserveAtypMore := 0;

        // cyklus prochází všechna data a ukládá je do gridů
        while (iSC < laSqlResultStdCapacity.Count)
          or (iAC < laSqlResultAtypCapacity.Count)
          or (iSL < laSqlResultStdLine.Count)
          or (iAL < laSqlResultAtypLine.Count)
          or (iSLM < laSqlResultStdLineMore.Count)
          or (iALM < laSqlResultAtypLineMore.Count)
          or (iReserve < laSqlResultRelayReserve.Count) do
        begin
          if liActCol > 2 then liColsDay := liColsDay + 1;

{         // po kazdem zvednuti promenne se zavola, neni treba volat 2x
          setTemp(iSC, laSqlResultStdCapacity, laTempSC);
          setTemp(iAC, laSqlResultAtypCapacity, laTempAC);
          setTemp(iSL, laSqlResultStdLine, laTempSL);
          setTemp(iAL, laSqlResultAtypLine, laTempAL);
          setTemp(iSLM, laSqlResultStdLineMore, laTempSLM);
          setTemp(iALM, laSqlResultAtypLineMore, laTempALM);
          setTemp(iReserve, laSqlResultRelayReserve, laTempReserve); }

          lsDate := getMinDateOfSqlRecords(laTempSC, laTempAC, laTempSL, laTempAL, laTempSLM, laTempALM, laTempReserve);

          ldDate := GetFloatDef(lsDate);
          if (ldDate > ldSunday) then // jsme v dalším týdnu
          begin
            // uložíme předchozí týden
            if ldSunday > 0 then
            begin
              pgGridWeek.ColCount := pgGridWeek.ColCount + 1; // zvětšíme počet sloupců gridu
              pgGridWeek.Cells(liActColWeek, 0) := inttostr(WeekOf(ldMonday)) + '. týden';
              pgGridWeek.Cells(liActColWeek, 1) := DateToStr(ldMonday) + ' - ' + DateToStr(ldSunday);
              //pgGridWeek.Cells(liActColWeek + 1, 0) := pgGridWeek.Cells(liActColWeek, 0);
              //pgGridWeek.Cells(liActColWeek + 1, 1) := pgGridWeek.Cells(liActColWeek, 1);
              //pgGridWeek.Cells(liActColWeek, 2) := 'K.';//'Kapacita';
              pgGridWeek.Cells(liActColWeek, 2) := 'Plán';
              if liActColWeek mod 2 = 0 then pgGridWeek.Cells(liActColWeek, 2)
                := ' ' + pgGridWeek.Cells(liActColWeek, 2) + ' ';
              for j := 3 to 8 do
              begin
                //pgGridWeek.Cells(liActColWeek, j) := FloatToStr(laWeekSummary[j]);
                pgGridWeek.Cells(liActColWeek, j) :=
                  FloatToStr(laWeekSummaryReserve[j])
                  + '+' + FloatToStr(laWeekSummaryPlan[j]-laWeekSummaryDone[j])
                  + '+' + FloatToStr(laWeekSummaryDone[j])
                  + '   ' + FloatToStr(laWeekSummary[j]-laWeekSummaryPlan[j]-laWeekSummaryReserve[j])
                  + '/' + FloatToStr(laWeekSummaryPlan[j]+laWeekSummaryReserve[j])
                  + '/' + FloatToStr(laWeekSummary[j]);
              end;
              liActColWeek := liActColWeek + 1;
            end;

            // nastavíme hodnoty pro nový týden
            ldMonday := ldDate - (DayOfWeek(ldDate) - 2); // neděle = 1, pondělí = 2, ...
            ldSunday := ldMonday + 6;
            
            for j := 3 to 8 do
            begin
              laWeekSummary[j]:=0;
              laWeekSummaryPlan[j]:=0;
              laWeekSummaryReserve[j]:=0;
              laWeekSummaryDone[j]:=0;
            end;
          end;

          // vložení kapacit
          Cells(liActCol, 0) := cDays[DayOfWeek(ldDate)];
          Cells(liActCol, 1) := DateToStr(ldDate);
          //Cells(liActCol, 2) := 'K.';//'Kapacita';
          for j := 3 to 8 do
          begin
            //Cells(liActCol, j) := '0';
            laDayCap[j] := 0;
            laDayCapRes[j] := 0;
          end;

          // std kapacity
          while laTempSC.Count > 2 do
          begin
            if abs(StrToFloat(laTempSC[0]) - ldDate) >= cMaxFloatErr then break;
            j:=StrToIntDef(laTempSC[1],3)+2;

            laDayCap[j] := StrToFloat(laTempSC[2]); // standardní linka
            laDayCapRes[j] := StrToFloat(laTempSC[3]);
            laWeekSummary[j] := laWeekSummary[j] + laDayCap[j];
            iSC := iSC + 1;
            setTemp(iSC, laSqlResultStdCapacity, laTempSC);
          end;

          // atyp kapacity
          while laTempAC.Count > 2 do
          begin
            if abs(StrToFloat(laTempAC[0]) - ldDate) >= cMaxFloatErr then break;
            j:=StrToIntDef(laTempAC[1],3)+5;
            laDayCap[j] := StrToFloat(laTempAC[2]); // atypická linka
            laDayCapRes[j] := StrToFloat(laTempAC[3]);
            laWeekSummary[j] := laWeekSummary[j] + laDayCap[j];
            iAC := iAC + 1;
            setTemp(iAC, laSqlResultAtypCapacity, laTempAC);
          end;

          // vložení plánovaných zakázek
          //liActCol := liActCol + 1; // 1. inkrementace liActCol
          //Cells(liActCol, 0) := Cells(liActCol-1, 0);
          //Cells(liActCol, 1) := Cells(liActCol-1, 1);
          Cells(liActCol, 2) := 'Plán';
          if liActCol mod 2 = 0 then Cells(liActCol, 2)
            := ' ' + Cells(liActCol, 2) + ' ';
          for j := 3 to 8 do
          begin
            laDayPlanAll[j] := 0;
            laDayPlanDone[j] := 0;
          end;
          
          // pokus o vložení std přetečených a skutečně naplánovaných, které mohou přetékat
          // hodnoty nad kapacitu se uloží do pole přetečených
          liRow := 3; j := 1; // sql výsledek seřazen dle data a směny
          lfInsertTotal := 0; lfDoneTotal := 0; lfCapacity := laDayCap[liRow];
          while (laTempSL.Count > 3) /// !!!
            and (abs(StrToFloat(laTempSL[0]) - ldDate) < cMaxFloatErr) do
          begin
            // naplnění kapacit, pro které není sql plán
            while StrToInt(laTempSL[1]) > j do
            begin
              laDayPlanAll[liRow] := lfInsertTotal
                + addPreviousNotFilled(liActCol, liRow, lfCapacity - lfInsertTotal, lfDone);
              laDayPlanDone[liRow] := lfDoneTotal + lfDone;
              liRow := liRow + 1; j := j + 1;
              lfInsertTotal := 0; lfDoneTotal := 0; lfCapacity := laDayCap[liRow];
            end;

            f:=StrToFloat(laTempSL[2]);
            lfInsert := minFloat(lfCapacity - lfInsertTotal, f);
            lfInsertTotal := lfInsertTotal + lfInsert;
            if laTempSL[4] = csS35id then lfDoneTotal := lfDoneTotal + lfInsert;
            if Abs(lfInsert-f)<cMaxFloatErr then // celý se vlezl
            begin
              insertInShowPlanArray(laTempSL[3], liActCol, liRow, lfInsert, laTempSL[4] = csS35id, true);
            end
            else if lfInsert < cMaxFloatErr then // nevlezlo se nic
            begin // sloupec 0 značí nezařazeno, liRow vkládáme kvůli rozeznání std a atypu !!!
              insertInShowPlanArray(laTempSL[3], 0, liRow, f, laTempSL[4] = csS35id, false);
            end
            else // vlezla se část
            begin
              insertInShowPlanArray(laTempSL[3], liActCol, liRow, lfInsert, laTempSL[4] = csS35id, true); // vložená část
              // sloupec 0 značí nezařazeno, liRow vkládáme kvůli rozeznání std a atypu !!!
              insertInShowPlanArray(laTempSL[3], 0, liRow, f - lfInsert, laTempSL[4] = csS35id, false); // nevložená část
            end;
            iSL := iSL + 1;
            setTemp(iSL, laSqlResultStdLine, laTempSL);
          end;
          // naplnění kapacit, pro které není sql plán
          while j <= 3 do
          begin
            lfCapacity := laDayCap[liRow];
            laDayPlanAll[liRow] := lfInsertTotal
              + addPreviousNotFilled(liActCol, liRow, lfCapacity - lfInsertTotal, lfDone);
            laDayPlanDone[liRow] := lfDoneTotal + lfDone;
            liRow := liRow + 1; j := j + 1;
            lfInsertTotal := 0; lfDoneTotal := 0;
          end;

          // pokus o vložení atyp přetečených a skutečně naplánovaných, které mohou přetékat
          // hodnoty nad kapacitu se uloží do pole přetečených
          liRow := 6; j := 1; // sql výsledek seřazen dle data a směny
          lfInsertTotal := 0; lfDoneTotal := 0; lfCapacity := laDayCap[liRow];
          while (laTempAL.Count > 3) /// !!!
            and (abs(StrToFloat(laTempAL[0]) - ldDate) < cMaxFloatErr) do
          begin
            // naplnění kapacit, pro které není sql plán
            while StrToInt(laTempAL[1]) > j do
            begin
              laDayPlanAll[liRow] := lfInsertTotal
                + addPreviousNotFilled(liActCol, liRow, lfCapacity - lfInsertTotal, lfDone);
              laDayPlanDone[liRow] := lfDoneTotal + lfDone;
              liRow := liRow + 1; j := j + 1;
              lfInsertTotal := 0; lfDoneTotal := 0; lfCapacity := laDayCap[liRow];
            end;
            
            f:=StrToFloat(laTempAL[2]);
            lfInsert := minFloat(lfCapacity - lfInsertTotal, f);
            lfInsertTotal := lfInsertTotal + lfInsert;
            if laTempAL[4] = csS35id then lfDoneTotal := lfDoneTotal + lfInsert;
            if Abs(lfInsert-f)<cMaxFloatErr then // celý se vlezl
            begin
              insertInShowPlanArray(laTempAL[3], liActCol, liRow, lfInsert, laTempAL[4] = csS35id, true);
            end
            else if lfInsert < cMaxFloatErr then // nevlezlo se nic
            begin // sloupec 0 značí nezařazeno, liRow vkládáme kvůli rozeznání std a atypu !!!
              insertInShowPlanArray(laTempAL[3], 0, liRow, f, laTempAL[4] = csS35id, false);
            end
            else // vlezla se část
            begin
              insertInShowPlanArray(laTempAL[3], liActCol, liRow, lfInsert, laTempAL[4] = csS35id, true); // vložená část
              // sloupec 0 značí nezařazeno, liRow vkládáme kvůli rozeznání std a atypu !!!
              insertInShowPlanArray(laTempAL[3], 0, liRow, f - lfInsert, laTempAL[4] = csS35id, false); // nevložená část
            end;
            iAL := iAL + 1;
            setTemp(iAL, laSqlResultAtypLine, laTempAL);
          end;
          // naplnění kapacit, pro které není sql plán
          while j <= 3 do
          begin
            lfCapacity := laDayCap[liRow];
            laDayPlanAll[liRow] := lfInsertTotal
              + addPreviousNotFilled(liActCol, liRow, lfCapacity - lfInsertTotal, lfDone);
            laDayPlanDone[liRow] := lfDoneTotal + lfDone;
            liRow := liRow + 1; j := j + 1;
            lfInsertTotal := 0; lfDoneTotal := 0;
          end;

          (*// pokus o vložení std přetečených a skutečně naplánovaných, které mohou přetékat
          // hodnoty nad kapacitu se uloží do pole přetečených
          for j := 1 to 3 do
          begin
            if (laTempSL.Count > 2)
              and (abs(StrToFloat(laTempSL[0]) - ldDate) < cMaxFloatErr)
              and (StrToInt(laTempSL[1]) = j) then
            begin
              lfPlanNextStd := lfPlanNextStd + StrToFloat(laTempSL[2]);
              iSL := iSL + 1;
              setTemp(iSL, laSqlResultStdLine, laTempSL);
            end;
            lfInsert := minFloat(lfPlanNextStd, StrToFloat(Cells(liActCol-1, j + 1)));
            Cells(liActCol, j + 1) := FloatToStr(lfInsert);
            lfPlanNextStd := lfPlanNextStd - lfInsert;
          end; *)
          
          (*// pokus o vložení atyp přetečených a skutečně naplánovaných, které mohou přetékat
          // hodnoty nad kapacitu se uloží do pole přetečených
          for j := 1 to 3 do
          begin
            if (laTempAL.Count > 2)
              and (abs(StrToFloat(laTempAL[0]) - ldDate) < cMaxFloatErr)
              and (StrToInt(laTempAL[1]) = j) then
            begin
              lfPlanNextAtyp := lfPlanNextAtyp + StrToFloat(laTempAL[2]);
              iAL := iAL + 1;
              setTemp(iAL, laSqlResultAtypLine, laTempAL);
            end;
            lfInsert := minFloat(lfPlanNextAtyp, StrToFloat(Cells(liActCol-1, j + 4)));
            Cells(liActCol, j + 4) := FloatToStr(lfInsert);
            lfPlanNextAtyp := lfPlanNextAtyp - lfInsert;
          end; *)

          // vložení std skutečně naplánovaných, které nemohou přetékat
          // hodnoty budou vloženy, i kdyby přesahovaly kapacitu
          while laTempSLM.Count > 3 do
          begin
            if abs(StrToFloat(laTempSLM[0]) - ldDate) >= cMaxFloatErr then break;
            liRow:=StrToIntDef(laTempSLM[1],3)+2;
            laDayPlanAll[liRow] := laDayPlanAll[liRow]
              + StrToFloat(laTempSLM[2]);
            //lfDone := laDayPlanDone[liRow];
            if laTempSLM[4] = csS35id then
              laDayPlanDone[liRow] := laDayPlanDone[liRow] + StrToFloat(laTempSLM[2]);
            insertInShowPlanArray(laTempSLM[3], liActCol, liRow, laDayPlanAll[liRow], laTempSLM[4] = csS35id, true);
            iSLM := iSLM + 1;
            setTemp(iSLM, laSqlResultStdLineMore, laTempSLM);
          end;

          // vložení atyp skutečně naplánovaných, které nemohou přetékat
          // hodnoty budou vloženy, 2 kdyby přesahovaly kapacitu
          while laTempALM.Count > 3 do
          begin
            if abs(StrToFloat(laTempALM[0]) - ldDate) >= cMaxFloatErr then break;
            liRow:=StrToIntDef(laTempALM[1],3)+5;
            laDayPlanAll[liRow] := laDayPlanAll[liRow]
              + StrToFloat(laTempALM[2]);
            //lfDone := laDayPlanDone[liRow];
            if laTempALM[4] = csS35id then
              laDayPlanDone[liRow] := laDayPlanDone[liRow] + StrToFloat(laTempALM[2]);
            insertInShowPlanArray(laTempALM[3], liActCol, liRow, laDayPlanAll[liRow], laTempALM[4] = csS35id, true);
            
            iALM := iALM + 1;
            setTemp(iALM, laSqlResultAtypLineMore, laTempALM);
          end;
          
          // přičtení k týdennímu plánu
          for j := 3 to 8 do
          begin
            Cells(liActCol, j) :=
              FloatToStr(laDayPlanAll[j] - laDayPlanDone[j]) + '+' + FloatToStr(laDayPlanDone[j]) + '   ';
            laWeekSummaryPlan[j] := laWeekSummaryPlan[j]
              + laDayPlanAll[j];
            laWeekSummaryDone[j] := laWeekSummaryDone[j]
              + laDayPlanDone[j];
          end;

          // výpočet rezervovaných
          //lfReserveStd := 0; lfReserveAtyp := 0;
          while laTempReserve.Count > 3 do
          begin
            //NxShowSimpleMessage(DateToStr(StrToFloat(laTempReserve[0])));
            if abs(StrToFloat(laTempReserve[0]) - ldDate) >= cMaxFloatErr then break;

            lfReserveStd  := StrToFloat(laTempReserve[2]) - StrToFloat(laTempReserve[4]); // standardní linka
            lfReserveAtyp := StrToFloat(laTempReserve[3]) - StrToFloat(laTempReserve[5]); // atypická linka

            //lfReserveStd := negativeToZero(lfReserveStd - StrToFloat(laTempReserve[4])); // při odečtech nejdeme do mínusu
            //lfReserveAtyp := negativeToZero(lfReserveAtyp - StrToFloat(laTempReserve[5])); // při odečtech nejdeme do mínusu
{            laTempAct := getReserveMinus(pmContext, laTempReserve[1]); // získání odečtů z rezervy podle ID zakázky
            lfReserveStd := negativeToZero(lfReserveStd - StrToFloat(laTempAct[0])); // při odečtech nejdeme do mínusu
            lfReserveAtyp := negativeToZero(lfReserveAtyp - StrToFloat(laTempAct[1])); // při odečtech nejdeme do mínusu
}
            // nemusí nutně souhlasit rozdělení na STD a ATYP, musí souhlasit součty
            if (lfReserveStd > 0) and (lfReserveAtyp < 0) then
              lfReserveStd := lfReserveStd + lfReserveAtyp
            else if (lfReserveStd < 0) and (lfReserveAtyp > 0) then
              lfReserveAtyp := lfReserveStd + lfReserveAtyp;

            // záporná množství nepřičítám
            if lfReserveStd > 0 then
              lfReserveStdMore := lfReserveStdMore + lfReserveStd;
            if lfReserveAtyp > 0 then
              lfReserveAtypMore := lfReserveAtypMore + lfReserveAtyp;
            iReserve := iReserve + 1;
            setTemp(iReserve, laSqlResultRelayReserve, laTempReserve);
          end;

          // zápis rezervy a volných kapacit
          for j := 3 to 5 do
          begin
            // volná kapacita := celková - skutečně plánovaná // jdeme do záporných
            lfFreeStd := laDayCap[j] - laDayPlanAll[j];
            lfFreeAtyp := laDayCap[j+3] - laDayPlanAll[j + 3];

            (*if j < 5 then
            begin // do prvních dvou směn vložíme to z rezervy, co se vejde *)
              lfInsertStd := negativeToZero(minFloat(minFloat(lfFreeStd, laDayCapRes[j]), lfReserveStdMore));
              lfInsertAtyp := negativeToZero(minFloat(minFloat(lfFreeAtyp, laDayCapRes[j + 3]), lfReserveAtypMore));
              // výpočet nevložené části rezervy
              lfReserveStdMore := lfReserveStdMore - lfInsertStd;
              lfReserveAtypMore := lfReserveAtypMore - lfInsertAtyp;
            (*end
            else
            begin // do třetí směny celý zbytek rezervy, i pokud se nevejde
              lfInsertStd := lfReserveStd;
              lfInsertAtyp := lfReserveAtyp;
            end; *)

            // zápis vložené části rezervy
            Cells(liActCol, j) := FloatToStr(lfInsertStd) + '+' + Cells(liActCol, j); // standardní linka
            Cells(liActCol, j+3) := FloatToStr(lfInsertAtyp) + '+' + Cells(liActCol, j+3); // atypická linka

            // přičtení k týdennímu souhrnu
            laWeekSummaryReserve[j] := laWeekSummaryReserve[j] + lfInsertStd;
            laWeekSummaryReserve[j+3] := laWeekSummaryReserve[j+3] + lfInsertAtyp;

            // zápis zbylých volných kapacit (bez vložené rezervy)
            Cells(liActCol, j) := Cells(liActCol, j) + FloatToStr(lfFreeStd-lfInsertStd) + '/'
              + FloatToStr(laDayCap[j]-lfFreeStd+lfInsertStd) + '/' + FloatToStr(laDayCap[j]); // standardní linka
            Cells(liActCol, j+3) := Cells(liActCol, j+3) + FloatToStr(lfFreeAtyp-lfInsertAtyp) + '/'
              + FloatToStr(laDayCap[j+3]-lfFreeAtyp+lfInsertAtyp) + '/' + FloatToStr(laDayCap[j+3]); // atypická linka
          end;

          liActCol := liActCol + 1; // 2. inkrementace liActCol
        end;

        // uložení posledního týdne po konci cyklu ukládání dní
        pgGridWeek.Cells(liActColWeek, 0) := IntToStr(WeekOf(ldMonday)) + '. týden';
        pgGridWeek.Cells(liActColWeek, 1) := DateToStr(ldMonday) + ' - ' + DateToStr(ldSunday);
        //pgGridWeek.Cells(liActColWeek, 2) := 'K.';//'Kapacita';
        //pgGridWeek.Cells(liActColWeek + 1, 0) := pgGridWeek.Cells(liActColWeek, 0);
        //pgGridWeek.Cells(liActColWeek + 1, 1) := pgGridWeek.Cells(liActColWeek, 1);
        pgGridWeek.Cells(liActColWeek, 2) := 'Plán';
        if liActColWeek mod 2 = 0 then pgGridWeek.Cells(liActColWeek, 2)
          := ' ' + pgGridWeek.Cells(liActColWeek, 2) + ' ';
        for j := 3 to 8 do
        begin
          //pgGridWeek.Cells(liActColWeek, j) := FloatToStr(laWeekSummary[j]);
          pgGridWeek.Cells(liActColWeek, j) :=
            FloatToStr(laWeekSummaryReserve[j])
            + '+' + FloatToStr(laWeekSummaryPlan[j]-laWeekSummaryDone[j])
            + '+' + FloatToStr(laWeekSummaryDone[j])
            + '   ' + FloatToStr(laWeekSummary[j]-laWeekSummaryPlan[j]-laWeekSummaryReserve[j])
            + '/' + FloatToStr(laWeekSummaryPlan[j]+laWeekSummaryReserve[j])
            + '/' + FloatToStr(laWeekSummary[j]);
        end
      finally
        laTempSC.Free;
        laTempAC.Free;
        laTempSL.Free;
        laTempAL.Free;
        laTempSLM.Free;
        laTempALM.Free;
        laTempReserve.Free;
        laTempAct.Free; // chvíli to padalo, nevím proč, teď ne (?)
      end;
      Height := RowCount * (DefaultRowHeight+GridLineWidth) + 20;
      ldDate := TDateEdit(findForm(pgGrid).FindComponent('DDateView')).Date;
      pgGrid.ColCount := liColsDay;
      setCapacityGridColsWidth(pgGrid);
      setCapacityGridColsWidth(pgGridWeek);
      if pgGrid.ColCount > 4 then
        setLeftColToDate(pgGrid, ldDate);
      if pgGridWeek.ColCount > 4 then
        setLeftColToWeekContaining(pgGridWeek, ldDate);
    end;
  finally
    for j:=pgGridWeek.FixedRows to pgGridWeek.RowCount-1 do pgGridWeek.Rows[j].EndUpdate;
    laSqlResultStdCapacity.Free;
    laSqlResultAtypCapacity.Free;
    laSqlResultStdLine.Free;
    laSqlResultAtypLine.Free;
    laSqlResultStdLineMore.Free;
    laSqlResultAtypLineMore.Free;
    laSqlResultRelayReserve.Free;
  end;
end;

// naplní Gridy zakázek
procedure fillGridBusOrders(pmContext: TNxContext; var pgGrid: TStringGrid; pbPaidOnly: Boolean; psCondition: string);
var
  i, j, liAdd: integer;
  //lfResStd, lfResAtyp: extended;
  lsUvolneno, lsSql: string;
  ldDate: TDate;
  laSqlResult, laTemp: TStringList;
  lcColor: TColor;
begin
  laSqlResult := TStringList.Create;
  try
    if (pgGrid.Name = 'GProduction') then
    begin
      gaGridProductionIDs.Free;
      gaGridProductionStateIDs.Free;
      gaGridProductionIDs := TStringList.Create;
      gaGridProductionStateIDs := TStringList.Create;
      lsSql := 'select d.code || '' '' || d.name, bo.code, bo.name, boPar.x_date_uvolneno_do_tpv, bo.plannedEndDate$DATE, bo.x_kap_vyr_std, bo.x_kap_vyr_atyp, bo.x_express, bo.x_colour, bo.x_profil, bo.id, bo.x_stav, dCap.x_dateFrom, dCap.X_RelayNr, dCapAtyp.x_dateFrom, dCapAtyp.X_RelayNr, bo.x_skutecneDatumVyroby, bo.x_skutecnaSmena, bo.x_predpoklDatumNaskladneni'
                          +#13#10'from busorders bo'
                            +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'left join defrolldata dCap on dCap.id = bo.x_plan_id and dCap.CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                            +#13#10'left join defrolldata dCapAtyp on dCapAtyp.id = bo.x_planAtyp_id and dCapAtyp.CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                            +#13#10'left join busOrders boPar on boPar.id = bo.parent_id'
                          +#13#10'where (bo.x_typ_zakazky = 2) and (bo.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                            +#13#10 + psCondition
                          +#13#10'order by d.code, bo.code, bo.name';
    end
    else if (pgGrid.Name = 'GProductionPlan') then
    begin
      gaGridProductionPlanIDs.Free;
      gaGridProductionPlanStateIDs.Free;
      gaGridProductionPlanIDs := TStringList.Create;
      gaGridProductionPlanStateIDs := TStringList.Create;
      lsSql := 'select d.code || '' '' || d.name, bo.code, bo.name, boPar.x_date_uvolneno_do_tpv, bo.plannedEndDate$DATE, bo.x_kap_vyr_std, bo.x_kap_vyr_atyp, bo.x_express, bo.x_colour, bo.x_profil, bo.id, bo.x_stav, dCap.x_dateFrom, dCap.X_RelayNr, dCapAtyp.x_dateFrom, dCapAtyp.X_RelayNr, bo.x_skutecneDatumVyroby, bo.x_skutecnaSmena, bo.x_predpoklDatumNaskladneni'
                          +#13#10'from busorders bo'
                            +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'left join defrolldata dCap on dCap.id = bo.x_plan_id and dCap.CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                            +#13#10'left join defrolldata dCapAtyp on dCapAtyp.id = bo.x_planAtyp_id and dCapAtyp.CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                            +#13#10'left join busOrders boPar on boPar.id = bo.parent_id'
                          +#13#10'where (bo.x_typ_zakazky = 2) and (bo.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                            +#13#10'and (' + psCondition + ')'
                          +#13#10'order by d.code, bo.code, bo.name';
    end
    else if (pgGrid.Name = 'GProductionActPlan') then
    begin
      gaGridProductionActPlanIDs.Free;
      gaGridProductionActPlanStateIDs.Free;
      gaGridProductionActPlanIDs := TStringList.Create;
      gaGridProductionActPlanStateIDs := TStringList.Create;
      lsSql := 'select d.code || '' '' || d.name, bo.code, bo.name, boPar.x_date_uvolneno_do_tpv, bo.plannedEndDate$DATE, bo.x_kap_vyr_std, bo.x_kap_vyr_atyp, bo.x_express, bo.x_colour, bo.x_profil, bo.id, bo.x_stav, dCap.x_dateFrom, dCap.X_RelayNr, dCapAtyp.x_dateFrom, dCapAtyp.X_RelayNr, bo.x_skutecneDatumVyroby, bo.x_skutecnaSmena, bo.x_predpoklDatumNaskladneni, bo.x_kap_ob_std, bo.x_kap_ob_atyp, bo.x_typ_zakazky'
                          +#13#10'from busorders bo'
                            +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                            +#13#10'left join defrolldata dCap on dCap.id = bo.x_plan_id and dCap.CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                            +#13#10'left join defrolldata dCapAtyp on dCapAtyp.id = bo.x_planAtyp_id and dCapAtyp.CLSID=''3QC0BBFEEZQOPBKRXHTNICM4IG'''
                            +#13#10'left join busOrders boPar on boPar.id = bo.parent_id'
                          +#13#10'where (bo.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                            +#13#10'and (bo.x_typ_zakazky = 2 or bo.x_kap_ob_std + bo.x_kap_ob_atyp'
                                 +#13#10'- COALESCE((SELECT SUM(boc.x_kap_vyr_std)'
                                    +#13#10'FROM BusOrders boc'
                                      //+#13#10'JOIN defrolldata d ON bo.x_stav = d.id AND d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                                    +#13#10'WHERE boc.X_typ_zakazky = 2 and (boc.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                                      //+#13#10'AND (boc.x_stav = ''3Q10000101'' OR boc.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                                      +#13#10'AND boc.x_plan_id <> ''0000000000''' // --zaplánováno na směnu nebo vyrobeno
                                      //+#13#10'AND boc.x_smena > 0 AND boc.x_smena <= 3' // -- směna je správně zadána
                                      //+#13#10'AND boc.x_datummontaze > 0' // -- je správně zadáno
                                      +#13#10'AND boc.parent_id=bo.id),0)'
                                  +#13#10'- COALESCE((SELECT SUM(boc.x_kap_vyr_atyp)'
                                    +#13#10'FROM BusOrders boc'
                                      //+#13#10'JOIN defrolldata d ON bo.x_stav = d.id AND d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                                    +#13#10'WHERE boc.X_typ_zakazky = 2 and (boc.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                                      //+#13#10'AND (boc.x_stav = ''3Q10000101'' OR boc.x_stav = ''1B00000101'')' // --zaplánováno na směnu nebo vyrobeno
                                      +#13#10'AND boc.x_planAtyp_id <> ''0000000000''' // --zaplánováno na směnu nebo vyrobeno
                                      //+#13#10'AND boc.x_smena > 0 AND boc.x_smena <= 3' // -- směna je správně zadána
                                      //+#13#10'AND boc.x_datummontaze > 0' // -- je správně zadáno
                                      +#13#10'AND boc.parent_id=bo.id),0)'
                              +#13#10'> 0)'
                            +#13#10'and (' + psCondition + ')'
                          +#13#10'order by d.code, bo.code, bo.name';
    end
    else //if pgGrid.Name = 'GBussiness' then
    begin
      gaGridBussinessIDs.Free;
      gaGridBussinessStateIDs.Free;
      gaGridBussinessIDs := TStringList.Create;
      gaGridBussinessStateIDs := TStringList.Create;
      (*if pbPaidOnly then
      begin
        lsUvolneno := #13#10'and (bo.X_uvolneno = ''A'')';  // pouze zaplacené (=uvolněné)
      end
      else
      begin
        lsUvolneno := ''; // všechny
      end;*)
        //upravit zobrazené zakázky nebo zobrazené počty nebo obojí? -> pokyn ToKu: jen zobrazené zakázky
      lsSql := 'select d.code || '' '' || d.name, bo.code, bo.name, bo.x_date_uvolneno_do_tpv, bo.plannedEndDate$DATE, bo.x_kap_ob_std, bo.x_kap_ob_atyp, bo.x_express, bo.x_colour, bo.x_profil, bo.id, bo.x_stav, bo.X_uvolneno, bo.x_datummontaze'
                          +#13#10'from busorders bo'
                            +#13#10'join defrolldata d on bo.x_stav = d.id and d.CLSID=''BO1SJTK5JBV4XGR05DHK0JC4CK'''
                          +#13#10'where (bo.X_typ_zakazky = 1) and (bo.hidden = ''N'')' // -- 1=obchodní, 2=výrobní
                          +#13#10'and (bo.X_profil <> '' '' and not(bo.X_profil is null))' //-- musí být vyplněno
                            //+#13#10'and (bo.X_stav = ''3100000101'' or bo.X_stav = ''2100000101'' or bo.X_stav = ''1Q10000101'')'
                            //+#13#10 + lsUvolneno //--uvolněno = zaplaceno
                            +#13#10 + psCondition
                          +#13#10'order by d.code, bo.X_uvolneno, bo.code, bo.name';
    end;
    if (psCondition <> '') then
      pmContext.SQLSelect(lsSql ,laSqlResult);

    with pgGrid do
    begin
      //RowCount := max(1, laSqlResult.Count) + 1; // počet položek + nadpisy sloupců
      // odlišné sloupce
      if pgGrid.Name = 'GBussiness' then
      begin
        ColCount := 12;
        Cells(10, 0) := 'Zaplaceno';
        Cells(11, 0) := 'Požad. termín mont.';
      end
      else
      begin
        ColCount := 13;
        Cells(10, 0) := 'Plán';
        Cells(11, 0) := 'Před. sklad';
        Cells(12, 0) := 'Skutečnost';
      end;

      // společné sloupce
      Cells(0, 0) := 'Stav';
      Cells(1, 0) := 'Kód';
      Cells(2, 0) := 'Název';
      Cells(3, 0) := 'Uvolněno do TPV';
      //Cells(4, 0) := 'Datum uzavření';
      Cells(4, 0) := 'Požad. termín výr.';
      Cells(5, 0) := 'STD';
      Cells(6, 0) := 'ATYP';
      Cells(7, 0) := 'Expresní';
      Cells(8, 0) := 'Barva';
      Cells(9, 0) := 'Rámový systém';

      if laSqlResult.Count = 0 then
        for j:= 0 to ColCount - 1 do Cells(j, 1) := '';

      laTemp := TStringList.Create;
      try
        laTemp.Delimiter:=';';
        (*for i := laSqlResult.Count-1 downto 0 do
        begin
          laTemp.DelimitedText:=laSqlResult[i];

          // podmínka pro obchodní na Zakázky pro směnu
          if Name = 'GProductionActPlan' then
          begin
            if (laTemp[21] = '1') and
              (StrToFloat(laTemp[19]) + StrToFloat(laTemp[20]) - StrToFloat(laTemp[5]) - StrToFloat(laTemp[6]) <= 0) then
                laSqlResult.Delete(i);
          end;
        end;*)

        RowCount := max(1, laSqlResult.Count) + 1; // počet položek + nadpisy sloupců
        for i:= 0 to laSqlResult.Count-1 do
        begin
          laTemp.DelimitedText:=laSqlResult[i];
          
          // společné sloupce
          for j:=0 to 2 do // textové
          begin
            Cells(j, i+1) := laTemp[j];
          end;
          
          for j:=3 to 4 do // datumové
          begin
            ldDate := StrToFloat(laTemp[j]);
            if abs(ldDate) < cMaxFloatErr then Cells(j, i+1) := ''
            else Cells(j, i+1) := DateToStr(ldDate);
          end;
          
          if Name = 'GProductionActPlan' then
          begin
            if laTemp[21] = '1' then liAdd := 14
            else                   liAdd := 0;
          end
          else
            liAdd := 0;
          for j:=5 to 6 do // číselné
          begin
            Cells(j, i+1) := laTemp[j + liAdd];
            //Cells(j, i+1) := FloatToStr(StrToFloat(laTemp[j]));
          end;

          if laTemp[7] <> 'A' then // bool
          begin
            Cells(7, i+1) := 'Ne';
          end
          else
          begin
            Cells(7, i+1) := 'Ano';
          end;

          for j:=8 to 9 do // textové
          begin
            Cells(j, i+1) := laTemp[j];
          end;

          // rozdílné sloupce
          if Name = 'GBussiness' then
          begin
            // naplnění pomocných polí
            gaGridBussinessIDs.Add(laTemp[10]);
            gaGridBussinessStateIDs.Add(laTemp[11]);

            if laTemp[12] <> 'A' then
            begin
              Cells(10, i+1) := 'Ne';
            end
            else
            begin
              Cells(10, i+1) := 'Ano';
            end;
            ldDate := StrToFloat(laTemp[13]);
            if abs(ldDate) < cMaxFloatErr then Cells(11, i+1) := ''
            else Cells(11, i+1) := DateToStr(ldDate);
          end
          else
          begin
            // naplnění pomocných polí
            if Name = 'GProduction' then
            begin
              gaGridProductionIDs.Add(laTemp[10]);
              gaGridProductionStateIDs.Add(laTemp[11]);
            end
            else if Name = 'GProductionPlan' then
            begin
              gaGridProductionPlanIDs.Add(laTemp[10]);
              gaGridProductionPlanStateIDs.Add(laTemp[11]);
            end
            else //if Name = 'GProductionActPlan' then
            begin
              gaGridProductionActPlanIDs.Add(laTemp[10]);
              gaGridProductionActPlanStateIDs.Add(laTemp[11]);
            end;

            // std zaplánováno na
            ldDate := StrToFloat(laTemp[12]);
            if not(abs(ldDate) < cMaxFloatErr) and (laTemp[13] <> '0') then
              Cells(10, i+1) := DateToStr(ldDate) + ', směna ' + laTemp[13] + 'S'
            else //Cells(10, i+1) := ''; // pro jistotu kvůli překreslení
            begin
              // atyp zaplánováno na
              ldDate := StrToFloat(laTemp[14]);
              if not(abs(ldDate) < cMaxFloatErr) and (laTemp[15] <> '0') then
                Cells(10, i+1) := DateToStr(ldDate) + ', směna ' + laTemp[15] + 'A'
              else Cells(10, i+1) := ''; // pro jistotu kvůli překreslení
            end;
            
            ldDate := StrToFloat(laTemp[16]);
            if not(abs(ldDate) < cMaxFloatErr) and (laTemp[17] <> '0') then
              Cells(12, i+1) := DateToStr(ldDate) + ', směna ' + laTemp[17]
            else Cells(12, i+1) := ''; // pro jistotu kvůli překreslení
            
            ldDate := StrToFloat(laTemp[18]);
            if abs(ldDate) >= cMaxFloatErr then
              Cells(11, i+1) := DateToStr(ldDate)
            else Cells(11, i+1) := ''; // pro jistotu kvůli překreslení
         end;

        end;
      finally
        laTemp.Free;
      end;
    end;
  finally
    laSqlResult.Free;
  end;
end;

procedure RadioClick(Sender: TCheckBox);
var
  lfForm: TForm;
begin
  lfForm:=FindForm(Sender);
  if Sender.Name='RWeek' then
  begin
    TRadioButton(lfForm.FindComponent('RDay')).Checked:=false;
  end
  else // if Sender.Name='RDay' then
  begin
    TRadioButton(lfForm.FindComponent('RWeek')).Checked:=false;
  end;
  
  TStringGrid(lfForm.FindComponent('GDay')).Visible:=TRadioButton(lfForm.FindComponent('RDay')).Checked;
  TStringGrid(lfForm.FindComponent('GWeek')).Visible:=TRadioButton(lfForm.FindComponent('RWeek')).Checked;
end;

procedure BRefreshClick(Sender:TButton);
var
  lfForm: TForm;
  lgDay, lgWeek, lgBussiness, lgProduction: TStringGrid;
begin
  lfForm := FindForm(Sender);
  lgDay := TStringGrid(lfForm.FindComponent('GDay'));
  lgWeek := TStringGrid(lfForm.FindComponent('GWeek'));
  lgBussiness := TStringGrid(lfForm.FindComponent('GBussiness'));
  lgProduction := TStringGrid(lfForm.FindComponent('GProduction'));
  fillCapacityGrids(gmContext, lgDay, lgWeek);
  // ERR-153/2012
  fillGridBusOrders(gmContext, lgBussiness, false, //TButton(lfForm.FindComponent('BBussinessFilter')).Caption = 'Zobrazit nezaplacené',
    createCondition(lfForm, lgBussiness));
  //fillGridBusOrders(gmContext, lgBussiness, Sender.Caption = 'Zobrazit nezaplacené',
  //  createCondition(lfForm, lgBussiness));
  fillGridBusOrders(gmContext, lgProduction, false,
    createCondition(lfForm, lgProduction));
  if lgWeek.Visible then
    GridWeekSelect(lgWeek, lgWeek.Col, lgWeek.Row, true)
  else
    GridDaySelect(lgDay, lgDay.Col, lgDay.Row, true);
end;

procedure BOKClick(Sender:TButton);
begin
  Sender.SetFocus;
  FindForm(Sender).ModalResult:=6;
end;

procedure BStornoClick(Sender:TButton);
begin
  Sender.SetFocus;
  FindForm(Sender).ModalResult:=7;
end;

procedure BToProducedClick(Sender:TButton);
var
  liRelay: integer;
  ldDate: tDATE;
  lsCondition: string;
  laIDs, laStateIDs: TStringList;
  loBusOrder: TNxCustomBusinessObject;
  lfForm: TForm;
  lgGrid, lgDay, lgWeek: TStringGrid;
  ldDateEd: TDateEdit;
  leEdit: TEdit;
begin
  lfForm := FindForm(Sender);

  if isNotAuthorized('X_NeZakazkyNaVyr') then
  begin
    NxShowSimpleMessage('Nemáte oprávnění měnit stav zakázky na stav Vyrobeno!', lfForm);
    exit;
  end;

  if Sender.Name = 'BToProducedVyr' then
  begin
    laIDs := gaGridProductionIDs;
    laStateIDs := gaGridProductionStateIDs;
    lgGrid := TStringGrid(lfForm.FindComponent('GProduction'));
    ldDateEd := TDateEdit(lfForm.FindComponent('ldToProdDateVyr'));
    leEdit := TEdit(lfForm.FindComponent('leToProdRelayVyr'));
  end
  else if Sender.Name = 'BToProducedZaplan' then
  begin
    laIDs := gaGridProductionPlanIDs;
    laStateIDs := gaGridProductionPlanStateIDs;
    lgGrid := TStringGrid(lfForm.FindComponent('GProductionPlan'));
    ldDateEd := TDateEdit(lfForm.FindComponent('ldToProdDateZaplan'));
    leEdit := TEdit(lfForm.FindComponent('leToProdRelayZaplan'));
  end
  else //if Sender.Name = 'BToProducedZaplanZak' then
  begin
    laIDs := gaGridProductionActPlanIDs;
    laStateIDs := gaGridProductionActPlanStateIDs;
    lgGrid := TStringGrid(lfForm.FindComponent('GProductionActPlan'));
    ldDateEd := TDateEdit(lfForm.FindComponent('ldToProdDateZaplanZak'));
    leEdit := TEdit(lfForm.FindComponent('leToProdRelayZaplanZak'));
  end;
  if laIDs.Count < 1 then
  begin
    NxShowSimpleMessage('Seznam zakázek je prázdný!', lfForm);
    exit;
  end;

  ldDate := ldDateEd.Date;
  liRelay := StrToIntDef(leEdit.Text, 0);
  // POZ-554/2013
  if (ldDate < 1) or (liRelay < 1) or (liRelay > 3) then
  begin
    NxShowSimpleMessage('Musí být vyplněna směna výroby (v rozmezí 1 - 3) a datum výroby!', lfForm);
    exit;
  end;

  if laStateIDs[lgGrid.Row - lgGrid.FixedRows] = csS35id then  // lgGrid.Cells(0, lgGrid.Row) = 'S04 Vyrobeno'
  begin
    //NxShowSimpleMessage('Zakázka již je označena jako vyrobená!', lfForm);
    if NxMessageBox('Vyrobení zákázky', 'Zakázka již je označena jako vyrobená. Opravdu chcete přepsat datum a směnu její výroby?', mdConfirm, mdbYesNo, 0, 0, false,
      lfForm) = mrNo then exit;
  end;

  // updatujeme záznam v databázi
  // POZ-862/2012
  (*gmContext.SQLExecute('UPDATE busorders'
                        +#13#10'SET x_stav = ''1B00000101''' // vyrobena
                        +#13#10'WHERE ID=''' + gaGridProductionIDs[lgGrid.Row - lgGrid.FixedRows] + ''''
  );*)
  loBusOrder := gmContext.GetObjectSpace.CreateObject(Class_BusOrder);
  try
    if loBusOrder.Test(laIDs[lgGrid.Row - lgGrid.FixedRows]) then
    begin
      loBusOrder.Load(laIDs[lgGrid.Row - lgGrid.FixedRows], nil);
      if loBusOrder.GetFieldValueAsInteger('X_typ_zakazky') <> 2 then
      begin
        NxShowSimpleMessage('Zakázka není výrobní, nelze ji tedy označit jako vyrobenou!', lfForm);
        exit;
      end;
      
      loBusOrder.SetFieldValueAsString('X_Stav', csS35id);
      
      // POZ-554/2013
      (*if ldDate >= 1 then
      begin
        loBusOrder.SetFieldValueAsDateTime('X_SkutecneDatumVyroby', ldDate);
      end;
      if (liRelay >= 1) and (liRelay <= 3) then
      begin
        loBusOrder.SetFieldValueAsInteger('X_SkutecnaSmena', liRelay);
      end;*)
      loBusOrder.SetFieldValueAsDateTime('X_SkutecneDatumVyroby', ldDate);
      loBusOrder.SetFieldValueAsInteger('X_SkutecnaSmena', liRelay);

      if loBusOrder.NeedSave then
      begin
        if loBusOrder.Validate then
          loBusOrder.Save
        else
          NxShowSimpleMessage('Chyba při úpravě stavu zakázky.', lfForm);
      end;
    end;
  finally
    loBusOrder.Free;
  end;
  
  //ldDateEd.Date := 0; // POZ-554/2013
  //leEdit.Text := '';  // POZ-554/2013

  // znovunačtení gridů - aby zobrazily upravená data
  TButton(lfForm.FindComponent('BRefresh')).Click;
  (*lgDay := TStringGrid(lfForm.FindComponent('GDay'));
  lgWeek := TStringGrid(lfForm.FindComponent('GWeek'));
  fillCapacityGrids(gmContext, lgDay, lgWeek);

  fillGridBusOrders(gmContext, TStringGrid(lfForm.FindComponent('GProduction')), false, createCondition(lfForm, lgGrid));
  if lgDay.Visible then
    GridDaySelect(lgDay, lgDay.Col, lgDay.Row, true)
  else
    GridWeekSelect(lgWeek, lgWeek.Col, lgWeek.Row, true); *)
end;

// vytiskne soubor se zadaným názvem a cestou
// cesta nesmí být ukončena \
procedure printFile(psFileName: string; psPath: string; pfForm: TForm);
var
  i: integer;
  liPosY: integer;
  llLabel, llLabelFileName, llLabelHelp, llLabelPath: TLabel;
  lfFormNew: TForm;
  lrRadio: TRadioButton;
  lbButtonStorno, lbButtonOK: TButton;
begin
  //NxShellOpenFile(lsFileName); // otvírá v asoc. programu
  //NxShellPrintFile(lsFileName); // tiskne na výchozí tiskárně
  lfFormNew:=TForm.Create(pfForm);
  liPosY := 10;
  with lfFormNew do
  begin
      //ClientWidth:=cFldPosX2+cFldW+20+25;
      ClientHeight:=100;
      clientWidth := 310;
      BorderStyle:=bsDialog;
      Left:=max(0,(Screen.Width-Width) div 2);
      Top := max(0, (Screen.Height - Height) div 2);
      Caption:='Tisk';
      BorderIcons:=nil;
      DoubleBuffered:=sDoubleBuff;
      Font.Name:=GetFormFont(Font.Name);
  end;

  llLabel := CreateLabelP(lfFormNew,lfFormNew,0,liPosY,'TiskVyber',
    'Vyberte tiskárnu, na které chcete tisknout soubor');
  with llLabel do
  begin
    //Width := 1000;
    //Height := 50;
    //BorderStyle:=bsDialog;
    //Left:=max(0,(lfForm.ClientWidth-Width) div 2);
    left := 5;
    Top := liPosY;
    //Caption:='Týdenní rozpis';
    //BorderIcons:=nil;
    //DoubleBuffered:=sDoubleBuff;
    //Font.Height := 20;
    //Font.Style := [fsBold];
    liPosY := liPosY + Height + 5;
  end;
  
  llLabelFileName := CreateLabelP(lfFormNew,lfFormNew,0,liPosY,'NazevSouboru',
    psFileName);
  with llLabelFileName do
  begin
    //Width := 1000;
    //Height := 50;
    //BorderStyle:=bsDialog;
    //Left:=max(0,(lfForm.ClientWidth-Width) div 2);
    left := 5;
    Top := liPosY;
    //Caption:='Týdenní rozpis';
    //BorderIcons:=nil;
    //DoubleBuffered:=sDoubleBuff;
    //Font.Height := 20;
    //Font.Style := [fsBold];
    liPosY := liPosY + Height + 5;
  end;

  llLabelHelp := CreateLabelP(lfFormNew,lfFormNew,0,liPosY,'Pomocny',
    'ze složky');
  with llLabelHelp do
  begin
    //Width := 1000;
    //Height := 50;
    //BorderStyle:=bsDialog;
    //Left:=max(0,(lfForm.ClientWidth-Width) div 2);
    left := 5;
    Top := liPosY;
    //Caption:='Týdenní rozpis';
    //BorderIcons:=nil;
    //DoubleBuffered:=sDoubleBuff;
    //Font.Height := 20;
    //Font.Style := [fsBold];
    liPosY := liPosY + Height + 5;
  end;
  
  llLabelPath := CreateLabelP(lfFormNew,lfFormNew,0,liPosY,'Cesta',
    psPath);
  with llLabelPath do
  begin
    //Width := 1000;
    //Height := 50;
    //BorderStyle:=bsDialog;
    //Left:=max(0,(lfForm.ClientWidth-Width) div 2);
    left := 5;
    Top := liPosY;
    //Caption:='Týdenní rozpis';
    //BorderIcons:=nil;
    //DoubleBuffered:=sDoubleBuff;
    //Font.Height := 20;
    //Font.Style := [fsBold];
    liPosY := liPosY + Height + 5;
  end;

  for i := 0 to Printer.Printers.Count-1 do
  begin
    lrRadio:=TRadioButton.Create(lfFormNew);
    with lrRadio do begin
      Parent:=lfFormNew;
      Name:='Radio' + IntToStr(i);
      //Left:=lfFormNew.ClientWidth div 2-Width;
      left := 5;
      Top:=liPosY;
      Caption:=Printer.Printers[i];
      Width:=lfFormNew.ClientWidth;
      if i = Printer.PrinterIndex then Checked := true;
      liPosY := liPosY + Height + 5;
    end;
  end;
  lbButtonStorno:=CreateButtonP(lfFormNew,lfFormNew,0,liPosY,'BRozdelStorno','Storno','Zrušení výběru');
  lbButtonStorno.Width:=75;
  lbButtonStorno.Left := lfFormNew.ClientWidth - lbButtonStorno.Width;
  lbButtonStorno.OnClick:=@BStornoClick;

  lbButtonOK:=CreateButtonP(lfFormNew,lfFormNew,0,liPosY,'BRozdelOK','OK','Potvrzení výběru');
  lbButtonOK.Width:=75;
  lbButtonOK.Left := lbButtonStorno.Left - lbButtonOK.Width;
  lbButtonOK.OnClick:=@BOKClick;
  //lbButtonOK.SetFocus;

  lfFormNew.clientHeight := liPosY + lbButtonStorno.Height + 25;

  lbButtonStorno.Top := lfFormNew.ClientHeight - lbButtonStorno.Height;
  lbButtonOK.Top := lfFormNew.ClientHeight - lbButtonOK.Height;

  if lfFormNew.ShowModal(nil) <>6 then exit;
  
  for i := 0 to Printer.Printers.Count - 1 do
  begin
    lrRadio := TRadioButton(lfFormNew.FindComponent('Radio' + IntToStr(i)));
    if lrRadio.Checked then
    begin
      NxShellExecute('printto',
                      TLabel(lfFormNew.FindComponent('NazevSouboru')).Caption,
                      '"'+Printer.Printers[i]+'"',
                      TLabel(lfFormnew.FindComponent('Cesta')).Caption);
      break;
    end;
  end;
  
  if assigned(lfFormNew) then lfFormNew.Free;
end;

// hledá soubor v adresáři psPartPath a jeho poadresářích
// vrací úplnou cestu k soubouru
function getFullPath(psFilename, psPartPath: string): string;
var
  i: integer;
  psActPath: string;
  paFileList: TStringList;
begin
  Result := '';
  paFileList := TStringList.Create;
  try
    NxGetFileList(psPartPath, paFileList, '*', false);
    for i := paFileList.Count-1 downto 0 do
    begin
      if (paFileList[i] = '.') or (paFileList[i] = '..') then // tyto adresáře mažeme (kvůli zacyklení), ostatní adresáře ponecháme
        paFileList.Delete(i)                                  // poznámka: soubor takto pojmenovat nelze
      else if not DirectoryExists (psPartPath + '\' + paFileList[i]) then
      begin
        if paFileList[i] = psFileName then
        begin // soubor nalezen
          Result := psPartPath;
          exit;
        end;
        
        // ostatní soubory mažeme ze seznamu - zbudou nám pouze podadresáře
        paFileList.Delete(i);
      end;
    end;
    
    // soubor nebyl nalezen - prohledáme podadresáře
    for i := paFileList.Count-1 downto 0 do
    begin
      Result := getFullPath(psFilename, psPartPath + '\' + paFileList[i]);
      if Result <> '' then exit;
    end;

  finally
    paFileList.Free;
  end;
end;

procedure BMultiClick(Sender: TButton);
var
  lsFileName, lsPath, lsFullPath, lsPrintReportBusOrderID: string;
  lfForm: TForm;
  lgGrid: TStringGrid;
  laSqlResult: TStringlist;
  lmApp, lmDynSQL: Variant;
begin
  lfForm := FindForm(Sender);
  if gaGridProductionIDs.Count < 1 then
  begin
    NxShowSimpleMessage('Seznam výrobních zakázek je prázdný!', lfForm);
    exit;
  end;
  
  if Sender.Name = 'BMulti' then
    lgGrid := TStringGrid(lfForm.FindComponent('GProduction'))
  else
    lgGrid := TStringGrid(lfForm.FindComponent('GBussiness'));

  if Sender.Tag = 2 then
  begin
    GetGlobalSettings(gmContext, 'PrintReportBusOrder_ID', lsPrintReportBusOrderID); // zde ne 'U_PrintReportBusOrder_ID' // tisková sestava
    if lsPrintReportBusOrderID<>'' then
    begin
      laSqlResult := TStringList.Create;
      try
        gmContext.SQLSelect('SELECT DataSource FROM Reports WHERE ID='+QuotedStr(lsPrintReportBusOrderID),laSqlResult);
        if laSqlResult.Count>0 then
        begin
          laSqlResult.Delimiter:=';';
          laSqlResult.DelimitedText:=laSqlResult[0];

          lmApp:=gmContext.GetAbraOLEApplication;
          lmDynSQL:=lmApp.CreateCustomCommand(laSqlResult[0]);
          lmDynSQL.ConstraintByID('ID').UsedKind:=ckSingle;

          lmDynSQL.ConstraintByID('ID').Value:=QuotedStr(gaGridProductionIDs[lgGrid.Row - lgGrid.FixedRows]);
          lmDynSQL.Print(lsPrintReportBusOrderID,0, '', '');
        end;
      finally
        laSqlResult.Free;
      end;
    end; // konec if lsPrintReportBusOrderID<>'' then
  end
  else // if (Sender.Tag = 1) or (Sender.Tag = 0) then
  begin
    GetGlobalSettings(gmContext, 'DocStorePath', lsPath); // zde ne 'U_DocStorePath' // cesta k úložišti dokumentů
    if copy(lsPath, Length(lsPath), 1) <> '\' then lsPath := lsPath + '\';
    lsPath := lsPath + copy(lgGrid.Cells(1, lgGrid.Row),1,2)
      +'\'+'20'+copy(lgGrid.Cells(1, lgGrid.Row),3,2)
      +'\'+copy(lgGrid.Cells(1, lgGrid.Row),1,7);
      
    if (Sender.Tag = 1) and (Sender.Name = 'BMulti') then
      lsFileName := lgGrid.Cells(1, lgGrid.Row) + '.VYRLIST.RTF'
    else
      lsFileName := lgGrid.Cells(1, lgGrid.Row) + '.SMLOUVA-KLAES.RTF';
      
    lsFullPath := getFullPath(lsFileName, lsPath); // prohledání úložiště včetně podadresářů
    
    if lsFullPath = '' then
      NxShowSimpleMessage('Soubor pro tisk/otevření (' + lsFileName + ') nebyl v úložišti dokumentů (' + lsPath + ') nalezen!', lfForm)
    else
    begin
      if (Sender.Tag = 1) and (Sender.Name <> 'BMulti') then
        NxShellOpenFile(lsFullPath + '\' + lsFileName)
      else
        printFile(lsFileName, lsFullPath, lfForm);
    end;
    
    if Sender.Tag <> 1 then exit;
    if Sender.Name <> 'BMulti' then exit;
    
    lsFileName := lgGrid.Cells(1, lgGrid.Row) + '.VYZTUHY.TXT';
    lsFullPath := getFullPath(lsFileName, lsPath); // prohledání úložiště včetně podadresářů
    if lsFullPath = '' then
      NxShowSimpleMessage('Soubor pro tisk (' + lsFileName + ') nebyl v úložišti dokumentů (' + lsPath + ') nalezen!', lfForm)
    else
      printFile(lsFileName, lsFullPath, lfForm);
  end;
end;

procedure BDivideClick(Sender:TButton);
var
  liPosY, i: integer;
  lsRadioName, lsList, lsList2, lsList3, lsList4: string;
  lfForm, lfFormNew: TForm;
  lcTemp: TCheckBox;
  lbButtonOK, lbButtonStorno: TButton;
  laForCopy: array of boolean;
  laSubTypes, laHelp, laRadioNames: TStringList;
  lgGrid: TStringGrid;
begin
  lfForm := FindForm(Sender);
  // ošetření prázdného gridu
  if gaGridBussinessIDs.Count < 1 then
  begin
    NxShowSimpleMessage('Seznam obchodních zakázek je prázdný!', lfForm);
    exit;
  end;

  lgGrid := TStringGrid(lfForm.FindComponent('GBussiness'));
  if gaGridBussinessStateIDs[lgGrid.Row - lgGrid.FixedRows] <> csS15id then
  begin
    NxShowSimpleMessage('Dělit lze pouze zakázky ve stavu '
      + getStateCodeName(gmContext, csS15id) + '!', lfForm
    );
    exit;
  end;

  // kontrola oprávnění dle x_položky
  if isNotAuthorized('X_NeDeliZakazky') then
  begin
    NxShowSimpleMessage('Nemáte oprávnění dělit zakázky!', lfForm);
    exit;
  end;

  liPosY := 10;
  lfFormNew:=TForm.Create(lfForm);
  with lfFormNew do
  begin
      ClientWidth:=cFldPosX2+cFldW+20+25;
      ClientHeight:=100;
      Width := 310;
      BorderStyle:=bsDialog;
      Left:=max(0,(Screen.Width-Width) div 2);
      Top := max(0, (Screen.Height - Height) div 2);
      Caption:='Rozdělení';
      BorderIcons:=nil;
      DoubleBuffered:=sDoubleBuff;
      Font.Name:=GetFormFont(Font.Name);
  end;
  
  GlobParams.GetOrCreateParam(dtString,'MOVAT_ID'+IntToStr(ObjToInt(lfFormNew))).AsString:='';
  GlobParams.GetOrCreateParam(dtString,'CUR_ID'+IntToStr(ObjToInt(lfFormNew))).AsString:='';

  laHelp := TStringList.Create;
  laSubTypes := getSubBusOrderTypes(gmContext);
  laRadioNames := TStringList.Create;
  laHelp.Delimiter := ';';
  try
    if laSubTypes.Count < 1 then
    begin
      NxShowSimpleMessage('Číselník Typy podzakázek je prázdný. Dělení nelze provést.', lfForm);
      exit;
    end;
    
    SetLength(laForCopy, laSubTypes.Count);
    for i := 0 to laSubTypes.Count-1 do
    begin
      laHelp.DelimitedText := laSubTypes[i];
      
      lsRadioName := '';
      repeat // aby nebyla dvě stejná jména prvků formuláře
        lsRadioName := lsRadioName + laHelp[0]
      until lfFormNew.FindComponent(lsRadioName) = nil;
      
      lcTemp := CreateCheck(lfFormNew, 5,liPosY,300, lsRadioName, laHelp[0] + ' - ' + laHelp[1],'');
      liPosY := liPosY + lcTemp.Height + 5;
      laRadioNames.Add(lsRadioName);
      laForCopy[i] := laHelp[2] = 'A';
    end;

    lbButtonStorno:=CreateButtonP(lfFormNew,lfFormNew,0,liPosY,'BRozdelStorno','Storno','Zrušení výběru');
    lbButtonStorno.Width:=75;
    lbButtonStorno.Left := lfFormNew.ClientWidth - lbButtonStorno.Width;
    lbButtonStorno.OnClick:=@BStornoClick;

    lbButtonOK:=CreateButtonP(lfFormNew,lfFormNew,0,liPosY,'BRozdelOK','OK','Potvrzení výběru');
    lbButtonOK.Width:=75;
    lbButtonOK.Left := lbButtonStorno.Left - lbButtonOK.Width;
    lbButtonOK.OnClick:=@BOKClick;

    lfFormNew.clientHeight := liPosY + lbButtonStorno.Height + 25;

    lbButtonStorno.Top := lfFormNew.ClientHeight - lbButtonStorno.Height;
    lbButtonOK.Top := lfFormNew.ClientHeight - lbButtonOK.Height;

    if lfFormNew.ShowModal(nil) <>6 then exit;

    // následující kód se provede pouze po stisku OK
    lsList := '';
    lsList2 := '';
    lsList3 := '';
    lsList4 := '';
    for i := 0 to laRadioNames.Count - 1 do
    begin
      if not TCheckBox(lfFormNew.FindComponent(laRadioNames[i])).Checked then continue;

      InsertSubOrder(
        gmContext.GetObjectSpace, gaGridBussinessIDs[lgGrid.Row - lgGrid.FixedRows], laRadioNames[i],
        laForCopy[i], lsList, lsList2, lsList3, lsList4
      );
    end;
    
    if lsList<>'' then begin
      CheckBussinessClick(Sender);
      CheckProductionClick(Sender);
    end;

    lsList:='Nově byly založeny tyto výrobní zakázky:' + #13#10 + lsList;
    if lsList2<>'' then lsList:=lsList+#13#10'Již dříve však byly založeny tyto výrobní zakázky:'#13#10+lsList2;
    if lsList3<>'' then lsList:=lsList+#13#10'Již však existují soubory pro:'#13#10+lsList3;
    if lsList4<>'' then lsList:=lsList+#13#10'Pro následující výrobní zakázky se nezdařilo zkopírovat soubor, nebyly tedy založeny:'#13#10+lsList4;
    NxShowSimpleMessage(lsList, lfForm);
  finally
    laHelp.Free;
    laSubTypes.Free;
    laRadioNames.Free;
    SetLength(laForCopy, 0);
  end;
end;

procedure BBussinessFilterClick(Sender:TButton);
var
  lfForm: TForm;
  llLabelNotPaid, llLabelPaid: TLabel;
  lgGrid: TStringGrid;
begin
  lfForm:=FindForm(Sender);

  //llLabelNotPaid := TLabel(lfForm.FindComponent('VysvetlivkyZlute'));
  //llLabelPaid := TLabel(lfForm.FindComponent('VysvetlivkyBile'));
  lgGrid := TStringGrid(lfForm.FindComponent('GBussiness'));

  if Sender.Caption = 'Zobrazit nezaplacené' then
  begin
    Sender.Caption := 'Skrýt nezaplacené';
    //llLabelNotPaid.Visible := true;
    //llLabelPaid.Visible := true;
    fillGridBusOrders(gmContext, lgGrid, false, createCondition(lfForm, lgGrid));
  end
  else // if Sender.Caption = 'Skrýt nezaplacené' then
  begin
    Sender.Caption := 'Zobrazit nezaplacené';
    //llLabelNotPaid.Visible := false;
    //llLabelPaid.Visible := false;
    fillGridBusOrders(gmContext, lgGrid, true, createCondition(lfForm, lgGrid));
  end;
end;

// přidá stav psAdd do podmínky pro createCondition
procedure addToCondition(var psCondition: string; psAdd: string);
begin
  psAdd := '(bo.x_stav = ''' + psAdd + ''')';
  if psCondition = '' then psCondition := psAdd
  else psCondition := psCondition + ' or ' + psAdd;
end;

// vytváří řetězec pro klauzuli LIKE ve vyhledávání
function createConditionSearch(psSearchedText: string): string;
begin
  psSearchedText:=StringReplace(psSearchedText,'\','\\',[rfReplaceAll]);
  psSearchedText:=StringReplace(psSearchedText,'_','\_',[rfReplaceAll]);
  psSearchedText:=StringReplace(psSearchedText,'%','\%',[rfReplaceAll]);
  
  Result := QuotedStr('%' + psSearchedText + '%');
end;

// vytváří podmínku pro grid obchodních a výrobních zakázek
// při změně checkboxů a vyhledávacích polí
function createCondition(pfForm: TForm; pgGrid: TStringGrid): string;
var
  lcCheck: TCheckBox;
  leEdit: TEdit;
begin
  Result := '';

  // podmínky z checkboxů
  if pgGrid.Name = 'GProduction' then
  begin
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS22id));
    if lcCheck.Checked then
      addToCondition(Result, csS22id);
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS25id));
    if lcCheck.Checked then
      addToCondition(Result, csS25id);
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS30id));
    if lcCheck.Checked then
      addToCondition(Result, csS30id);
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS35id));
    if lcCheck.Checked then
      addToCondition(Result, csS35id);
      
    if Result <> '' then Result := ' and (' + Result + ')';
  end
  else // if pgGrid.Name = 'GBusiness' then
  begin
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS10id));
    if lcCheck.Checked then
      addToCondition(Result, csS10id);
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS15id));
    if lcCheck.Checked then
      addToCondition(Result, csS15id);
    lcCheck := TCheckBox(pfForm.FindComponent('check' + csS20id));
    if lcCheck.Checked then
      addToCondition(Result, csS20id);

    if Result <> '' then Result := ' and (' + Result + ')';
  end;
  // if pgGrid.Name = 'GProductionPlan' then // nepočítá se
  
  // podmínka z vyhledávání pro kód
  leEdit := TEdit(pfForm.FindComponent('ESearchInCode'));
  if leEdit.Text <> '' then
  begin
    Result := Result + ' and (upper(bo.code) like upper(' + createConditionSearch(leEdit.Text) + ') escape ''\'')';
  end;
  
  // podmínka z vyhledávání pro jméno
  leEdit := TEdit(pfForm.FindComponent('ESearchInName'));
  if leEdit.Text <> '' then
  begin
    Result := Result + ' and (upper(bo.name) like upper(' + createConditionSearch(leEdit.Text) + ') escape ''\'')';
  end;
end;

procedure CheckBussinessClick(Sender: TWinControl);
var
  lfForm: TForm;
  lgGrid: TStringGrid;
  //lbButton: TButton;
begin
  // pozor, je volano i po rozdeleni zakazky - Sender ale bude tlacitko!
  lfForm:=FindForm(Sender);
  lgGrid := TStringGrid(lfForm.FindComponent('GBussiness'));
  //lbButton := TButton(lfForm.FindComponent('BBussinessFilter'));
  fillGridBusOrders(gmContext, lgGrid, false, createCondition(lfForm, lgGrid)); //lbButton.Caption = 'Zobrazit nezaplacené'
end;

procedure CheckProductionClick(Sender: TWinControl);
var
  lfForm: TForm;
  lgGrid: TStringGrid;
begin
  // pozor, je volano i po rozdeleni zakazky - Sender ale bude tlacitko!
  lfForm:=FindForm(Sender);
  lgGrid := TStringGrid(lfForm.FindComponent('GProduction'));
  fillGridBusOrders(gmContext, lgGrid, false, createCondition(lfForm, lgGrid));
end;

procedure OnSearchEditChange(Sender: TEdit);
var
  lfForm: TForm;
  lgGrid: TStringGrid;
  //llLabelHint: TLabel;
  lbButton: TButton;
begin
  lfForm:=FindForm(Sender);
  lgGrid := TStringGrid(lfForm.FindComponent('GProduction'));
  fillGridBusOrders(gmContext, lgGrid, false, createCondition(lfForm, lgGrid));
  
  lgGrid := TStringGrid(lfForm.FindComponent('GBussiness'));
  //llLabelHint := TLabel(lfForm.FindComponent('VysvetlivkyBile'));
  //lbButton := TButton(lfForm.FindComponent('BBussinessFilter'));
  fillGridBusOrders(gmContext, lgGrid, false, createCondition(lfForm, lgGrid)); //lbButton.Caption = 'Zobrazit nezaplacené'
end;

procedure DDateViewChange(Sender: TDateEdit);
var
  lfForm: TForm;
  lgDay, lgWeek: TStringGrid;
begin
  lfForm := FindForm(Sender);
  lgDay  := TStringGrid(lfForm.FindComponent('GDay'));
  lgWeek := TStringGrid(lfForm.FindComponent('GWeek'));
  
  setLeftColToDate(lgDay, Sender.Date);
  setLeftColToWeekContaining(lgWeek, Sender.Date);
end;

procedure comboTypeChange(Sender: TComboBox);
var
  lfForm: TForm;
  lgDay, lgWeek: TStringGrid;
begin
  // kontrola oprávnění dle x_položky
  if isNotAuthorized('X_NeZobraziDny') then
  begin
    Sender.ItemIndex := 0;
    NxShowSimpleMessage('Máte oprávnění zobrazit pouze týdenní plán (denní zobrazit nelze)!', lfForm);
    exit;
  end;

  lfForm := FindForm(Sender);
  lgDay  := TStringGrid(lfForm.FindComponent('GDay'));
  lgWeek := TStringGrid(lfForm.FindComponent('GWeek'));
  
  if lgDay.Visible then
  begin
    lgDay.Visible := false;
    lgWeek.Visible := true;
  end
  else
  begin
    lgWeek.Visible := false;
    lgDay.Visible := true;
  end;
end;

procedure GridProductionCellClick(Sender: TStringGrid);
var
  lbCondition: boolean;
  ldDate: TDate; // , ldDateStd, ldDateAtyp
  lfForm: TForm;
  lgProduction, lgDay, lgWeek: TStringGrid;
  llLabelHighlightHint: TLabel;
  ldDateView: TDateEdit;
  laSqlResult: TStringList;
begin
  lfForm := FindForm(Sender);
  lgProduction := TStringGrid(lfForm.FindComponent('GProduction'));
  llLabelHighlightHint := TLabel(lfForm.FindComponent('HighlightHint'));
  ldDateView := TDateEdit(lfForm.FindComponent('DDateView'));
  lgDay := TStringGrid(lfForm.FindComponent('GDay'));
  lgWeek := TStringGrid(lfForm.FindComponent('GWeek'));

  lbCondition := (giRowOfBusOrderToHighligt = lgProduction.Row)
    or (gaGridProductionStateIDs[lgProduction.Row - lgProduction.FixedRows] = csS10id) // nejsou v plánu
    or (gaGridProductionStateIDs[lgProduction.Row - lgProduction.FixedRows] = csS15id) // nejsou v plánu
    or ((lgProduction.Cells(10, lgProduction.Row) = '')
      and (lgProduction.Cells(11, lgProduction.Row) = ''));
    
  if lbCondition then
  begin
    // zrušíme zvýraznění
    giRowOfBusOrderToHighligt := 0;
    llLabelHighlightHint.Visible := false;
    llLabelHighlightHint.Caption := '';
  end
  else
  begin
    // vytvoříme zvýraznění
    giRowOfBusOrderToHighligt := lgProduction.Row;
    llLabelHighlightHint.Visible := true;
    llLabelHighlightHint.Caption := 'Zvýrazněna směna zakázky: ' + lgProduction.Cells(1, lgProduction.Row)
      + ' ' + lgProduction.Cells(2, lgProduction.Row) + ' (' + lgProduction.Cells(0, lgProduction.Row) +  ')';
    llLabelHighlightHint.Left := ldDateView.Left - llLabelHighlightHint.Width - 5;

    // zisk data
    (*ldDateStd := getDateFromGridProdCol(lgProduction, 10, lgProduction.Row);
    ldDateAtyp := getDateFromGridProdCol(lgProduction, 11, lgProduction.Row);
    
    if (abs(ldDateStd) < cMaxFloatErr)
      or (abs(StrToFloat(lgProduction.Cells(5, lgProduction.Row))) < cMaxFloatErr) then
        ldDate := ldDateAtyp
    else if (abs(ldDateAtyp) < cMaxFloatErr)
      or (abs(StrToFloat(lgProduction.Cells(6, lgProduction.Row))) < cMaxFloatErr) then
        ldDate := ldDateStd
    else ldDate := minFloat(ldDateStd, ldDateAtyp);*)
    ldDate := getDateFromGridProdCol(lgProduction, 10, lgProduction.Row);
    
    // posun sloupce zařídí vykreslení
    if abs(ldDate) > cMaxFloatErr then // nezadaná data vynecháme
    begin // posouvá se na datum zaplánování, ne na datum posunuté přetečením
      setLeftColToDate(lgDay, ldDate);
      setLeftColToWeekContaining(lgWeek, ldDate);
    end;
  end;
  
  lgDay.Repaint;
  lgWeek.Repaint;
end;

procedure OnCapacityGridShift(Sender: TButton);
var
  liColsWidth, liColNr: integer;
  ldDate: TDate;
  lfForm: TForm;
  lgDay, lgWeek: TStringGrid;
begin
  lfForm := FindForm(Sender);
  lgDay  := TStringGrid(lfForm.FindComponent('GDay'));
  lgWeek := TStringGrid(lfForm.FindComponent('GWeek'));
  
  if lgDay.Visible then
  begin
    liColsWidth := lgDay.ColWidths(0) + lgDay.ColWidths(1);
    liColNr := lgDay.LeftCol;
    if liColNr mod 2 = 1 then liColNr := liColNr - 1; // zarovnání na sudý sloupec
    while (liColsWidth < lgDay.Width)
      and (liColNr >= 2) and (liColNr < lgDay.ColCount - 2) do
    begin
      liColsWidth := liColsWidth + lgDay.ColWidths(liColNr);
      if        Sender.Name = 'BDatePlus'  then   liColNr := liColNr + 1
      else (*if Sender.Name = 'BDateMinus' then*) liColNr := liColNr - 1;
      liColsWidth := liColsWidth + lgDay.ColWidths(liColNr);
      if        Sender.Name = 'BDatePlus'  then   liColNr := liColNr + 1
      else (*if Sender.Name = 'BDateMinus' then*) liColNr := liColNr - 1;
    end;
    if        Sender.Name = 'BDatePlus'  then   lgDay.LeftCol := liColNr - 2
    else (*if Sender.Name = 'BDateMinus' then*) lgDay.LeftCol := liColNr + 2;
    ldDate := getDateFromGridCol(lgDay, lgDay.LeftCol);
    TDateEdit(lfForm.FindComponent('DDateView')).Date := ldDate;
    setLeftColToWeekContaining(lgWeek, ldDate);
  end
  else // if lgWeek.Visible then
  begin
    liColsWidth := lgWeek.ColWidths(0) + lgWeek.ColWidths(1);
    liColNr := lgWeek.LeftCol;
    if liColNr mod 2 = 1 then liColNr := liColNr - 1; // zarovnání na sudý sloupec
    while (liColsWidth < lgWeek.Width)
      and (liColNr >= 2) and (liColNr < lgWeek.ColCount - 2) do
    begin
      liColsWidth := liColsWidth + lgWeek.ColWidths(liColNr);
      if        Sender.Name = 'BDatePlus'  then   liColNr := liColNr + 1
      else (*if Sender.Name = 'BDateMinus' then*) liColNr := liColNr - 1;
      liColsWidth := liColsWidth + lgDay.ColWidths(liColNr);
      if        Sender.Name = 'BDatePlus'  then   liColNr := liColNr + 1
      else (*if Sender.Name = 'BDateMinus' then*) liColNr := liColNr - 1;
    end;
    if        Sender.Name = 'BDatePlus'  then   lgWeek.LeftCol := liColNr - 2
    else (*if Sender.Name = 'BDateMinus' then*) lgWeek.LeftCol := liColNr + 2;
    ldDate := getDateFromGridWeekCol(lgWeek, lgWeek.LeftCol);
    TDateEdit(lfForm.FindComponent('DDateView')).Date := ldDate;
    setLeftColToDate(lgDay, ldDate);
  end;
end;

// zřetězí šířky sloupců gridu
function userColsWidthToString(pgGrid: TStringGrid): string;
var
  i: integer;
  laColWidths: TStringList;
begin
  laColWidths := TStringList.Create;
  try
    laColWidths.Delimiter := ';';


    for i := 0 to pgGrid.ColCount - 1 do
    begin
      laColWidths.Add(IntToStr(pgGrid.ColWidths(i)));
    end;
    
    Result := laColWidths.DelimitedText;
  finally
    laColWidths.Free;
  end;
end;

procedure FormClose(Sender: TForm; var Action: TCloseAction);
var
  lsUserID: string;
  loUser: TNxCustomBusinessObject;
  lgGrid: TStringGrid;
begin
  // získání uživatele
  lsUserID := NxGetActualUserID(gmContext.GetObjectSpace);
  loUser := gmContext.GetObjectSpace.CreateObject(Class_SecurityUser);
  try
    if not loUser.Test(lsUserID) then
    begin
      NxShowSimpleMessage('Nezdařilo se uložení rozměrů formuláře a šířek sloupců.', Sender);
    end;
    loUser.Load(lsUserID, nil);
    
    // uložení rozměrů
    loUser.SetFieldValueAsInteger('X_FormCapacitiesWidth' , Sender.ClientWidth);
    loUser.SetFieldValueAsInteger('X_FormCapacitiesHeight', Sender.ClientHeight);
    loUser.SetFieldValueAsInteger('X_FormCapacitiesLeft'  , Sender.Left);
    loUser.SetFieldValueAsInteger('X_FormCapacitiesTop'   , Sender.Top);

    // uložení rozměrů sloupců gridu
    loUser.SetFieldValueAsString('X_ColWidthsCapGBussiness'     ,
      userColsWidthToString(TStringGrid(Sender.FindComponent('GBussiness'     ))));
    loUser.SetFieldValueAsString('X_ColWidthsCapGProduction'    ,
      userColsWidthToString(TStringGrid(Sender.FindComponent('GProduction'    ))));
    loUser.SetFieldValueAsString('X_ColWidthsCapGProductionPlan',
      userColsWidthToString(TStringGrid(Sender.FindComponent('GProductionPlan'))));
    loUser.SetFieldValueAsString('X_ColWidthsCapGProductionPlanA',
      userColsWidthToString(TStringGrid(Sender.FindComponent('GProductionActPlan'))));

    if loUser.Validate then loUser.Save
    else NxShowSimpleMessage('Nezdařilo se uložení rozměrů formuláře a šířek sloupců.', Sender);
  finally
    loUser.Free;
  end;
end;

procedure onEditRelayChange(Sender: TEdit);
begin
  if copy(Sender.Text, 1, 1) in ['1','2','3'] then
    Sender.Text := copy(Sender.Text, 1, 1)
  else
    Sender.Text := '';
end;

procedure ShowCapacitiesClick(Sender: TObject);
var
  i, liPosY, liPosZalozkaY, liPosGroupX, liPosGroupY,
    liFormWidth, liFormHeight, liFormLeft, liFormTop: integer;
  lsTest, lsUserID,
    lsGBussColWidths, lsGProdColWidths, lsGProdPlanColWidths, lsGProdActPlanColWidths: string;
  laList: TStringList;
  lmSite: TSiteForm;
  lmContext: TNxContext;
  loUser: TNxCustomBusinessObject;
  lfForm: TForm;
  lgDay, lgWeek, lgBussiness, lgProduction, lgProductionPlan, lgProductionActPlan: TStringGrid;
  llLabel, llLabelHighlightHint,
    llLabelBussinessWhite, llLabelBussinessYellow: TLabel;
  lpZalozky: TPageControl;
  lpZalozka: TTabSheet;
  //lrRadio: TRadioButton;
  lbDivide, lbToProduced,
    lbButtonStorno, (*lbButtonOK,*) lbButtonRefresh, lbButtonMulti, lbMultiBuss,
    lbDatePlus, lbDateMinus: TButton;
  lcComboType: TComboBox;
  lgGroupStates: TGroupBox;
  lcCheckS01, lcCheckS02, lcCheckS03, lcCheckS04: TCheckBox;
  ldDateView, ldToProdDate: TDateEdit;
  leSearchInCode, leSearchInName, leToProdRelay: TEdit;
begin
  giRowOfBusOrderToHighligt := 0; // na počátku nezvýrazňujeme nic

  if not(Sender is TComponent) then exit;
  lmSite:=TComponent(Sender).site;
  if not(Assigned(lmSite)) then exit;
  
  lmContext:=lmSite.SiteContext;
  gmContext := lmContext;
  gApp:=lmContext.GetAbraOLEApplication;

  if SiteEdit(lmSite) then begin
    ShowMessage('Nelze v režimu editace');
    exit;
  end;
  
  LogTime;
  
  lsUserID := NxGetActualUserID(gmContext.GetObjectSpace);
  loUser := gmContext.GetObjectSpace.CreateObject(Class_SecurityUser);
  try
    if loUser.Test(lsUserID) then
    begin
      loUser.Load(lsUserID, nil);
      
      liFormWidth  := min(    loUser.GetFieldValueAsInteger('X_FormCapacitiesWidth' )       , Screen.Width );
      liFormHeight := min(max(loUser.GetFieldValueAsInteger('X_FormCapacitiesHeight'), 400) , Screen.Height); // max nutné - jinak se zobrazí chybně
      liFormLeft   := loUser.GetFieldValueAsInteger('X_FormCapacitiesLeft');
        if liFormLeft >= Screen.Width  then liFormLeft := 0;
      liFormTop    := loUser.GetFieldValueAsInteger('X_FormCapacitiesTop');
        if liFormTop  >= Screen.Height then liFormTop  := 0;

      lsGBussColWidths     := loUser.GetFieldValueAsString('X_ColWidthsCapGBussiness'     );
      lsGProdColWidths     := loUser.GetFieldValueAsString('X_ColWidthsCapGProduction'    );
      lsGProdPlanColWidths := loUser.GetFieldValueAsString('X_ColWidthsCapGProductionPlan');
      lsGProdActPlanColWidths := loUser.GetFieldValueAsString('X_ColWidthsCapGProductionPlanA');
    end
    else
    begin
      liFormWidth  := min(1000, Screen.Width);
      liFormHeight := min( 700, Screen.Height);
      liFormLeft   := 0;
      liFormTop    := 0;
      
      lsGBussColWidths     := '';
      lsGProdColWidths     := '';
      lsGProdPlanColWidths := '';
      lsGProdActPlanColWidths := '';
    end;
  finally
    loUser.Free;
  end;

  liPosY := 0;
  lfForm:=nil;
  try
    lfForm:=TForm.Create(nil);
    with lfForm do
    begin
      ClientWidth := liFormWidth;
      ClientHeight := liFormHeight;
      Left := liFormLeft;
      Top := liFormTop;
      BorderStyle := bsSizeable;
      Caption:='Kapacity';
      BorderIcons:=nil;
      DoubleBuffered:=sDoubleBuff;
      Font.Name:=GetFormFont(Font.Name);
      VertScrollBar.Visible := false;
      HorzScrollBar.Visible := false;
      OnClose := @FormClose;
    end;
    GlobParams.GetOrCreateParam(dtString,'MOVAT_ID'+IntToStr(ObjToInt(lfForm))).AsString:='';
    GlobParams.GetOrCreateParam(dtString,'CUR_ID'+IntToStr(ObjToInt(lfForm))).AsString:='';

    llLabel := CreateLabelP(lfForm,lfForm,0,0,'Rozpis','Rozpis');
    with llLabel do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      //Left:=max(0,(lfForm.ClientWidth-Width) div 2);
      left := 5;
      Top := liPosY;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      Font.Height := 20;
      Font.Style := [fsBold];
      liPosY := liPosY + Height + 5;
    end;

(*  // nahrazeno comboBoxem
    lrRadio:=TRadioButton.Create(lfForm);
    with lrRadio do begin
      Parent:=lfForm;
      Width:=80;
      Name:='RDay';
      Left:=lfForm.ClientWidth div 2-Width;
      Top:=liPosY;
      Caption:='Denní';
      Checked:=true;
      OnClick:=@RadioClick;
      //liPosY := liPosY + Height + 5; // na stejné úrovni s dalším radiem
    end;

    lrRadio:=TRadioButton.Create(lfForm);
    with lrRadio do begin
      Parent:=lfForm;
      Width:=80;
      Name:='RWeek';
      Left:=lfForm.ClientWidth div 2;
      Top:=liPosY;
      Caption:='Týdenní';
      Checked:=false;
      OnClick:=@RadioClick;
      liPosY := liPosY + Height + 5;
    end;    *)
    
    lcComboType := TComboBox.Create(lfForm);
    with lcComboType do
    begin
      Parent:=lfForm;
      Name:='comboType';
      Width:=300;
      Left := lfForm.ClientWidth - Width;
      Top:=0;
      Style:=csDropDownList;
      //Items.CommaText:=Text;
      //ParentShowHint:=false;
      //ShowHint:=Hint<>'';
      //DoubleBuffered:=sDoubleBuff;
      //Hint:=Hint;
      // liPosY := liPosY + Height; // vedle labelu Rozpis
      Items.Add('Zobrazení celých týdnů');
      Items.Add('Zobrazení jednotlivých dní');
      ItemIndex:=0;
      OnChange := @comboTypeChange;
      Anchors := [akRight, akTop];
    end;
    
    lbDatePlus := CreateButtonP(lfForm,lfForm,0,2,'BDatePlus','+','Posun zobrazených kapacit');
    lbDatePlus.Height := lcComboType.Height * 4 div 5 + 1;
    lbDatePlus.Width := lbDatePlus.Height;
    lbDatePlus.Left := lcComboType.Left - lbDatePlus.Width - 5;
    lbDatePlus.OnClick := @OnCapacityGridShift;
    lbDatePlus.Anchors := [akRight, akTop];

    lbDateMinus := CreateButtonP(lfForm,lfForm,0,2,'BDateMinus','-','Posun zobrazených kapacit');
    lbDateMinus.Height := lbDatePlus.Height;
    lbDateMinus.Width := lbDatePlus.Height;
    lbDateMinus.Left := lbDatePlus.Left - lbDateMinus.Width;
    lbDateMinus.OnClick := @OnCapacityGridShift;
    lbDateMinus.Anchors := [akRight, akTop];

    ldDateView := CreateDateEditP(lfForm, lfForm, 0, 0, cFldW, 'DDateView', now, 'Zobraz plán od data');
    ldDateView.Left := lbDateMinus.Left - ldDateView.Width - 5;
    ldDateView.OnExit := @DDateViewChange;
    ldDateView.Anchors := [akRight, akTop];

    llLabelHighlightHint := CreateLabelP(lfForm,lfForm,0,0,'HighlightHint','');
    with llLabelHighlightHint do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      Top := 0;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      Left := ldDateView.Left - Width - 5;
      Anchors := [akRight, akTop];
    end;

    lgDay := TStringGrid.Create(lfForm);
    with lgDay do begin
      Parent:=lfForm;
      Left := 0; //max(0,(Screen.Width-Width) div 2);
      Top := liPosY;
      Width:=lfForm.ClientWidth;
      Name := 'GDay';
      //      Anchors:=[akLeft,akTop,akBottom,akRight];}
      //Align:=alClient;
      Visible:=false;

      DefaultRowHeight:=18;
      ScrollBars:=ssBoth;
      //SetGridOptions(grid,true,false,true);
      //OnExit:=@GridExit;
      //OnSetEditText:=@GridEdit;
      //OnGetEditText:=@GridStartEdit;
      OnSelectCell:=@GridDaySelect;
      OnDrawCell:=@GridDrawCell;
      OnDblClick := @GridDayDblClick;
      //OnColumnMoved:=@GridColMoved;
      DefaultDrawing:=false;
     ///Name:='Grid';
//      DoubleBuffered:=sDoubleBuff;
      DoubleBuffered:=true;
      //OnKeyDown:=@GridKeyDown;
      //OnMouseWheelUp:=@GridMouseWheelUp;
      //OnMouseWheelDown:=@GridMouseWheelDown;
      Anchors := [akLeft, akRight, akTop];
    end;

    lgWeek := TStringGrid.Create(lfForm);
    with lgWeek do begin
      Parent:=lfForm;
      Left := 0; //max(0,(Screen.Width-Width) div 2);
      Top := liPosY;
      Width:=lfForm.ClientWidth;
      Name := 'GWeek';
//      Height:=tree.Height;
//      Anchors:=[akLeft,akTop,akBottom,akRight];}
      //Align:=alClient;
      Visible:=true;

      DefaultRowHeight:=18;
      ScrollBars:=ssBoth;
      //SetGridOptions(grid,true,false,true);
      //OnExit:=@GridExit;
      //OnSetEditText:=@GridEdit;
      //OnGetEditText:=@GridStartEdit;
      OnSelectCell:=@GridWeekSelect;
      OnDrawCell:=@GridDrawCell;
      //OnColumnMoved:=@GridColMoved;
      DefaultDrawing:=false;
     ///Name:='Grid';
//      DoubleBuffered:=sDoubleBuff;
      DoubleBuffered:=true;
      //OnKeyDown:=@GridKeyDown;
      //OnMouseWheelUp:=@GridMouseWheelUp;
      //OnMouseWheelDown:=@GridMouseWheelDown;
      Anchors := [akLeft, akRight, akTop];
    end;
    LogTime('Start 1');
    fillCapacityGrids(lmContext, lgDay, lgWeek);
    LogTime('Grid 1');
    setCapacityGridColsWidth(lgDay);
    lgDay.Width := lfForm.ClientWidth; //lgDay.ColWidths(0) + lgDay.ColWidths(1) + 2*lgDay.GridLineWidth + cShownDaysInGrid * (lgDay.ColWidths(2) + lgDay.ColWidths(3) + 2*lgDay.GridLineWidth) + 3;
    lgDay.Left := 0; //max(0,(lfForm.Width-lgDay.Width) div 2);
    setCapacityGridColsWidth(lgWeek);
    lgWeek.Width := lfForm.ClientWidth;
    lgWeek.Left := 0;
    //llLabel := CreateLabelP(lfForm,lfForm,0,lgWeek.Top+lgWeek.Height,'llLabelLegend','Legenda: 39+25+7   29/71/100 => 39 jednotek je rezervováno (světle modře), 25 jednotek je plánováno a nevyrobeno (žlutě), 7 je již vyrobeno (zeleně), 29 je volná kapacita (bíle), 71 je obsazená kapacita, 100 je celková kapacita. Přeplnění kapacity značeno červeně.');
    llLabel := CreateLabelP(lfForm,lfForm,5,lgWeek.Top+lgWeek.Height,'llLabelLegend','Legenda: ');
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendRes','rezervováno');
    llLabel.Transparent := false;
    llLabel.Color := csS10color;
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendPlus',' + ');
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendPlan','naplánováno');
    llLabel.Transparent := false;
    llLabel.Color := csS30color;
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendPlus1',' + ');
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendDone','vyrobeno');
    llLabel.Transparent := false;
    llLabel.Color := csS35color;
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendUnit',' jednotek');
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width + ldDateView.width,lgWeek.Top+lgWeek.Height,'llLabelLegendFree','volná');
    llLabel.Transparent := false;
    llLabel.Color := $ffffff;
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendCap','/obsazená/celková kapacita směny.');
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width + ldDateView.width,lgWeek.Top+lgWeek.Height,'llLabelLegendFill',' Přeplněná');
    llLabel.Transparent := false;
    llLabel.Color := $003F3FFF;
    llLabel := CreateLabelP(lfForm,lfForm,llLabel.Left + llLabel.Width,lgWeek.Top+lgWeek.Height,'llLabelLegendCap1',' kapacita směny.');

    if lgWeek.Visible then liPosY := liPosY + lgWeek.Height + 20
    else liPosY := liPosY + lgDay.Height + 20;
    
    lbButtonStorno:=CreateButtonP(lfForm,lfForm,0,liPosY,'BStorno','Konec','Zavře okno');
    lbButtonStorno.Width:=75;
    lbButtonStorno.Height:=30;
    lbButtonStorno.Left := lfForm.ClientWidth - lbButtonStorno.Width;
    lbButtonStorno.Top := lfForm.ClientHeight - lbButtonStorno.Height;
    lbButtonStorno.OnClick:=@BStornoClick;
    lbButtonStorno.Anchors := [akRight, akBottom];

(*    lbButtonOK:=CreateButtonP(lfForm,lfForm,0,liPosY,'BOK','OK','Potvrzení změn');
    lbButtonOK.Width:=75;
    lbButtonOK.Height:=30;
    lbButtonOK.Left := lbButtonStorno.Left - lbButtonOK.Width;
    lbButtonOK.Top := lfForm.ClientHeight - lbButtonOK.Height;
    lbButtonOK.OnClick:=@BOKClick;
    lbButtonOK.Anchors := [akRight, akBottom];*)

    lbButtonRefresh:=CreateButtonP(lfForm,lfForm,0,liPosY,'BRefresh','Refresh','Znovu načte všechna data');
    lbButtonRefresh.Width:=75;
    lbButtonRefresh.Height:=30;
    lbButtonRefresh.Left := lbButtonStorno.Left - lbButtonRefresh.Width;
    lbButtonRefresh.Top := lbButtonStorno.Top;
    lbButtonRefresh.OnClick:=@BRefreshClick;
    lbButtonRefresh.Anchors := [akRight, akBottom];

    llLabel := CreateLabelP(lfForm,lfForm,0,0,'LabelSearchCode','Filtruj zakázky dle kódu');
    with llLabel do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      Top := lfForm.ClientHeight - lbButtonStorno.Height;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      Left := 5;
      Anchors := [akLeft, akBottom];
    end;

    leSearchInCode := CreateEditP(lfForm, lfForm, llLabel.Left + llLabel.Width + 5, lfForm.ClientHeight - lbButtonStorno.Height, 100, 'ESearchInCode','','');
    leSearchInCode.Anchors := [akLeft, akBottom];

    llLabel := CreateLabelP(lfForm,lfForm,0,0,'LabelSearchName','Filtruj zakázky dle jména');
    with llLabel do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      Top := lfForm.ClientHeight - lbButtonStorno.Height;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      Left := leSearchInCode.Left + leSearchInCode.Width + 25;
      Anchors := [akLeft, akBottom];
    end;

    leSearchInName := CreateEditP(lfForm, lfForm, llLabel.Left + llLabel.Width + 5, lfForm.ClientHeight - lbButtonStorno.Height,100, 'ESearchInName','','');
    leSearchInName.Anchors := [akLeft, akBottom];

    leSearchInCode.OnChange := @OnSearchEditChange;
    leSearchInName.OnChange := @OnSearchEditChange;

    lpZalozky := TPageControl.Create(lfForm);
    with lpZalozky do begin
      Parent:=lfForm;
      Left:=0;
      Top:=liPosY;
      //lfForm.VertScrollBar.Visible:=false;
      //lfForm.HorzScrollBar.Visible:=false;
      Width:=lfForm.ClientWidth;
      //Style:=tsButtons;
      Height:=lfForm.ClientHeight-liPosY-lbButtonStorno.Height -5;
      Name:='Zakazky';
      //OnGetImageIndex:=@DummyImageIndex;
      //liPosY:=liPosY+Height +5;
      Anchors := [akLeft, akRight, akTop, akBottom];
    end;

    lpZalozka:=MakePage(lpZalozky,'Obchodní zakázky','Obch',0,true);
    
    liPosZalozkaY := 0;
    lgGroupStates := CreateGroupP(lfForm, lpZalozka, 0, liPosZalozkaY, lpZalozka.ClientWidth,cRowH+cgroupH,'GStavyObch','Zobraz zakázky ve stavech','');
    lgGroupStates.Anchors:=[akLeft,akTop,akRight];
    liPosGroupX := 5;
    liPosGroupY := 20;
    lcCheckS01 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 280,
      'check' + csS10id, StringReplace(getStateCodeName(gmContext, csS10id), '"', '', [rfReplaceAll]) + ' (světle modře)', '');
    lcCheckS01.Checked := true;
    lcCheckS01.Anchors:=[akLeft,akTop];
    liPosGroupX := liPosGroupX + lcCheckS01.Width + 5;
    lcCheckS02 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 280,
      'check' + csS15id, StringReplace(getStateCodeName(gmContext, csS15id), '"', '', [rfReplaceAll]) + ' (tmavě modře)', '');
    lcCheckS02.Checked := true;
    lcCheckS02.Anchors:=[akLeft,akTop];
    liPosGroupX := liPosGroupX + lcCheckS02.Width + 5;
    lcCheckS03 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 280,
      'check' + csS20id, StringReplace(getStateCodeName(gmContext, csS20id), '"', '', [rfReplaceAll]) + ' (růžově)', '');
    lcCheckS03.Checked := true;
    lcCheckS03.Anchors:=[akLeft,akTop];
    lcCheckS01.OnClick := @CheckBussinessClick;
    lcCheckS02.OnClick := @CheckBussinessClick;
    lcCheckS03.OnClick := @CheckBussinessClick;
    liPosZalozkaY := liPosZalozkaY + lgGroupStates.Height + 5;

(*  // údajně není potřeba
    llLabelBussiness := CreateLabelP(lfForm,lpZalozka,0,0,'LabelNadpisObchZalozka','Obchodní zakázky');
    with llLabelBussiness do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      //Color := clWhite;
      //Left := 0;
      //Top := liPosY;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      Font.Height := 20;
      Font.Style := [fsBold];
      liPosZalozkaY := liPosZalozkaY + Height + 5;
    end;
*)

    lbMultiBuss:=CreateMultiButtonP(lfForm,lpZalozka,0, lpZalozka.ClientHeight - 25, 75,
      'BMultiBuss','Smlouva','"Tisk smlouvy","Otevření smlouvy"', '');
    //lbMultiBuss.Width:=150;
    //lbMultiBuss.Height:=17;
    lbMultiBuss.OnClick:=@BMultiClick;
    lbMultiBuss.Anchors := [akLeft, akBottom];
    TControl(lbMultiBuss.FindComponent('SpeedB')).Anchors:=[akLeft,akBottom];

    (*lbBussinessFilter:=CreateButtonP(lfForm,lpZalozka,lbMultiBuss.Width+15,liPosZalozkaY,'BBussinessFilter','Zobrazit nezaplacené','Zobrazí i nezaplacené zakázky');
    lbBussinessFilter.Width:=150;
    //lbBussinessFilter.Height:=17;
    lbBussinessFilter.Top := lpZalozka.ClientHeight - lbBussinessFilter.Height;
    lbBussinessFilter.OnClick:=@BBussinessFilterClick;
    lbBussinessFilter.Anchors := [akLeft, akBottom];*)

    (*llLabelBussinessWhite := CreateLabelP(lfForm,lpZalozka,lbBussinessFilter.Left + lbBussinessFilter.Width+5,liPosZalozkaY,'VysvetlivkyBile','Bílá zakázka = zaplacená,');
    with llLabelBussinessWhite do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      //Left := 0;
      Top := lpZalozka.ClientHeight - lbBussinessFilter.Height;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      //Font.Height := 20;
      //Font.Style := [fsBold];
      //liPosZalozkaY := liPosZalozkaY + Height + 5;
      Color := clWhite;
      Visible:=false;
      Anchors := [akLeft, akBottom];
    end;

    llLabelBussinessYellow := CreateLabelP(lfForm,lpZalozka,llLabelBussinessWhite.Left+llLabelBussinessWhite.Width + 5,liPosZalozkaY,'VysvetlivkyZlute','žlutá zakázka = nezaplacená');
    with llLabelBussinessYellow do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      //Left := llLabelBussinessWhite.Width + 5;
       Top := lpZalozka.ClientHeight - lbBussinessFilter.Height;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      //Font.Height := 20;
      //Font.Style := [fsBold];
      //liPosZalozkaY := liPosZalozkaY + Height + 5;
      Color := clYellow;
      Visible:=false;
      Anchors := [akLeft, akBottom];
    end;*)

    lbDivide:=CreateButtonP(lfForm,lpZalozka,0,liPosZalozkaY,'BDivide','Rozděl','Otevře formulář pro rozdělení');
    lbDivide.Width:=150;
    //lbDivide.Height:=17;
    lbDivide.Left := lpZalozka.ClientWidth - lbDivide.Width;
    lbDivide.Top := lpZalozka.ClientHeight - lbMultiBuss.Height;
    lbDivide.OnClick:=@BDivideClick;
    lbDivide.Anchors := [akRight, akBottom];

    lgBussiness := TStringGrid.Create(lfForm);
    with lgBussiness do begin
      Parent:=lpZalozka;
      Left := 0; //max(0,(Screen.Width-Width) div 2);
      Top := liPosZalozkaY;
      Width:=lpZalozka.ClientWidth;
      Height := lpZalozka.ClientHeight - lbMultiBuss.Height - 5 - liPosZalozkaY;
      Name := 'GBussiness';
      //Align:=alClient;
      FixedCols:=0;
      RowCount:=2;
      FixedRows:=1;
      Visible:=true;

      Options := [goFixedVertLine,goFixedHorzLine,goVertLine,goHorzLine,
        goDrawFocusSelected,goColSizing,
        goRowSelect,goThumbTracking];
      DefaultRowHeight:=18;
      ScrollBars:=ssBoth;
      //SetGridOptions(grid,true,false,true);
      //OnExit:=@GridExit;
      //OnSetEditText:=@GridEdit;
      //OnGetEditText:=@GridStartEdit;
      //OnSelectCell:=@GridSelect;
      OnDrawCell:=@GridDrawCell;
      //OnColumnMoved:=@GridColMoved;
      DefaultDrawing:=false;
     ///Name:='Grid';
//      DoubleBuffered:=sDoubleBuff;
      DoubleBuffered:=true;
      //OnKeyDown:=@GridKeyDown;
      //OnMouseWheelUp:=@GridMouseWheelUp;
      //OnMouseWheelDown:=@GridMouseWheelDown;
      Anchors:=[akLeft,akTop,akBottom,akRight];
    end;
    LogTime('Start 2');
    fillGridBusOrders(lmContext, lgBussiness, true, createCondition(lfForm, lgBussiness));
    LogTime('Grid 2');
    setGridColsWidth(lgBussiness, lsGBussColWidths);

    lpZalozka:=MakePage(lpZalozky,'Výrobní zakázky','Vyr',0,true);
    liPosZalozkaY := 0;
    lgGroupStates := CreateGroupP(lfForm, lpZalozka, 0, liPosZalozkaY, lpZalozka.ClientWidth,cRowH+cgroupH,'GStavy','Zobraz zakázky ve stavech','');
    lgGroupStates.Anchors:=[akLeft,akTop,akRight];
    liPosGroupX := 5;
    liPosGroupY := 20;
    lcCheckS01 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 210,
      'check' + csS22id, StringReplace(getStateCodeName(gmContext, csS22id), '"', '', [rfReplaceAll]) + ' (růžově)', '');
    lcCheckS01.Checked := true;
    lcCheckS01.Anchors:=[akLeft,akTop];
    liPosGroupX := liPosGroupX + lcCheckS01.Width + 5; // ERR-76/2012, bod 2
    lcCheckS02 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 210,
      'check' + csS25id, StringReplace(getStateCodeName(gmContext, csS25id), '"', '', [rfReplaceAll]) + ' (fialově)', '');
    lcCheckS02.Checked := true;
    lcCheckS02.Anchors:=[akLeft,akTop];
    liPosGroupX := liPosGroupX + lcCheckS02.Width + 5; // ERR-76/2012, bod 2
    lcCheckS03 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 210,
      'check' + csS30id, StringReplace(getStateCodeName(gmContext, csS30id), '"', '', [rfReplaceAll]) + ' (žlutě)', '');
    lcCheckS03.Checked := true;
    lcCheckS03.Anchors:=[akLeft,akTop];
    liPosGroupX := liPosGroupX + lcCheckS03.Width + 5; // ERR-76/2012, bod 2
    lcCheckS04 := CreateCheckP(lfForm, lgGroupStates, liPosGroupX, liPosGroupY, 210,
      'check' + csS35id, StringReplace(getStateCodeName(gmContext, csS35id), '"', '', [rfReplaceAll]) + ' (zeleně)', '');
    lcCheckS04.Checked := true;
    lcCheckS04.Anchors:=[akLeft,akTop];
    lcCheckS01.OnClick := @CheckProductionClick;
    lcCheckS02.OnClick := @CheckProductionClick;
    lcCheckS03.OnClick := @CheckProductionClick;
    lcCheckS04.OnClick := @CheckProductionClick;

    liPosZalozkaY := liPosZalozkaY + lgGroupStates.Height + 5;
    lbToProduced:=CreateButtonP(lfForm,lpZalozka,0,liPosZalozkaY,'BToProduced'+lpZalozka.Name, 'Označ jako vyrobenou','Označí vybranou zakázku jako vyrobenou');
    lbToProduced.Width:=150;
    //lbToProduced.Height:=17;
    lbToProduced.Left := lpZalozka.ClientWidth - lbDivide.Width;
    lbToProduced.Top := lpZalozka.ClientHeight - lbMultiBuss.Height;
    lbToProduced.OnClick:=@BToProducedClick;
    lbToProduced.Anchors:=[akRight,akBottom];
    
    leToProdRelay := CreateEditP(lfForm, lpZalozka, 0, lbToProduced.Top, 20, 'leToProdRelay'+lpZalozka.Name, '', '');
    leToProdRelay.Left := lbToProduced.Left - leToProdRelay.Width - 5;
    leToProdRelay.Anchors:=[akRight,akBottom];
    leToProdRelay.OnChange := @onEditRelayChange;

    llLabel := CreateLabelP(lfForm, lpZalozka, 0, lbToProduced.Top, 'llRelToProd'+lpZalozka.Name, 'Směna výroby');
    llLabel.Left := leToProdRelay.Left - llLabel.Width - 5;
    llLabel.Anchors:=[akRight,akBottom];

    ldToProdDate := CreateDateEditP(lfForm, lpZalozka, 0, lbToProduced.Top, cFldW, 'ldToProdDate'+lpZalozka.Name, 0, '');
    ldToProdDate.Left := llLabel.Left - ldToProdDate.Width - 10;
    ldToProdDate.Anchors:=[akRight,akBottom];

    llLabel := CreateLabelP(lfForm, lpZalozka, 0, lbToProduced.Top, 'llDateToProd'+lpZalozka.Name, 'Datum výroby');
    llLabel.Left := ldToProdDate.Left - llLabel.Width - 5;
    llLabel.Anchors:=[akRight,akBottom];

    lbButtonMulti := CreateMultiButtonP(lfForm, lpZalozka, 0, lpZalozka.ClientHeight - lbToProduced.Height, 75,
      'BMulti', 'Tisk', 'Smlouva,"Rozpiska výztuh a Výrobní list","Průvodka zakázky"', '');
    lbButtonMulti.OnClick := @BMultiClick;
    lbButtonMulti.Anchors:=[akLeft,akBottom];
    TControl(lbButtonMulti.FindComponent('SpeedB')).Anchors:=[akLeft,akBottom];

    llLabel := CreateLabelP(lfForm,lpZalozka,0,lpZalozka.ClientHeight - lbToProduced.Height,'VysvetlivkaZaplan','Zaplánování vybrané zakázky proveďte kliknutím na směnu v denním plánu.');
    with llLabel do
    begin
      //Width := 1000;
      //Height := 50;
      //BorderStyle:=bsDialog;
      //Caption:='Týdenní rozpis';
      //BorderIcons:=nil;
      //DoubleBuffered:=sDoubleBuff;
      Font.Height := 14;
      Font.Style := [fsBold];
      Left:=lbButtonMulti.Left + lbButtonMulti.Width + 20;
      Anchors:=[akLeft,akBottom];
    end;

    lgProduction := TStringGrid.Create(lfForm);
    with lgProduction do begin
      Parent:=lpZalozka;
      Left := 0; //max(0,(Screen.Width-Width) div 2);
      Top := liPosZalozkaY;
      Width:=lpZalozka.ClientWidth;
      Height := lpZalozka.ClientHeight - liPosZalozkaY - lbToProduced.Height - 5;
      Name := 'GProduction';
      //Align:=alClient;
      FixedCols:=0;
      //RowCount:=3;
      FixedRows:=1;
      Visible:=true;

      DefaultRowHeight:=18;
      ScrollBars:=ssBoth;
      //SetGridOptions(grid,true,false,true);
      options := [goFixedVertLine,goFixedHorzLine,goVertLine,goHorzLine,
        goDrawFocusSelected,goColSizing, goRowSelect,goThumbTracking];

      //OnExit:=@GridExit;
      //OnSetEditText:=@GridEdit;
      //OnGetEditText:=@GridStartEdit;
      ///OnSelectCell:=@GridSelect;
      OnDrawCell:=@GridDrawCell;
      //OnColumnMoved:=@GridColMoved;
      DefaultDrawing:=false;
     ///Name:='Grid';
//      DoubleBuffered:=sDoubleBuff;
      DoubleBuffered:=true;
      //OnKeyDown:=@GridKeyDown;
      //OnMouseWheelUp:=@GridMouseWheelUp;
      //OnMouseWheelDown:=@GridMouseWheelDown;
      OnClick := @GridProductionCellClick;
      Anchors:=[akLeft,akTop,akBottom,akRight];
    end;
    LogTime('Start 3');
    fillGridBusOrders(lmContext, lgProduction, false,
      createCondition(lfForm, lgProduction));
    LogTime('Grid 3');
    setGridColsWidth(lgProduction, lsGProdColWidths);

    lpZalozka:=MakePage(lpZalozky,'Plán na vybranou směnu','Zaplan',0,true);
    lbToProduced:=CreateButtonP(lfForm,lpZalozka,0,liPosZalozkaY,'BToProduced'+lpZalozka.Name, 'Označ jako vyrobenou','Označí vybranou zakázku jako vyrobenou');
    lbToProduced.Width:=150;
    //lbToProduced.Height:=17;
    lbToProduced.Left := lpZalozka.ClientWidth - lbToProduced.Width;
    lbToProduced.Top := lpZalozka.ClientHeight - lbToProduced.Height;
    lbToProduced.OnClick:=@BToProducedClick;
    lbToProduced.Anchors:=[akRight,akBottom];

    leToProdRelay := CreateEditP(lfForm, lpZalozka, 0, lbToProduced.Top, 20, 'leToProdRelay'+lpZalozka.Name, '', '');
    leToProdRelay.Left := lbToProduced.Left - leToProdRelay.Width - 5;
    leToProdRelay.Anchors:=[akRight,akBottom];
    leToProdRelay.OnChange := @onEditRelayChange;

    llLabel := CreateLabelP(lfForm, lpZalozka, 0, lbToProduced.Top, 'llRelToProd'+lpZalozka.Name, 'Směna výroby');
    llLabel.Left := leToProdRelay.Left - llLabel.Width - 5;
    llLabel.Anchors:=[akRight,akBottom];

    ldToProdDate := CreateDateEditP(lfForm, lpZalozka, 0, lbToProduced.Top, cFldW, 'ldToProdDate'+lpZalozka.Name, 0, '');
    ldToProdDate.Left := llLabel.Left - ldToProdDate.Width - 10;
    ldToProdDate.Anchors:=[akRight,akBottom];
    
    llLabel := CreateLabelP(lfForm, lpZalozka, 0, lbToProduced.Top, 'llDateToProd'+lpZalozka.Name, 'Datum výroby');
    llLabel.Left := ldToProdDate.Left - llLabel.Width - 5;
    llLabel.Anchors:=[akRight,akBottom];

    lgProductionPlan := TStringGrid.Create(lfForm);
    with lgProductionPlan do begin
      Parent:=lpZalozka;
      Left := 0; //max(0,(Screen.Width-Width) div 2);
      Top := 0;
      Width:=lpZalozka.ClientWidth;
      Height := lbToProduced.Top - 5;
      Name := 'GProductionPlan';
//      Height:=tree.Height;
      //Align:=alClient;
      FixedCols:=0;
      //RowCount:=3;
      FixedRows:=1;
      Visible:=true;

      DefaultRowHeight:=18;
      ScrollBars:=ssBoth;
      //SetGridOptions(grid,true,false,true);
      options := [goFixedVertLine,goFixedHorzLine,goVertLine,goHorzLine,
        goDrawFocusSelected,goColSizing, goRowSelect,goThumbTracking];

      //OnExit:=@GridExit;
      //OnSetEditText:=@GridEdit;
      //OnGetEditText:=@GridStartEdit;
      //OnSelectCell:=@GridProductionPlanSelect;
      OnDrawCell:=@GridDrawCell;
      //OnColumnMoved:=@GridColMoved;
      DefaultDrawing:=false;
     ///Name:='Grid';
//      DoubleBuffered:=sDoubleBuff;
      DoubleBuffered:=true;
      //OnKeyDown:=@GridKeyDown;
      //OnMouseWheelUp:=@GridMouseWheelUp;
      //OnMouseWheelDown:=@GridMouseWheelDown;
      Anchors:=[akLeft,akTop,akBottom,akRight];
    end;

    lpZalozka:=MakePage(lpZalozky,'Zakázky na zvolenou směnu','ZaplanZak',0,true);
    lbToProduced:=CreateButtonP(lfForm,lpZalozka,0,liPosZalozkaY,'BToProduced'+lpZalozka.Name, 'Označ jako vyrobenou','Označí vybranou zakázku jako vyrobenou');
    lbToProduced.Width:=150;
    //lbToProduced.Height:=17;
    lbToProduced.Left := lpZalozka.ClientWidth - lbToProduced.Width;
    lbToProduced.Top := lpZalozka.ClientHeight - lbToProduced.Height;
    lbToProduced.OnClick:=@BToProducedClick;
    lbToProduced.Anchors:=[akRight,akBottom];

    leToProdRelay := CreateEditP(lfForm, lpZalozka, 0, lbToProduced.Top, 20, 'leToProdRelay'+lpZalozka.Name, '', '');
    leToProdRelay.Left := lbToProduced.Left - leToProdRelay.Width - 5;
    leToProdRelay.Anchors:=[akRight,akBottom];
    leToProdRelay.OnChange := @onEditRelayChange;

    llLabel := CreateLabelP(lfForm, lpZalozka, 0, lbToProduced.Top, 'llRelToProd'+lpZalozka.Name, 'Směna výroby');
    llLabel.Left := leToProdRelay.Left - llLabel.Width - 5;
    llLabel.Anchors:=[akRight,akBottom];

    ldToProdDate := CreateDateEditP(lfForm, lpZalozka, 0, lbToProduced.Top, cFldW, 'ldToProdDate'+lpZalozka.Name, 0, '');
    ldToProdDate.Left := llLabel.Left - ldToProdDate.Width - 10;
    ldToProdDate.Anchors:=[akRight,akBottom];

    llLabel := CreateLabelP(lfForm, lpZalozka, 0, lbToProduced.Top, 'llDateToProd'+lpZalozka.Name, 'Datum výroby');
    llLabel.Left := ldToProdDate.Left - llLabel.Width - 5;
    llLabel.Anchors:=[akRight,akBottom];

    lgProductionActPlan := TStringGrid.Create(lfForm);
    with lgProductionActPlan do begin
      Parent:=lpZalozka;
      Left := 0; //max(0,(Screen.Width-Width) div 2);
      Top := 0;
      Width:=lpZalozka.ClientWidth;
      Height := lbToProduced.Top - 5;
      Name := 'GProductionActPlan';
//      Height:=tree.Height;
      //Align:=alClient;
      FixedCols:=0;
      //RowCount:=3;
      FixedRows:=1;
      Visible:=true;

      DefaultRowHeight:=18;
      ScrollBars:=ssBoth;
      //SetGridOptions(grid,true,false,true);
      options := [goFixedVertLine,goFixedHorzLine,goVertLine,goHorzLine,
        goDrawFocusSelected,goColSizing, goRowSelect,goThumbTracking];

      //OnExit:=@GridExit;
      //OnSetEditText:=@GridEdit;
      //OnGetEditText:=@GridStartEdit;
      //OnSelectCell:=@GridProductionPlanSelect;
      OnDrawCell:=@GridDrawCell;
      //OnColumnMoved:=@GridColMoved;
      DefaultDrawing:=false;
     ///Name:='Grid';
//      DoubleBuffered:=sDoubleBuff;
      DoubleBuffered:=true;
      //OnKeyDown:=@GridKeyDown;
      //OnMouseWheelUp:=@GridMouseWheelUp;
      //OnMouseWheelDown:=@GridMouseWheelDown;
      Anchors:=[akLeft,akTop,akBottom,akRight];
    end;

    GridWeekSelect(lgWeek, lgWeek.Col, lgWeek.Row, true);
    setGridColsWidth(lgProductionPlan, lsGProdPlanColWidths); // !!! až po selectu
    setGridColsWidth(lgProductionActPlan, lsGProdActPlanColWidths); // !!! až po selectu
    //fillGridBusOrders(lmContext, lgProductionPlan, false,
    //  '((d.code = ''S03'') or (d.code = ''S04''))');
    
     // ERR-76/2012, bod 1
    (*lsTest := '';
    for i := 0 to gaShowPlanBoId.Count - 1 do
    begin
      lsTest := lsTest + IntToStr(i) + ' ' + gaShowPlanBoId[i] + ' '
        + IntToStr(gaShowPlanCapCol[i]) + ' ' + IntToStr(gaShowPlanCapRow[i]) + ' '
        + FloatToStr(gaShowPlanQuantity[i]) + #13#10;
    end;*)
    LogTime('End');
//    ShowMessage(lsTest);

//    ShowMessage(GlobParams.ParamAsString('gLogs',''));
    if lfForm.ShowModal(nil) <>6 then exit;
    //SiteRefresh(lmSite);
  finally
    if Assigned(lfForm) then lfForm.Free;
  end;

end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  lmAction:     TBasicAction;
begin
  GlobParams.GetOrCreateParam(dtInteger,'cntForms',pkInputOutput).AsInteger:=GlobParams.ParamAsInteger('cntForms',0)+1;
  lmAction := Self.GetNewAction;
  lmAction.ShowControl := True;
  lmAction.ShowMenuItem := True;
  lmAction.Caption := '   + Kapacity výroby   ';
  lmAction.Hint := 'Zobrazí náhled na kapacity s možností plánování výroby';
  lmAction.Category := 'tabList, tabDetail';
  lmAction.Name:='actCapacities';
  lmAction.OnExecute := @ShowCapacitiesClick;
end;

begin
end.