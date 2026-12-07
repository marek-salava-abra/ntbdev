uses
  'eu.abra.mavy.LabelPrinter.API.CreatePDM';

var
 mCbTransport, mCBStore: TRollComboEdit;
 mAllowedList:TStringList;
 mOS:TNxCustomObjectSpace;

procedure MassGenerateOnExecute(Sender: TMultiAction; Index: integer);
begin
  if Index = 0 then begin
    MassCreateDocs(Sender.DynSite, '01CPMINJW3DL342X01C0CX3FCC');
  end;
  if Index = 1 then begin
    ShowSelectedForm(Sender.DynSite, nil, '01CPMINJW3DL342X01C0CX3FCC');
  end;
end;

procedure MassGenerateOnExecute2(Sender: TMultiAction; Index: integer);
var
 mList:TStringList;
 mStore_ID, mTransportationType_ID:string;
 mSite:TSiteForm;
 mRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mBO:TNxCustomBusinessObject;
begin
  if Index = 0 then begin
    mList:=TStringList.create;
    mSite:=TComponent(Sender).DynSite;
    TDynSiteForm(mSite).List.GetSelectedId(mList);
    if GetDataForLP(mSite,mStore_ID,mTransportationType_ID) then begin
      if NxIsEmptyOID(mStore_ID) or NxIsEmptyOID(mTransportationType_ID) then begin
        NxShowSimpleMessage('Nebyly vyplněny obě hodnoty, ukončuji',mSite);
        exit;
      end else begin
        for j:=0 to mlist.count-1 do begin
           mBO:=TDynSiteForm(mSite).BaseObjectSpace.CreateObject(Class_ReceivedOrder);
           mBO.Load(mList.strings[j],nil);
           mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
           for i:=0 to mRows.Count-1 do begin
             if mRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then mRows.BusinessObject[i].SetFieldValueAsString('Store_ID',mStore_ID);
           end;
           mbo.SetFieldValueAsString('TransportationType_ID',mTransportationType_ID);
           mBO.save;
        end;
         MassCreateDocs(Sender.DynSite, '01CPMINJW3DL342X01C0CX3FCC');
      end;
    end;
  end;
end;


procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
begin
  if CheckLicence(Self.SiteContext) then begin
    mAction := Self.GetNewMultiAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Name := 'actPDM';
    mAction.Caption := 'Vytvořit balíky';
    mAction.Items.Text := 'Hromadná tvorba balíků'#13#10'Zobrazit balíky';
    mAction.Hint := 'Funkce balíků';
    mAction.Category := 'tabList;tabDetail';
    mAction.OnExecuteItem := @MassGenerateOnExecute;
    mAction.OnUpdate := @btnOnUpdate;
    mAction := Self.GetNewMultiAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Name := 'actPDMNew';
    mAction.Caption := 'Vytvořit balíky NOVÉ';
    mAction.Items.Text := 'Hromadná tvorba balíků';
    mAction.Hint := 'Funkce balíků';
    mAction.Category := 'tabList;tabDetail';
    mAction.OnExecuteItem := @MassGenerateOnExecute2;
    mAction.OnUpdate := @btnOnUpdate;
  end;
end;

procedure btnOnUpdate(Sender: TMultiAction);
var
  mSite: TDynSiteForm;
begin
  mSite := Sender.DynSite;
  if Assigned(mSite) then begin
    // akce je k dispozici pouze v pripade, ze je v datasetu nejaky zaznam
    // a v pripade, ze neni zahajena editace
    Sender.Enabled := Not mSite.ActiveDataSet.EOF and Not mSite.Edit;
  end;
end;

Function GetDataForLP(var ASite : TSiteform; var aStore_ID, aTransport_ID:string):Boolean;
var
    mLabel, mCbCCTransport, mCbCCStore : TLabel;
    mResult, mCount : integer;
    mForm : TForm;
    mButOk, mButCancel : TButton;
    mStoreList:TStringList;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro balíky:';
    mForm.OnCloseQuery:= @OnFormCloseAction;
    mOS:=ASite.BaseObjectSpace;

    mStoreList:=TStringList.Create;
    mStoreList.add('1000000101');       //opava
    mStoreList.add('1200000101');       //holasovice

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Sklad:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCStore:= TLabel.Create(mForm);
    mCbCCStore.Parent:= mForm;
    mCbCCStore.Left:= 236;
    mCbCCStore.Top:= (mCount*25)+12;
    mCbCCStore.Width:= 255;

    mCBStore:= TRollComboEdit.Create(mForm);
    mCBStore.Parent:= mForm;
    mCBStore.ClassID:= Roll_Stores;
    mCBStore.Complete:= True;
    mCBStore.Prefilling:= pmNone;
    mCBStore.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCBStore.Top:= (mCount*25)+10;
    mCBStore.Left:= 140;
    mCBStore.Width:= 80;
    mCBStore.Parameters.Clear;
    mCBStore.Parameters.Add('_Allowed='+mStoreList.DelimitedText);
    mCBStore.ConnectedControl:= mCbCCStore;
    mCBStore.ConnectedControlField:= 'Name';
    mCBStore.OnExit:=@SetTransport;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Způsob dopravy:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCTransport:= TLabel.Create(mForm);
    mCbCCTransport.Parent:= mForm;
    mCbCCTransport.Left:= 236;
    mCbCCTransport.Top:= (mCount*25)+12;
    mCbCCTransport.Width:= 255;

    mCbTransport:= TRollComboEdit.Create(mForm);
    mCbTransport.Parent:= mForm;
    mCbTransport.ClassID:= Roll_TransportationTypes;
    mCbTransport.Complete:= True;
    mCbTransport.Prefilling:= pmNone;
    mCbTransport.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbTransport.Top:= (mCount*25)+10;
    mCbTransport.Left:= 140;
    mCbTransport.Width:= 80;
    mCbTransport.ConnectedControl:= mCbCCTransport;
    mCbTransport.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         Result:=true;
         aStore_ID:=mCBStore.DataText;
         aTransport_ID:=mCbTransport.DataText;
     end;
    mForm.free;
  end;
end;


procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

Procedure SetTransport(Sender:TRollComboEdit);
var
 mBO:TNxCustomBusinessObject;
begin
   if not(NxIsEmptyOID(mCBStore.DataText)) then begin
     mAllowedList:=TStringList.Create;
     if mCBStore.DataText='1000000101' then mOS.SQLSelect('select id from transportationtypes where X_Opava=''A'' ',mAllowedList);
     if mCBStore.DataText='1200000101' then mOS.SQLSelect('select id from transportationtypes where X_Holasovice=''A'' ',mAllowedList);
     mCbTransport.Parameters.Clear;
     mCbTransport.Parameters.Add('_Allowed='+mAllowedList.DelimitedText);
   end;
end;

begin
end.