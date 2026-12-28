procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Oprava skladu';
    mAction.Hint := 'Opraví Karty';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ChangeStore;

  //end;
end;

Procedure ChangeStore(sender:Tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO, mVATBO:TNxCustomBusinessObject;
 mVatCol:TNxCustomBusinessMonikerCollection;
 i:Integer;
begin
  mSite:=TComponent(sender).BusRollSite;
  mOS:= TBusRollSiteForm(mSite).BaseObjectSpace;
  mList:=TStringList.create;
  mos.SQLSelect('Select id from storecards where hidden=''N'' ',mList);
  ProgressInit(mSite, 'Import csv...', mList.count);
  for i:=0 to mList.count-1 do begin
         try
          mBO:=mOS.CreateObject(Class_StoreCard);
          mBO.load(mlist.strings[i],nil);
          mVatCol:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('VatRates'));
          mVATBO:=mVatCol.AddNewObject;
          mVATBO.SetFieldValueAsString('Country_ID','00000PL000');
          mVATBO.SetFieldValueAsString('VatRate_ID','02300XPL00');
          mVATBO:=mVatCol.AddNewObject;
          mVATBO.SetFieldValueAsString('Country_ID','00000SK000');
          mVATBO.SetFieldValueAsString('VatRate_ID','02000XSK00');
          mbo.save;
          mbo.free;
          Except

          end;
          ProgressSetPos(i+1);
         end;
      ProgressDispose();
end;

var
  gProgressForm : TForm;


procedure ProgressInit(ASite : TSiteForm; ACaption : string; AMaxValue : Integer);
begin
  gProgressForm:= TForm.Create(ASite.GetSiteAppForm);
  gProgressForm.BorderStyle:= bsToolWindow;
  gProgressForm.Position:= poScreenCenter;
  gProgressForm.ClientWidth:= 220;
  gProgressForm.ClientHeight:= 25;
  gProgressForm.Caption := ACaption;

  with TProgressBar.Create(gProgressForm) do
  begin
    Parent:= gProgressForm;
    Left:= 2;
    Top:= gProgressForm.ClientHeight - Height - 2;
    Width:= gProgressForm.ClientWidth - 4;
    Name:= 'prgBar';
    Max := AMaxValue
  end;

  gProgressForm.Show();
  Application.ProcessMessages();
end;

procedure ProgressDispose;
begin
  gProgressForm.Close();
end;

procedure ProgressSetMax(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Max:= aValue;
end;

procedure ProgressSetPos(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Position:= aValue + 1;
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Repaint;

  gProgressForm.Refresh();
  gProgressForm.BringToFront();

  Application.ProcessMessages();
end;

function FrmTeplomer(aParentForm: TForm): TForm;
var Frm: TForm;
begin
  Frm:= TForm.Create(aParentForm);
  Frm.BorderStyle:= bsDialog;
  Frm.Position:= poScreenCenter;
  Frm.ClientWidth:= 150;
  Frm.ClientHeight:= 30;
  with TProgressBar.Create(Frm) do
  begin
    Parent:= Frm;
    Left:= 2;
    Top:= Frm.ClientHeight - Height - 2;
    Width:= Frm.ClientWidth - 4;
    Name:= 'prgBar'
  end;
  Result:= Frm;
end;







begin
end.