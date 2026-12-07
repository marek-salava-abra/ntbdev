procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actUpdateSC';
  mAction.Caption := 'Update SC';
  mAction.Hint := 'Zaktualizuje hmotnosti na kartách';
  mAction.Category := 'tabList';
  mAction.OnExecute := @UpdateSC;
end;

procedure UpdateSC(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOS.SQLExecute('update storeunits set weight=0.06, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 50g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.25, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 250g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.4, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 340g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.4, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 375g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.4, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 396g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.4, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 400g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 446g%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 447g%')+')');
 mOS.SQLExecute('update storeunits set weight=1, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 1kg%')+')');
 mOS.SQLExecute('update storeunits set weight=5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 5kg%')+')');
 mOS.SQLExecute('update storeunits set weight=8, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 8kg%')+')');
 mOS.SQLExecute('update storeunits set weight=17, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 17kg%')+')');
 mOS.SQLExecute('update storeunits set weight=18, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 18kg%')+')');
 mOS.SQLExecute('update storeunits set weight=50, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 50kg%')+')');
 mOS.SQLExecute('update storeunits set weight=170, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 170kg%')+')');
 mOS.SQLExecute('update storeunits set weight=180, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 180kg%')+')');

 mOS.SQLExecute('update storeunits set weight=0.06, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 50ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.1, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 100ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.2, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 177ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.3, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 242ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.3, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 250ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.3, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 300ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 326ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 325ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 355ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 400ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 443ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 452ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 454ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 500ml%')+')');
 mOS.SQLExecute('update storeunits set weight=1, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 946ml%')+')');
 mOS.SQLExecute('update storeunits set weight=0.5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 0,5L%')+')');
 mOS.SQLExecute('update storeunits set weight=1, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 1L%')+')');
 mOS.SQLExecute('update storeunits set weight=2, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 2L%')+')');
 mOS.SQLExecute('update storeunits set weight=3, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 3L%')+')');
 mOS.SQLExecute('update storeunits set weight=4, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 4L%')+')');
 mOS.SQLExecute('update storeunits set weight=5, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 5L%')+')');
 mOS.SQLExecute('update storeunits set weight=10, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 10L%')+')');
 mOS.SQLExecute('update storeunits set weight=20, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 20L%')+')');
 mOS.SQLExecute('update storeunits set weight=25, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 25L%')+')');
 mOS.SQLExecute('update storeunits set weight=60, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 60L%')+')');
 mOS.SQLExecute('update storeunits set weight=205, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 205L%')+')');
 mOS.SQLExecute('update storeunits set weight=208, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 208L%')+')');
 mOS.SQLExecute('update storeunits set weight=1000, weightunit=1 where id in (select su.id from storeunits su left join storecards sc on su.parent_id=sc.id '+
                ' where su.code=sc.mainunitcode and sc.name like '+QuotedStr('% 1000L%')+')');
 NxShowSimpleMessage('hotovo',mSite);
end;

begin
end.