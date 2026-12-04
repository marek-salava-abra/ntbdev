
procedure _BeforeValidate_PreHook(Self: TNxCustomBusinessObject);
var
 mStoreCardCode, mText, mStoreCard_ID, mAssortmentGroup_ID:string;
 mStoreCardBO:TNxCustomBusinessObject;
 mFirmRows: TNxCustomBusinessMonikerCollection;
 mDiscount, mAssortmentDiscount:Extended;
 i, j: integer;
begin
  if (osNew in Self.State) then begin
    NxShowSimpleMessage('tu', nil);
    if NxMessageBox('Aplikování slev', 'Přejete si dohledat dealerské nebo sortimetní slevy k řádku typu 2?',mdConfirm,mdbYesNo,mrYes,nil,false,nil) = mrYes then begin
      if (self.GetFieldValueAsInteger('RowType')=2) and (Self.GetFieldValueAsString('Parent_ID.DocQueue_ID') = 'BF90000101')then begin   //FVSE
        if not(self.GetFieldValueAsFloat('RowDiscount')>0) then begin
          mDiscount:=0;
          mText:=self.GetFieldValueAsString('Text');
          for i:= 0 to NxCharCount('(', mText) - 1 do begin
            mStoreCardCode:=NxTrapStr(mText,'(');
            mStoreCardCode:=NxTrapStr(mText,')');
            if NxIsEmptyOID(mStoreCard_ID) then begin
              mStoreCard_ID:=GetStoreCard_ID(self.ObjectSpace,mStoreCardCode);
            end;
          end;

          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
            mStoreCardBO:=self.ObjectSpace.CreateObject(Class_StoreCard);
            mStoreCardBo.Load(mStoreCard_ID,nil);
            mDiscount:=GetDiscount(self.ObjectSpace,mStoreCardBO.GetFieldValueAsString('DealerDiscount_ID'), Self.GetFieldValueAsString('Parent_ID.Firm_ID.DealerCategory_ID'));
            mAssortmentGroup_ID:= mStoreCardBO.GetFieldValueAsString('StoreAssortmentGroup_ID');
            mAssortmentDiscount:= GetAssortmentDiscount(Self.ObjectSpace, mAssortmentGroup_ID, Self.GetFieldValueAsString('Parent_ID.Firm_ID'));
            if (mDiscount = 0) or (mDiscount < mAssortmentDiscount) then begin
              mDiscount:= mAssortmentDiscount;
            end;
            self.SetFieldValueAsFloat('RowDiscount',mDiscount);
          end;
        end;
      end;
    end;
  end;
end;



{
Umožňuje ovlivnit validaci.
}
{
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mStoreCardCode, mText, mStoreCard_ID, mAssortmentGroup_ID:string;
 mStoreCardBO:TNxCustomBusinessObject;
 mFirmRows: TNxCustomBusinessMonikerCollection;
 mDiscount, mAssortmentDiscount:Extended;
 i, j: integer;
begin
  if osNew in Self.State then begin
    if self.GetFieldValueAsInteger('RowType')=2 then begin
      if not(self.GetFieldValueAsFloat('RowDiscount')>0) then begin
        mDiscount:=0;
        mText:=self.GetFieldValueAsString('Text');
        for i:= 0 to NxCharCount('(', mText) - 1 do begin
          mStoreCardCode:=NxTrapStr(mText,'(');
          mStoreCardCode:=NxTrapStr(mText,')');
          if NxIsEmptyOID(mStoreCard_ID) then begin
            mStoreCard_ID:=GetStoreCard_ID(self.ObjectSpace,mStoreCardCode);
          end;
        end;

        if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mStoreCardBO:=self.ObjectSpace.CreateObject(Class_StoreCard);
          mStoreCardBo.Load(mStoreCard_ID,nil);
          mDiscount:=GetDiscount(self.ObjectSpace,mStoreCardBO.GetFieldValueAsString('DealerDiscount_ID'), Self.GetFieldValueAsString('Parent_ID.Firm_ID.DealerCategory_ID'));
          mAssortmentGroup_ID:= mStoreCardBO.GetFieldValueAsString('StoreAssortmentGroup_ID');
          mAssortmentDiscount:= GetAssortmentDiscount(Self.ObjectSpace, mAssortmentGroup_ID, Self.GetFieldValueAsString('Parent_ID.Firm_ID'));
          if (mDiscount = 0) or (mDiscount < mAssortmentDiscount) then begin
            mDiscount:= mAssortmentDiscount;
          end;
          //self.SetFieldValueAsFloat('RowDiscount',mDiscount);
          NxShowSimpleMessage('Aplikována sleva - test', nil);
        end;

      end;
    end;
  end;
end;
}

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE Code like ''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;

function GetDiscount(AOS : TNxCustomObjectSpace; aCode, bCode : string) : Extended;
const
  cSQL = 'SELECT Discount FROM DEALERDISCOUNTS2 WHERE Parent_ID=''%s'' and DealerCategory_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode, bCode]), mList);
    if mList.Count > 0 then
      Result := NxIBStrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;




function GetAssortmentDiscount(AOS: TNxCustomObjectSpace; AID, AFirmID: string;): Extended;
var
  mDiscountID, mParentID : string;
  mCounter: integer;
begin
  mCounter:= 0;
  mParentID:= '';
  repeat
    mDiscountID:= AOS.SQLSelectFirstAsString(
      ' SELECT FAD.ID FROM FirmAssortmentDiscounts FAD '+
      ' JOIN StoreAssortmentGroups SAG ON SAG.ID = FAD.StoreAssortmentGroup_ID '+
      ' WHERE FAD.Parent_ID = '+QuotedStr(AFirmID)+
      ' AND SAG.ID = '+QuotedStr(AID)+
      ' AND FAD.Discount > 0 ');
    if not(NxIsEmptyOID(mDiscountID)) then begin
      Result:= AOS.SQLSelectFirstAsExtended(' SELECT Discount FROM FirmAssortmentDiscounts WHERE ID = '+QuotedStr(mDiscountID));
      exit;
    end;
    mParentID:= AOS.SQLSelectFirstAsString('SELECT Parent_ID FROM StoreAssortmentGroups WHERE Hidden = ''N'' AND ID = '+QuotedStr(AID));
    AID:= mParentID;
    mCounter:= mCounter + 1;
  until not(NxIsEmptyOID(mParentID)) or not(NxIsEmptyOID(mDiscountID)) or (NxIsEmptyOID(mDiscountID) and NxIsEmptyOID(mParentID)) or (mCounter = 10);
end;

begin
end.