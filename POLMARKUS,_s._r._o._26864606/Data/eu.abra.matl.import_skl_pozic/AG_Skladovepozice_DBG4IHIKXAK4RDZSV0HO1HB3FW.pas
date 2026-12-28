const
  mStore_ID = '1410000101';
  mWidth = 2;
  mHeight = 2;
  mDepth = 1;
  mMaxWeight = 1500;
  mAccessibility = '1';

procedure InitSite_Hook(Self: TSiteForm);
Var
  mBUTTON: TBasicAction;
begin
  mBUTTON:=self.GetNewAction;
  mBUTTON.Name:='fileopener_SK';
  mBUTTON.caption:='Import skladových pozic';
  mBUTTON.category:='Tablist';
  mBUTTON.OnExecute:=@openfile_2;
end;
procedure openfile_2 (Sender: TComponent);
Var
  msite: TSiteForm;
  mf_dialog:TOpenDialog;
  mFile:String;
  mOS: TNxCustomObjectSpace;
  mPosition: TNxCustomBusinessObject;
  i: Integer;
  mcode:string;
  mList:TStringList;

begin
  msite:=Sender.Site;
  mOS:=msite.BaseObjectSpace;
  mf_dialog := TOpenDialog.Create(Sender);
      mf_dialog.Title:='Import skladových pozic z XLS';
      mf_dialog.Filter:='Soubory s daty (*.csv)|*.csv';
        if mf_dialog.Execute then begin
          mList:=TStringList.create;
          mlist.LoadFromFile(mf_dialog.FileName);

          for i:=0 to mlist.Count -1 do begin
            mcode:=NxTrapStrTrim(mList.Strings[i],',');
            mPosition:=mOS.CreateObject(Class_LogStorePosition);
            mPosition.New;
            mPosition.SetFieldValueAsString('CODE', mcode);
            mPosition.SetFieldValueAsString('Name', 'Pozice '+mcode);
            mPosition.SetFieldValueAsString('Store_ID', mStore_ID);
            mPosition.SetFieldValueAsString('Accessibility', mAccessibility);
            mPosition.SetFieldValueAsInteger('Width', mWidth);
            mPosition.SetFieldValueAsInteger('Height', mHeight);
            mPosition.SetFieldValueAsInteger('Depth', mDepth);
            mPosition.SetFieldValueAsInteger('MaxWeight', mMaxWeight);

            mPosition.Save;
            mPosition.Free;

          end;
          mList.Free;
          NxShowSimpleMessage('Skladové pozice naimportovány', msite);
        end;
end;

begin
end.
