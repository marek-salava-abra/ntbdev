Function CreateTPanel2(MyParent: TForm; MyName:String;MyCaption: String; MyAlign: TAlign; MyWidth: Integer; MyHeight:Integer): TPanel;
var
   mPanel: TPanel;
begin
   mPanel:= TPanel.Create(MyParent);

   With mPanel do
   begin
      Parent:= MyParent;
      Name:= MyName;
      Caption:= MyCaption;
      Align:= MyAlign;
      Width:= MyWidth;
      Height:= MyHeight;
   end;

   Result:= mPanel;
end;

function CreateSpeedButton(afrmVYP: TForm; aName: String; MyParent: TPanel; A: String; mLeft: Integer; mTop: Integer; aWidth: Integer; aHeight:Integer):TSpeedButton;
var
   mFontHeight: Integer;
   mSpeedButton: TSpeedButton;
begin
   mFontHeight:= 13;
   mSpeedButton:= TSpeedButton.Create(MyParent);
   With mSpeedButton do
   begin
      Parent:= MyParent;
      Width:= aWidth;
      Height:= aHeight;
      Left:= mLeft;
      Top:= mTop;
      Caption:= A;
    //  Font.Style:= [fsBold];
      Font.Height:= mFontHeight;

      Name:= aName;
   end;
   Result:= mSpeedButton;
end;

procedure btnStornoOnClick(Sender:TSpeedButton);
begin
   Sender.GetParentForm.Close;
end;

procedure btnOKOnClick(Sender:TSpeedButton);
var
   mDataSet: TDataSet;
   mStoreSubCard: TNxCustomBusinessObject;
begin
   mDataSet:= TMultiGrid(Sender.GetParentForm.FindChildControl('grdStoreSubCards')).DataSource.DataSet;

   mStoreSubCard:= Sender.Site.BaseObjectSpace.CreateObject(Class_StoreSubCard);
   try
      mDataSet.First;
      While Not(mDataSet.Eof) do
      begin
         if mDataSet.FieldByName('Apply').AsInteger = 1 then
         begin
            mStoreSubCard.Load(mDataSet.FieldByName('ID').AsString,nil);

            mStoreSubCard.SetFieldValueAsFloat('LowLimitQuantity',mDataSet.FieldByName('SL').AsFloat);
            mStoreSubCard.SetFieldValueAsFloat('HighLimitQuantity',mDataSet.FieldByName('HL').AsFloat);

            if mStoreSubCard.NeedSave then mStoreSubCard.Save;
         end;
         mDataSet.Next;
      end;
   finally
      mStoreSubCard.Free;
   end;

   Sender.GetParentForm.Close;
end;

begin
end.