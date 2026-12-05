uses 'eu.abra.masa.MP.CreateInvoice.Lib';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vytvořit fakturu';
  mAction.Hint := 'Vytvoří nájmovou fakturu';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateInvoiceRest;
end;


procedure CreateInvoiceRest(sender:tcomponent);
var
 mSite:TSiteForm;
 mCurrentBO, mInvoiceBO, mInvoiceRowBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDate:extended;
 mDays, mKoef, mPrice:Extended;
 mPrintList:TStringList;
begin
   mSite:=TComponent(Sender).BusRollSite;
   if assigned(msite) then mCurrentBO:=TBusRollSiteForm(msite).CurrentObject;
   if Assigned(mCurrentBO) then mOS:=mCurrentBO.ObjectSpace;
   mDate:=IncMonth(Date,1);
   mDays:=DaysInAMonth(NxExtractYear(date),NxExtractMonth(date));
    if NxMessageBox('Dotaz', 'Přejete si vytvořit fakturu pro zakázku '+mCurrentBO.DisplayName+'na zbytek aktuálního měsíce?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mKoef:=(mDays-(NxExtractDay(mCurrentBO.GetFieldValueAsDateTime('X_ValidFrom$Date'))-1))/mDays;
       mPrice:=NxEvalObjectExprAsFloatDef(mCurrentBO,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' + QuotedStr(mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID')) + ','+Quotedstr('1000000401')+', '+Quotedstr(mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID.MainUnitCode'))+',true,'+QuotedStr('0000CZK000')+','+inttostr(trunc(date))+')',0);
       mInvoiceBO:=mOS.CreateObject(Class_IssuedInvoice);
       mInvoiceBO.new;
       mInvoiceBO.prefill;
       minvoicebo.SetFieldValueAsString('DocQueue_ID','P200000401');
       mInvoiceBO.SetFieldvalueasString('Firm_ID',mCurrentBO.GetFieldValueAsString('Firm_ID'));
       mInvoiceBO.SetFieldValueAsString('VarSymbol',mCurrentBO.GetFieldValueAsString('Code'));
       mINvoiceBO.SetFieldValueAsString('BankAccount_ID',mCurrentBO.GetFieldValueAsString('X_BankAccount_ID'));
       mINvoiceBO.SetFieldValueAsString('PaymentType_ID','2000000401');
       mInvoiceBO.SetFieldValueAsDateTime('DueDate$Date', Date);
       mRows:=mInvoiceBO.GetLoadedCollectionMonikerForFieldCode(mInvoiceBO.GetFieldcode('Rows'));
       mInvoiceRowBO:=mRows.AddNewObject;
       minvoiceRowBO.Prefill;
       mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
       mInvoiceRowBO.SetFieldValueAsString('Text','Nájemné za '+FormatDateTime('YYYY/MM',Date)+' pro předmět nájmu '+mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.Code')+' '+mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID.Name'));
       mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', NxRoundByValue(mkoef*mPrice,ctUp,1));
       mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
       mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
       mInvoiceRowBO.SetFieldValueAsString('VatRate_ID',mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID.VatRate_ID'));
       if mCurrentBO.GetFieldValueAsFloat('X_ServiceFee')>0 then begin
         mInvoiceRowBO:=mRows.AddNewObject;
         minvoiceRowBO.Prefill;
         mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
         mInvoiceRowBO.SetFieldValueAsString('Text','Pojistné');
         mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', Nxroundbyvalue(mkoef*mCurrentBO.GetFieldValueAsFloat('X_ServiceFee'),ctUp,1));
         mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
         mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
         mInvoiceRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
       end;
       if mCurrentBO.GetFieldValueAsFloat('X_Caution')>0 then begin
         mInvoiceRowBO:=mRows.AddNewObject;
         minvoiceRowBO.Prefill;
         mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
         mInvoiceRowBO.SetFieldValueAsString('Text','Vratná kauce');
         mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_Caution'));
         mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
         mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
         mInvoiceRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
       end;
       minvoiceBO.save;
       mPrintList:=TStringList.Create;
       mPrintList.Add(mInvoiceBO.OID);

       if NxMessageBox('Dotaz','Vytvořil jsem doklad '+ mInvoiceBO.DisplayName+'. Přejete si jej zobrazit?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
                   //   msite.ShowDynForm('PLC2EX0BUJD13ACP03KIU0CLP4', nil, nil, False, 'DoShow;' + mInvoiceBO.OID);
          CFxReportManager.PrintByIDs(NxCreateContext_1(minvoiceBO), mPrintList, GetDynSource(mOS,'W400000001'), 'W400000001',
              rtoPreview, pekPDF, '', '');
       end;
       minvoiceBO.free;
    end;
end;

begin
end.