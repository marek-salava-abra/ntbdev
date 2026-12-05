procedure AfterSetFieldValue_Hook(mSkladovaKarta: TNxCustomBusinessObject; mFieldCode: Integer; mValue: TNxParameter; mOriginalValue: TNxParameter);
  begin
    if(mFieldCode = mSkladovaKarta.GetFieldCode('StoreCardCategory_ID')) or (mFieldCode = mSkladovaKarta.GetFieldCode('X_NOVA_POLOZKA')) then
      begin
        if   (mSkladovaKarta.GetFieldValueAsString('StoreCardCategory_ID') = '1001000000')
             and
             (mSkladovaKarta.GetFieldValueAsBoolean('X_NOVA_POLOZKA.X_AUTO_OV') = True)
             and
             (mSkladovaKarta.GetFieldValueAsInteger('ObjVersion') = 0) then
          begin
            OutputDebugString('Nastavuji novy limit');
            mSkladovaKarta.SetFieldValueAsInteger('X_LimitForAutoIssuedOrder', 50);
          end;
      end;
  end;

begin
end.