procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
        m_historyID, m_result, m_name, m_nameOrig, m_fieldName, m_fieldNameTemp, m_storeCardID, m_storeCardOrigID, m_fieldParam1, m_valueParam1, m_valueOrigParam1, m_fieldParam2, m_valueParam2, m_valueOrigParam2: String;
        m_history, m_storeCardOrig: TNxCustomBusinessObject;
begin
        m_storeCardID := Self.GetFieldValueAsString('ID');
        m_fieldNameTemp := SqlSelect('SELECT DESCRIPTION FROM SCRIPTPACKAGES WHERE NAME = ' + QuotedStr('eu.abra.toda.skladovaKarta.historieZmenUrl'), Self);
        m_fieldNameTemp := NxTrim(m_fieldNameTemp, '"');

        if (NxAt(';', m_fieldNameTemp) > 0) then {skripting nezna Split():(}
        begin
                m_fieldName := NxLeft(m_fieldNameTemp, NxAt(';', m_fieldNameTemp) - 1);
                m_fieldParam2 := NxRight(m_fieldNameTemp, Length(m_fieldNameTemp) - NxAt(';', m_fieldNameTemp));
                m_fieldParam1 := NxLeft(m_fieldParam2, NxAt(';', m_fieldParam2) - 1);
                m_fieldParam2 := NxRight(m_fieldParam2, Length(m_fieldParam2) - NxAt(';', m_fieldParam2));
        end
        else
        begin
                m_fieldName := m_fieldNameTemp;
        end;
        
        
        m_storeCardOrigID := SqlSelect('SELECT ID FROM STORECARDS WHERE HIDDEN = ' + QuotedStr('N') + ' AND ID = ' + QuotedStr(m_storeCardID), Self);
        if ((m_fieldName <> '""') and (m_storeCardOrigID <> '')) then
        begin
                m_storeCardOrig := Self.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                try
                        m_storeCardOrig.Load(m_storeCardID, Nil);
                        m_nameOrig := m_storeCardOrig.GetFieldValueAsString(m_fieldName);
                        m_name := Self.GetFieldValueAsString(m_fieldName);
                        if (m_fieldParam1 <> '') then
                        begin
                                m_valueParam1 := Self.GetFieldValueAsString(m_fieldParam1);
                                m_valueOrigParam1 := m_storeCardOrig.GetFieldValueAsString(m_fieldParam1);
                        end;
                        if (m_fieldParam2 <> '') then
                        begin
                                m_valueParam2 := Self.GetFieldValueAsString(m_fieldParam2);
                                m_valueOrigParam2 := m_storeCardOrig.GetFieldValueAsString(m_fieldParam2);
                        end;
                finally
                        m_storeCardOrig.Free;
                end;
                
                if ((m_name <> m_nameOrig) or (m_valueParam1 <> m_valueOrigParam1) or (m_valueParam2 <> m_valueOrigParam2)) then
                begin
                        m_history := Self.ObjectSpace.CreateObject('ZJ05EJ0WKPG4342V21KRYUZMMK');
                        try
                                m_history.New;
                                m_history.Prefill;
                                m_history.SetFieldValueAsString('CODE',NxLeft(Self.GetFieldValueAsString('CODE'),10));
                                m_history.SetFieldValueAsString('NAME',NxLeft(Self.GetFieldValueAsString('NAME') + ' ' + m_valueOrigParam1 + ' ' + m_valueOrigParam2,50));
                                m_history.SetFieldValueAsString('X_STORECARD_ID', m_storeCardID);
                                
                                m_result := m_nameOrig;
                                if (m_fieldParam1 <> '') then
                                begin
                                        m_result := m_result + '  ' + m_valueOrigParam1;
                                end;
                                if (m_fieldParam2 <> '') then
                                begin
                                        m_result := m_result + ' ' + m_valueOrigParam2;
                                end;
                                m_history.SetFieldValueAsString('X_VALUE_CS', m_result);
                                
                                m_history.SetFieldValueAsDateTime('X_DATE', Now());
                                
                                m_historyID := SqlSelect('SELECT ID FROM DEFROLLDATA WHERE X_STORECARD_ID = ' + QuotedStr(m_storeCardID) + ' AND CLSID = ' + QuotedStr('ZJ05EJ0WKPG4342V21KRYUZMMK') + ' AND X_VALUE_CS = ' + QuotedStr(m_result), Self);
                                if ((m_historyID = '""') or (m_historyID = '')) then
                                begin
                                        m_history.Save();
                                end;
                        finally
                                m_history.Free;
                        end;
                end;
        end
        else if (m_storeCardOrigID <> '') then
        begin
                ShowMessage('Není definován název pole v popisu skriptu eu.abra.toda.skladovaKarta.historieZmenUrl s názvem pro eshop. Uložení změny názvu do historie změn nebylo provedeno.');
        end;
end;


function SqlSelect(sql: string; mObj: TNxCustomBusinessObject) : string;
var
    mList: TStrings;
    mContext: TNxContext;
begin
    mList := TStringList.Create;
    Result := '';
    try
        mContext := NxCreateContext_1(mObj);
        try
            mContext.SQLSelect(sql, mList);
        finally
            mContext.Free;
        end;
        if (mList.Count > 0) then
        begin
            if (VarIsStr(mList.Strings[0])) then
            begin
                Result := mList.Strings[0];
            end;
        end;
    finally
        mList.Free;
    end;
end;

begin
end.