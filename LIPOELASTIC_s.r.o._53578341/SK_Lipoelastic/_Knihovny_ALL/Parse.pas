 function DecodeBatches(os:TNxCustomObjectSpace;mBatch:string):string;
var
  mStorecard_ID:string;
  mStoreBatch_ID:string;
  mVerze:string;
  mQuantity:string;
  mr,mFieldValue:TStringList;
  mNameBatch:string;
begin
mStorecard_ID:='';
mStoreBatch_ID:='';
mVerze:='';
mQuantity:='0';

     mFieldValue:=TStringList.create;
        //NxShowSimpleMessage(mDatamatrix,nil);
        try
           mFieldValue:=fnParsevalue(mBatch,';');
              if mFieldValue.Count >0 then begin
                  mr:=tstringlist.create;
                  try
                        os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mfieldValue.strings[0]),mr);
                          if trim(mfieldValue.strings[0])<>'' then begin
                              //NxShowSimpleMessage(mfieldValue.strings[1],nil);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                                  mQuantity:= mfieldValue.strings[1];
                              end else begin
                              //          NxShowSimpleMessage(mfieldValue.strings[1] + ' - ' + mStoreBatch_ID ,nil);
                              end;
                          end;
                  finally
                      mr.free;
                  end;
              end;
        finally
            mfieldValue.free;
        end;





 if mStorecard_ID='' then begin
        result:='' ;
    end else begin
        result:='0000000000' + ';' +  mStorecard_ID + ';' + mStoreBatch_ID+';' + mQuantity;
    end;

end;



function GetValuesFromDocDisplayName(os:TNxCustomObjectSpace;mDocDisplayName:string):string;
var
mDocType:String;
mDocClsid:string;
mDoctable:string;
mString:string;
mDoc_ID:string;
mDocQueue_ID:string;
mParsevalue:TStringList;
mDocQueue_code:string;
mPeriod_code:string;
mOrdNumber:string;
begin
      mDocQueue_ID:=' ';
      mDocClsid:=' ';
      mDoctable:=' ';

    mDocQueue_code:='' ;
    mDocQueue_code:=trim(copy(mDocDisplayName,1,AnsiPos('-', mDocDisplayName)-1));
    mDocDisplayName:=copy(mDocDisplayName,Length(mDocQueue_code)+2,100);
    mOrdNumber:='';
    mOrdNumber:=trim(copy(mDocDisplayName,1,AnsiPos('/', mDocDisplayName)-1));
    mDocDisplayName:=copy(mDocDisplayName,Length(mDocQueue_code)+2,100);
    mPeriod_code:='' ;
    mPeriod_code:=trim(copy(mDocDisplayName,2,100));
    mString:='';
    mString:= os.SQLSelectFirstAsString('Select id||DocumentType from DocQueues where Code=' + quotedstr(mDocQueue_code));
    if trim(mString)<>'' then begin

                              mDocQueue_ID:=copy(mstring,1,10);
                              case copy(mstring,11,2) of
                                    'RO' :begin
                                              mDocClsid:='01CPMINJW3DL342X01C0CX3FCC';
                                              mDoctable:='ReceivedOrders';
                                          end;
                                    'IO' :begin
                                              mDocClsid:='CDMK5QAWZZDL342X01C0CX3FCC';
                                              mDoctable:='IssuedOrders';
                                          end;
                                    '20' :begin
                                              mDocClsid:='E03ZNUMDTCC4PDAUIEY1MBTJC0';
                                              mDoctable:='StoreDocuments';
                                          end;
                                    '21' :begin
                                              mDocClsid:='050I5SAOS3DL3ACU03KIU0CLP4';
                                              mDoctable:='StoreDocuments';
                                          end;
                                    '22' :begin
                                              mDocClsid:='1D0I5SAOS3DL3ACU03KIU0CLP4';
                                              mDoctable:='StoreDocuments';
                                          end;
                              end;


     end;
     if mDoctable<>'' then begin
           mDoc_ID:= os.SQLSelectFirstAsString('Select H.ID from ' + mDoctable +' H join Periods P on p.ID=h.period_ID join Docqueues DQ on DQ.ID=H.Docqueue_ID where DQ.code=' + quotedstr(mDocQueue_code)
                     + ' and P.code=' + quotedstr(mPeriod_code)
                     + ' and H.OrdNumber=' + mOrdNumber );
     end;

    result:=mDocClsid + ';' + mDoctable + ';' + mDoc_ID;
end  ;


function ID_from_GS_DecodeDatamatrix(os:TNxCustomObjectSpace;gs01:string;gs10:string;mquantity:double):string;
var
    mr:tstringlist;
    mStoreBatch_ID,mStorecard_ID:string;
begin
//  mStoreBatch_ID:='0000000000';
//  mStorecard_ID:='0000000000';
  mStoreBatch_ID:='';
  mStorecard_ID:='';

           if gs10<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select SB.id,SB.Storecard_ID from StoreBatches SB join StoreCards SC on sc.id=SB.Storecard_ID where SB.Name=' + quotedstr(gs10) + ' and sb.hidden=' + quotedstr('N')
                                           + ' and SC.EAN=' + QuotedStr(gs01),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                                  if mQuantity=0 then mQuantity:= 1;
                              end else begin
                                  mQuantity:= 0;
                              end;
                        finally
                            mr.free;
                        end;
           end;


           if ((gs01<>'') and (mStoreBatch_ID='')) then begin
                     mr:=tstringlist.create;
                        try
                              os.SQLSelect('select Sc.id from StoreCards SC where SC.EAN=' + quotedstr(gs01) + ' and sc.hidden=' + quotedstr('N'),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:='';
                                  mStorecard_ID:=mr.strings[0];
                                  mQuantity:= 1;
                              end else begin
                                  mStoreBatch_ID:='';
                                  mStorecard_ID:='';
                                  mQuantity:= 1;
                              end;
                        finally
                            mr.free;
                        end;
           end;


   result:=mStoreBatch_ID+';'+mStorecard_ID+';'+NxFloatToIBStr(mquantity);


end;






function GS_DecodeDatamatrix(os:TNxCustomObjectSpace;mDatamatrix:string):string;
var
  mStorecard_ID:string;
  mStoreBatch_ID:string;
  mVerze:string;
  mQuantity:string;
  mr,mFieldValue:TStringList;
  mNameBatch:string;
  GS01,GS10,GS17:string;
  mStart,mEnd:integer;
  mHelpString:string;
  msbody:string;
  mbo:TNxCustomBusinessObject;
  mJSON:TJSONSuperObject;
  mDoc_id,mRow_id:string;
begin
GS01:='';
GS10:='';
GS17:='';
mStorecard_ID:='';
mStoreBatch_ID:='';
mVerze:='';
mQuantity:='1';




if true then begin


 if trim(copy(mdatamatrix,48,2))='99' then begin
    mdatamatrix:=copy(trim(mdatamatrix),1,47);
    mQuantity:= NxFloatToIBStr(NxIBStrToFloat(copy(mDatamatrix,44,4)));
    mDoc_id:= copy(trim(mdatamatrix),1,50);
end;





   if copy(mdatamatrix,1,3)='MAT' then begin
                        mr:=tstringlist.create;
                        try
                                os.SQLSelect('select SC.EAN,sb.Name from StoreBatches sb join Storecards SC on sc.id= sb.StoreCard_ID where sb.Name=' + quotedstr(trim(mDatamatrix)),mr);
                                if mr.count>0 then begin
                                      mFieldValue:=TStringList.create;
                                      try
                                           mFieldValue:= fnParsevalue(mr.Strings[0],';');
                                            GS10:=mFieldValue.Strings[1];
                   GS01:=mFieldValue.Strings[0];
                                      finally

                                      end;
                                end;
                        finally
                            mr.free;
                        end;
    end;






end else begin

                 mdatamatrix:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);


                if copy(mdatamatrix,1,1)='*' then begin
                      mdatamatrix:=NxSearchReplace(mdatamatrix,'*','',[srCase,srAll]);

                end;
                mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
                      mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);

                mdatamatrix:=NxSearchReplace(mdatamatrix,'&A','',[srCase,srAll]);
                      mdatamatrix:=NxSearchReplace(mdatamatrix,'&B','',[srCase,srAll]);
                      mdatamatrix:=NxSearchReplace(mdatamatrix,'&C','',[srCase,srAll]);
                      mdatamatrix:=NxSearchReplace(mdatamatrix,'&D','',[srCase,srAll]);
                      mdatamatrix:=NxSearchReplace(mdatamatrix,'&E','',[srCase,srAll]);

                //mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
                //mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);


                //NxShowSimpleMessage(mdatamatrix,nil);


end;


//Korektní datamatrix GS1 s závormama "()"
  if GS01='' then begin
    if ((Pos('(', mDatamatrix)<>0) and (Pos(')', mDatamatrix)<>0)) then begin
      // *****
      if (Pos('(01)0', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('(01)0', mDatamatrix) +5) ,Length(mDatamatrix));
          mEnd:=(Pos('(', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs01:=mHelpString;
      end;
      // ******
      if (Pos('(10)', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('(10)', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('(', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs10:=mHelpString;
      end;
      // *****
      if (Pos('(17)', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('(17)', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('(', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs17:=mHelpString;
      end;

    end;
  end;


   if GS01='' then begin

   if copy(mdatamatrix,1,3)='MAT' then begin
                        mr:=tstringlist.create;
                        try
                                os.SQLSelect('select SC.EAN,sb.Name from StoreBatches sb join Storecards SC on sc.id= sb.StoreCard_ID where sb.Name=' + quotedstr(trim(mDatamatrix)),mr);
                                if mr.count>0 then begin
                                      mFieldValue:=TStringList.create;
                                      try
                                           mFieldValue:= fnParsevalue(mr.Strings[0],';');
                                            GS10:=mFieldValue.Strings[1];
                   GS01:=mFieldValue.Strings[0];
                                      finally

                                      end;
                                end;
                        finally
                            mr.free;
                        end;
    end;
end;


  // ****    nové čtečky MAC OS
  if GS01='' then begin
    if ((Pos('*', mDatamatrix)<>0) and (Pos('(', mDatamatrix)<>0)) then begin
      // *****
      if (Pos('*01(0', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('*01(0', mDatamatrix) +5) ,Length(mDatamatrix));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs01:=mHelpString;
      end;
      // ******
      if (Pos('*10(', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('*10(', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs10:=mHelpString;
      end;
      // *****
      if (Pos('*17(', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('*17(', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs17:=mHelpString;
      end;

    end;
  end;

  // ****    nové čtečky MAC OS - lipo
  if GS01='' then begin
    if (copy(mDatamatrix,1,4)='LIPO') and (Pos('<', mDatamatrix)<>0) then begin
      // *****



      if (Pos('<', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('<', mDatamatrix) +1) ,Length(mDatamatrix));
          mEnd:=(Pos('<', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs10:=mHelpString;
          //NxShowSimpleMessage(gs10,nil);
          gs01:=os.SQLSelectFirstAsString('select sc.EAN from StoreBatches SB join storecards SC on SC.id=SB.StoreCard_ID where sb.Name=' + quotedstr(gs10));
          //NxShowSimpleMessage(gs01,nil);
      end;


      // *****
      if (Pos('<', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('<', mDatamatrix) +1) ,Length(mHelpString));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs17:=mHelpString;
      end;

    end;
  end;












// ***** odstranění závorek
if GS01='' then begin
    mdatamatrix:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);
    mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
    mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);
end;

  // náš qr code - LIPO-PI99V00X-W-3XL;932712206001;20270630;2027-06
  if GS01='' then begin
    if Pos(';', mDatamatrix)<>0 then begin
      if copy(mDatamatrix,1,5)='LIPO-' then begin

          mFieldValue:=TStringList.create;
               try
                    Parsevalue(mDatamatrix,';',mDatamatrix,mFieldValue,3);

                   if mFieldValue.count>1 then begin
                        gs01:=os.SQLSelectFirstAsString('select EAN from StoreCards where Specification2='+ QuotedStr(mfieldValue.strings[0]) + ' and hidden=' +quotedstr('N')) ;
                        gs10:=mfieldValue.strings[1] ;
                        gs17:='';
                   end;
                finally
                end;
      end;
    end;
  end;

   //  nový kód Teoxane - 010764017323110310194625B0~1721113021194625B01433
  if GS01='' then begin
      if (copy(mdatamatrix,1,5)='01076') AND (Pos('17', mDatamatrix)<>0) then begin
                        gs01:=copy(mdatamatrix,4,13) ;
                        gs10:=copy(mdatamatrix,19,8) ;
                        gs17:='';
      end;

  end;


  {Načtený řetězec obsahuje znaky „~17“ a „~11“ a zároveň začíná na "010859184" nebo "010222000" (naše EANy). Jedná se o náš nový DataMatrix kód
01----EAN-------10-LOT na 15 zn.-/V17RRMMDD
010859184620012610020012190300001/_17220520
Specifikum je v tom, že šarže je na 15 znaků doplněna nulami zleva. Systém po načtení kódu nuly ořeže. Když je však výsledná šarže kratší než 12 znaků, nuly doplní, aby šarže měla minimálně 12 znaků.
}


if GS01='' then begin
    if ((copy(mdatamatrix,1,9)='010859184') or (copy(mdatamatrix,1,9)='010222000')) and
       ((copy(mdatamatrix,(Length(mdatamatrix)-7),2)='17') or (copy(mdatamatrix,(Length(mdatamatrix)-8),2)='17'))
    then begin
           gs10:=copy(mdatamatrix,19,15);
           //NxShowSimpleMessage(copy(mdatamatrix,19,15),nil);
           gs10:=Trim(NxFloatToIBStr(NxIBStrToFloat(gs10)));
           if Length(gs10)<12 then begin
                 gs10:='0000000000000' +gs10;
                 gs10:=RightStr(gs10,12);
           end;
           gs01:=copy(mdatamatrix,4,13) ;
    end;
end;


{Načtený řetězec obsahuje znaky „~17“ a nevyhovuje předchozím pravidlům
Jedná se o kód používaný na produktech Teoxane
010060640114707010231582~17230630212315820001
}
 if GS01='' then begin
    if (Pos('~17', mDatamatrix)<>0) then begin
       GS10:=copy(mdatamatrix,24,15);
       gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{
Načtený kód obsahuje ".-"
Kód používaný u ostatní kosmetiky
801500.-W282G243-147057
}
  if GS01='' then begin
    if (Pos('.-', mDatamatrix)<>0) then begin
        GS10:=copy(mdatamatrix,9,15);
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód obsahuje dvě pomlčky a neobsahuje text „LIPOLINE“
 Jedná se o kódy označující implantáty
 TMM2350-Z090F042-177026 }
 if GS01='' then begin
    if (Pos('-', mDatamatrix)<>0) and (Pos('LIPOLINE', mDatamatrix)=0) then begin
       GS10:=copy(mdatamatrix,9,15);
       gs01:='.'
    end;
end;

{Délka načteného řetězce je větší než 45 znaků a na 44 pozici je „240“ Jedná se o náš starý DataMatrix XX--EAN---------XX---šarže-------XXDat.exp-XXX—Katalogové č.----
0108591846544329100544321906000021723062022240LIPO-MH01C00C-B-XL}
 if GS01='' then begin
    if (Length(mDatamatrix)>45) and (copy(mDatamatrix,44,3)='240') then begin
      gs10:=copy(mdatamatrix,18,15);
      gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je na 41 znaků a na 34 pozici je „17“ Jedná se o náš aktuální DataMatrix XX--------------XX---------------XX------   0----EAN------  -LOT na 15 zn.-  RRMMDD
01085918469175431000091754201000117251015}
 if GS01='' then begin
    if (Length(mDatamatrix)=41) and (copy(mDatamatrix,34,2)='17') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je na 41 znaků a na 34 pozici je „11“ Jedná se o Náš DataMatrix - Lipoline (má datum produkce, ne expirace)--- XX--------------XX---------------XX------   0----EAN------  -LOT na 15 zn.-  RRMMDD
01085918469175431000091754201000111251015}
 if GS01='' then begin
    if (Length(mDatamatrix)=41) and (copy(mDatamatrix,34,2)='11') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je na 44 znaků a na 42 pozici je „37“ Jedná se o náš DataMatrix na výrobním štítku XX--------------XX---------------XX------XX--   0----EAN------10-LOT na 15 zn.-17RRMMDD  Počet kusů
010859184674212110000742122108007172608273730}
 if GS01='' then begin
    if (Length(mDatamatrix)>=44) and (Length(mDatamatrix)<48) and (copy(mDatamatrix,42,2)='37') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{- Nově přidáno i číslo objednávky a poč.kusů rozšířen n 4 místa 010----EAN------10-LOT na 15 zn.-17RRMMDD37Poč.99-Objednávka--
0108591846924831100009248322070061727080937001099OV2-4120/2022}
  if GS01='' then begin
    if (Length(mDatamatrix)>47) and (copy(mDatamatrix,42,2)='37') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je delší než 42 znaků a začíná na „01“  Jedná se o kód na produktech Nagor 01---Ean -------10----šarže -----21—výr.číslo
01037004697171491030015791722123121AA004M1127}
 if GS01='' then begin
    if (Length(mDatamatrix)>42) and (copy(mDatamatrix,1,2)='01') and (copy(mDatamatrix,17,2)='10') and (copy(mDatamatrix,34,2)='21')then begin
          gs10:=trim(copy(mdatamatrix,36,15));
          gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{ Kód na začátku má „01“ a od čtvrté pozice 6 znaků je „426017“ Jedná se o produkty HumanMed - BodyJet . Mají dvě délky kódů. 01-----EAN------11-Vyr.-17-exp--10-šarže--
011426017088147911220509172509051000934306}
 if GS01='' then begin
    if (copy(mDatamatrix,1,3)='011') and (copy(mDatamatrix,4,6)='426017') then begin
         GS10:=NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,33,8)));
         gs01:=copy(mdatamatrix,3,14) ;
    end;
end;

{Nebo01--------------11------10------
01042601708812361122041210921346}
 if GS01='' then begin
    if (copy(mDatamatrix,1,2)='01') and (copy(mDatamatrix,4,6)='426017') then begin
         GS10:=copy(mdatamatrix,26,6);
         gs01:=copy(mdatamatrix,4,13) ;
    end;
end;


  if GS01='' then begin
    if ((Length(Trim(mdatamatrix))>25) and (Length(Trim(mdatamatrix))<40)) then begin //    01040262754455261728081510EK231016
              if (copy(mdatamatrix,1,3)='010') AND (copy(mdatamatrix,17,2)='17') AND (copy(mdatamatrix,25,2)='10') then begin
                                  GS10:=trim(copy(mdatamatrix,27,50));
                                  gs01:=copy(mdatamatrix,4,13) ;
              end;
    end;
end;


if GS01='' then begin
       if NxCharPos(';',trim(mdatamatrix))>0 then begin
              mFieldValue:=TStringList.create;
              try
                   mFieldValue:= fnParsevalue(mdatamatrix,';');
                   GS10:=mFieldValue.Strings[1];
                   GS01:=mFieldValue.Strings[0];
            finally
                mfieldValue.free;
            end;
       end;
end;











  if GS01='' then begin

                   GS10:=(copy(mdatamatrix,19,15));
                   GS10:=NxFloatToIBStr(NxIBStrToFloat(GS10));
                   gs01:=copy(mdatamatrix,4,13) ;

  end;

{Pokud načtený řetězec nevyhovuje ani jedné podmínce, je považován pouze za šarži}
  if GS01='' then begin
         GS10:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);
         GS10:=NxSearchReplace(GS10,';','',[srCase,srAll]);
         GS10:=NxSearchReplace(GS10,' ','',[srCase,srAll]);
         GS10:=trim(GS10);
         GS01:=trim(GS10);
   end;
     //NxShowSimpleMessage(mStoreBatch_ID + ';' + mStorecard_ID + ';' + mQuantity,nil);


   result:= gs10+ ';' + gs01 + ';' + GS17 + ';' + mQuantity+ ';' + mDoc_id+ ';' + mRow_id;

end;











function GS_DecodeDatamatrix_XXXXXX(os:TNxCustomObjectSpace;mDatamatrix:string):string;
var
  mStorecard_ID:string;
  mStoreBatch_ID:string;
  mVerze:string;
  mQuantity:string;
  mr,mFieldValue:TStringList;
  mNameBatch:string;
  GS01,GS10,GS17:string;
  mStart,mEnd:integer;
  mHelpString:string;
  msbody:string;
  mbo:TNxCustomBusinessObject;
begin
GS01:='';
GS10:='';
GS17:='';

mStorecard_ID:='';
mStoreBatch_ID:='';
mVerze:='';
mQuantity:='1';


 mdatamatrix:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);


if copy(mdatamatrix,1,1)='*' then begin
      mdatamatrix:=NxSearchReplace(mdatamatrix,'*','',[srCase,srAll]);

end;
mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);

mdatamatrix:=NxSearchReplace(mdatamatrix,'&A','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&B','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&C','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&D','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&E','',[srCase,srAll]);

//mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
//mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);


//NxShowSimpleMessage(mdatamatrix,nil);

//Korektní datamatrix GS1 s závormama "()"
  if GS01='' then begin
    if ((Pos('(', mDatamatrix)<>0) and (Pos(')', mDatamatrix)<>0)) then begin
      // *****
      if (Pos('(01)0', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('(01)0', mDatamatrix) +5) ,Length(mDatamatrix));
          mEnd:=(Pos('(', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs01:=mHelpString;
      end;
      // ******
      if (Pos('(10)', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('(10)', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('(', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs10:=mHelpString;
      end;
      // *****
      if (Pos('(17)', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('(17)', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('(', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs17:=mHelpString;
      end;

    end;
  end;

  // ****    nové čtečky MAC OS
  if GS01='' then begin
    if ((Pos('*', mDatamatrix)<>0) and (Pos('(', mDatamatrix)<>0)) then begin
      // *****
      if (Pos('*01(0', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('*01(0', mDatamatrix) +5) ,Length(mDatamatrix));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs01:=mHelpString;
      end;
      // ******
      if (Pos('*10(', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('*10(', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs10:=mHelpString;
      end;
      // *****
      if (Pos('*17(', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('*17(', mDatamatrix) +4) ,Length(mDatamatrix));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs17:=mHelpString;
      end;

    end;
  end;

  // ****    nové čtečky MAC OS - lipo
  if GS01='' then begin
    if (copy(mDatamatrix,1,4)='LIPO') and (Pos('<', mDatamatrix)<>0) then begin
      // *****



      if (Pos('<', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('<', mDatamatrix) +1) ,Length(mDatamatrix));
          mEnd:=(Pos('<', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs10:=mHelpString;
          //NxShowSimpleMessage(gs10,nil);
          gs01:=os.SQLSelectFirstAsString('select sc.EAN from StoreBatches SB join storecards SC on SC.id=SB.StoreCard_ID where sb.Name=' + quotedstr(gs10));
          //NxShowSimpleMessage(gs01,nil);
      end;


      // *****
      if (Pos('<', mDatamatrix)<>0) then begin
          mHelpString:=copy(mDatamatrix,(Pos('<', mDatamatrix) +1) ,Length(mHelpString));
          mEnd:=(Pos('*', mHelpString));
          if mEnd=0 then mEnd:= Length(mHelpString)+1;
          mHelpString:=copy(mHelpString,1,mEnd-1);
          gs17:=mHelpString;
      end;

    end;
  end;












// ***** odstranění závorek
if GS01='' then begin
    mdatamatrix:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);
    mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
    mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);
end;

  // náš qr code - LIPO-PI99V00X-W-3XL;932712206001;20270630;2027-06
  if GS01='' then begin
    if Pos(';', mDatamatrix)<>0 then begin
      if copy(mDatamatrix,1,5)='LIPO-' then begin

          mFieldValue:=TStringList.create;
               try
                    Parsevalue(mDatamatrix,';',mDatamatrix,mFieldValue,3);

                   if mFieldValue.count>1 then begin
                        gs01:=os.SQLSelectFirstAsString('select EAN from StoreCards where Specification2='+ QuotedStr(mfieldValue.strings[0]) + ' and hidden=' +quotedstr('N')) ;
                        gs10:=mfieldValue.strings[1] ;
                        gs17:='';
                   end;
                finally
                end;
      end;
    end;
  end;

   //  nový kód Teoxane - 010764017323110310194625B0~1721113021194625B01433
  if GS01='' then begin
      if (copy(mdatamatrix,1,5)='01076') AND (Pos('17', mDatamatrix)<>0) then begin
                        gs01:=copy(mdatamatrix,4,13) ;
                        gs10:=copy(mdatamatrix,19,8) ;
                        gs17:='';
      end;

  end;


  {Načtený řetězec obsahuje znaky „~17“ a „~11“ a zároveň začíná na "010859184" nebo "010222000" (naše EANy). Jedná se o náš nový DataMatrix kód
01----EAN-------10-LOT na 15 zn.-/V17RRMMDD
010859184620012610020012190300001/_17220520
Specifikum je v tom, že šarže je na 15 znaků doplněna nulami zleva. Systém po načtení kódu nuly ořeže. Když je však výsledná šarže kratší než 12 znaků, nuly doplní, aby šarže měla minimálně 12 znaků.
}


if GS01='' then begin
    if ((copy(mdatamatrix,1,9)='010859184') or (copy(mdatamatrix,1,9)='010222000')) and
       ((copy(mdatamatrix,(Length(mdatamatrix)-7),2)='17') or (copy(mdatamatrix,(Length(mdatamatrix)-8),2)='17'))
    then begin
           gs10:=copy(mdatamatrix,19,15);
           //NxShowSimpleMessage(copy(mdatamatrix,19,15),nil);
           gs10:=Trim(NxFloatToIBStr(NxIBStrToFloat(gs10)));
           if Length(gs10)<12 then begin
                 gs10:='0000000000000' +gs10;
                 gs10:=RightStr(gs10,12);
           end;
           gs01:=copy(mdatamatrix,4,13) ;
    end;
end;


{Načtený řetězec obsahuje znaky „~17“ a nevyhovuje předchozím pravidlům
Jedná se o kód používaný na produktech Teoxane
010060640114707010231582~17230630212315820001
}
 if GS01='' then begin
    if (Pos('~17', mDatamatrix)<>0) then begin
       GS10:=copy(mdatamatrix,24,15);
       gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{
Načtený kód obsahuje ".-"
Kód používaný u ostatní kosmetiky
801500.-W282G243-147057
}
  if GS01='' then begin
    if (Pos('.-', mDatamatrix)<>0) then begin
        GS10:=copy(mdatamatrix,9,15);
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód obsahuje dvě pomlčky a neobsahuje text „LIPOLINE“
 Jedná se o kódy označující implantáty
 TMM2350-Z090F042-177026 }
 if GS01='' then begin
    if (Pos('-', mDatamatrix)<>0) and (Pos('LIPOLINE', mDatamatrix)=0) then begin
       GS10:=copy(mdatamatrix,9,15);
       gs01:='.'
    end;
end;

{Délka načteného řetězce je větší než 45 znaků a na 44 pozici je „240“ Jedná se o náš starý DataMatrix XX--EAN---------XX---šarže-------XXDat.exp-XXX—Katalogové č.----
0108591846544329100544321906000021723062022240LIPO-MH01C00C-B-XL}
 if GS01='' then begin
    if (Length(mDatamatrix)>45) and (copy(mDatamatrix,44,3)='240') then begin
      gs10:=copy(mdatamatrix,18,15);
      gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je na 41 znaků a na 34 pozici je „17“ Jedná se o náš aktuální DataMatrix XX--------------XX---------------XX------   0----EAN------  -LOT na 15 zn.-  RRMMDD
01085918469175431000091754201000117251015}
 if GS01='' then begin
    if (Length(mDatamatrix)=41) and (copy(mDatamatrix,34,2)='17') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je na 41 znaků a na 34 pozici je „11“ Jedná se o Náš DataMatrix - Lipoline (má datum produkce, ne expirace)--- XX--------------XX---------------XX------   0----EAN------  -LOT na 15 zn.-  RRMMDD
01085918469175431000091754201000111251015}
 if GS01='' then begin
    if (Length(mDatamatrix)=41) and (copy(mDatamatrix,34,2)='11') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je na 44 znaků a na 42 pozici je „37“ Jedná se o náš DataMatrix na výrobním štítku XX--------------XX---------------XX------XX--   0----EAN------10-LOT na 15 zn.-17RRMMDD  Počet kusů
010859184674212110000742122108007172608273730}
 if GS01='' then begin
    if (Length(mDatamatrix)>=44) and (Length(mDatamatrix)<48) and (copy(mDatamatrix,42,2)='37') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{- Nově přidáno i číslo objednávky a poč.kusů rozšířen n 4 místa 010----EAN------10-LOT na 15 zn.-17RRMMDD37Poč.99-Objednávka--
0108591846924831100009248322070061727080937001099OV2-4120/2022}
  if GS01='' then begin
    if (Length(mDatamatrix)>47) and (copy(mDatamatrix,42,2)='37') then begin
        gs10:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
        gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{Načtený kód je delší než 42 znaků a začíná na „01“  Jedná se o kód na produktech Nagor 01---Ean -------10----šarže -----21—výr.číslo
01037004697171491030015791722123121AA004M1127}
 if GS01='' then begin
    if (Length(mDatamatrix)>42) and (copy(mDatamatrix,1,2)='01') and (copy(mDatamatrix,17,2)='10') and (copy(mDatamatrix,34,2)='21')then begin
          gs10:=trim(copy(mdatamatrix,36,15));
          gs01:=copy(mdatamatrix,4,13) ;
    end;
end;

{ Kód na začátku má „01“ a od čtvrté pozice 6 znaků je „426017“ Jedná se o produkty HumanMed - BodyJet . Mají dvě délky kódů. 01-----EAN------11-Vyr.-17-exp--10-šarže--
011426017088147911220509172509051000934306}
 if GS01='' then begin
    if (copy(mDatamatrix,1,3)='011') and (copy(mDatamatrix,4,6)='426017') then begin
         GS10:=NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,33,8)));
         gs01:=copy(mdatamatrix,3,14) ;
    end;
end;

{Nebo01--------------11------10------
01042601708812361122041210921346}
 if GS01='' then begin
    if (copy(mDatamatrix,1,2)='01') and (copy(mDatamatrix,4,6)='426017') then begin
         GS10:=copy(mdatamatrix,26,6);
         gs01:=copy(mdatamatrix,4,13) ;
    end;
end;


  if GS01='' then begin
    if ((Length(Trim(mdatamatrix))>25) and (Length(Trim(mdatamatrix))<40)) then begin //    01040262754455261728081510EK231016
              if (copy(mdatamatrix,1,3)='010') AND (copy(mdatamatrix,17,2)='17') AND (copy(mdatamatrix,25,2)='10') then begin
                                  GS10:=trim(copy(mdatamatrix,27,50));
                                  gs01:=copy(mdatamatrix,4,13) ;
              end;
    end;
end;


if GS01='' then begin
       if NxCharPos(';',trim(mdatamatrix))>0 then begin
              mFieldValue:=TStringList.create;
              try
                   mFieldValue:= fnParsevalue(mdatamatrix,';');
                   GS10:=mFieldValue.Strings[1];
                   GS01:=mFieldValue.Strings[0];
            finally
                mfieldValue.free;
            end;
       end;
end;


if GS01='' then begin

   if copy(mdatamatrix,1,3)='MAT' then begin
                        mr:=tstringlist.create;
                        try
                                os.SQLSelect('select SC.EAN,sb.Name from StoreBatches sb join Storecards SC on sc.id= sb.StoreCard_ID where sb.Name=' + quotedstr(trim(mDatamatrix)),mr);
                                if mr.count>0 then begin
                                      mFieldValue:=TStringList.create;
                                      try
                                           mFieldValue:= fnParsevalue(mr.Strings[0],';');
                                            GS10:=mFieldValue.Strings[1];
                                            GS01:=mFieldValue.Strings[0];
                                      finally
                                        mFieldValue.free;
                                      end;
                                end;
                        finally
                            mr.free;
                        end;
    end;
end;











  if GS01='' then begin

                   GS10:=(copy(mdatamatrix,19,15));
                   GS10:=NxFloatToIBStr(NxIBStrToFloat(GS10));
                   gs01:=copy(mdatamatrix,4,13) ;

  end;

{Pokud načtený řetězec nevyhovuje ani jedné podmínce, je považován pouze za šarži}
  if GS01='' then begin
         GS10:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);
         GS10:=NxSearchReplace(GS10,';','',[srCase,srAll]);
         GS10:=NxSearchReplace(GS10,' ','',[srCase,srAll]);
         GS10:=trim(GS10);
   end;
     //NxShowSimpleMessage(mStoreBatch_ID + ';' + mStorecard_ID + ';' + mQuantity,nil);


   result:= gs10+ ';' + gs01 + ';' + GS17 + ';' + '1';

end;















  procedure Parsevalue(const ADescription : string; const ASeparator: string; const AData : string; AHead:TStringList;sloupcu:integer);
// rozdělení hodnot pro import
var
    mStr, mToken : string;
    mPos, i : integer;
begin
    mStr := AData;
    try
        for i := 0 to sloupcu - 1 do begin
            mPos := AnsiPos(ASeparator, mStr);
            if mPos = 0 then mPos := Length(mStr) + 1;
                AHead.Add(NxLeft(mStr, mPos - 1));
                mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
            end;
        finally
  end;
end;

  function ParsevalueLight(AData : string; ASeparator: string):TStringList;
// rozdělení hodnot pro import
var
    mStr, mToken : string;
    mPos, i : integer;
    mList:tstringlist;
begin
    mStr := AData;
    mlist:=tstringlist.create;

    try
        while AnsiPos(ASeparator,mStr)>0 do  begin
            mPos := AnsiPos(ASeparator, mStr);
            if mPos = 0 then mPos := Length(mStr) + 1;
                mList.Add(NxLeft(mStr, mPos - 1));
                mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);

        end;
        mList.Add(mStr);
        result:=mlist;
   finally
       mlist.free;
   end;
end;

 function mForm_Function(xSite:TSiteForm;mTop:integer;mLeft:integer;mWith:integer;mHeight:integer;mLabel:string;mDescription:string;mDescription1:string;mbuton1:string;mbuton2:string;mbuton3:string;mbuton4:string;mbuton5:string;mbuton6:string;mbuton7:string;mbuton8:string;mbuton9:string;mbuton10:string):Variant;
var
mform:tform;
mBtn : TButton;
mlabel2,mlabel3:TLabel;
mFont: TFont;
mPocet:integer;
mpozice:Integer;
begin
mPocet:=1;
if mDescription<>'' then mPocet:=mpocet+1;
if mDescription1<>'' then mPocet:=mpocet+1;

if mbuton1<>'' then mPocet:=mpocet+1;
if mbuton2<>'' then mPocet:=mpocet+1;
if mbuton3<>'' then mPocet:=mpocet+1;
if mbuton4<>'' then mPocet:=mpocet+1;
if mbuton5<>'' then mPocet:=mpocet+1;
if mbuton6<>'' then mPocet:=mpocet+1;
if mbuton7<>'' then mPocet:=mpocet+1;
if mbuton8<>'' then mPocet:=mpocet+1;
if mbuton9<>'' then mPocet:=mpocet+1;
if mbuton10<>'' then mPocet:=mpocet+1;

            mForm := TForm.Create(xsite);
            try
                                  mpozice:=0;
                                  mForm.Caption := mLabel;
                                  mForm.FormStyle := fsStayOnTop;
                                  //mForm.BorderStyle := bsDialog;
                                  mForm.Left:= mLeft;
                                  mForm.Top := mTop;
                                  mForm.Width := mWith;
                                  if True then mForm.Color := clGreen else mForm.Color:= clRed ;     //clBtnFace
                                  mForm.Height := mHeight;
                                  mForm.Scaled := False;
                                  //mform.Position := poScreenCenter;



                                  if mDescription<>'' then begin

                                          CreateLabel('mLabel2', mDescription,mForm,
                                              10, mpozice*(round(mForm.Height/(mpocet))) +5, 340,round(mForm.Height/(mpocet)),
                                              True,False,
                                              round(480/24/(mpocet/4)),[fsBold],255);
                                              mpozice:=mpozice+1;
                                   end;
                                   if mDescription1<>'' then begin

                                          CreateLabel('mLabel3', mDescription1,mForm,
                                              10,mpozice*(round(mForm.Height/(mpocet))) , 340, round(mForm.Height/(mpocet)),
                                              True,False,
                                              round(480/24/(mpocet/4)),[fsBold],255);
                                              mpozice:=mpozice+1;
                                   end;





                                if mbuton1<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton1;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];

                                    mBtn.ModalResult := 1;
                                    mBtn.Cancel := False;
                                    mBtn.Default := false;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2-10) ;
                                    mBtn.Top :=mpozice*(round(mForm.Height/(mpocet)))-10 ; // // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton1';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                end;


                                if mbuton2<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton2;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 2;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2)-10 ;
                                    mBtn.Top :=mpozice*(mBtn.Height) -10; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton2';
                                    mForm.InsertControl(mBtn);
                                     mpozice:=mpozice+1;
                                end;

                                if mbuton3<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton3;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 3;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height)-10 ; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton3';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;


                                    if mbuton4<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton4;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 4;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height) -10; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton4';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;



                                    if mbuton5<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton5;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 5;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height)-10 ; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton5';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;


                                    if mbuton6<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton6;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 6;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height)-10; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton6';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;


                                    if mbuton7<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton7;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 7;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height)-10; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton7';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;


                                    if mbuton8<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton8;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 8;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height)-10 ; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton8';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;


                                    if mbuton9<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := round(mForm.Height/(mpocet ));
                                    mBtn.Caption := mbuton9;
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.ModalResult := 9;
                                    mBtn.Cancel := False;
                                    mBtn.Default := False;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2) -10;
                                    mBtn.Top :=mpozice*(mBtn.Height)-10 ; // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton9';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;
                                    end;

                                if mbuton10<>'' then begin

                                    mBtn := TButton.Create(mForm);
                                    mBtn.Width := mForm.Width-80;
                                      mBtn.Height := Round(mForm.Height/(mpocet));
                                    mFont := mBtn.Font;
                                       mFont.Size := round(480/24/(mpocet/4));
                                       mFont.Style := [fsBold];
                                    mBtn.Caption := mbuton10;
                                    mBtn.ModalResult := 10;
                                    mBtn.Cancel := True;
                                    mBtn.Left :=  round((mForm.Width - (mBtn.Width))/2)-10 ;
                                    mBtn.Top := mpozice*(round(mForm.Height/(mpocet)))-10 ; // // mForm.Height - mBtn.Height - 40;
                                    mBtn.Name := 'mbuton10';
                                    mForm.InsertControl(mBtn);
                                    mpozice:=mpozice+1;

                                end;

                                result:=mForm.ShowModal(xSite)
                    finally

                  mform.free;
                    end;
end;

function CreateLabel(AName, ACaption: String;
                     AParent: TWinControl;
                     ALeft, ATop, AWidth, AHeight: Integer;
                     AVisibled,AEnabled:boolean;
                     AFontSize: Integer; AFontStyles: TFontStyles;AFontColor:TColor): TLabel;
var mLbl: TLabel;
  mFont: TFont;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Name:= 'lbl_'+AName;
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop;
  mLbl.Left:= ALeft;
  mFont := mLbl.Font;
  if AFontSize >= 0 then
     mFont.Size := AFontSize;
     mFont.Style := AFontStyles;
  if AWidth <> -1 then
  begin
    mLbl.AutoSize:= true;
    mlbl.Alignment:=taCenter;
    mLbl.Width:= AWidth;
  end else
    mLbl.AutoSize:= True;
  mLbl.Caption:= ACaption;




  Result:= mLbl;
end;



function DatamatrixDecodeBatches(os:TNxCustomObjectSpace;mDatamatrix:string):string;
var
  mStorecard_ID:string;
  mStoreBatch_ID:string;
  mVerze:string;
  mQuantity,xQuantity:string;
  mr,mFieldValue:TStringList;
  mNameBatch:string;
  mDoc_ID,mRow_ID:string;
  mvalues:TStringList;
  mdoctable:string;
  mstring:String;
begin
mStorecard_ID:='';
mStoreBatch_ID:='';
mVerze:='';
mQuantity:='0';
xQuantity:='0';
mDoc_ID:='';
mRow_ID:='';
mdoctable:= '';
mDoc_id:= '';

mdatamatrix:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);


if copy(mdatamatrix,1,1)='*' then begin
      mdatamatrix:=NxSearchReplace(mdatamatrix,'*','',[srCase,srAll]);
end;

      mdatamatrix:=NxSearchReplace(mdatamatrix,'(','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,')','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&A','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&B','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&C','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&D','',[srCase,srAll]);
      mdatamatrix:=NxSearchReplace(mdatamatrix,'&E','',[srCase,srAll]);


 // NxShowSimpleMessage(mDatamatrix,nil);

{    Popis dekódování QR / DataMatrix kódu

Popis dekódování QR kódu / Datamarixu, který umí systém rozeznat. Dekódování probíhá ve sledu, jak je popsáno.

V načteném řetězci se vyskytují středníky. Identifikováno jako náš QR kód.

Mezi prvním a druhým středníkem se nachází šarže. Pokud jsou v řetězci obsaženy 3 středníky, za třetím je datum expirace. V opačném případě je datum expirace za čtvrtým. Vzor řetězce :

Katalogové číslo --;Šarže ------;Expirace;Rok-měs expirace

LIPO-PI99V00X-W-3XL;932712206001;20270630;2027-06
}

 if trim(copy(mdatamatrix,48,2))='99' then begin

    mvalues:=TStringList.create;
    try
        mstring:= GetValuesFromDocDisplayName(os,copy(trim(mdatamatrix),50,40));
        mvalues:=fnParsevalue(mstring,';');
            if mvalues.count>=2 then begin
                mdoctable:= mvalues.Strings[1];
                mDoc_id:= mvalues.Strings[2];
            end else begin
                mdoctable:= '';
                mDoc_id:= '';
            end;
    finally
        mvalues.free;
    end;
    mdatamatrix:=copy(trim(mdatamatrix),1,47);
    mQuantity:= NxFloatToIBStr(NxIBStrToFloat(copy(mDatamatrix,44,4)));
    xQuantity:=mQuantity ;
end;





if mStorecard_ID='' then begin
    //if Pos(';', mDatamatrix)<>0 then begin
    if copy(mDatamatrix,1,5)='LIPO-' then begin
        mFieldValue:=TStringList.create;
        //NxShowSimpleMessage(mDatamatrix,nil);
        try
           Parsevalue(mDatamatrix,';',mDatamatrix,mFieldValue,3);
              if mFieldValue.Count >0 then begin
                  mr:=tstringlist.create;
                  try
                        os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mfieldValue.strings[1]),mr);
                        //NxShowSimpleMessage(mfieldValue.strings[1],nil);
                        if mr.count>0 then begin
                            mStoreBatch_ID:=copy(mr.strings[0],1,10);
                            mStorecard_ID:=copy(mr.strings[0],12,10);
                        end else begin
                        //          NxShowSimpleMessage(mfieldValue.strings[1] + ' - ' + mStoreBatch_ID ,nil);
                        end;
                  finally
                      mr.free;
                  end;
              end;
        finally
            mfieldValue.free;
        end;
    end;
end;

{Načtený řetězec začíná „01076“ a obsahuje znaky „~17“. Vlnovka je náhrada za speciální řídící znak GS1, který se vkládá do DataMatrix kódu jako oddělovač.

Jedná se o nový kód Teoxane

Originál: 010764017323110310194625B0~1721113021194625B01433

Čtivě:  01 07640173231103 10 194625B0 17 211130 21 194625B01433

}

if mStorecard_ID='' then begin
    if (copy(mdatamatrix,1,5)='01076') AND (Pos('17', mDatamatrix)<>0) then begin
           mr:=tstringlist.create;
                  try
                        mNameBatch:=copy(mdatamatrix,19,8);
                        //NxShowSimpleMessage(mNameBatch,nil);
                        os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                        if mr.count>0 then begin
                            mStoreBatch_ID:=copy(mr.strings[0],1,10);
                            mStorecard_ID:=copy(mr.strings[0],12,10);
                        end else begin
                            //      NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                        end;
                  finally
                      mr.free;
                  end;
    end;
end;


{Načtený řetězec obsahuje znaky „~17“ a „~11“ a zároveň začíná na "010859184" nebo "010222000" (naše EANy). Jedná se o náš nový DataMatrix kód
01----EAN-------10-LOT na 15 zn.-/V17RRMMDD
010859184620012610020012190300001/_17220520
Specifikum je v tom, že šarže je na 15 znaků doplněna nulami zleva. Systém po načtení kódu nuly ořeže. Když je však výsledná šarže kratší než 12 znaků, nuly doplní, aby šarže měla minimálně 12 znaků.
}


if mStorecard_ID='' then begin
    if ((copy(mdatamatrix,1,9)='010859184') or (copy(mdatamatrix,1,9)='010222000')) and
       ((copy(mdatamatrix,(Length(mdatamatrix)-7),2)='17') or (copy(mdatamatrix,(Length(mdatamatrix)-8),2)='17'))
    then begin
         //(Pos('~17', mDatamatrix)<>0) and (Pos('~11', mDatamatrix)<>0)  then begin

           mNameBatch:=copy(mdatamatrix,19,15);
           //NxShowSimpleMessage(copy(mdatamatrix,19,15),nil);
           mNameBatch:=Trim(NxFloatToIBStr(NxIBStrToFloat(mNameBatch)));
           if Length(mNameBatch)<12 then begin
                 mNameBatch:='0000000000000' +mNameBatch;
                 mNameBatch:=RightStr(mNameBatch,12);
           end;


           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                               //   NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;

    end;
end;


{Načtený řetězec obsahuje znaky „~17“ a nevyhovuje předchozím pravidlům
Jedná se o kód používaný na produktech Teoxane
010060640114707010231582~17230630212315820001
}

 if mStorecard_ID='' then begin
    if (Pos('~17', mDatamatrix)<>0) then begin
       mNameBatch:=copy(mdatamatrix,24,15);
          //*** error
           //NxShowSimpleMessage(mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                                //  NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;
    end;
end;


{




Načtený kód obsahuje ".-"

Kód používaný u ostatní kosmetiky

801500.-W282G243-147057

}
  if mStorecard_ID='' then begin
    if (Pos('.-', mDatamatrix)<>0) then begin
        mNameBatch:=copy(mdatamatrix,9,15);
           //NxShowSimpleMessage(mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);

                              end else begin
                               //   NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;
    end;
end;

{


Načtený kód obsahuje dvě pomlčky a neobsahuje text „LIPOLINE“

Jedná se o kódy označující implantáty

TMM2350-Z090F042-177026


}
 if mStorecard_ID='' then begin
    if (Pos('-', mDatamatrix)<>0) and (Pos('LIPOLINE', mDatamatrix)=0) then begin
       mNameBatch:=copy(mdatamatrix,9,15);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);

                              end else begin
                                //  NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;


    end;
end;

{


Délka načteného řetězce je větší než 45 znaků a na 44 pozici je „240“

Jedná se o náš starý DataMatrix

XX--EAN---------XX---šarže-------XXDat.exp-XXX—Katalogové č.----

0108591846544329100544321906000021723062022240LIPO-MH01C00C-B-XL


}

 if mStorecard_ID='' then begin
    if (Length(mDatamatrix)>45) and (copy(mDatamatrix,44,3)='240') then begin
      mNameBatch:=copy(mdatamatrix,18,15);
           //NxShowSimpleMessage(mNameBatch,nil);
           // *** error
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                                //  NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;





    end;
end;

{

Načtený kód je na 41 znaků a na 34 pozici je „17“

Jedná se o náš aktuální DataMatrix

XX--------------XX---------------XX------

  0----EAN------  -LOT na 15 zn.-  RRMMDD

01085918469175431000091754201000117251015

}

 if mStorecard_ID='' then begin
    if (Length(mDatamatrix)=41) and (copy(mDatamatrix,34,2)='17') then begin
    mNameBatch:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
           //NxShowSimpleMessage(mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                              //    NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;





    end;
end;

{

Načtený kód je na 41 znaků a na 34 pozici je „11“

Jedná se o Náš DataMatrix - Lipoline (má datum produkce, ne expirace)---

XX--------------XX---------------XX------

  0----EAN------  -LOT na 15 zn.-  RRMMDD

01085918469175431000091754201000111251015


}


 if mStorecard_ID='' then begin
    if (Length(mDatamatrix)=41) and (copy(mDatamatrix,34,2)='11') then begin
    mNameBatch:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
           //NxShowSimpleMessage(mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                               //   NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;





    end;
end;

{




Načtený kód je na 44 znaků a na 42 pozici je „37“

Jedná se o náš DataMatrix na výrobním štítku

XX--------------XX---------------XX------XX--

  0----EAN------10-LOT na 15 zn.-17RRMMDD  Počet kusů

010859184674212110000742122108007172608273730

}

 if mStorecard_ID='' then begin
    if (Length(mDatamatrix)>=44) and (Length(mDatamatrix)<48) and (copy(mDatamatrix,42,2)='37') then begin
    mNameBatch:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
           //NxShowSimpleMessage(mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                                  mQuantity:= copy(mDatamatrix,44,2);
                              end else begin
                              //    NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;





    end;
end;

{


- Nově přidáno i číslo objednávky a poč.kusů rozšířen n 4 místa

010----EAN------10-LOT na 15 zn.-17RRMMDD37Poč.99-Objednávka--

0108591846924831100009248322070061727080937001099OV2-4120/2022


}


  if mStorecard_ID='' then begin
    if (Length(mDatamatrix)>47) and (copy(mDatamatrix,42,2)='37') then begin
    mNameBatch:= NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,19,15)));
           //NxShowSimpleMessage(mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                                  mQuantity:= copy(mDatamatrix,44,4);
                              end else begin
                              //    NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;





    end;
end;


{





Načtený kód je delší než 42 znaků a začíná na „01“

Jedná se o kód na produktech Nagor

01---Ean -------10----šarže -----21—výr.číslo

01037004697171491030015791722123121AA004M1127

}

 if mStorecard_ID='' then begin
    if (Length(mDatamatrix)>42) and (copy(mDatamatrix,1,2)='01') and (copy(mDatamatrix,17,2)='10') and (copy(mDatamatrix,34,2)='21')then begin
//          NxShowSimpleMessage(copy(mDatamatrix,17,2),nil);
                 //   NxShowSimpleMessage(copy(mDatamatrix,34,2),nil);

          // *** error
          mNameBatch:=trim(copy(mdatamatrix,36,15));
//              NxShowSimpleMessage('XX' + mNameBatch,nil);
           if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                             //     NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;
    end;
end;

{




Kód na začátku má „01“ a od čtvrté pozice 6 znaků je „426017“

Jedná se o produkty HumanMed - BodyJet . Mají dvě délky kódů.



01-----EAN------11-Vyr.-17-exp--10-šarže--

011426017088147911220509172509051000934306
}
 if mStorecard_ID='' then begin
    if (copy(mDatamatrix,1,3)='011') and (copy(mDatamatrix,4,6)='426017') then begin
         mNameBatch:=NxFloatToIBStr(NxIBStrToFloat(copy(mdatamatrix,33,8)));
//        NxShowSimpleMessage(mNameBatch,nil);
        // **** error
        if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count=1 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                              //    NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
           end;
    end;
end;
{

Nebo



01--------------11------10------

01042601708812361122041210921346

}

 if mStorecard_ID='' then begin
    if (copy(mDatamatrix,1,2)='01') and (copy(mDatamatrix,4,6)='426017') then begin
         mNameBatch:=copy(mdatamatrix,26,6);

         // **** error
        if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count=1 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                             //     NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
        end;
    end;
end;

{




Pokud načtený řetězec nevyhovuje ani jedné podmínce, je považován pouze za šarži

  }


  if mStorecard_ID='' then begin
    if ((Length(Trim(mdatamatrix))>25) and (Length(Trim(mdatamatrix))<40)) then begin
 //    01040262754455261728081510EK231016


              if (copy(mdatamatrix,1,3)='010') AND (copy(mdatamatrix,17,2)='17') AND (copy(mdatamatrix,25,2)='10') then begin


              // (Pos('17', mDatamatrix)<>0) then begin
                     mr:=tstringlist.create;
                            try
                                  mNameBatch:=trim(copy(mdatamatrix,27,50));
                                  //NxShowSimpleMessage(mNameBatch,nil);
                                  os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                                  if mr.count>0 then begin
                                      mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                      mStorecard_ID:=copy(mr.strings[0],12,10);
                                  end else begin
                                      //      NxShowSimpleMessage(mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                                  end;
                            finally
                                mr.free;
                            end;
              end;
    end;
end;

















  if mStorecard_ID='' then begin
       if NxCharPos(';',trim(mdatamatrix))>0 then begin
              mFieldValue:=TStringList.create;
              try
                    mFieldValue:= fnParsevalue(mdatamatrix,';');

                   mNameBatch:=mFieldValue.Strings[1];
                   //NxShowSimpleMessage(mNameBatch,nil);
                   mr:=tstringlist.create;
                  try
                        os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                        //NxShowSimpleMessage(mfieldValue.strings[1],nil);
                        if mr.count>0 then begin
                            mStoreBatch_ID:=copy(mr.strings[0],1,10);
                            mStorecard_ID:=copy(mr.strings[0],12,10);
                        end else begin
                        //          NxShowSimpleMessage(mfieldValue.strings[1] + ' - ' + mStoreBatch_ID ,nil);
                        end;
                  finally
                      mr.free;
                  end;
            finally
                mfieldValue.free;
            end;
       end;
  end;


  if mStorecard_ID='' then begin

                   mNameBatch:=(copy(mdatamatrix,19,15));
                   mNameBatch:=NxFloatToIBStr(NxIBStrToFloat(mNameBatch));
                   //NxShowSimpleMessage(mNameBatch,nil);
                   mr:=tstringlist.create;
                  try
                        os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                           //  NxShowSimpleMessage(mfieldValue.strings[1] + ' - ' + mStoreBatch_ID ,nil);
                        if mr.count>0 then begin

                            mStoreBatch_ID:=copy(mr.strings[0],1,10);
                            mStorecard_ID:=copy(mr.strings[0],12,10);
                     //         NxShowSimpleMessage(mStorecard_ID + ' - ' + mStoreBatch_ID ,nil);
                        end else begin
                             //     NxShowSimpleMessage(mfieldValue.strings[1] + ' - ' + mStoreBatch_ID ,nil);
                        end;
                  finally
                      mr.free;
                  end;

  end;













  if mStorecard_ID='' then begin
         mNameBatch:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);
         mNameBatch:=NxSearchReplace(mNameBatch,';','',[srCase,srAll]);
         mNameBatch:=NxSearchReplace(mNameBatch,' ','',[srCase,srAll]);
         mNameBatch:=trim(mNameBatch);
        if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id,Storecard_ID from StoreBatches where Name=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:=copy(mr.strings[0],1,10);
                                  mStorecard_ID:=copy(mr.strings[0],12,10);
                              end else begin
                                  mStoreBatch_ID:='';
                                  //NxShowSimpleMessage(' Bez pravidla: - čistě šarže' + mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
         end;
      end;
     //NxShowSimpleMessage(mStoreBatch_ID + ';' + mStorecard_ID + ';' + mQuantity,nil);

























     if mStorecard_ID='' then begin
         mNameBatch:=NxSearchReplace(mdatamatrix,'"','',[srCase,srAll]);
         mNameBatch:=NxSearchReplace(mNameBatch,';','',[srCase,srAll]);
         mNameBatch:=NxSearchReplace(mNameBatch,' ','',[srCase,srAll]);
         mNameBatch:=trim(mNameBatch);
        if mNameBatch<>'' then begin
                 mr:=tstringlist.create;
                        try
                              os.SQLSelect('select id from Storecards where Code=' + quotedstr(mNameBatch),mr);
                              if mr.count>0 then begin
                                  mStoreBatch_ID:='0000000000';
                                  mStorecard_ID:=mr.strings[0];

                              end else begin
                                  mStoreBatch_ID:='';
                                  //NxShowSimpleMessage(' Bez pravidla: - čistě šarže' + mNameBatch + ' - ' + mStoreBatch_ID ,nil);
                              end;
                        finally
                            mr.free;
                        end;
         end;
      end;
     //NxShowSimpleMessage(mStoreBatch_ID + ';' + mStorecard_ID + ';' + mQuantity,nil);




   if (trim(mdoctable)<>'') and (mStorecard_ID<>'') then begin
           mRow_ID:=os.SQLSelectFirstAsString('select id||Store_ID from ' + mdoctable + '2' + ' where parent_id=' + QuotedStr(mDoc_ID)  + ' and Storecard_ID=' + QuotedStr(mStorecard_ID));
    end;





    if (mquantity<>xquantity) and (xquantity<>'0') then begin
        mquantity:=xquantity;
    end;


    if mStorecard_ID='' then begin
        result:=' ; ; ; ; ; ; ' ;
    end else begin
        result:='0000000000' + ';' +  mStorecard_ID + ';' + mStoreBatch_ID+';' + mQuantity+';' + mDoc_ID+';' + copy(mRow_ID,1,10) +';' + copy(mRow_ID,11,10);
    end;
end;




    function FNParsevalue(const AData : string; ASeparator:string):TStringList;
// rozdělení hodnot pro import
var
    mStr, mToken : string;
    mPos, i : integer;
     AHead:TStringList  ;
begin
    AHead:=TStringList.create;
    mStr := AData;
    try
        while AnsiPos(ASeparator,mStr)>0 do  begin
            mPos := AnsiPos(ASeparator, mStr);
            if mPos = 0 then mPos := Length(mStr) + 1;
                AHead.Add(NxLeft(mStr, mPos - 1));
                mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
        end;
        if Length(trim(mStr))>0 then AHead.Add(mstr) ;
     finally
     end;

     result:=ahead;
end;



  procedure ParsevalueRow(const AData : string; ASeparator:string; AHead:TStringList);
// rozdělení hodnot pro import
var
    mStr, mToken : string;
    mPos, i : integer;
begin
    mStr := AData;
    try
        while AnsiPos(ASeparator,mStr)>0 do  begin
            mPos := AnsiPos(ASeparator, mStr);
            if mPos = 0 then mPos := Length(mStr) + 1;
                AHead.Add(NxLeft(mStr, mPos - 1));
                mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
        end;
        if Length(trim(mStr))>0 then AHead.Add(mstr) ;
     finally
     end;
end;



begin
end.