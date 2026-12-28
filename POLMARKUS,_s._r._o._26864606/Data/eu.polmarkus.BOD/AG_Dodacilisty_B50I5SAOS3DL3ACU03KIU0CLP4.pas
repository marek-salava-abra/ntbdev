uses 'eu.polmarkus.bod.mdialog';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

  mUser : TNxCustomBusinessObject;
begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Založ faktury';
mBut.Category := 'tabList';
mBut.OnExecute := @CreateFV;
end;


procedure CreateFV(Sender:TObject);
var
 mSite:TSiteForm;
 mList, mListFV:TStringList;
 mBOD:TNxCustomBusinessObject;
 i: Integer;
 mDocQueue_ID:String;
 mImportMan: TNxDocumentImportManager;
 mOS: TNxCustomObjectSpace;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mDate:TDateTime;
 mdialog:Boolean;
 mSelPar, mPars: TNxParameters;
begin
mList := TStringList.Create;
mListFV := TStringList.Create;
mDocQueue_ID:='4000000101';
mDate:=Date;
  try
    mSite := NxFindSiteForm(TComponent(Sender));
    mOS:=TDynSiteForm(msite).CurrentObject.ObjectSpace;
      if Assigned(mSite) then begin
        TDynSiteForm(mSite).FillListWithSelectedRows(mList);
          if (mList.count) > 0 then begin
             if NxMessageBox('Dotaz', 'Přejete si automaticky vytvořit faktury vydané pro '+IntToStr(mlist.count)+' záznamů?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
             mdialogFV(msite,mDocQueue_ID,mdate, mDialog);
             if not(mdialog) then begin
                NxShowSimpleMessage('Ruším',msite);
                exit;
             end;
              // nejprve prověřím čerpatelnost
              for i:=0 to mList.count-1 do begin

              mBOD:=mOS.CreateObject(Class_BillOfDelivery);
              mbod.Load(mlist.Strings[i],nil);
               if mBOD.GetFieldValueAsBoolean('IsAvailableForDelivery') then begin
                 mInputParams := TNxParameters.Create;
                 mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                 mParam.AsString := mDocQueue_ID;
                 mImportMan := NxCreateDocumentImportManager(mOS, Class_BillOfDelivery, Class_IssuedInvoice);
                    try
                    mImportMan.AddInputDocument(mBOD.OID);
                    mImportMan.LoadParams(mInputParams);
                    mImportMan.Execute;
                    mImportMan.CheckOutputDocument;
                    if Assigned(mImportMan.OutputDocument) then begin
                     mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mDocQueue_ID); // musi byt...
                     mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mBOD.GetFieldValueAsString('Firm_ID'));
                     mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID', mBOD.GetFieldValueAsString('FirmOffice_ID'));
                     mImportMan.OutputDocument.SetFieldValueAsDateTime('DocDate$Date',mDate);
                     mImportMan.OutputDocument.Save;
                     mListFV.Add(mImportMan.OutputDocument.OID);
                    end;
                    finally
                    mImportMan.Free;
                    end;
                mInputParams.Free;

               end;
              mbod.Free;
              end;
             end;
          end;
          if NxMessageBox('Dotaz', 'Založil jsem '+IntToStr(mlistFV.count)+' faktur, zobrazit?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
                  mSelPar := TNxParameters.Create;
                  mPars := TNxParameters.Create;
                  for i:=0 to mListFV.Count-1 do mSelPar.NewFromDataType(dtString, mListFV[i], pkInput).AsString := mListFV[i];
                  mPars.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := 'Moje FV';
                  ShowDynForm('PLC2EX0BUJD13ACP03KIU0CLP4',NxCreateContext_1(TDynSiteForm(msite).CurrentObject),mpars,mSelPar,False,'');

                end;
      end;
  finally
  mlist.Free;
  mListFV.Free;
end;

end;



begin
end.