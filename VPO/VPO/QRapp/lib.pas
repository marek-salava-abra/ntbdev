
{POST_BusOrder}

procedure POST_BusOrder(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mHeaders: TStringList;
  i: Integer;
  mInputJSON, mOutputJSON, mRowJSON:TJSONSuperObject;
  mBusOrderCode, mPosition, mOrder_ID:string;
  mOS:TNxCustomObjectSpace;
  mBO, mRowBO:TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
begin
  mOS:=AContext.GetObjectSpace;
  mInputJSON:=TJSONSuperObject.Create;
  mOutputJSON:=TJSONSuperObject.Create;
  mInputJSON:=TJSONSuperObject.ParseString(ARequest.Body,True);
  mInputJSON.SaveToFile('c:\json_qr\'+FormatDateTime('yyyymmddhhnnss',Now)+'.json');
  mBusOrderCode:=mInputJSON.S['BusOrderCode'];
  mPosition:=mInputJSON.S['Position'];
  mOrder_ID:=mOS.SQLSelectFirstAsString('SELECT distinct(ro.id) FROM ReceivedOrders2 A JOIN ReceivedOrders RO ON RO.ID = A.Parent_ID '+
                                        'join busorders bo on bo.id = a.busorder_id WHERE (RO.DOCQUEUE_ID IN (''B200000101'')) AND (BO.Code='
                                        +QuotedStr(mBusOrderCode)+')','');
  if not(NxIsEmptyOID(mOrder_ID)) then begin
     mBO:=mOS.CreateObject(Class_ReceivedOrder);
     mBO.Load(mOrder_ID,nil);
     mOutputJSON.S['Status']:='Ok';
     mOutputJSON.S['Message']:='';
     mOutputJSON.S['Order']:=mBO.DisplayName;
     mOutputJSON.S['CompanyName']:=mBO.GetFieldValueAsString('Firm_ID.Name');
     mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
     mOutputJSON.O['Rows']:=mOutputJSON.CreateJSONArray;
     for i:=0 to mrows.count-1 do begin
       mRowBO:=mRows.BusinessObject[i];
       if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
          mRowJSON:=TJSONSuperObject.Create;
          mRowJSON.S['Note']:=mRowBO.GetFieldValueAsString('U_poznamka');
          mrowJSON.S['Position']:=mRowBO.GetFieldValueAsString('U_Position');
          mRowJSON.S['Name']:=mRowBO.GetFieldValueAsString('StoreCard_ID.Name');
          mRowJSON.D['Quantity']:=mRowBO.GetFieldValueAsFloat('Quantity');
          mOutputJSON.A['Rows'].Add(mRowJSON);
       end;
     end;
     mbo.free;
  end else begin
     mOutputJSON.S['Status']:='error';
     mOutputJSON.S['Message']:='Nedohledána objednávka dle zakázky '+mInputJSON.S['BusOrderCode'];
     mOutputJSON.S['Order']:='';
     mOutputJSON.S['CompanyName']:='';
  end;
  try
    AResponse.Body:=mOutputJSON.AsString;
    AResponse.SetHeader('Content-Type','application/json');
    AResponse.Status := 200;
  finally
    mOutputJSON.Free;
  end;
end;

begin
end.