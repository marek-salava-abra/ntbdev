



{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
mi:INTEGER;
mr:tstringlist;
begin

                                                      self.setFieldValueAsFloat('roundingamount',0);
                                                      self.setFieldValueAsFloat('localroundingamount',0);
                                                      // *****  bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.TAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('AmountWithoutVAT',NxIBStrToFloat(mr.Strings[0])) ;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.TAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('Amount',NxIBStrToFloat(mr.Strings[0])) ;
                                                                    finally
                                                                       mr.free;
                                                                    end;








              mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.localTAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                            self.setFieldValueAsFloat('localAmountWithoutVAT',NxIBStrToFloat(mr.Strings[0])) ;

                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** lokálně s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.localTAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('localAmount',NxIBStrToFloat(mr.Strings[0])) ;

                                                                    finally
                                                                       mr.free;
                                                                    end;

end;



{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);

   var
mi:INTEGER;
mr:tstringlist;
begin


                                                      // *****  bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.TAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('AmountWithoutVAT',NxIBStrToFloat(mr.Strings[0])) ;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.TAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('Amount',NxIBStrToFloat(mr.Strings[0])) ;
                                                                    finally
                                                                       mr.free;
                                                                    end;








              mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.localTAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                            self.setFieldValueAsFloat('localAmountWithoutVAT',NxIBStrToFloat(mr.Strings[0])) ;

                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** lokálně s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.localTAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('localAmount',NxIBStrToFloat(mr.Strings[0])) ;

                                                                    finally
                                                                       mr.free;
                                                                    end;

end;

begin
end.