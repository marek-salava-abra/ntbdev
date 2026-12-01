
procedure exportproucetni(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mContext: TNxContext;
  mIDs: TStrings;
  mDynSourceID, mExportID, mFileName, mSQL: String;
  mCommand: Integer;
  mFTP: TFTP;
  mDateFrom,mDateTo:double;
  mdateobdobi:string;
  mbo:TNxCustomBusinessObject;
  mStringlist:tstringlist;
  exportdir,mid_report:string;
  i:integer;
  mid:string;
  mResult:boolean;
  mdate:TDateTime   ;
begin
 mdate:=Now();


 //mDateFrom:=EncodeDate(strtoint(formatdatetime('YYYY',mdate)),  strtoint(formatdatetime('MM',mdate))-1,1);
 //mDateTo:=EndOfAMonth(strtoint(formatdatetime('YYYY',mdate)),  strtoint(formatdatetime('MM',mdate))-1)+1;
 mDateFrom:=1+EndOfTheMonth(NxIncMonth(mdate,-2));
 mDateTo:=1+EndOfTheMonth(NxIncMonth(mdate,-1));
 //mDateFrom:=45536 ;
 //mDateTo:=45566;
 mdateobdobi:= FormatDateTime('YYYY_MM', mDatefrom);
 exportdir:='\\10.5.5.206\export\Uctarna\' + mdateobdobi + '\'  ;


 if not DirectoryExists(exportdir)  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir);
 end;



  Success := True;
  LogInfoStr := 'Datum od '+DateToStr(mDateFrom)+' a datum do '+DateToStr(mDateTo-1);

  mContext := NxCreateContext(OS);
  mDynSourceID := '40SBPEINEFD13ACM03KIU0CLP4';
  mExportID := '1010000S01' ;//'2TM0000101';
  mCommand := 0;
   mFileName := exportdir+ '\FVT\FV_Tuzemske.csv';     //pozor, cesta je vzhledem k autoserveru

   // fv tuzemské
    if not DirectoryExists(exportdir+ '\FVT\')  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir+ '\FVT\');
 end;
  mSQL:='SELECT a.ID FROM IssuedInvoices A WHERE ( ( A.TradeType = 1 ) ) AND (A.VATDate$DATE >= ' +NxFloatToIBStr(mDateFrom) + ' and A.VATDate$DATE < ' + NxFloatToIBStr(mDateTo)+' ) ORDER BY A.OrdNumber ASC,A.DocDate$DATE ASC';
  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);

    mbo:=os.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4');
    mid_report:='1000000301';
    mfilename:='';
    try
          for i := 0 to mIDs.Count- 1 do begin
                 mStringlist:=TStringList.create;
                      try
                        mbo.load(mIDs.strings[i],nil);
                         mStringlist.Add(mIDs.strings[i]);
                         mfilename:=Format('%s_%s_%s_%s', [mbo.GetFieldValueAsString('Docqueue_id.code'), inttostr(mbo.GetFieldValueAsInteger('Ordnumber')), mbo.GetFieldValueAsString('Period_id.code'),  mbo.GetFieldValueAsString('Varsymbol') ]);
                         mid:=iPrintDocument(mbo,'',mid_report,NxCreateContext(os),mStringlist,mfilename +'.pdf',exportdir+ '\FVT\');
                         finally
                             mStringlist.free;
                         end;
          end;
     finally
    mbo.free;
    end;
  finally
    mIDs.Free;
  end;


    // fv zahraniční
  if not DirectoryExists(exportdir+'\FVZ\')  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir + '\FVZ\');
 end;

  mFileName := exportdir+'\FVZ\FV_zahranicni.csv';     //pozor, cesta je vzhledem k autoserveru
  mSQL:='SELECT a.ID FROM IssuedInvoices A WHERE ( ( A.TradeType <> 1 ) ) AND (A.VATDate$DATE >= ' +NxFloatToIBStr(mDateFrom) + ' and A.VATDate$DATE < ' + NxFloatToIBStr(mDateTo)+') ORDER BY A.OrdNumber ASC,A.DocDate$DATE ASC';
  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);


   mbo:=os.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4');
    mid_report:='1000000301';
    mfilename:='';
    try
          for i := 0 to mIDs.Count- 1 do begin
                 mStringlist:=TStringList.create;
                      try
                        mbo.load(mIDs.strings[i],nil);
                         mStringlist.Add(mIDs.strings[i]);
                         mfilename:=Format('%s_%s_%s_%s', [mbo.GetFieldValueAsString('Docqueue_id.code'), inttostr(mbo.GetFieldValueAsInteger('Ordnumber')), mbo.GetFieldValueAsString('Period_id.code'),  mbo.GetFieldValueAsString('Varsymbol') ]);
                         mid:=iPrintDocument(mbo,'',mid_report,NxCreateContext(os),mStringlist,mfilename+'.pdf',exportdir + '\FVZ\');
                         finally
                             mStringlist.free;
                         end;
          end;
     finally
    mbo.free;
    end;
  finally
    mIDs.Free;
  end;







 // zálohové listy
  if not DirectoryExists(exportdir+ '\ZL\')  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir + '\ZL\');
 end;

  mDynSourceID := 'S4STXJVRM3DL35J301C0CX3F40';
  mExportID := '3010000S01' ;//'2TM0000101';
  mCommand := 0;

 mFileName := exportdir+ '\ZL\ZL_vydane.csv';     //pozor, cesta je vzhledem k autoserveru
  mSQL:='SELECT a.ID FROM IssuedDInvoices A WHERE (A.DocDate$DATE >= ' +NxFloatToIBStr(mDateFrom) + ' and A.DocDate$DATE  < ' + NxFloatToIBStr(mDateTo)+' )';

  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);
 mbo:=os.CreateObject('WEN033MLM3DL35J301C0CX3F40');
    mid_report:='7700000001';
    mfilename:='';
    try
          for i := 0 to mIDs.Count- 1 do begin
                 mStringlist:=TStringList.create;
                      try
                        mbo.load(mIDs.strings[i],nil);
                         mStringlist.Add(mIDs.strings[i]);
                         mfilename:=Format('%s_%s_%s_%s', [mbo.GetFieldValueAsString('Docqueue_id.code'), inttostr(mbo.GetFieldValueAsInteger('Ordnumber')), mbo.GetFieldValueAsString('Period_id.code'),  mbo.GetFieldValueAsString('Varsymbol') ]);
                         mid:=iPrintDocument(mbo,'',mid_report,NxCreateContext(os),mStringlist,mfilename+'.pdf',exportdir + '\ZL\');
                         finally
                             mStringlist.free;
                         end;
          end;
     finally
    mbo.free;
    end;
  finally
    mIDs.Free;
  end;


   // dobropisy vydane
    if not DirectoryExists(exportdir + '\DBV\')  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir+ '\DBV\');
 end;
Success := True;
  mDynSourceID := 'KLFAXNODG3DL3ACT03KIU0CLP4';
  mExportID := '2010000S01' ;//'2TM0000101';
  mCommand := 0;

 mFileName := exportdir + '\DBV\DBV Dobropis vydany.csv';     //pozor, cesta je vzhledem k autoserveru
  mSQL:='SELECT a.ID from  IssuedCreditNotes A WHERE (A.VATDate$DATE >= ' +NxFloatToIBStr(mDateFrom) + ' and A.VATDate$DATE < ' + NxFloatToIBStr(mDateTo)+' )';

  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);
  mbo:=os.CreateObject('W402MSU3BBDL3ACR03KIU0CLP4');
    mid_report:='2010000S01';
    mfilename:='';
    try
          for i := 0 to mIDs.Count- 1 do begin
                 mStringlist:=TStringList.create;
                      try
                        mbo.load(mIDs.strings[i],nil);
                         mStringlist.Add(mIDs.strings[i]);
                         mfilename:=Format('%s_%s_%s_%s', [mbo.GetFieldValueAsString('Docqueue_id.code'), inttostr(mbo.GetFieldValueAsInteger('Ordnumber')), mbo.GetFieldValueAsString('Period_id.code'),  mbo.GetFieldValueAsString('Varsymbol') ]);
                         mid:=iPrintDocument(mbo,'',mid_report,NxCreateContext(os),mStringlist,mfilename+'.pdf',exportdir+ '\DBV\');
                         finally
                             mStringlist.free;
                         end;
          end;
     finally
    mbo.free;
    end;
  finally
    mIDs.Free;
  end;



  // faktury přijaté
  if not DirectoryExists(exportdir+ '\FP\')  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir+ '\FP\');
 end;

  mDynSourceID := 'C1BAWYWLGJD13ACM03KIU0CLP4';
  mExportID := '~S00000002' ;//'2TM0000101';
  mCommand := 0;

 mFileName := exportdir+ '\FP\FP_Prijate.csv';     //pozor, cesta je vzhledem k autoserveru
  mSQL:='SELECT a.ID from ReceivedInvoices A WHERE ((A.VATAdmitDate$DATE >= ' +NxFloatToIBStr(mDateFrom) + ' and VATAdmitDate$DATE  < ' + NxFloatToIBStr(mDateTo)+'))';

  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);
  mbo:=os.CreateObject('42HE04FZGJD13ACM03KIU0CLP4');
    mid_report:='1000000301';
    mfilename:='';
    try
          for i := 0 to mIDs.Count- 1 do begin
                 mStringlist:=TStringList.create;
                      try
                        mbo.load(mIDs.strings[i],nil);
                         mStringlist.Add(mIDs.strings[i]);
                         mfilename:=Format('%s_%s_%s_%s', [mbo.GetFieldValueAsString('Docqueue_id.code'), inttostr(mbo.GetFieldValueAsInteger('Ordnumber')), mbo.GetFieldValueAsString('Period_id.code'),  mbo.GetFieldValueAsString('Varsymbol') ]);
                         mid:=iPrintDocument(mbo,'',mid_report,NxCreateContext(os),mStringlist,mfilename+'.pdf',exportdir+ '\FP\');
                         finally
                             mStringlist.free;
                         end;
          end;
     finally
    mbo.free;
    end;
  finally
    mIDs.Free;
  end;







  // dobropisy přijate
    if not DirectoryExists(exportdir + '\DBP\')  then begin   // uloziste je pristupne
                                        mResult:=NxCreateDir(exportdir+ '\DBP\');
 end;
Success := True;
  mDynSourceID := 'K30RGW0JBBDL3A2D01C0CSUFSG';
  mExportID := '~S00000003' ;//'2TM0000101';
  mCommand := 0;

 mFileName := exportdir + '\DBP\DBP Dobropis přijaty.csv';     //pozor, cesta je vzhledem k autoserveru
  mSQL:='SELECT a.ID from ReceivedCreditNotes A WHERE (A.VATDate$DATE >= ' +NxFloatToIBStr(mDateFrom) + ' and A.VATDate$DATE < ' + NxFloatToIBStr(mDateTo)+' )';

  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);
  mbo:=os.CreateObject('WED420SMBBDL3A2D01C0CSUFSG');
    mid_report:='D500000101';
    mfilename:='';
    try
          for i := 0 to mIDs.Count- 1 do begin
                 mStringlist:=TStringList.create;
                      try
                        mbo.load(mIDs.strings[i],nil);
                         mStringlist.Add(mIDs.strings[i]);
                         mfilename:=Format('%s_%s_%s_%s', [mbo.GetFieldValueAsString('Docqueue_id.code'), inttostr(mbo.GetFieldValueAsInteger('Ordnumber')), mbo.GetFieldValueAsString('Period_id.code'),  mbo.GetFieldValueAsString('Varsymbol') ]);
                         mid:=iPrintDocument(mbo,'',mid_report,NxCreateContext(os),mStringlist,mfilename+'.pdf',exportdir+ '\DBP\');
                         finally
                             mStringlist.free;
                         end;
          end;
     finally
    mbo.free;
    end;
  finally
    mIDs.Free;
  end;











  {

        mFTP := TFTP.Create;
          try
            // pasivní režim komunikace není třeba explicitně nastavovat, defaultní hodnot je True
            //mFTP.Passive := True;
            // nastavíme přístupové parametry spojení
            mFTP.Host := 'lipoelastic-medical-products.com.uvirt35.active24.cz';
            mFTP.Username:= 'lipoelasti7';
            mFTP.Password:= 'z1m7OqTEBC';


            mFTP.Connect;   // otevřeme spojení na FTP server
                  try
                       mFTP.Put('D:\E_SHOP\export\Stav_Skladu.xml','Stav_Skladu.xml');
                  finally
                    // uzavřeme spojení na FTP server
                    mFTP.Disconnect;
                  end;
          finally
            mFTP.Free;
          end;}
  //finally
  //  mIDs.Free;
  //end;
end;



function iPrintDocument(Obj:TNxCustomBusinessObject;ADynCLSID:string;ReportID:string;Acontext:TNxContext;mprintlist:TStrings;AName:string;Adir:string):string;
var
        mOLEApp: Variant;
        mCommand: Variant;
        mCond: Variant;
        FName:string;
        mbo: TNxCustomBusinessObject;
        mDynCLSID:string;
begin
        if  NxIsBlank(ADynCLSID) then begin
            mDynCLSID := Obj.DefaultDynSourceID;
        end else begin
            mDynCLSID:=ADynCLSID;
        end;
        try
                mOLEApp := GetAbraOLEApplication;
                        mCommand := mOLEApp.CreateCustomCommand(mDynCLSID);  // ZL
                        mCond := mCommand.ConstraintByID('ID');
                        mCond.UsedKind := 1;
                        mCond.Value := QuotedStr(Obj.OID);
                mCommand.Execute;
        finally
        end;
        FName:=aname;
        if not (mCommand.RowSets[0].EOF) then
                begin
                        FName:=aname;
                        //FName:=aname+'.pdf';;
                        mCommand.Print(ReportID,8,adir,FName);
                end;
                //NxShowSimpleMessage(adir+ FName,nil);
                NxPrintByIDs(Acontext, mPrintList, mDynCLSID, ReportID, rtofile, pekpdf, adir, FName) ;
                result:=adir+FName;
end;




begin
end.