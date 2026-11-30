// verze scriptů pro porovnani s verzi web aplikace
const cVersion = '6.2';
      cLogUsers = '';
// Language
const   cLngEmailCaption = 'Online schvalovani ';
        cLngEmailLink = 'Schvalovat můžete na adrese <a href="%s" style="color: #d13251; text-decoration: none;">%s</a> pod svým přístupem.';
        cLngEmailFooter = 'Na email neodpovídejte.';
      cLngEmailConfirmSubject = 'Schválení dokladu';
      cLngEmailSubject = 'Schválená objednávka %s';
      cLngEmailConfirmBody = 'Posíláme Vám v příloze schválenou objednávku, prosíme o potvrzení přijetí kontaktní osobě z formuláře objednávky.';

      cLngEmailCRMFooter = '<a href="%s" style="color: #d13251; text-decoration: none;">Odkaz na detail dokladu </a>.';
      cLngConfirmatorsMessageSummary = 'Schvalovatelé připojili následující komentář :'+ chr(13)+chr(10);

// jayzkove konstanty Reportu do emailu s doklady ke schvaleni
//    cLngReportSubject = 'Dokumenty ke schválení';
      cLngReportHeader = 'Doklady ke schválení';
      cLngReportCaption =  '<table class="ab-pt20" border=0 cellPadding=0 cellSpacing=0 width="100%" style="padding-top: 20px"><tr> ' +
         '<td><h2 class="ab-pt20 ab-pb0 style="FONT-SIZE: 18px; FONT-FAMILY: Verdana, Helvetica, sans-serif; FONT-WEIGHT: 300; COLOR: #37373e; padding: 0px;">$documenttype$</h2></td> ' +
         '<td align="right" style="FONT-SIZE: 10px; font-family: Verdana, Helvetica, sans-serif; COLOR: #37373e; PADDING: 0px; LINE-HEIGHT: 23px;">částka</td></tr>';


      cLngReportBody =  '<tr><td style="font-size: 13px; font-family: Verdana, Helvetica, sans-serif; COLOR: #37373e; PADDING: 0px; LINE-HEIGHT: 23px;">'+
         '<a href="$urldocument$" class="but" style="color:#37373e; text-decoration: none;"  mc:edit="but1">$docdescription$</a></td> '+
         '<td style="font-size: 13px; font-family: Verdana, Helvetica, sans-serif; COLOR: #37373e; PADDING: 0px; LINE-HEIGHT: 23px; text-align: right" align="right"><strong>'+
         '<a href="$urldocument$" class="but" style="color:#37373e; text-decoration: none;" mc:edit="but1">$docamount$</a></strong></td></tr> ';


      cLngButton =    '</table><table width="100%" border="0" cellpadding="0" cellspacing="0"> '+
        '<tr><td align="left" style="padding-top: 20px; padding-bottom: 30px;" class="ab-pb30 ab-pt20"><table border="0" cellpadding="0" cellspacing="0"><tr> ' +
        '<td class="ab-pt15 ab-pb15" align="center" bgcolor="#d13251" style="font-family:Verdana, Helvetica, sans-serif; font-size:11px; line-height:16px; font-weight: bold; color:#FFFFFF; border-radius:2px; padding:8px 15px;">'+
        '<a href="$urlbutton$" class="but" style="color:#FFFFFF; text-decoration: none;" mc:edit="but1">ZOBRAZIT A SCHVÁLIT V APLIKACI</a></td></tr></table></td></tr></table> ';



      cLngEmailWarnRollbackSubject = 'Doklad %s byl zamítnut.';
      cLngEmailWarnRollbackBody = 'Uživatel %s zamítl doklad č. %s ' +chr(13)+chr(10)+ 'na firmu %s, částku %s .';
      cLngEmailNoteBody = 'Odůvodnění';
      cLngEmailReturnBody = 'Doklad %s byl uživatelem %s <strong>vrácen k doplnení</strong>.';
      cLngEmailRejectBody = 'Doklad %s byl uživatelem %s <strong>zamítnut</strong>.';
      cLngEmailChangedBody = 'Doklad %s byl uživatelem %s <strong>změněn</strong>.';
      cLngEmailCheckBody = 'Ověřte, zda bylo zahájeno schvalování';
      cLngRelationMessageHeader = 'Komentář k <a href="%s" style="color: #d13251; text-decoration: none;>%s</a>';
{Tyto constanty jsou do verze 12.03, pak jiz nebudou treba }
const Class_WebServiceDescriptionBusinessObject ='CPUERVRRDARONHML3ONDD2YTTW';
    Class_WebServiceFilterBusinessObject ='OSLDCRYRSUGOFCOZONSAW2C5PC';
    Class_WebServiceModuleBusinessObject ='R1EW1EAWLQNOJHB15IXU22MGUW';
    Class_WebServiceParamBusinessObject =  '3USNFOWV12H4F2XGZRTYXV5MAK';

  // licences
Const
    cLicWebModul = '{A8750A4F-3BEA-4570-84CC-94CDCF940166}';
    cLicPDMDocs = '{82D490E0-BC00-42A7-BAD8-792A59E5F8E8}';

    cModuleRelActivity = 1;
    cModuleRelDocument = 2;
    cPath = 'NxMakeAndGetExportFolder(''Schvalovani'', true)';
    cFile = 'DOcqueue_ID.Code+''_''+ NxPadl( Nxinttostr(OrdNumber),5,''0'')+''_''+ Period_ID.Code+''_Schvalovani.pdf''';



{error messages}
const cErrorField = 'Chyba ve vyrazu pole';
      cErrorLoginTimeOut = 'Pro dlouhou nečinnost není již přihlášení platné';
      cErrorLoginName = 'Prázdné přihlašovací jméno';
      cErrorLoginPasw = 'Prázdné heslo';
      cErrorWrongLogin = 'Přihlášení není platné';
      cErrorLoginWithoutAcces = 'Uživatel nemá oprávnění pro WEB';
      cErrorLicWebModules = 'Počet licencovaných agend pro web je nižší než nastavený počet webových agend.';
      cErrorLisWebUsers = 'Nemáte dostatečný počet licencí pro uživatele s oprávněním k doplňku Webového schvalování.';


//konstanty misto licencovani doplnku
const cLicWebModules = 5;
      cLicPDMDoc = 1;
      
      

const cSQLExpenseTypeID = 'Select id from expensetypes where cODE =  upper('+QuotedStr('%s')+')';
      cSQLDocQueueID = 'Select id from docqueues where cODE =  upper('+QuotedStr('%s')+') and hidden =''N'' and DocumentType = ' + QuotedStr('%s');
      cSQLPeriodForCodeID = 'Select id from periods where cODE =  upper('+QuotedStr( '%s') +') ';
      cSQLPeriodForDateOrID = 'Select GETFIRSTPERIODBYDATES (%s,%s,null) as rperiod_id from globdata';
      cSQLPeriodForDateFbID = 'Select RPERIOD_ID from GETFIRSTPERIODBYDATES (%s,%s,null)';


// sql
      cSQLDocumentID = 'select id from documents where Description = '+QuotedStr('PDF %s')+' and Category_Id = '+QuotedStr('%s');
      cSQLUpdateCRMAct = 'update crmactivities set X_SourceObject = %s, x_source = %s where id = %s';
      cSQLEmailForCRMMessage = 'select id from crmactivities where x_formessage = ''A''';

{
Nicméně v OLE existují procedury, ktere ale nekdo sikovne neudelal u dosle posty.
procedure Confirm(const OBJID: WideString; const Note: WideString);
procedure Reject(const OBJID: WideString; const Note: WideString);
procedure Return(const OBJID: WideString; const Note: WideString);
procedure StartConfirmation(const OBJID: WideString);
}

      cCurrencyRate = 'select ER2.CurrRate from ExchangeRates2 ER2 '  +
                  '  join ExchangeRates ER on ER.ID = ER2.Parent_ID ' +
                  '  where er.currency_id = ''%s'' and ER2.Date$DATE <= %s order by ER2.Date$DATE desc';


//------------------------------------------------------------------------------------

const cSQLConfirmExists = 'select ID from docconfirmations d '+
                          'where  doctype = '+ QuotedStr('P1') +
                           ' and document_id = '+ QuotedStr('%s');

const cSQLConfirmStatus = 'select confirmationstate from docconfirmations d '+
                          'where  doctype = '+ QuotedStr('P1') +
                           ' and document_id = '+ QuotedStr('%s');


      cSQLCountForUser = 'select count (1) from usr$pdmreceiveddocs2 d2 join pdmusers p on d2.pdmuser_id = p.id '+
                          ' where d2.parent_id ='+QuotedStr('%s') +
                          '   and p.securityuser_id ='  +QuotedStr('%s');

      cSQLCountChangedForUser = cSQLCountForUser + ' and d2.LASTCHANGEUSER_ID is not null' ;
const cSQLRowsConfirmators = 'select distinct  s.securityuser_id as user_id, s2.securityuser_id as LEADER_ID '+
                              ' from usr$pdmreceiveddocs2 d2 '+
                              ' join pdmusers s on d2.pdmuser_id = s.id ' +
                              ' left join pdmusers s2 on s.x_LeaderPDMUSer_ID = s2.id' +
                              ' where  d2.parent_id = '+ QuotedStr('%s');

const cSQLRowsConfirmatorsChanged = 'select distinct  s.securityuser_id as user_id, s2.securityuser_id as LEADER_ID '+
                              ' from usr$pdmreceiveddocs2 d2 '+
                              ' join pdmusers s on d2.pdmuser_id = s.id ' +
                              ' left join pdmusers s2 on s.x_LeaderPDMUSer_ID = s2.id' +
                              ' where  d2.lastchangeuser_id is not null and  d2.parent_id = '+ QuotedStr('%s');



const cSQLSumAmountForUser = 'select sum (amount) from usr$pdmreceiveddocs2 d2 left join pdmusers p on d2.pdmuser_id = p.id '+
                          ' where d2.parent_id ='+QuotedStr('%s') ;//+
//                          '   and p.securityuser_id ='  +QuotedStr('%s');
const cSQLUserForAdd = 'select p.securityuser_id as user_id, p2.securityuser_id as leader_id '+
                         'from usr$pdmreceiveddocs2 d2 '+
                         'join pdmusers p on d2.pdmuser_id = p.id '+
                         'left join pdmusers p2 on p2.id = p.x_LeaderPDMUser_ID '+
                          ' where d2.parent_id ='+QuotedStr('%s') +
                              ' and p.securityuser_id  <>  '+QuotedStr('%s') +
                          ' and not exists(select id from docconfirmations2 where parent_id = '+QuotedStr('%s')+
                                              ' and canceled = '+QuotedStr('N')+
                                              ' and ConfirmatorUser_ID = p.securityuser_id '+
                                              ' and ConfirmationState = 0)';
const cSQLRowsAutoConfirmators = 'select distinct  s.securityuser_id as user_id'+
                              ' from usr$pdmreceiveddocs2 d2 '+
                              ' join pdmusers s on d2.pdmuser_id = s.id ' +
                              ' where s.x_AutoApproveElDoc = '+QuotedStr('A')+' and  d2.parent_id = '+ QuotedStr('%s');



      cSQLFindReportbyTable = 'select id from defrolldata a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''%s'''+
                       '   and (a.X_FieldReference) <> '''' ' +
                       '    and lower(a.x_FieldName) like lower(''%s'')';



      cSQLUPDConfirm = 'update USR$PDMRECEIVEDDOCS2 ' +
           ' set LASTCHANGEUSER_ID = null where PARENT_ID = '+QuotedStr('%s') + ' and  LASTCHANGEUSER_ID is not null ' +
           ' and PDMUSER_ID in (select a.id from PDMUSERS a where a.securityuser_id = '+QuotedStr('%s')+')' ;


//------------------------------------------------------------------------------------
// SQL Licence Control
const cSQLLicWebModulesCount =
           'select count(1) from defrolldata '+
           ' where clsid = '+ QuotedStr(Class_WebServiceModuleBusinessObject) +
           '   and hidden = '+ quotedStr('N') + ' and X_FieldForObject = '+QuotedStr('A');

      cSQLLicWebUsersCount =
           'select count(1) from securityusers '+
           '   where Locked = '+ quotedStr('N') + ' and X_WebUSer = '+QuotedStr('A');





const cRowCount = 100; // po4et vracenych radku
const cLngAutoConfirmationNote ='Automatické schválení el. dokladu dle nastavení uživatele pošty.';


Const cSQLExportDynID = 'select datasource from exports where id = ''%s''';
Const cSQLReportDynID = 'select datasource from reports where id = ''%s''';

//  selecty pro schvalovani došlé pošty
Const cSQLRecipientsComment = 'select aa.email from securityuserrolelinks a '+
                                '  join securityusers s on s.id = a.user_id '+
                                '  join addresses aa on aa.id = s.address_id '+
                                ' where  s.locked = ''N'' and nullif(trim(aa.email),'''') is not null '+
                                ' and  a.role_id = ''%s''';


{MS-SQL}
Const cSQLRecipientsComment_MS = 'select aa.email from securityuserrolelinks a '+
                                '  join securityusers s on s.id = a.user_id '+
                                '  join addresses aa on aa.id = s.address_id '+
                                ' where  s.locked = ''N'' and nullif(ltrim(rtrim(aa.email)),'''') is not null '+
                                ' and  a.role_id = ''%s''';

const cSQLCLSIDExist = 'select   X_FIELDNAME'+
                       '  from DEFROLLDATA a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''CPUERVRRDARONHML3ONDD2YTTW'''+
                       '    and lower(a.X_FIELDCLSID) = lower(''%s'')';

const cSQLFieldListID = 'select id from defrolldata a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = '''+Class_webServiceDescriptionBusinessObject+''''+
                       '    and a.X_FieldClass = ''%s'''+
                       '    and lower(a.x_FieldName) = lower(''%s'')';
                       
const cSQLFilterListID = 'select id from defrolldata a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = '''+Class_webServiceFilterBusinessObject+''''+
                       '    and a.X_FieldClass = ''%s'''+
                       '    and lower(a.x_FieldName) = lower(''%s'')';

const cSQLModuleListID = 'select id from defrolldata a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''%s'''+
                       '    and lower(a.x_FieldName) = lower(''%s'')';


const cSQLModuleList  = 'select X_FieldName as ModuleCode,  ' +
                       '   X_FieldCaption as ModuleName,  ' +
                       '   X_FieldSQLValue as ModuleDescription,  '+
                       '   coalesce(x_modulfunctions,''0000000000'')||coalesce(x_modulfunctions2,''0000000000'') as ModuleFunctions,' +
                       '   ''00000000000000000000'' as UserNotFunctions,' +
                       '   X_ModulActNames as Fc_Names, X_FieldFormSpec as ModuleSpec ' +
                       ' from defrolldata a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''%s'''+
                       '    and X_FieldForObject = ''A'' order by a.x_FieldColPosition';

const cSQLModuleListForUser  = 'select a.X_FieldName as ModuleCode,  ' +
                       '   a.X_FieldCaption as ModuleName,  ' +
                       '   a.X_FieldSQLValue as ModuleDescription, ' +
                       '   coalesce(a.x_modulfunctions,''0000000000'')||coalesce(a.x_modulfunctions2,''0000000000'') as ModuleFunctions,' +
                       '   coalesce(b.x_webfunctions,''0000000000'')||coalesce(b.x_webfunctions2,''0000000000'') as UserNotFunctions,' +
                       '   a.X_ModulActNames as Fc_Names, a.X_FieldFormSpec as ModuleSpec ' +
                       ' from defrolldata a,  securityusers b '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''%s'''+
                       '    and b.ID = ''%s'''+
                       '    and a.X_FieldForObject = ''A''' +
                       '    and exists(select s.id from securityusers s where s.id = ''%s''' +
                       '              and upper(s.x_WebModules) like %s ||upper(trim(a.X_FieldName))|| %s )' +
                       '  order by a.X_FieldListPosIndex' ;


{MSSQL}
const cSQLModuleListForUser_MS  = 'select a.X_FieldName as ModuleCode,  ' +
                       '   a.X_FieldCaption as ModuleName,  ' +
                       '   a.X_FieldSQLValue as ModuleDescription, ' +
                       '   coalesce(a.x_modulfunctions,''0000000000'')||coalesce(a.x_modulfunctions2,''0000000000'') as ModuleFunctions,' +
                       '   coalesce(b.x_webfunctions,''0000000000'')||coalesce(b.x_webfunctions2,''0000000000'') as UserNotFunctions,' +
                       '   a.X_ModulActNames as Fc_Names, a.X_FieldFormSpec as ModuleSpec ' +
                       ' from defrolldata a,  securityusers b '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''%s'''+
                       '    and b.ID = ''%s'''+
                       '    and a.X_FieldForObject = ''A''' +
                       '    and exists(select s.id from securityusers s where s.id = ''%s''' +
                       '              and upper(s.x_WebModules) like %s ||upper( ltrim(rtrim(a.X_FieldName)))|| %s )' +
                       '  order by a.X_FieldListPosIndex' ;

const cSQLModuleCollectionList = 'select x_fieldcollection '+
                       ' from defrolldata a '+
                       ' where a.hidden = ''N'' and a.X_FieldForObject = ''A'' and a.x_fieldtype  in (13,16) '+
                       '   and a.CLSID = ''%s'' '+
                       '   and a.x_fieldclass = ''%s'' order by X_FieldListPosIndex ';

const cSQLDefinition = 'select   X_FIELDNAME as FieldName, '+
                       '     X_FIELDREFERENCE as FieldReference,' +
                       '     X_FIELDCOLLECTION as FieldListCollection,' +
                       '     X_FIELDCAPTION as FieldCaption, '+
                       '     X_FieldFormSection as SectionCaption, '+
                       '     case X_FIELDFORMDISPLAY  '+
                       '        when 0 then ''editable'''+
                       '        when 1 then ''readonly'''+
                       '        when 2 then ''viewonly'''+
                       '        when 3 then ''text'''+
                       '     end as FieldDisplay, ' +
                       '     X_FieldRowPosition as RowPosition, '+
                       '     X_FieldColPosition as ColPosition, '+
                       '     X_FieldSectPosition as SectPosition, '+
                       '     X_FIELDFORMSPEC as FieldSpec, ' +
                       '     X_FieldSQLCondition as FieldCondition,' +
                       '     X_FIELDTYPE as FieldType, '+
                       '     X_FIELDOBJECTVALUE as FieldObjectValue,' +
                       '     X_FIELDISID as FieldIsID, '+
                       '     X_FIELDSIZE as FieldSize, '+
                       '     X_FIELDCLASS as FieldClass, '+
                       '     X_FIELDCLSID as FieldCLSID, ' +
                       '     X_FIELDFormWidth as FieldFormWidth, '+
                       '     X_FIELDListWidth as FieldListWidth, '+
                       '     X_FieldSQLTable as FieldSQLTable,' +
                       '     X_FieldSQLVAlue as FieldSQLValue, ' +
                       '     X_FieldForListSortField as SortField,  '+
                       '     X_FieldSysDefinition as SysDef, ' +
                       '     X_FieldForAddOnly as ListNoShow , '+
                       '     X_FieldFormBackColorHEX as FieldFormColor '   +
                       '  from DEFROLLDATA a '+
                       '  where a.hidden = ''N'''+
                       '    and a.CLSID = ''%s'''+
                       '    and lower(a.X_FIELDCLASS) = lower(''%s'')'+
                       '    and (a.x_field%s = ''A''  %s)' +
                       '    %s ' +
                       '  order by %s ';

const cSQLDescrFormOrder = 'A.X_FIELDROWPOSITION, a.X_FIELDCOLPOSITION, '+
                           'A.X_FIELDSECTPOSITION,A.X_FIELDFORMPOSINDEX ';
      cSQLDescrListOrder = '     A.X_FIELDLISTPOSINDEX';
      cSQLBaseOrder = 'A.X_FIELDNAME';



   //Part SQL Firebird
      cPart_SQLInsert_PDMReceivedDocs2 = '  nullif(trim( NULLIF( %s , %s )), %s )  ';
      //Part SQL MS-SQL
      cPart_SQLInsert_PDMReceivedDocs2_MS = '  nullif( ltrim( rtrim(NULLIF( %s , %s ))), %s )  ';


       //Part SQL Firebird
      cPart_SQLUpdate_PDMReceivedDocs2 = '= nullif(trim( NULLIF( %s , %s )), %s ),  ' ;
       //Part SQL MS-SQL
      cPart_SQLUpdate_PDMReceivedDocs2_MS = '= nullif(ltrim( rtrim( NULLIF( %s , %s ))), %s ),  ' ;



function getSQLForFields ( aObject, aAction : string;aUsedForDescr, aUsedForReference :boolean):string;
var mSQL : string;
    mReference :string;
begin
  if aUsedForReference then
    mReference := 'ReferenceVisible'
  else
    mREference := '';

 if aUsedForDescr then
 begin
   case lowerCase(aAction) of
     'form'     : mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,NxIifStr(mReference = '','for'+aAction,mReference ),'','', cSQLDescrFormOrder]);
     'massform' : mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,
                                    NxIifStr(mReference = '','forform',mReference ),'',' and X_FIELDFORMDISPLAY = 0 ', cSQLDescrFormOrder]);
     'add' : mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,
                                    NxIifStr(mReference = '','forform',mReference ),'','', cSQLDescrFormOrder]);

     'list'  : mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,NxIifStr(mReference = '','for'+aAction,mReference ),'','', cSQLDescrListOrder]);
     'filter'   : mSQL := Format(cSQLDefinition,[Class_WebServiceFilterBusinessObject,aObject,'forform','','', cSQLDescrFormOrder]);
     'object'   : mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,NxIifStr(mReference = '','for'+aAction,mReference ),'','', cSQLBaseOrder]);
     'roll'     : mSQL := Format(cSQLDefinition,  [Class_WebServiceDescriptionBusinessObject,aObject,'forobject','','and (a.X_FieldName = ''ID'' or a.X_FieldName = ''DisplayName'')', cSQLBaseOrder]);
   end;
 end
 else
   case lowerCase(aAction) of
     'roll' :mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,'forlist',
                                            ' or (a.X_FieldName = ''ID'' ) or (a.X_FieldName = ''DisplayName'' )',
                                            ' and ((a.X_FieldName = ''ID'' ) or (a.X_FieldName = ''DisplayName'' ))',cSQLBaseOrder]);

     'edit' :  mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,NxIifStr(mReference = '','forobject',mReference ),'','and (a.X_FIELDFORMDISPLAY = 0)', cSQLBaseOrder]);
   else
     mSQL := Format(cSQLDefinition,[Class_WebServiceDescriptionBusinessObject,aObject,NxIifStr(mReference = '','for'+aAction,mReference ),' or a.X_FieldName = ''ID''','',cSQLBaseOrder]);
   end;
 OutputdebugString(mSQL);
 result := mSQL;
end;

function WebObjectExist( aOS :TNxCustomObjectSpace; aCLSID: string):boolean;
var mList :TStringList;
begin
  result := false;
  mList := tStringList.Create();
  try
    aOS.SQLSelect(Format(cSQLCLSIDExist,[aCLSID]),mList);
    if mList.Count > 0 then result := true;
  finally
    mList.Free;
  end;
end;


begin
end.