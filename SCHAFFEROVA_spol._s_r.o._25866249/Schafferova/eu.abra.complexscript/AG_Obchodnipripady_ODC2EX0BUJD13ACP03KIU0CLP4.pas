procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Kopíruj do ZAK';
  mAction.Hint := 'Kopíruje do Zakázky';
  mAction.Category := 'tabDetail, tabList';
  mAction.OnExecute := @CopytoBO;


end;

procedure CopytoBO(Sender: TObject);
Var
  mSite: TSiteForm;
  mObj, mBusorder : TNxCustomBusinessObject;
  mBusOrder_ID: String;


begin
if not (Sender is TComponent) then
    exit;
  mSite := NxFindSiteForm(TComponent(Sender));
    if mSite is TRollSiteForm then begin
      mObj := TBusRollSiteForm(mSite).DataSet.CurrentObject;
      mBusOrder_ID:=scrGetBusOrder_ID(mObj.ObjectSpace,'Code',mobj.GetFieldValueAsString('Code'));
      if not(NxIsEmptyOID(mBusOrder_ID)) then begin
        NxShowSimpleMessage('Zakázka již existuje!',mSite);
      end;
      if (NxIsEmptyOID(mBusOrder_ID)) then begin
      mBusorder:=mObj.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusorder.New;
      mBusorder.SetFieldValueAsString('Code',mObj.GetFieldValueAsString('Code'));
      mBusorder.SetFieldValueAsString('Name',mObj.GetFieldValueAsString('Name'));
      mBusorder.SetFieldValueAsString('Firm_ID',mObj.GetFieldValueAsString('Firm_ID'));
      mBusorder.SetFieldValueAsString('Division_ID',mObj.GetFieldValueAsString('Division_ID'));
      mBusorder.SetFieldValueAsString('Note',mObj.GetFieldValueAsString('Note'));
      mBusorder.SetFieldValueAsFloat('U_Zakazkaobjemcelkem',mobj.GetFieldValueAsFloat('U_ObjembezDPH'));
      mBusorder.save;
      mbusorder.free;
      end;

    end;
end;

function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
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