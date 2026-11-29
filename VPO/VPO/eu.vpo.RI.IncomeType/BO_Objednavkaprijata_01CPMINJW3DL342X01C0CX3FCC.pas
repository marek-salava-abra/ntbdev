uses 'eu.vpo.RI.IncomeType.fce';
{
Umožňuje ovlivnit validaci. pokud je aktivita tak SOD jinak KS
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mRows: TNxCustomBusinessMonikerCollection;
mRow, mBusBO,mStoreCardBO: TNxCustomBusinessObject;
mMOPR, mActivityCode,mIncomeType_ID:String;
j: integer;
mSOD:Boolean;
begin

  if (self.GetFieldValueAsString('DocQueue_ID') in ['1F30000101','B200000101']) and ((NxGetActualUserID_1(self)='1M00000101')) then begin
      //or(NxGetActualUserID_1(self)='1E00000101')  or (NxGetActualUserID_1(self)='1F00000101') or (NxGetActualUserID_1(self)='1320000101')) then begin
     mrows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
           mSOD:=false;
           for j:=0 to mrows.Count-1 do begin


            mRow:=mrows.BusinessObject[j];
            mMOPR:=mrow.GetFieldValueAsString('X_kod_MOPR');
            if not(NxIsBlank(mMOPR)) and not(mSOD) then begin
                 mActivityCode:=NxSearchReplace(scrGetActivityCode(self.ObjectSpace,mMOPR,),'"','',[srAll]);
                 if not(mSOD) and ((Trim(mActivityCode))='M') then mSOD:=true;

              end;
          end;

          for j:=0 to mrows.Count-1 do begin
            mRow:=mrows.BusinessObject[j];
            mMOPR:=mrow.GetFieldValueAsString('X_kod_MOPR');


            if mSOD and not(NxIsBlank(mMOPR)) then begin
               mIncomeType_ID:=scrGetIncomeType_ID_SOD(self.ObjectSpace,mMOPR);
               if not(NxIsEmptyOID(mIncomeType_ID)) then
               mrow.SetFieldValueAsString('IncomeType_ID',mIncomeType_ID);
            end;
            if (mSOD and NxIsBlank(mMOPR)) then begin
             mrow.SetFieldValueAsString('IncomeType_ID','Y100000101');
            end;
            if (not(mSOD) and NxIsBlank(mMOPR)) then begin
             if mrow.GetFieldValueAsInteger('RowType')=3 then begin
             mStoreCardBO:=self.ObjectSpace.CreateObject(Class_StoreCard);
             mStoreCardBO.Load(mrow.GetFieldValueAsString('StoreCard_ID'),nil);
             if (mStoreCardBO.GetFieldValueAsString('StoreCardCategory_ID')='K100000101') then mrow.SetFieldValueAsString('IncomeType_ID','X100000101');
             mstorecardbo.Free;
             end;
            end;
            if not(mSOD) and not(NxIsBlank(mMOPR)) then begin
               mIncomeType_ID:=scrGetIncomeType_ID_KS(self.ObjectSpace,mMOPR);
               if not(NxIsEmptyOID(mIncomeType_ID)) then
               mrow.SetFieldValueAsString('IncomeType_ID',mIncomeType_ID);
            end;
          
          end;

  end;
end;

begin
end.