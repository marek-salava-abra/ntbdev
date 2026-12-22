procedure _BeforeSave_PreHook(Self: TNxCustomBusinessObject);
begin
  // Insert watch dog point check before BO save.

  CFxWDRHelper.CheckWatchDog('ZHZ5AUC4SIA4153SPJBVNP0AO0', Self)
end;

begin
end.
