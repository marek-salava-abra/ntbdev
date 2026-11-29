uses 'eu.vpo.NewProd.fce', 'eu.vpo.NewProd.KAP_U', 'eu.vpo.NewProd.B60_U',
     'eu.vpo.NewProd.G60_U', 'eu.vpo.NewProd.G61_U', 'eu.vpo.NewProd.K60_U', 'eu.vpo.NewProd.Z60_U', 'eu.vpo.NewProd.PUR', 'eu.vpo.constants.const', 'eu.vpo.xml.doc';
const
  cRowDescription = ['Position','Position2', 'Quantity', 'Unit', 'Skupina','RamSystem','Kridlo','barvacode','barvaname','Note'];
  cSeparator = ';';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseData(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescription) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription[i], pkInput).AsString := Trim(mToken);
    end;
  end;

end;


procedure  Parse_A60_U(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;  Directory: string; FileName: string);
Var
  mFile : TstringList;
  mHeader, mStoreCard_id, mBusOrder_id, mparent_id, aStoreCard_ID : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mString, mBarva, mRam, mAdresar: String;
  mHead,mRow, mStoreCard, mBusOrder, mBusOrder2: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
  mMemory:TMemoryStream;
  mBytes:TBytes;
  mBarvaList, mRamList:TStringList;
begin
  try
    mBarvaList:=TStringList.create;
    mRamList:=TStringList.create;
    mFile := TStringList.Create();
    mMemory:= TMemoryStream.Create;
    mMemory.LoadFromFile(Directory +'\'+ FileName);
    mBytes:=mMemory.GetBytes;
    mFile.Text := TEncoding.UTF8.GetString(mBytes);
    try
      //mFile.LoadFromFile(Directory +'\'+ FileName);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [FileName]));
      mHeader := AnsiRightStr(NxToken(mFile.Strings[0],';'),8);
      mFile.Delete(0);
      mParams := ParseData(mFile);
      mBarvaList.Clear;
       mBarvaList.Duplicates := dupIgnore;
       mRamList.Clear;
       mRam:='';
       mBarva:='';
       for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then begin
         //NxShowSimpleMessage(mParRow.ParamByName('barvaname').AsString+' '+ IntToStr(mBarvaList.IndexOfName(mParRow.ParamByName('barvaname').AsString)),mSite);
          if mBarvaList.IndexOf(mParRow.ParamByName('barvaname').AsString) < 0 then mBarvaList.Add(mParRow.ParamByName('barvaname').AsString);

        end;
        if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then begin
           if mRamList.IndexOf(mParRow.ParamByName('RamSystem').AsString) < 0 then mRamList.Add(mParRow.ParamByName('RamSystem').AsString);
        end;
       end;
      if mBarvaList.count>0 then begin
        for i:=0 to mBarvaList.Count-1 do begin
          if i=0 then mBarva:=mBarvaList.strings[i] else mBarva:= mBarva+'|'+mBarvaList.strings[i];
        end;
      end;
      if mRamList.count>0 then begin
        for i:=0 to mRamList.Count-1 do begin
          if i=0 then mRam:=mRamList.strings[i] else mRam:= mRam+'|'+mRamList.strings[i];
        end;
      end;
      try
      mBusOrder_id:='';
      mBusOrder_id:=GetBusOrder_ID(OS,mHeader);
      if NxIsEmptyOID(mbusorder_ID) then begin
        mBusOrder:=OS.CreateObject(Class_BusOrder);
        mBusOrder2:=OS.CreateObject(Class_BusOrder);
        mBusOrder.New;
        mBusORder.Prefill;
        mBusOrder.SetFieldValueAsString('Code',mHeader);
        mparent_ID:=GetBusOrder_ID(OS,trim(nxleft(mheader,Length(mheader)-1)));
        if mParent_ID<>'' then begin
        mbusorder.SetFieldValueAsString('Parent_ID',mParent_ID);
        mbusorder2.Load(mparent_id,nil);
        mbusorder.SetFieldValueAsString('Division_ID',mbusorder2.GetFieldValueAsString('Division_ID'));
        mbusorder.SetFieldValueAsString('Firm_ID',mbusorder2.GetFieldValueAsString('Firm_ID'));
        mBusOrder.SetFieldValueAsString('X_FirmOffice_ID',mBusOrder2.GetFieldValueAsString('X_FirmOffice_ID'));
        mbusorder.SetFieldValueAsDateTime('PlannedEnddate$date',mbusorder2.GetFieldValueAsDateTime('PlannedEnddate$date'));
        mBusOrder.SetFieldValueAsDateTime('X_datummontaze',mbusorder2.GetFieldValueAsDateTime('X_datummontaze'));
        mBusOrder.SetFieldValueAsString('Name',trim(nxleft(mheader,Length(mheader)-1)) +'|'+NxRest(mbusorder2.GetFieldValueAsString('Name'),9));
        mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',2);
        mBusOrder.SetFieldValueAsString('X_stav','2Q10000101');
        mBusOrder2.SetFieldValueAsString('X_stav','1Q10000101');
        end;
        mBusOrder.SetFieldValueAsString('X_colour',NxLeft(mBarva,100));
        mBusOrder.SetFieldValueAsString('X_profil',NxLeft(mRam,100));
        mbusorder.SetFieldValueAsBoolean('X_express',mbusorder2.GetFieldValueAsBoolean('X_express'));
        mbusorder.SetFieldValueAsBoolean('X_stavba_pro_bydleni',mbusorder2.GetFieldValueAsBoolean('X_stavba_pro_bydleni'));
        mbusorder.SetFieldValueAsBoolean('X_specsmluv',mbusorder2.GetFieldValueAsBoolean('X_specsmluv'));
        mbusorder.SetFieldValueAsBoolean('X_nestandart',mbusorder2.GetFieldValueAsBoolean('X_nestandart'));
        mBusOrder.SetFieldValueAsString('X_InternalIdentification',mBusOrder2.GetFieldValueAsString('X_InternalIdentification'));
        mBusOrder.Save;
        mBusOrder_ID:=mBusOrder.OID;
        mAdresar:=Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky', NxLeft(filename,2),'20'+NxRight(NxLeft(FileName,4),2),NxLeft(FileName,7)]);
        if not(DirectoryExists(mAdresar)) then NxCreateDir(mAdresar);
         if FileExists(Directory+'\'+mHeader+'-OBJSKLO.G08_U') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJSKLO.G08_U',
              mAdresar+'\'+mHeader+'-OBJSKLO.G08_U');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-OBJSKLO.G08_U','Objednávka skla G08_U');
              NxCopyFile(Directory+'\'+mHeader+'-OBJSKLO.G08_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJSKLO.G08_U');

              DeleteFile(Directory+'\'+mHeader+'-OBJSKLO.G08_U');
         end;
         if FileExists(Directory+'\'+mHeader+'-OBJSKLO.RTF') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJSKLO.RTF',
              mAdresar+'\'+mHeader+'-OBJSKLO.RTF');
              NxCopyFile(Directory+'\'+mHeader+'-OBJSKLO.RTF',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJSKLO.RTF');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-OBJSKLO.RTF','Objednávka skla RTF');
              DeleteFile(Directory+'\'+mHeader+'-OBJSKLO.RTF');
         end;
         if FileExists(Directory+'\'+mHeader+'-OBJVYPLN.RTF') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJVYPLN.RTF',
              mAdresar+'\'+mHeader+'-OBJVYPLN.RTF');
              NxCopyFile(Directory+'\'+mHeader+'-OBJVYPLN.RTF',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJVYPLN.RTF');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-OBJVYPLN.RTF','Objednávka výplně RTF');
              DeleteFile(Directory+'\'+mHeader+'-OBJVYPLN.RTF');
         end;
         if FileExists(Directory+'\'+mHeader+'-VYRLIST.RTF') then begin

              NxCopyFile(Directory+'\'+mHeader+'-VYRLIST.RTF',
              mAdresar+'\'+mHeader+'-VYRLIST.RTF');
              NxCopyFile(Directory+'\'+mHeader+'-VYRLIST.RTF',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-VYRLIST.RTF');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-VYRLIST.RTF','VYRLIST RTF');
              DeleteFile(Directory+'\'+mHeader+'-VYRLIST.RTF');
         end;
         if FileExists(Directory+'\'+mHeader+'-VYZTUHY.TXT') then begin

              NxCopyFile(Directory+'\'+mHeader+'-VYZTUHY.TXT',
              mAdresar+'\'+mHeader+'-VYZTUHY.TXT');
              NxCopyFile(Directory+'\'+mHeader+'-VYZTUHY.TXT',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-VYZTUHY.TXT');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-VYZTUHY.TXT','Výztuhy');
              DeleteFile(Directory+'\'+mHeader+'-VYZTUHY.TXT');
         end;
         if FileExists(Directory+'\'+mHeader+'-ZASKLISTY.TXT') then begin

              NxCopyFile(Directory+'\'+mHeader+'-ZASKLISTY.TXT',
              mAdresar+'\'+mHeader+'-ZASKLISTY.TXT');
              NxCopyFile(Directory+'\'+mHeader+'-ZASKLISTY.TXT',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-ZASKLISTY.TXT');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-ZASKLISTY.TXT','Zasklívací lišty');
              DeleteFile(Directory+'\'+mHeader+'-ZASKLISTY.TXT');
         end;
         if FileExists(Directory+'\'+mHeader+'.000_U') then begin
              NxCopyFile(Directory+'\'+mHeader+'.000_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.000_U');
              DeleteFile(Directory+'\'+mHeader+'.000_U');
         end;
         if FileExists(Directory+'\'+mHeader+'.T60_U') then begin
              NxCopyFile(Directory+'\'+mHeader+'.T60_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.T60_U');
              DeleteFile(Directory+'\'+mHeader+'.T60_U');
         end;
         if FileExists(Directory+'\'+mHeader+'-OBJPURENIT.TXT') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJPURENIT.TXT',
              mAdresar+'\'+mHeader+'-OBJPURENIT.TXT');

              Parse_PUR(OS,Directory,mHeader+'-OBJPURENIT.TXT', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'-OBJPURENIT.TXT',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJPURENIT.TXT');
              //CreateDocument(OS, mBusOrder,mAdresar+'\'+mHeader+'-OBJPURENIT.TXT','Objednávka PURENIT');
              DeleteFile(Directory+'\'+mHeader+'-OBJPURENIT.TXT');
         end;
         if FileExists(Directory+'\'+mHeader+'.KAP_U') then begin

              Parse_KAP_U(OS,Directory,mHeader+'.KAP_U', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'.KAP_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.KAP_U');
              DeleteFile(Directory+'\'+mHeader+'.KAP_U');
         end;
         if FileExists(Directory+'\'+mHeader+'.B60_U') then begin
              Parse_B60_U(OS,Directory,mHeader+'.B60_U', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'.B60_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.B60_U');
              DeleteFile(Directory+'\'+mHeader+'.B60_U');
         end;
         if FileExists(Directory+'\'+mHeader+'.G60_U') then begin
              Parse_G60_U(OS,Directory,mHeader+'.G60_U', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'.G60_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.G60_U');
              DeleteFile(Directory+'\'+mHeader+'.G60_U');
         end;
         if FileExists(Directory+'\'+mHeader+'.G61_U') then begin
              Parse_G61_U(OS,Directory,mHeader+'.G61_U', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'.G61_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.G61_U');
              DeleteFile(Directory+'\'+mHeader+'.G61_U');
         end;
         if FileExists(Directory+'\'+mHeader+'.K60_U') then begin
              Parse_K60_U(OS,Directory,mHeader+'.K60_U', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'.K60_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.K60_U');
              DeleteFile(Directory+'\'+mHeader+'.K60_U');
         end;
         if FileExists(Directory+'\'+mHeader+'.Z60_U') then begin
              Parse_Z60_U(OS,Directory,mHeader+'.Z60_U', mBusOrder_id);
              NxCopyFile(Directory+'\'+mHeader+'.Z60_U',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'.Z60_U');
              DeleteFile(Directory+'\'+mHeader+'.Z60_U');
         end;
         if FileExists(Directory+'\'+mHeader+'-OBJPARAPETYPRM.CSV') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJPARAPETYPRM.CSV',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJPARAPETYPRM.CSV');
              DeleteFile(Directory+'\'+mHeader+'-OBJPARAPETYPRM.CSV');
         end;
         if FileExists(Directory+'\'+mHeader+'-OBJSPH.TXT') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJSPH.TXT',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJSPH.TXT');
              DeleteFile(Directory+'\'+mHeader+'-OBJSPH.TXT');
         end;
         if FileExists(Directory+'\'+mHeader+'-OBJZALUZIE.TXT') then begin

              NxCopyFile(Directory+'\'+mHeader+'-OBJZALUZIE.TXT',
              cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano-v'+'\'+mHeader+'-OBJZALUZIE.TXT');
              DeleteFile(Directory+'\'+mHeader+'-OBJZALUZIE.TXT');
         end;
         //DeleteFile(Directory+'\'+mHeader+'.A60_U');




        mBusOrder.free;
        mbusorder2.save;
        mbusorder2.free;
    end;



{        mParams.SaveToFile('d:\params.dat');
        mFile.Clear;
        mFile.Text := mParams.Text;
        mFile.SaveToFile('d:\params.txt');}
      finally
        mParams.Free;
      end;
    finally
      mFile.Free;
    end;
  except
    ProcessContinue := False;
    RaiseException(ExceptionMessage);
  end;
end;


begin
end.