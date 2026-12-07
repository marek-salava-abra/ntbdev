procedure  CreatePLM(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mSCBO:TNxCustomBusinessObject;
 mProduceQuantity:Extended;
begin
  mList:=TStringList.Create;
  os.SQLSelect('Select ssc.id from storecards sc left join storesubcards ssc on sc.id=ssc.storecard_id where sc.isproduct=''A'' and ssc.store_id=''1200000101'' and ssc.lowlimitquantity>0 ',mList);
  if mList.count>0 then begin
    for i:=0 to mList.count-1 do begin
      mSCBO:=os.CreateObject(Class_StoreSubCard);
      mSCBO.Load(mList.strings[i],nil);
      mProduceQuantity:=mSCBO.GetFieldValueAsFloat('LowLimitQuantity')-(mSCBO.GetFieldValueAsFloat('Quantity')-mSCBO.GetFieldValueAsFloat('bookedQuantity'));
      if mProduceQuantity>0 then begin
        //dodělat dle dodavatele kesselgruber
        GeneratePLM(OS,mSCBO.GetFieldValueAsString('StoreCard_ID'),mProduceQuantity,2,'');
      end;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

function GeneratePLM(var AOS:TNxCustomObjectSpace; var aStoreCard_ID:string; var aQuantity:Extended; var aPriority:Integer; var aDescription:string):string;
var
 mKLBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mRowBO:TNxCustomBusinessObject;
begin
  mKLBO:=aos.CreateObject(Class_SPMAssemblyList);
  mKLBO.New;
  mKLBO.Prefill;
  mKLBO.SetFieldValueAsString('Description',aDescription);
  mKLBO.SetFieldValueAsInteger('X_Priority',aPriority);
  mRows:=mKLBO.GetLoadedCollectionMonikerForFieldCode(mKLBO.GetFieldCode('Rows'));
  mRowBO:=mRows.AddNewObject;
  mRowBO.Prefill;
  mRowBO.SetFieldValueAsString('StoreCard_ID',aStoreCard_ID);
  mRowBO.SetFieldValueAsFloat('Quantity',aQuantity);
  mRowBO.SetFieldValueAsFloat('QuantityProduced',0);
  mKLBO.save;
  Result:=mKLBO.OID;
  //NxShowSimpleMessage(mKLBO.DisplayName,nil);
  mKLBO.free;
end;



begin
end.