procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mGrdRows: TMultiGrid;
  i:Integer;
  mText:string;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := '#&#';
  mBut.Category := 'tabList';
  mBut.OnExecute := @ImportSignys;

end;

Procedure ImportSignys(sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 i,j:integer;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mStoreCard_ID:string;
 mUnits, mEans, mStorePrices:TNxCustomBusinessMonikerCollection;
 mCena:Extended;
 mCountry_ID:string;
 mIORowsFound, mIOFound, mIONotFound:TStringList;
 mOrderRow_ID, mOrder_ID, mIO_ID:string;
 mIOProvideRow_ID:string;
 mImportManager: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mRows:TNxCustomBusinessMonikerCollection;
 mRowBO, mIOBO:TNxCustomBusinessObject;
 mDelete:Boolean;
 mPrice, mMessage:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mIOFound:=TStringList.create;
 mIORowsFound:=TStringList.create;
 mIONotfound:=TStringList.create;
 mMessage:='';
 if mOpenDlg.Execute then begin
       mXMLHead:=TNxScriptingXMLWrapper.create;
       mXMLHead.loadFromFile(mOpenDlg.FileName);
       if mXMLHead.getElementsCountInArray('data')>0 then begin
        for i:=0 to mXMLHead.getElementsCountInArray('data')-1 do begin
          mBO:=mOS.CreateObject(Class_StoreCard);
          mbo.Load(mXMLHead.getElementAsString('data['+IntToStr(i)+'].OID_ABRA'),nil);
          mbo.SetFieldValueAsString('Note',mXMLHead.getElementAsString('data['+IntToStr(i)+'].note'));
          mbo.save;
          mbo.free;
        end;
       end;
  end;
end;

begin
end.