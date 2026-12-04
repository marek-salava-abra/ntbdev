uses 'eu.vpo.constants.const';

const
  constStoragePath = cRootPath01+'vpo\A_zakazky\';
  constNewDirStr = '%s\%s';




{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}


{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}


procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
parent_id:string;
begin
  if osNew in Self.State then begin
    NxCreateDir(Format('%s\%s\%s\%s', [constStoragePath, copy(self.GetFieldValueAsString('Code'),1,2),'20'+copy(self.GetFieldValueAsString('Code'),3,2),copy(self.GetFieldValueAsString('Code'),1,7)]));
    if not(NxIsEmptyoid( self.GetFieldValueAsString('parent_id'))) then begin
    parent_id:=self.GetMonikerForFieldCode(self.getfieldcode('parent_id')).BusinessObject.GetFieldValueAsString('Name');
    self.SetFieldValueAsString('Name',parent_id);
    end;
  end;
end;



{
Umožňuje ovlivnit validaci.
}

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mUser : TNxCustomBusinessObject;
 mBool: Boolean;
 mStav: String;
 mDate: TDateTime;
begin
self.GetOriginalValue_3('X_uvolneno',mBool);
self.GetOriginalValue('X_stav', mStav);
self.GetOriginalValue_1('X_date_uvolneno_do_TPV', mDate);
  if NxIsBlank(self.GetFieldValueAsString('Code')) then begin
    Self.AddValidateError(Self.GetFieldCode('Code'), 'Kód zakázky musí být vyplněnn.');
    AResult := False;
    exit;
  end;
  if not(mBool=self.GetFieldValueAsBoolean('X_uvolneno')) then begin
       if self.GetFieldValueAsBoolean('X_uvolneno') then begin

       self.SetFieldValueAsDateTime('X_date_uvolneno_do_TPV',Now);
       self.SetFieldValueAsString('X_stav','2100000101');
       if scrCheckControl(self.ObjectSpace,'Code',Nxleft(self.GetFieldValueAsString('Code'),2))='A' then self.SetFieldValueAsString('X_stav','21W3000101');
       end;
       if not(self.GetFieldValueAsBoolean('X_uvolneno')) then begin
       mUser := Self.ObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
       mUser.Load(NxGetActualUserID_1(self), nil);

       if (BoolToStr(mUser.GetFieldValueAsBoolean('U_opravit_zakazku'))='0')  then begin
       Self.AddValidateError(Self.GetFieldCode('Code'),'Nemáte oprávnění zrušit uvolnění do TPV! '+chr(10)+chr(13)+'Dejte "Zrušit změny"');
       self.SetFieldValueAsBoolean('X_uvolneno',True);
       self.SetFieldValueAsString('X_stav','2100000101');
       self.SetFieldValueAsDateTime('X_date_uvolneno_do_TPV',mDate);
       self.Invalidate;
       self.Refresh;
       AResult:=False;
       exit;
       end;
       if not(BoolToStr(mUser.GetFieldValueAsBoolean('U_opravit_zakazku'))='0')  then
       self.SetFieldValueAsDateTime('X_date_uvolneno_do_TPV',0);
       self.SetFieldValueAsString('X_stav','3100000101');
       end;
       end;

  if not NxIsBlank(self.GetFieldValueAsString('Code')) then begin
    self.SetFieldValueAsString('Code',NxTrim(self.GetFieldValueAsString('Code'),' '));
  end;

end;

function scrCheckControl(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_copyfile FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW''';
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


begin
end.