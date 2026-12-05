uses 'eu.ambg.IIReminder.fce';

procedure GenMail00 (mObjectSpace: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);

  var
    mTextList: TStringList;
    k: Integer;
    mTextBO: TNxCustomBusinessObject;
    mDateString: String;
    mIIList: TStringList;
    mSQL: String;
    i: Integer;
    mIDList: TStringList;
    mDivision_ID: String;
    mBusOrder_ID: String;
    mIIBO: TNxCustomBusinessObject;
    mMailText: String;
    mMena: String;
    mReplyTo: String;
    mFirmMail: String;
    mFileName: String;
    mIIRow: TNxCustomBusinessMonikerCollection;
    j: Integer;
    mSubject: String;
    mMail_ID: String;
    mActivityBO: TNxCustomBusinessObject;
    mRelationBO: TNxCustomBusinessObject;
    mActivity_ID: String;

  begin
    mTextList:= TStringList.Create();

    // hledam nastaveni upominek
    mObjectSpace.SQLSelect('SELECT DRD.ID FROM DefRollData DRD WHERE (DRD.ClsID = ''DCHDUXZ0S3RO1DVWDVB0PD51U0'') AND (DRD.Hidden = ''N'') AND (DRD.X_DayAfter > 0)', mTextList);

    for k:= 0 to (mTextList.Count() - 1) do
      begin

        mTextBO:= mObjectSpace.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
        mTextBO.Load(mTextList.Strings[k], nil);
        mDateString:= IntToStr(trunc(Now() - mTextBO.GetFieldValueAsInteger('X_DayAfter')));   //Počet dní po splatnosti
        mIIList:= TStringList.Create();

        try

          mSQL:= 'SELECT II.ID ' +
                 'FROM IssuedInvoices II ' +
                 'LEFT JOIN Firms F ON (F.ID = II.Firm_ID) ' +
                 'WHERE ((II.Amount - ii.CreditAmount- II.PaidAmount) > 0) ' +
                 '       AND ' +
                 '       (F.X_ExcludeReminder = ''N'') ' +
                 '       AND ' +
                 '       (II.X_Excluded = ''N'') ' +
                 '       AND ' +
                 '       (II.DueDate$Date = ' + mDateString + ') ' +
                 '       AND ' +
                 '       (II.Country_id = ' + QuotedStr(mTextBO.GetFieldValueAsString('X_COUNTRY_ID')) + ') ';

          mObjectSpace.SQLSelect(mSQL, mIIList);

          if mIIList.Count() > 0 then
            begin

              for i:= 0 to (mIIList.count() - 1) do
                begin

                  mIDList:= TStringList.Create();
                  mDivision_ID:= '';
                  mBusOrder_ID:= '';

                  mIIBO:= mObjectSpace.CreateObject(Class_IssuedInvoice);
                  mIIBO.Load(mIIList.Strings[i], nil);

                  mMailText:= mTextBO.GetFieldValueAsString('X_note');
                  if (mIIBO.GetFieldValueAsFloat('Amount') - mIIBO.GetFieldValueAsFloat('PaidAmount')) > 0 then
                    begin

                      mMena:= mIIBO.GetFieldValueAsString('Currency_ID.Symbol');

                      mMailText:= NxSearchReplace(mMailText, '#CISLOFAKTURY#',    mIIBO.DisplayName,[srAll]);
                      mMailText:= NxSearchReplace(mMailText, '#VARSYMBOL#',       mIIBO.GetFieldValueAsString('VarSymbol'), [srAll]);
                      mMailText:= NxSearchReplace(mMailText, '#DATUMVYSTAVENI#',  DateToStr(mIIBO.GetFieldValueAsDateTime('DocDate$Date')), [srAll]);
                      mMailText:= NxSearchReplace(mMailText, '#DATUMSPLATNOSTI#', DateToStr(mIIBO.GetFieldValueAsDateTime('DueDate$Date')), [srAll]);
                      mMailText:= NxSearchReplace(mMailText, '#CASTKA_MENA#',     NxFormatNumeric('0.00,', mIIBO.GetFieldValueAsFloat('Amount')) + ' ' + mMena, [srAll]);
                      mMailText:= NxSearchReplace(mMailText, '#NEHRAZENACASTKA#', NxFormatNumeric('0.00,', mIIBO.GetFieldValueAsFloat('Amount') - mIIBO.GetFieldValueAsFloat('PaidAmount')) + ' ' + mMena,[srAll]);

                      mIDList.Append(mIIBO.OID);

                      mReplyTo:= '';
                      mFirmMail:= mIIBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');

                      if not(NxIsValidEMail(mFirmMail,False)) then mFirmMail:= mIIBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');

                      if not(NxIsValidEMail(mFirmMail,False)) then mFirmMail:= 'pohledavky@ambg.cz';

                      mFileName:= NxSearchReplace(mIIBO.DisplayName, '/', '-', [srall]) + '.pdf';
                      CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO), mIDList, GetDynSource(mObjectSpace, mTextBO.GetFieldValueAsString('X_Form_ID')), mTextBO.GetFieldValueAsString('X_Form_ID'), rtoFile, pekPDF, NxGetTempDir, mFileName);

                      mIIRow:= mIIBO.GetLoadedCollectionMonikerForFieldCode(mIIBO.GetFieldCode('Rows'));

                      for j:=0 to (mIIRow.Count() - 1) do
                        begin

                          if NxIsEmptyOID(mDivision_ID) then mDivision_ID:= mIIRow.BusinessObject[j].GetFieldValueAsString('Division_ID');
                          if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:= mIIRow.BusinessObject[j].GetFieldValueAsString('BusOrder_ID');

                        end;

                      mSubject:= mTextBO.GetFieldValueAsString('X_Subject') + ' ' + mIIBO.DisplayName;

                      mMail_ID:= SendInternalMail(mObjectSpace, mFirmMail, '', '', mSubject, mMailText, NxGetTempDir + '\' + mFileName, mIIBO.GetFieldValueAsString('Firm_ID'), mDivision_ID, mBusOrder_ID, mReplyTo);

                      DeleteFile(NxGetTempDir + '\' + mFileName);

                      LogInfoStr:= LogInfoStr + mIIBO.GetFieldValueAsString('Firm_ID.name') + ' email pro upomínky ' + mFirmMail + Chr(10) + Chr(13);

                      // CreateActivity
                      try
                        mActivityBO:= mObjectSpace.CreateObject(Class_CRMActivity);
                        mActivityBO.New();
                        mActivityBO.Prefill();
                        mActivityBO.SetFieldValueAsString('ActivityArea_ID', C_Activity_ActivityArea_ID);
                        mActivityBO.SetFieldValueAsString('ActivityType_ID', C_Activity_ActivityType_ID);
                        mActivityBO.SetFieldValueAsString('ActQueue_ID',     C_Activity_ActQueue_ID);
                        mActivityBO.SetFieldValueAsString('Firm_ID',         mIIBO.GetFieldValueAsString('Firm_ID'));
                        mActivityBO.SetFieldValueAsString('Division_ID',     mDivision_ID);
                        mActivityBO.SetFieldValueAsString('Subject',         mTextBO.GetFieldValueAsString('X_Subject') + ' ' + mIIBO.DisplayName);
                        mActivityBO.SetFieldValueAsString('SolverRole_ID',   C_Activity_SolverRole_ID);
                        mActivityBO.Save();
                        mActivity_ID:= mActivityBO.OID;
                        mActivityBO.Free();
                      except
                        LogInfoStr:= LogInfoStr + #13#10 + ExceptionMessage;
                      end;
                      // EndCreateActivity

                      // CreateRelation
                      if not(NxIsEmptyOID(mActivity_ID)) then
                        begin
                          mRelationBO:= mObjectSpace.CreateObject(Class_Relation);
                          mRelationBO.New();
                          mRelationBO.SetFieldValueAsString('LEFTSIDE_ID', mActivity_ID);
                          mRelationBO.SetFieldValueAsString('RIGHTSIDE_ID', mIIBO.OID);
                          mRelationBO.SetFieldValueAsInteger('Rel_Def', 1200);
                          mRelationBO.SetFieldValueAsFloat('NumValue', 1200);
                          mRelationBO.Save();
                          mRelationBO.Free();
                        end;
                       // EndCreateRelation

                      // CreateRelation
                      if not(NxIsEmptyOID(mActivity_ID)) and not(NxIsEmptyOID(mMail_ID)) then
                        begin
                          mRelationBO:= mObjectSpace.CreateObject(Class_Relation);
                          mRelationBO.New();
                          mRelationBO.SetFieldValueAsString('LEFTSIDE_ID', mActivity_ID);
                          mRelationBO.SetFieldValueAsString('RIGHTSIDE_ID', mMail_ID);
                          mRelationBO.SetFieldValueAsInteger('Rel_Def', 1272);
                          mRelationBO.SetFieldValueAsFloat('NumValue', 1272);
                          mRelationBO.Save();
                          mRelationBO.Free();
                        end;
                      // EndCreateRelation

                    end; // end pro IF zjisteni ze opravdu je dluznik

                  mIIBO.Free();
                  mIDList.Free();

                end; // end for i:=

            end; // end if mIIList.Count() > 0 then

        finally
          mIIList.Free();
        end;

      end; // end for k:= 0

    Success:= True;

  end;

begin
end.