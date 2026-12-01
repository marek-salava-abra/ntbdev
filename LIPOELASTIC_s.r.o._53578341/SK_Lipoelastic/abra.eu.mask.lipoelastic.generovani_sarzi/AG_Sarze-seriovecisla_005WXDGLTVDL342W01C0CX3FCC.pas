  Var
mbo:TNxCustomBusinessObject;
mr:tstringlist;
mID:string;




procedure ShowSDDocExecuteItem(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 msite:TBusRollSiteForm;
 mr2:TStringList;
 mStrings:string;
 i:integer;
 mOLE, mRoll,mRoll2,mAgenda, mOResult: Variant;
 mSelected ,_ss:Variant;
 mstring:string;
 mFilter:string;
 mB:boolean;
begin
  mSite := TComponent(sender).BusRollSite;
  mbo:=TBusRollSiteForm(mSite).CurrentObject;


              if index=0 then begin
                                          mr2:=TStringList.create;
                                           try
                                               mbo.ObjectSpace.SQLSelect('SELECT distinct a.id as hodnota FROM DefRollData A where A.CLSID=' + quotedstr('EC2R2HSFK5UOZ5MYVJWJOHUC4S') +
                                                ' and a.X_batches='+quotedstr(mbo.GetFieldValueAsString('ID')) ,mr2);
                                                if mr2.count>0 then begin

                                                         mFilter:= '';
                                                         for i:= 0 to mr2.Count - 1 do begin
                                                            mFilter:= mFilter + Format('''%s'',', [mr2[i]]);
                                                            if i = mr2.Count-1  then begin
                                                                mFilter:= copy(mFilter, 1, Length(mFilter) - 1);
                                                            end;
                                                          end;
                                                          msite.ShowSite('FJFZPKZ3TVMOV00YPT2WI34V34',true,'FilterByUserDynSQLCondition;A.ID in (' + mFilter + ') ');
                                                    end else begin
                                                        NxShowSimpleMessage('Pro šarži nebyly vygenerovány pohyby.',nil);
                                                    end;
                                           finally
                                              mr2.free;
                                           end;


              end;

              if index=1 then begin
                                          mr2:=TStringList.create;
                                           try
                                               mbo.ObjectSpace.SQLSelect('SELECT distinct b.id FROM DefRollData B where B.CLSID=' + quotedstr('EC2R2HSFK5UOZ5MYVJWJOHUC4S') +
                                                ' and b.X_parent_ID = (SELECT a.X_parent_ID FROM DefRollData a where a.CLSID=' + quotedstr('EC2R2HSFK5UOZ5MYVJWJOHUC4S') +
                                                ' and a.X_batches='+quotedstr(mbo.GetFieldValueAsString('ID'))+ ')' ,mr2);



                                                if mr2.count>0 then begin

                                                         mFilter:= '';
                                                         for i:= 0 to mr2.Count - 1 do begin
                                                            mFilter:= mFilter + Format('''%s'',', [mr2[i]]);
                                                            if i = mr2.Count-1  then begin
                                                                mFilter:= copy(mFilter, 1, Length(mFilter) - 1);
                                                            end;
                                                          end;
                                                          msite.ShowSite('FJFZPKZ3TVMOV00YPT2WI34V34',true,'FilterByUserDynSQLCondition;A.ID in (' + mFilter + ') ');
                                                    end else begin
                                                        NxShowSimpleMessage('Pro šarži nebyly vygenerovány pohyby.',nil);
                                                    end;
                                           finally
                                              mr2.free;
                                           end;


              end;

end;


  procedure iFillStores(AOS : TNxCustomObjectSpace; AList : Tstrings);
  const
    cSQL = 'SELECT Code FROM BusOrders WHERE Hidden=''N'' ORDER BY Code';
  begin
    AOS.SQLSelect(cSQL, AList);
  end;



procedure RowOperationOnExecute(Sender: TAction);
var
  mSite : TSiteForm;

begin
 mSite := NxFindSiteForm(Sender);



end;







  {
Vyvoláva sa po vykonaní inicializácie agendy/formulára. V tomto okamihu je už na formulári dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
  mCAction: TBasicAction;
  mAList: TActionList;
  i : integer;
  mUserFilter: Boolean;
  mUser: TNxCustomBusinessObject;
begin

        mAction := Self.GetNewAction;
        mAction.ShowControl := True;
        mAction.ShowMenuItem := True;
        mAction.Caption := '                                             .';
        mAction.Hint := '                                               .';
        mAction.Category := 'tablist,tabdetail';
        mAction.OnExecute := @RowOperationOnExecute;

      mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Pohyb na OV';
  mMAction.Hint := 'Pohyb na OV';
  mMAction.Category := 'tablist,tabdetail';
  mMAction.OnExecuteItem := @ShowSDDocExecuteItem;

  mMAction.Items.Add('Pohyb šarže na řádku OV');
  mMAction.Items.Add('Pohyby šarží na řádku OV');


end;



begin
end.