uses '.fce';
{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
  mBasicAction: TBasicAction;
begin
  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'TransferToTech';
  mAction.Caption:= '## Přeskladnit mat. ##';
  mAction.Items.Add('## Přeskladnit mat. ##');
  //mAction.Items.Add('## Naskladnit na sklad ##');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @CreateTransferToTech;

  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'CreateMaterialOutput';
  mAction.Caption:= '## Vydat mat. k ML ##';
  mAction.Items.Add('## Vydat mat. k ML ##');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @exeCreateMaterialOutput;
  {
  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'NotInvoiced';
  mAction.Caption:= '## Opravit na nefakturováno ##';
  mAction.Items.Add('## Opravit na nefakturováno ##');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @exeCorrectInvoicedState;
  }
end;
procedure _AfterNewRec_Hook(Self: TDynSiteForm);
begin
  //NxShowSimpleMessage( TDynSiteForm(self).CurrentObject.GetFieldValueAsString('ServiceDocument_ID'),Self);
   TDynSiteForm(self).CurrentObject.SetFieldValueAsDateTime('StartDate$DATE', TDynSiteForm(self).CurrentObject.GetFieldValueAsDateTime('ServiceDocument_ID.PromisedDeadLine$DATE'));
   TDynSiteForm(self).CurrentObject.SetFieldValueAsDateTime('EndDate$DATE', TDynSiteForm(self).CurrentObject.GetFieldValueAsDateTime('ServiceDocument_ID.PromisedDeadLine$DATE'));
   TDynSiteForm(self).ActiveDataSet.RefreshCurrentItem;
end;


procedure exeCorrectInvoicedState(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mSAFBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  i: Integer;
  mInvoice_ID: string;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  mSAFBO:= TDynSiteForm(mSite).CurrentObject;
  try
    mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
    for i:= 0 to mSAFRows.Count -1 do begin
      if (mSAFRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') in [0,1,3,4]) then begin
        if (not(NxIsEmptyOID(mSAFRows.BusinessObject[i].GetFieldValueAsString('InvoicingDoc_ID')))) then
          mInvoice_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM IssuedInvoices WHERE ID = '+QuotedStr(mSAFRows.BusinessObject[i].GetFieldValueAsString('InvoicingDoc_ID')), '');
        if NxIsEmptyOID(mInvoice_ID) then begin
          mSAFRows.BusinessObject[i].SetFieldValueAsString('InvoicingDoc_ID', '');
          mSAFRows.BusinessObject[i].SetFieldValueAsString('InvoicingDocType', '');
          mSAFRows.BusinessObject[i].SetFieldValueAsInteger('IsInvoiced', 0);
        end;
      end;
    end;
    mSAFBO.Save;
  finally
    mSAFBO.Free;
  end;
end;



begin
end.