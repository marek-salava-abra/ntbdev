procedure _BeforeSave_PreHook(Self: TNxCustomBusinessObject);
begin
  // Insert watch dog point check before BO save.

  CFxWDRHelper.CheckWatchDog('14VMQQUKOMUOJ5515MUCBZAGJ0', Self)
end;

begin
end.
