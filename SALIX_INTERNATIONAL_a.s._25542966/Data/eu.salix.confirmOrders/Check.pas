procedure  CheckOrders (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Email, EmailAttachment: TNxCustomBusinessObject);
var
 mBool:Boolean;
 mOrder_ID:String;
 mEmailFrom:String;
 mLevel, mConfirm, mRejected:Integer;
 mOrder:TNxCustomBusinessObject;
 mSearchText, mText:String;
begin
  mBool:=False;
  mConfirm:=0;
  mRejected:=0;
  ProcessContinue := True;
     if Email.GetFieldValueAsBoolean('HasTextHtml') then mText:=email.GetFieldValueAsString('Texthtml') else mText:=email.GetFieldValueAsString('TextPlain');
     //NxShowSimpleMessage(mText,nil);
     if (NxSearch(mtext,'GxID:',[srAll],1)>0) and not(mBool) then begin

      mOrder_ID:=Copy(mtext,NxSearch(mText,'GxID:',[srAll],1)+5,10);
      //NxShowSimpleMessage(mOrder_ID,nil);
      if Email.GetFieldValueAsBoolean('HasTextHtml') then mSearchText:=Copy(mText,0,500) else mSearchText:=Copy(mText,0,30);

      mEmailFrom:=AnsiLowerCase(Email.GetFieldValueAsString('Sender'));
      mOrder:=OS.CreateObject(Class_IssuedOrder);
      mOrder.Load(mOrder_ID,nil);
      mConfirm:=NxSearch(mSearchText,'Potvrzeno',[srAll],1)+NxSearch(mSearchText,'potvrzeno',[srAll],1);
      mRejected:=NxSearch(mSearchText,'Zamítnuto',[srAll],1)+NxSearch(mSearchText,'Zamitnuto',[srAll],1)+NxSearch(mSearchText,'zamitnuto',[srAll],1);
      //NxShowSimpleMessage(IntToStr(mLevel),nil);
      if mConfirm>0 then begin
         mOrder:=OS.CreateObject(Class_IssuedOrder);
         mOrder.Load(mOrder_ID,nil);
         mOrder.SetFieldValueAsBoolean('X_Approved',true);
         mOrder.Save;
      end;
      if mRejected>0 then begin
         mOrder:=OS.CreateObject(Class_IssuedOrder);
         mOrder.Load(mOrder_ID,nil);
         mOrder.SetFieldValueAsBoolean('X_Rejected',true);
         mOrder.Save;
      end;
     end;
end;

begin
end.