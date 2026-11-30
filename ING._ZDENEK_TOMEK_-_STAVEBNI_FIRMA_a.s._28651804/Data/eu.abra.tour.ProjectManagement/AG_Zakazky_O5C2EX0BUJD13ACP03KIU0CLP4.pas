uses 'eu.abra.tour.ProjectManagement.Lib',  'eu.abra.tour.ProjectManagement.FolderManagement', 'eu.abra.tour.ProjectManagement.FormOfferPrices' ;
const cOfferType = '1100000101';
procedure FormCreate_Hook(Self: TSiteForm);
//třída TSiteForm - pro všechny agendy

var
  mAction1,  mAction2,mAction3: TBasicAction;
  mMulti :TMultiAction;
  //třída TBasicAction vygeneruje tlačítko a položku menu
var
  mSepAction:TSeparatorAction;

begin

 { // Vytvořime novou akci v agendě
  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Připojit soubor';
  mAction1.Hint := 'Připojení externího souboru k podprojektu';
  mAction1.Category := 'tabList,tabDetail';
  mAction1.OnExecute := @XNewAttachmentExec;


  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Otevřít soubor';
  mAction2.Hint := 'Otevření externího souboru připojeného k podprojektu';
  mAction2.Category := 'tabList,tabDetail';
  mAction2.OnExecute := @XShowAttachmentExec;
  }
  mMulti := Self.GetNewMultiAction;
  mMulti.ShowControl := true;
  mMulti.ShowMenuItem := True;
  mMulti.Tag := 1100;
  mMulti.Category := 'tabList';
  mMulti.Caption := 'Import z Kros.XLS';
  mMulti.Items.Add('Aktualizace záznamu');
  mMulti.Items.Add('Nový dodatek s investorem');
  mMulti.Items.Add('Nový změnový list s investorem');
  mMulti.Hint := 'Import rozpočtu KROSS z XLS do nové či vybrané nabídky a smlouvy';
  mMulti.OnExecuteItem := @RunImport ;

  mMulti := Self.GetNewMultiAction;
  mMulti.ShowControl := true;
  mMulti.ShowMenuItem := True;
  mMulti.Tag := 1000;
  mMulti.Category := 'tabList';
  mMulti.Caption := 'Import z XLS';
  mMulti.Items.Add('Aktualizace záznamu');
  mMulti.Items.Add('Nový dodatek s investorem');
  mMulti.Items.Add('Nový změnový list s investorem');
  mMulti.Hint := 'Import rozpočtu z obecného XLS do nové či vybrané nabídky a smlouvy';
  mMulti.OnExecuteItem := @RunImport ;



  // Vytorime novou jednoduchou akci
  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Plánování cen';
  mAction1.Hint := 'Plánovaní nákladových cen';
  mAction1.Category := 'tabList, tabDetail';
  mAction1.OnExecute := @UpdateOfferPrices;

  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';

  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Připojit INV.SML';
  mAction1.Hint := 'Připojení externího souboru k zakázce';
  mAction1.Category := 'tabList,tabDetail';
  mAction1.OnExecute := @AddDocumentREFP;
  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';
end;


procedure AddDocumentREFP(Sender :TComponent);
begin
  If (  Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type')  < 4 ) then
    AddDocument(Sender.site, Sender.BusRollSite.CurrentObject,'1230000101',3,679);
end;


procedure UpdateOfferPrices(Sender : TButton);
var
  mForm : TForm;

begin
  try
    mForm := CreateFormUpdate (Sender.BusRollSite);
    mForm.ShowModal(Sender.BusRollSite)
  finally
    if assigned(mform) then
      mForm.Free;
  end;

end;





procedure RunImport(sender:TComponent;Index:integer);
var mBusOrderID, mOfferID, mFileName : string;
    mBOBusOrder, mBOOffer: TNxCustomBusinessObject;
    mList : TStringList;
    OLEExcel :variant;
begin
  mOfferID := '';
  mBusOrderID := '';
  if not CreateAndCheckBusOrder(sender, index, mOfferID,mBusOrderID) then exit;
  try
    if index = 0 then  mBOBusOrder := sender.BusRollSite.CurrentObject
    else
    begin
      mBOBusOrder := sender.Site.BaseObjectSpace.CreateObject(Class_BusOrder);
      mBOBusOrder.Load(mBusOrderID,nil);
    end;
    if NxIsEmptyOID(mBOBusOrder.GetFieldValueAsString('X_VATRate_ID')) then
    begin
      NxShowMessage('Import Kros','Nelze aktualizovat rozpočet zakázky, která nemá určenu sazbu DPH',mdError,false, Sender.Site) ;
      exit;
    end;

    mBOOffer :=  sender.Site.BaseObjectSpace.CreateObject(Class_IssuedOffer);
    mList := tStringList.Create();
    if not NxIsEmptyOID(mOfferID) then
    begin
      // pri aktualizaci kontrola, zda existuje vazba do objednavky
      if index = 0 then
      begin
        sender.Site.BaseobjectSpace.SQLSelect('select id from crmactivities where x_issuedoffer_id = '+QuotedStr(mOfferID), mList );
        if mList.Count > 0 then
        begin
         NxShowMessage('Import Kros','Nelze importovat nový rozpočet,  pokud má stávající nabídka vazby na objednávky vydané.',mdError,false, Sender.Site);
         exit;
        end;

      end;
      mBOOffer.Load(mOfferID,nil)
    end
    else
    begin
      mBOOffer.New;
      mBOOffer.Prefill;
      mBOOffer.SetFieldValueAsString('IssuedOfferType_ID', cOfferType);
      mBOOffer.SetFieldValueAsString('Firm_ID', mBOBusOrder.GetFieldValueAsString('Firm_ID') );
      mBOOffer.SetFieldValueAsString('ExternalNumber',mBOBusOrder.GetFieldValueAsString('Code'));
      mBOOffer.SetFieldValueAsString('Description', mBOBusOrder.DisplayName);
      mBOOffer.SetFieldValueAsString('ActualSolverRole_ID', mBoBusOrder.GetFieldValueAsString('MasterSolverRole_ID'));
      mBOOffer.SetFieldValueAsString('ResponsibleRole_ID', mBoBusOrder.GetFieldValueAsString('MasterSolverRole_ID'));
      mBOOffer.SetFieldValueAsDateTime('DeadlineToSend$DATE', date());
      mBOOffer.SetFieldValueAsBoolean('IsReverseChargeDeclared', mBoBusOrder.GetFieldValueAsBoolean('Parent_ID.X_TransferedVAT'));
    end;

    if  PromptForFileName(mFileName,'*.xls','*.xls','Výběr souboru pro import rozpočtu','', false, Sender.Site ) then
    try
      OLEExcel := CreateOLEObject('Excel.Application') ;
      OLEExcel.DisplayAlerts := false;
      OLEExcel.Workbooks.Open(mFileName);
      OLEExcel.Visible:= false;
      if Sender.Tag = 1100 then
        ImportRozpocetKros(sender, mBOOffer,mBOBusOrder,OLEExcel)
      else
        ImportRozpocet(sender, mBOOffer,mBOBusOrder,OLEExcel);
    finally
      OLEEXCEL.Workbooks.Close();
      OLEEXCEL.QUIT;
    end;
    if (osNew  in  mBOOffer.State) then
      TDynSiteForm.ShowDynFormWithNewDocument(Site_IssuedOffers, NxCreateContext_1(mBOOffer),mBOOffer, Sender.Site)
    else
      mBOOffer.Save;

    if not (osNew  in  mBOOffer.State) then
    begin
      mBOBusOrder.SetFieldValueAsString('IssuedOffer_ID', mBOOffer.OID);
      mBOBusOrder.SetFieldValueAsFloat('PlannedRevenuesOther', 0);
      mBOBusOrder.SetFieldValueAsFloat('X_PlanRevenues',0);
      mBOBusOrder.SetFieldValueAsFloat('FixedAmount',0);
      mBOBusOrder.SetFieldValueAsFloat('PlannedRevenuesTotal', mBOOffer.GetFieldValueAsFloat('LocalAmountWithoutVAT'));
      mBOBusOrder.Save;
    end;
    showmessage('Import dokončen');
  finally
    if index > 0 then mBOBusOrder.Free;
    mBOOffer.FRee;
    mList.free;
    Sender.BusRollSite.RefreshData;
  end;


end;


function CreateAndCheckBusOrder(sender:TComponent;Index:integer;var aOfferID, aBusOrderID : string) :boolean;
var mBO : TNxCustomBusinessObject;
     mList : TStringList;
begin
  result := false;
  if ((Index = 0) and
       (Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <> 1 ) and
       (Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <> 2 ) and
       (Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <> 3 )

       )
  then
    NxShowMessage('Import Kros','Nelze aktualizovat rozpočet zakázky, která není investorského typu smlouva/dodatek/změnový list',mdError,false, Sender.Site)
  else
    // dohledame stavajici nabidku
    if ((Index = 0) and
         ((Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <> 1 ) or
          (Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <> 2 ) or
          (Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <> 3 )
          )
         )
    then
    begin
      aOfferID := Sender.BusRollSite.CurrentObject.GetFieldValueAsString('IssuedOffer_ID');
      aBusOrderID := Sender.BusRollSite.CurrentObject.OID;
      result := true;
   end
   else
     if ((Index > 0) and ((Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') <>0 ) or
       NxIsEmptyOID( Sender.BusRollSite.CurrentObject.GetFieldValueAsString('Parent_ID') ) ) )
     then
       NxShowMessage('Import Kros','Nelze importovat nový rozpočet,  pokud se nejedná o "Investorskou zakázku"',mdError,false, Sender.Site)
     else
       if ((Index > 0) and (Sender.BusRollSite.CurrentObject.GetFieldValueAsInteger('X_Type') =0 ) and
         not NxIsEmptyOID( Sender.BusRollSite.CurrentObject.GetFieldValueAsString('Parent_ID') )   )
       then
       begin
       // zalozime zakazku
         try
           mBO := Sender.Site.BaseObjectSpace.CreateObject(Class_BusOrder);
           mList := TStringList.Create();
           mBO := Sender.BusRollSite.CurrentObject.Clone;
           mBO.SetFieldValueAsString('Parent_ID',Sender.BusRollSite.CurrentObject.OID );
           mBO.SetFieldValueAsInteger('X_Type', 1+ Index) ;
           Sender.Site.BaseObjectSpace.SQLSelect('select max(code) from busorders where parent_id = ' + QuotedStr(Sender.BusRollSite.CurrentObject.OID ), mList);

           mBO.SetFieldValueAsString('Code', mBO.GetfieldValueAsString('Parent_ID.Code') + '-'+ inttostr( strtoint(copy(mList[0], NxAt('-',mList[0])+1,5)) +1));
           mBO.SetFieldValueAsString('Name', mBO.GetFieldValueAsString('Parent_ID.Name') + '/'+ NxIIFStr(Index = 1,'dodatek smlouvy','změnový list'));
           mBO.SetFieldValueAsDateTime('Date$DATE', date());
           mBO.SetFieldValueAsString('MasterSolverRole_ID', mBO.GetFieldValueAsString('Parent_ID.MasterSolverRole_ID'));
           mBO.SetFieldValueAsString('X_VATRate_ID', mBO.GetFieldValueAsString('Parent_ID.X_VATRate_ID'));
           mBO.SetFieldValueAsBoolean('X_TransferedVat', mBO.GetFieldValueAsBoolean('Parent_ID.X_TransferedVat'));
           mBO.SetFieldValueAsInteger('ProcessState',1);
           mBO.Save;
           aBusOrderID := mBO.OID;
           result := true;
         finally
           mList.Free;
           mBO.Free;
         end;
       end;
end;


begin
end.