const
 cRoot = '\\172.22.1.27\abra-dokumenty\AMBG\technicke_vykresy\';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '#Technický výkres#';
  mAction.Hint := 'Založí z vybraného souhoru dokument';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateDoc;
end;

Procedure CreateDoc(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mDocBO:TNxCustomBusinessObject;
 mOpenDlg:TOpenDialog;
 mFullPathFileName, mFileName:string;
 mDoc_ID, mRel_ID:string;
 mOS:TNxCustomObjectSpace;
 mRelBO, mDocContent:TNxCustomBusinessObject;
 mDocContents:TNxCustomBusinessMonikerCollection;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 if Assigned(mBO) then begin
   if NxMessageBox('Dotaz', 'Přejete přiložit technický výkres k '+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mOpenDlg:=TOpenDialog.Create(sender);
       mOpenDlg.Title := 'Vytvoření technické dokumentace';
       mOpenDlg.Filter := 'Soubory PDF (*.pdf)| *.pdf';
        if mOpenDlg.Execute then begin
           mFullPathFileName:=mOpenDlg.FileName;
           mFileName:=ExtractFileName(mOpenDlg.FileName);
           if not(FileExists(cRoot+mFileName)) then begin
             NxCopyFile(mFullPathFileName,cRoot+mFileName);
             mDoc_ID:=mOS.SQLSelectFirstAsString(format('select parent_id from documentcontents where pathandfilename=''%s'' ',[cRoot+mFileName]),'');
             if NxIsEmptyOID(mDoc_ID) then begin
                mDocBO:=mOS.CreateObject(Class_Document);
                mDocBO.new;
                mDocBO.Prefill;
                mDocBO.SetFieldValueAsString('DocQueue_ID','~000000J01');
                mDocBo.SetFieldValueAsString('Category_ID','5000000000');
                mDocContents:= mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Contents'));
                mDocContent:= mDocContents.AddNewObject;
                mDocContent.SetFieldValueAsString('FileName',cRoot+mFileName);
                mDocContent.SetFieldValueAsString('PathAndFileName',cRoot+mFileName);
                mDocContent.SetFieldValueAsBoolean('ExternalFile',true);
                mDocBO.SetFieldValueAsString('Description',ChangeFileExt(mFileName,''));
                mDocBO.save;
                    mRelBO:=mOS.CreateObject(Class_Relation);
                    mRelBO.New;
                    mrelbo.Prefill;
                    mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                    mrelbo.SetFieldValueAsString('RightSide_ID',mDocBO.OID);
                    mrelbo.SetFieldValueAsInteger('Rel_Def',652);
                    mrelbo.save;
                    mrelbo.free;
                mDocBO.free;
                NxShowSimpleMessage('Založeno a připojeno.', mSite);
             end;
           end else begin
             mDoc_ID:=mOS.SQLSelectFirstAsString(format('select parent_id from documentcontents where pathandfilename=''%s'' ',[cRoot+mFileName]),'');
             if not(NxIsEmptyOID(mDoc_ID)) then begin
               if NxMessageBox('Dotaz', 'Soubor již v úložišti existuje včetně dokumentu výkresu,'+#13#10+
                 'připojit existující dokument k '+#13#10+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
                    mRel_ID:=mOS.SQLSelectFirstAsString('Select id from relations where rel_def=652 and leftside_id='+QuotedStr(mbo.oid)+' and RightSide_ID='+QuotedStr(mDoc_ID),'');
                    if NxIsEmptyOID(mRel_ID) then begin
                      mRelBO:=mOS.CreateObject(Class_Relation);
                      mRelBO.New;
                      mrelbo.Prefill;
                      mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                      mrelbo.SetFieldValueAsString('RightSide_ID',mDoc_ID);
                      mrelbo.SetFieldValueAsInteger('Rel_Def',652);
                      mrelbo.save;
                      mrelbo.free;
                     NxShowSimpleMessage('Připojeno.', mSite);
                    end else begin
                      NxShowSimpleMessage('Dokument ze souboru '+mFileName+' je již připojen k '+mbo.DisplayName,msite);
                    end;
               end;
             end else begin
              NxShowSimpleMessage('V úložišti existuje soubor '+mFileName+' ale neexistuje k němu dokument, smažte soubor v úložisšti '+cRoot,mSite);
             end;
           end;
        end;
   end;
 end;
end;


begin
end.