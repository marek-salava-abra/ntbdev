const
 cHeader='MOREL Eyewear s.r.o.;AMBG LTD S.r.o.;Typ obchodního vztahu;Kod zákazníka;Název zákazníka;IČ;Skupina prodejů;Obchodní zástupce 1;Obchodní zástupce 2;Obchodní zástupce 3;Země;Město;PSČ;Telefon;Email;Kod výrobku;'+
         'Název;Kategorie;Dodavatel;Brand;První příjem;Poslední příjem;Datum objednávky;Číslo objednávky;Obchodní případ;Objednávka celkem - Kus;Objednávka celkem - Obrat v nákupních cenách;'+
         'Objednávka celkem - Obrat v prodejích cenách;Objednávka celkem - Zisk z celé objednávky;Objednávka celkem - Marže celé objednávky % ;Objednávka celkem - Nákupní cena / ks;'+
         'Objednávka celkem - Prodejní cena / ks;Objednávka celkem - Zisk z ks;Objednávka celkem - Marže ks % ;Objednávka čerpáno - Kus;Objednávka čerpáno - Obrat v nákupních cenách;'+
         'Objednávka čerpáno - Obrat v prodejích cenách;Objednávka čerpáno - Zisk z celé objednávky;Objednávka čerpáno - Marže celé objednávky % ;Objednávka čerpáno - Nákupní cena / ks;'+
         'Objednávka čerpáno - Prodejní cena / ks;Objednávka čerpáno - Zisk z ks;Objednávka čerpáno - Marže ks %;Objednávka nečerpáno - Kus;Objednávka nečerpáno - Obrat v nákupních cenách;'+
         'Objednávka nečerpáno - Obrat v prodejích cenách;Objednávka nečerpáno - Zisk z celé objednávky;Objednávka nečerpáno - Marže celé objednávky % ;'+
         'Objednávka nečerpáno - Nákupní cena / ks;Objednávka nečerpáno - Prodejní cena / ks;Objednávka nečerpáno - Zisk z ks;Objednávka nečerpáno - Marže ks %;'+
         'Datum faktury/dobropisu;Číslo faktury/dobropisu;Obchodní případ;Sklad;Počet kusů;Obrat v nákupních cenách;Obrat v prodejích cenách;Zisk z celé faktury/dobropisu;'+
         'Marže celé faktury/dobropisu % ;Nákupní cena / ks;Prodejní cena / ks;Zisk z ks;Marže z ks %;Uhrazeno;Datum úhrady;Neuhrazeno;Slevy';


procedure MergeFiles (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFVList, mFVList20, mOPList, mOPList20, mDVList, mFVListm, mOPListm, mDVListm, mMergeList:TStringList;
 i:Integer;
begin
  mFVList:=tstringlist.Create;
  mFVList20:=tstringlist.Create;
  mOPList:=TStringList.create;
  mDVList:=tstringlist.create;
  mFVListm:=tstringlist.Create;
  mOPListm:=TStringList.create;
  mOPList20:=tstringlist.Create;
  mDVListm:=TStringList.Create;
  mMergeList:=TStringList.Create;
  mMergeList.Add(cHeader);
  mFVList.LoadFromFile('c:\export\FVambg.csv');
  mFVList20.LoadFromFile('c:\export\FVAmbg1820.csv');
  mOPlist.LoadFromFile('c:\export\OPambg.csv');
  mOPlist20.LoadFromFile('c:\export\OPambg1820.csv');
  mDVlist.LoadFromFile('c:\export\DVambg.csv');
  mFVListm.LoadFromFile('c:\export\FVMorel.csv');
  mOPlistm.LoadFromFile('c:\export\OPMorel.csv');
  mDVlistm.LoadFromFile('c:\export\DVMorel.csv');
  //for i:=0 to mOPList.count-1 do begin
    mMergeList.AddStrings(mOPList);
    mMergeList.AddStrings(mOPList20);
    mMergeList.AddStrings(mFVList20);
    mMergeList.AddStrings(mFVList);
    mMergeList.AddStrings(mDVList);
    mMergeList.AddStrings(mOPListm);
    mMergeList.AddStrings(mFVListm);
    mMergeList.AddStrings(mDVListm);
  //end;
  mMergeList.SaveToFile('\\SERVER\Server-DATA\AMBG, LTD s.r.o\PowerBI\merge.csv', TEncoding.ANSI);
  Success := True;
  LogInfoStr := '';
end;

procedure GenerateDataOP(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mSQL:String;
 mFileName,mDestFile:String;
 mContext:TNxContext;
begin
  mFileName:=NxGetTempDir+'OPambg2.csv';
  mContext:=NxCreateContext(OS);
  mSQL:='SELECT A.ID FROM receivedorders r left join receivedorders2 a on r.id=a.parent_id where r.docdate$date>44196 ';
  mList:=TStringList.Create;
  OS.SQLSelect(mSQL,mList);
  if mList.Count>0 then begin
    CFxReportManager.ExportByIDs(mContext,mlist,'LG3NV0P5MJF4LBDNXVGS33PWHW','1OB0000101',2,'',mfileName);

  end;
  NxCopyFile(mFileName,'C:\export\OPAmbg.csv');
  //NxCopyFile(mFileName,'E:\Server-DATA\AMBG, LTD s.r.o\PowerBI\OPAmbg.csv');
  Success := True;
  LogInfoStr := 'Založil jsem soubor '+mFileName+' s '+inttostr(mlist.Count)+' záznamy';
  mlist.free;
  mContext.free;
end;

procedure GenerateDataOP20(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mSQL:String;
 mFileName,mDestFile:String;
 mContext:TNxContext;
begin
  mFileName:=NxGetTempDir+'OPambg1820.csv';
  mContext:=NxCreateContext(OS);
  mSQL:='SELECT A.ID FROM receivedorders r left join receivedorders2 a on r.id=a.parent_id where r.docdate$date>43100 and docdate$date<44197 ';
  mList:=TStringList.Create;
  OS.SQLSelect(mSQL,mList);
  if mList.Count>0 then begin
    CFxReportManager.ExportByIDs(mContext,mlist,'LG3NV0P5MJF4LBDNXVGS33PWHW','1OB0000101',2,'',mfileName);

  end;
  NxCopyFile(mFileName,'C:\export\OPAmbg1820.csv');
  //NxCopyFile(mFileName,'E:\Server-DATA\AMBG, LTD s.r.o\PowerBI\OPAmbg.csv');
  Success := True;
  LogInfoStr := 'Založil jsem soubor '+mFileName+' s '+inttostr(mlist.Count)+' záznamy';
  mlist.free;
  mContext.free;
end;


procedure GenerateDataFV(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mSQL:String;
 mFileName,mDestFile:String;
 mContext:TNxContext;
begin
  mFileName:=NxGetTempDir+'FVambg.csv';
  mContext:=NxCreateContext(OS);
  mSQL:='SELECT A.ID FROM IssuedInvoices2 A left join issuedinvoices ii on ii.id=a.parent_id where ii.docdate$date>44196 ';//and docdate$date<44197 ';  //43100
  mList:=TStringList.Create;
  OS.SQLSelect(mSQL,mList);
  if mList.Count>0 then begin
    CFxReportManager.ExportByIDs(mContext,mlist,'PFYMGM3YC0YONHCL2DMKFMH2MO','2OB0000101',2,'',mfileName);

  end;
  NxCopyFile(mFileName,'C:\export\FVAmbg.csv');
  Success := True;
  LogInfoStr := 'Založil jsem soubor '+mFileName+' s '+inttostr(mlist.Count)+' záznamy';
  mlist.free;
  mContext.free;
end;

procedure GenerateDataFV20(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mSQL:String;
 mFileName,mDestFile:String;
 mContext:TNxContext;
begin
  mFileName:=NxGetTempDir+'FVAmbg1820.csv';
  mContext:=NxCreateContext(OS);
  mSQL:='SELECT A.ID FROM IssuedInvoices2 A left join issuedinvoices ii on ii.id=a.parent_id where ii.docdate$date>43100 and docdate$date<44197 ';  //43100
  mList:=TStringList.Create;
  OS.SQLSelect(mSQL,mList);
  if mList.Count>0 then begin
    CFxReportManager.ExportByIDs(mContext,mlist,'PFYMGM3YC0YONHCL2DMKFMH2MO','2OB0000101',2,'',mfileName);

  end;
  NxCopyFile(mFileName,'C:\export\FVAmbg1820.csv');
  Success := True;
  LogInfoStr := 'Založil jsem soubor '+mFileName+' s '+inttostr(mlist.Count)+' záznamy';
  mlist.free;
  mContext.free;
end;

procedure GenerateDataDV(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mSQL:String;
 mFileName,mDestFile:String;
 mContext:TNxContext;
begin
  mFileName:=NxGetTempDir+'DVambg.csv';
  mContext:=NxCreateContext(OS);
  mSQL:='SELECT A.ID FROM IssuedCreditnotes2 A left join IssuedCreditNotes ii on ii.id=a.parent_id where ii.docdate$date>43100 ';  //43100
  mList:=TStringList.Create;
  OS.SQLSelect(mSQL,mList);
  if mList.Count>0 then begin
    CFxReportManager.ExportByIDs(mContext,mlist,'NT4PPLKKF1N4L5I4BCG3MYWQYG','3OB0000101',2,'',mfileName);

  end;
  NxCopyFile(mFileName,'C:\export\DVAmbg.csv');
  Success := True;
  LogInfoStr := 'Založil jsem soubor '+mFileName+' s '+inttostr(mlist.Count)+' záznamy';
  mlist.free;
  mContext.free;
end;


begin
end.