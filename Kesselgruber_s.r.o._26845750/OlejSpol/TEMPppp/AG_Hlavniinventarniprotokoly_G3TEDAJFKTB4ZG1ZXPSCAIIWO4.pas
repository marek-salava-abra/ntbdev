procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actCorrectData';
  mAction.Caption := 'Oprava dat/SQLExecute';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CorrectData;
end;

Procedure CorrectData(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mList:TStringList;
 i,k, mRowCount:integer;
 mOS:TNxCustomObjectSpace;
 mStoreCard_ID, mRow_ID:String;
 mQuantity:Extended;
begin
 mSite:=TComponent(Sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mList:=TStringList.Create;
 mOS.SQLSelect('Select id from MAININVPROTOCOLrows where parent_id='+QuotedStr(mBO.OID),mList);
 if mlist.count>0 then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
          for i:=1 to mlist.count-1 do begin
             mRow_ID:='';
             mStoreCard_ID:=mOS.SQLSelectFirstAsString('select storecard_id from MAININVPROTOCOLrows where id='+QuotedStr(mList.Strings[i]),'');
             //if mStoreCard_ID='IS20000101' then begin
               mRowCount:=mOS.SQLSelectFirstAsInteger('Select count(id) from MAININVPROTOCOLrows where storecard_id='+QuotedStr(mStoreCard_ID)+' and parent_id='+QuotedStr(mBO.OID),0);
               if mRowCount=1 then begin
                 mQuantity:=GetSFDQuantity(mOS, mStoreCard_ID);
                 mOS.SQLExecute('Update MAININVPROTOCOLrows set DocumentedQuantity='+NxFloatToIBStr(mQuantity)+' where id='+QuotedStr(mList.Strings[i]));
               end else begin
                 mRow_ID:=mOS.SQLSelectFirstAsString('Select MIN(id) from MAININVPROTOCOLrows where storecard_id='+QuotedStr(mStoreCard_ID)+' and parent_id='+QuotedStr(mBO.OID),'');
                 mQuantity:=GetSFDQuantity(mOS, mStoreCard_ID);
                 mOS.SQLExecute('Update MAININVPROTOCOLrows set DocumentedQuantity='+NxFloatToIBStr(mQuantity)+' where id='+QuotedStr(mRow_ID));
               end;

            // end;
             WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
             WaitWin.StepIt;
          end;
     WaitWin.Stop;
     NxShowSimpleMessage('řádky '+IntToStr(mlist.count)+'.',mSite);
 end;
end;


function GetSFDQuantity(AOS:TNxCustomObjectSpace;StoreCard_ID:String;):Extended;
var
 mSQL,mSeldefCard, mSeldefStore,mDateTo:string;
 mListSC, mListStore:TStringList;
begin
  Result:=0;
  if not(NxIsEmptyOID(StoreCard_ID)) then begin
   mDateTo:=NxFloatToIBStr(46021+1);
   mListSC:=TStringList.Create;
   mListStore:=TStringList.Create;
   mListSC.Add(StoreCard_ID);
   mListStore.Add('1200000101');
   mSeldefCard:=GenerateString(10);
   StringsToSelDat(AOS,mSeldefCard,mListSC);
   mSeldefStore:=GenerateString(10);
   StringsToSelDat(AOS,mSeldefStore,mListStore);
   mSQL:='select BegQuantity+Quantity from StoreFlowsByDates(-1, '+mDateTo+', '+QuotedStr(mSeldefStore)+
         ', '+QuotedStr(mSeldefCard)+', '''', '''', '''', '''', '''', ''0'', ''0'', ''0'', ''0'', '''', '''')';
   Result:=AOS.SQLSelectFirstAsExtended(mSQL,0);
   mListSC.Free;
   mListStore.free;
  end;
end;


procedure AddStringsToSelDat(AOS : TNxCustomObjectSpace; AStation_ID: String; AValues: TStringList);
// Přidá do SelDat hodnoty ze StringListu pod AStation
var
  mStation_ID : String;
  i : Integer;
begin
  mStation_ID := aos.SQLSelectFirstAsString('Select ID from SelDef where ID = '+QuotedStr(AStation_ID), '');
  if NxIsEmptyOID(mStation_ID) then begin
    mStation_ID := AStation_ID;
    AOS.SQLExecute('Insert into SelDef (ID, Station) values ('+QuotedStr(mStation_ID) +', ''GeneratedByScript'')');
  end;
  For i:=0 to AValues.Count-1 do begin
    AOS.SQLExecute('Insert into SelDat (Sel_ID, Obj_ID) values ('+QuotedStr(mStation_ID) +', '+QuotedStr(AValues.Strings[i]) +')');
  end;
end;

procedure ClearSelDat(AOS : TNxCustomObjectSpace; AStation_ID: String);
// Smaže ze SelDat hodnoty pod AStation
begin
  AOS.SQLExecute('Delete from SelDef where ID = '+QuotedStr(AStation_ID));
end;

procedure StringsToSelDat(AOS : TNxCustomObjectSpace; AStation_ID: String; AValues: TStringList);
begin
  ClearSelDat(AOS, AStation_ID);
  AddStringsToSelDat(AOS, AStation_ID, AValues);
end;

function GenerateString(AChrCount: Integer): String;
Var
  i: integer;
  mResult, mSwitchResult: string;
  mSwitch: Array of string;

begin
  mResult:= '';
  SetLength(mSwitch,2);
  Randomize;
//Generuje pseudo-náhodný string o délce [AChrCount], složený z velkých a malých písmen a číslic
  for i := 0 to AChrCount -1 do begin
    //mSwitch[0]:= (Chr(ord('a') + RandomRange(0, 26)));
    mSwitch[0]:= (Chr(ord('A') + RandomRange(0, 26)));
    mSwitch[1]:= (Chr(ord('0') + RandomRange(0, 10)));
    mResult:= mResult + mSwitch[RandomRange(0, 2)];
  end;
  Result := mResult;
end;

begin
end.