uses 'abra.eu.ropa.zamena_DOC.lib';

var
xSite: TDynSiteForm;
mDBGrid : TDBGrid;
mTabList: TTabSheet;
mBookmark : TBookmarkList;
mbo,mBO_SL,mBONew_SL:TNxCustomBusinessObject;

mRows_ML,mRows_ML1: TNxCustomBusinessMonikerCollection;



procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction,mMAction1: TMultiAction;
  mUserFilter: Boolean;
  mUser: TNxCustomBusinessObject;
begin
  mUserFilter:=false;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');            // přihlášený uživatel
  try
      mUser.Load(Self.CompanyCache.GetUserID, nil);
            if mUser.GetFieldValueAsString('Name')='Supervisor' then mUserFilter:= true;
  finally
    mUser.Free;
  end;

  mMAction1 := Self.GetNewMultiAction;
  mMAction1.ShowControl := True;
  mMAction1.ShowMenuItem := True;
  mMAction1.Caption := 'Změna datumu';
  mMAction1.Hint := 'Práce s dokladem';
  mMAction1.Category := 'tabList';
  mMAction1.OnExecuteItem := @EDITSLExecuteItem;
  mMAction1.Items.Add('Změna datumu');

end;

procedure EDITSLExecuteItem(Sender: Tcomponent; Index: integer);
var
mMon:TNxCustomBusinessMonikerCollection;
i:integer;
mresult:Boolean;
msource,mtarget:TNxCustomBusinessObject;
mi:integer;
mdate:double;
 begin

    xSite := TComponent(Sender).DynSite;

    mTabList := TTabSheet(NxFindChildControl(xSite.MainPanel, 'tabList'));
    if mTabList = nil then RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    if mBookmark.Count=0 then begin
           mBO:=TDynSiteForm(xSite).CurrentObject;
           mdate:=0;
           mdate:=GetDate(Sender,xSite);
                  if mdate<>0 then xsite.BaseObjectSpace.SQLExecute('update storedocuments set docdate$date='+ NxFloatToIBStr(mdate) + ' where id=' + quotedstr(TDynSiteForm(xSite).CurrentObject.oid))

    end else begin

    end;
end;

begin
end.