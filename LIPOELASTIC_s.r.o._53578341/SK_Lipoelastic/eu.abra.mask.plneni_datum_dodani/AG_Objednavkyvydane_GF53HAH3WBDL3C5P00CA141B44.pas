procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
    mMon: TNxCustomBusinessMonikerCollection;
    i:integer;
    xdotaz:boolean;
    mI_Result:integer;
begin


          // ted projdeme radky - nejlepe v poradi radek prijemky
          mMon := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
          try
                  for i := 0 to mMon.Count-1 do begin
                        if self.GetFieldValueAsDateTime('X_datum_dodani')>1000 then begin
                             xdotaz:=false;
                                if mMon.BusinessObject[i].GetFieldValueAsDateTime('DeliveryDate$Date')<>self.GetFieldValueAsDateTime('X_datum_dodani') then begin
                                     if not xdotaz then begin
                                          //NxShowSimpleMessage('Nesouhlasí termín dodání na hlavičce s řádky. Řádky budou aktualizovány',nil);
                                          xdotaz:=true;
                                     end;
                                      if xdotaz then mMon.BusinessObject[i].setFieldValueAsDateTime('DeliveryDate$Date',self.GetFieldValueAsDateTime('X_datum_dodani'));
                                end;
                         end;
                         if NxIsEmptyOID(mMon.BusinessObject[i].GetFieldValueAsstring('X_provideRow_ID')) then begin
                              mMon.BusinessObject[i].setFieldValueAsstring('X_provideRow_ID',mMon.BusinessObject[i].oid);
                         end;


                  end;

          finally
          end;
end;



procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mCode: integer;
   mMon: TNxCustomBusinessMonikerCollection;
    i:integer;
    xdotaz:boolean;
    mI_Result:integer;
begin
  // Zjistime kod polozky Nazev
  mCode := Self.GetFieldCode('X_datum_dodani');
  // Pokud se meni polozka Nazev
  if AFieldCode = mCode then begin
    // A pokud v polozce Poznamka totez co bylo puvodne v polozce Nazev
    // zmenime polozku Poznamka
    if AOriginalValue.AsDateTime <> AValue.AsDateTime then
           if AValue.AsDateTime>1000 then begin
                  mMon := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
                      try
                              for i := 0 to mMon.Count-1 do begin
                                    if mMon.BusinessObject[i].GetFieldValueAsDateTime('DeliveryDate$Date')<>self.GetFieldValueAsDateTime('X_datum_dodani') then begin
                                         if not xdotaz then begin
                                              NxShowSimpleMessage('Nesouhlasí termín dodání na hlavičce s řádky. Řádky budou aktualizovány',nil);
                                              xdotaz:=true;
                                         end;
                                          if xdotaz then mMon.BusinessObject[i].setFieldValueAsDateTime('DeliveryDate$Date',self.GetFieldValueAsDateTime('X_datum_dodani'));
                                    end;
                              end;

                      finally
                      end;
               self.save;
           end;
  end;
end;

begin
end.