



{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
mi:INTEGER;
mr:tstringlist;
begin


                                                      // *****  bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.TAmountWithoutVAT) from issuedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('AmountWithoutVAT',NxIBStrToFloat(mr.Strings[0])) ;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.TAmount) from issuedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('Amount',NxIBStrToFloat(mr.Strings[0])) ;
                                                                    finally
                                                                       mr.free;
                                                                    end;








              mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.localTAmountWithoutVAT) from issuedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                            self.setFieldValueAsFloat('localAmountWithoutVAT',NxIBStrToFloat(mr.Strings[0])) ;

                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** lokálně s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             self.ObjectSpace.SQLSelect('select sum(b.localTAmount) from issuedorders2 B where b.parent_id=' + QuotedStr(self.oid),mr);
                                                                             self.setFieldValueAsFloat('localAmount',NxIBStrToFloat(mr.Strings[0])) ;

                                                                    finally
                                                                       mr.free;
                                                                    end;





//if (SELF.getFieldValueAsBoolean('WithPrices')) then begin
//    SELF.SetFieldValueAsBoolean('WithPrices',FALSE);
//    SELF.SetFieldValueAsfloat('localAmountWithoutVAT',0);
//    SELF.SetFieldValueAsfloat('localAmount',0);
//    SELF.SetFieldValueAsfloat('AmountWithoutVAT',0);
//    SELF.SetFieldValueAsfloat('Amount',0);





  //
 //   NxShowSimpleMessage('Korekce',nil);
end;


{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin

end;

begin
end.