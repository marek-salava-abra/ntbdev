uses
  'abra.cz.servis.fika.FolderSupport.Common';

// Agenda NV interni
procedure Example1(Self: TSiteForm);
var
  MyAction: TAction;
begin
  MyAction:= self.GetNewAction;
  MyAction.ShowControl:= True;
  MyAction.ShowMenuItem:= True;
  MyAction.Caption:= 'Vytvoř folder';
  MyAction.Category:= 'tabList';
  MyAction.OnExecute:= @CallCreateFolder;
end;

procedure CallCreateFolder(Sender: TObject; AIndex :Integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  CreateFolder('nabidky_vydane\'+mBo.GetFieldValueAsString('DocQueue_ID.Code')+'\'+mBo.GetFieldValueAsString('Period_ID.Code')+'\', mBo.GetFieldValueAsString('DisplayName'), mBo.GetFieldValueAsString('ID'));
end;


// Agenda NV externi
procedure Example2(Self: TSiteForm);
var
  MyAction: TAction;
begin
  MyAction:= self.GetNewAction;
  MyAction.ShowControl:= True;
  MyAction.ShowMenuItem:= True;
  MyAction.Caption:= 'Vytvoř folder';
  MyAction.Category:= 'tabList';
  MyAction.OnExecute:= @CallCreateFolder;
end;

procedure CallCreateFolderByExe(Sender: TObject; AIndex :Integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  CreateFolderExe('nabidky_vydane\',mBo.GetFieldValueAsString('DocQueue_ID.Code')+'\', mBo.GetFieldValueAsString('Period_ID.Code')+'\', mBo.GetFieldValueAsString('DisplayName'), mBo.GetFieldValueAsString('ID'))
end;

begin
end.