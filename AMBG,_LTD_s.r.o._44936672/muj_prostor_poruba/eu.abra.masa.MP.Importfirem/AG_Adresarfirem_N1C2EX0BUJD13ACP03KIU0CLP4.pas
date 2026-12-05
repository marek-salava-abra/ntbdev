procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Import firem';
    mAction.Hint := 'Nahraje data';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mOpenDlg:TOpenDialog;
 mBO:TNxCustomBusinessObject;
 mList:TStringList;
 i:integer;
 mTempStr:string;
 mName, mOrgIdentNumber, mVatIdentNumber, mStreet, mCity, mPostCode, mPhoneNumber, mPhoneNumber2, mEmail, mDueDate:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 try
    if mOpenDlg.Execute then begin
       mList:=tstringlist.create;
       mList.LoadFromFile(mOpenDlg.FileName);
       for i:=0 to mlist.count-1 do begin
         mTempStr:=mList.strings[i];
         mName:=NxTrapStr(mTempStr,';');
         mOrgIdentNumber:=NxTrapStr(mTempStr,';');
         mVatIdentNumber:=NxTrapStr(mTempStr,';');
         mStreet:=NxTrapStr(mTempStr,';');
         mCity:=NxTrapStr(mTempStr,';');
         mPostCode:=NxTrapStr(mTempStr,';');
         mPhoneNumber:=NxTrapStr(mTempStr,';');
         mPhoneNumber2:=NxTrapStr(mTempStr,';');
         mEmail:=NxTrapStr(mTempStr,';');
         mDueDate:=NxTrapStr(mTempStr,';');
         mBO:=mOS.CreateObject(Class_Firm);
         mBO.new;
         mbo.prefill;
         mbo.SetFieldValueAsString('Name',mName);
         mbo.SetFieldValueAsString('OrgIdentNumber',mOrgIdentNumber);
         mbo.SetFieldValueAsString('VatIdentNumber',mVatIdentNumber);
         mbo.SetFieldValueAsString('ResidenceAddress_ID.street',mStreet);
         mbo.SetFieldValueAsString('ResidenceAddress_ID.City',mCity);
         mbo.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mPostCode);
         mbo.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mPhoneNumber);
         mbo.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber2',mPhoneNumber2);
         mbo.SetFieldValueAsString('ResidenceAddress_ID.email',mEmail);
         mbo.SetFieldValueAsInteger('dueTerm',StrToInt(mDueDate));
         mbo.save;
         mbo.free;
       end;
    end;
 finally

 end;
end;

begin
end.