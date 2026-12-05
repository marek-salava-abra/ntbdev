// kdyz eshop, tak nastavuje obchodni pripad na ESHOP objednávky ID = 2200 000 101
procedure New_Hook(mDocumentRow: TNxCustomBusinessObject);
  var
    mUserId: String;
  begin
    try
      mUserId:= NxGetActualUserID(mDocumentRow.ObjectSpace);
      if(mUserId = '1X00000101') then
        begin
          mDocumentRow.SetFieldValueAsString('BusTransaction_ID', '2200000101');
        end;
    except
    end;
  end;

begin
end.