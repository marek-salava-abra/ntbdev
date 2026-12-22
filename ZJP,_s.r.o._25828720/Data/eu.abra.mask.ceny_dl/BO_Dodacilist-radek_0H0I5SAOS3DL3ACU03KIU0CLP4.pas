{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mr1:TStringList;
castka:double;
begin

  // try;
   //     mr1:=tstringlist.Create;
       //self.ObjectSpace.SQLSelect('SELECT sc2.amount*sc2.unitrate FROM StorePrices A JOIN StoreCards F ON F.ID=A.StoreCard_ID JOIN PriceLists B ON B.ID=A.PriceList_ID join StorePrices2 SC2 on sc2.parent_id=a.id WHERE (A.StoreCard_ID = ''4430000101'' ) AND (A.PriceList_ID = ''1000000101'' ) AND (sc2.Price_ID = ''1000000101'' )',mr1 ) ;
  //      castka:=StrToFloat(mr1.Strings[0]);
        //self.SetFieldValueAsFloat('U_Cena_celkem',self.GetFieldValueAsFloat('Quantity') * castka);

 //  finally
 //  end;

 //  mr1.free;


end;

begin
end.