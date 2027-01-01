
Procedure MultiColors(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mStoreCard_ID: string;
    mBusBO, mProjectPerson : TNxCustomBusinessObject;
    mParams: TNxParameters;
    mTemplates: TNxParameters;
    mContext: TNxContext;
    mRoll: TNxBusinessRoll;
    mOS : TNxCustomObjectSpace;
    l:TStringList;
const
  cSQL = 'SELECT ID FROM DefRollData DRD WHERE DRD.CLSID=''3A4MZJX0RWEO5DJLQW10YXMVM4'' AND DRD.X_Storecard_ID=''%s'' and drd.x_color_id is not null ';
begin

   mSite := NxFindSiteForm(TComponent(Sender));
   if Assigned(mSite) then begin
    if mSite is TBusRollSiteForm then begin
     mBusBO:=TBusRollSiteForm(msite).DataSet.CurrentObject;
     mStoreCard_ID:=mbusbo.oid;

     if Index=0 then begin

        mParams := TNxParameters.Create;
        L := TStringList.Create;

      mOS := mBusBO.ObjectSpace;
      mOS.SQLSelect(Format(cSQL, [mStoreCard_ID]), L);
      if L.Count > 0 then begin
        L.Delimiter := ';';
        mParams.NewFromDataType(dtString, '_Allowed').AsString := L.DelimitedText;
        NxShowRoll(NxCreateContext(TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace), 'TQJWHI32UBH4XAZFZHURCTLZZG', mParams, 0, '', mSite);
      end;
     end;
     if Index=1 then begin
        mProjectPerson:=TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace.CreateObject('3A4MZJX0RWEO5DJLQW10YXMVM4');
        mProjectPerson.New;
        mProjectPerson.Prefill;
        mProjectPerson.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(msite).DataSet.CurrentObject.OID);
        mProjectPerson.Save;
        mParams := TNxParameters.Create;
        mContext := mSite.SiteContext;
        mRoll := mContext.GetRoll('TQJWHI32UBH4XAZFZHURCTLZZG', 0);
        mRoll.ReLoad;
        mParams.NewFromDataType(dtString, '_Allowed').AsString := mProjectPerson.OID;
        ShowMessage('Vazba založena, doplňte a opravte údaje');
        NxShowRoll(NxCreateContext(TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace), 'TQJWHI32UBH4XAZFZHURCTLZZG', mParams, 0, '', mSite);

    //msite.('FNI41BZNYPK4FJYNTNOMOMN5YC', mParams2, Nil, False, 'DoNewOnly');
     end;
    end;
   end;

end;

Procedure MultiSymbols(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mStoreCard_ID: string;
    mBusBO, mProjectPerson : TNxCustomBusinessObject;
    mParams: TNxParameters;
    mTemplates: TNxParameters;
    mContext: TNxContext;
    mRoll: TNxBusinessRoll;
    mOS : TNxCustomObjectSpace;
    l:TStringList;
const
  cSQL = 'SELECT ID FROM DefRollData DRD WHERE DRD.CLSID=''ENNFA02H4UX4LGOTQLLXRNENMK'' AND DRD.X_Storecard_ID=''%s'' and drd.x_symbol_id is not null ';
begin

   mSite := NxFindSiteForm(TComponent(Sender));
   if Assigned(mSite) then begin
    if mSite is TBusRollSiteForm then begin
     mBusBO:=TBusRollSiteForm(msite).DataSet.CurrentObject;
     mStorecard_ID:=mbusbo.oid;

     if Index=0 then begin

        mParams := TNxParameters.Create;
        L := TStringList.Create;

      mOS := mBusBO.ObjectSpace;
      mOS.SQLSelect(Format(cSQL, [mStorecard_ID]), L);
      if L.Count > 0 then begin
        L.Delimiter := ';';
        mParams.NewFromDataType(dtString, '_Allowed').AsString := L.DelimitedText;
        NxShowRoll(NxCreateContext(TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace), 'LM4QIDOZNW44B2MVGMX1GQP3KS', mParams, 0, '', mSite);
      end;
     end;
     if Index=1 then begin
        mProjectPerson:=TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace.CreateObject('ENNFA02H4UX4LGOTQLLXRNENMK');
        mProjectPerson.New;
        mProjectPerson.Prefill;
        mProjectPerson.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(msite).DataSet.CurrentObject.OID);
        mProjectPerson.Save;
        mParams := TNxParameters.Create;
        mContext := mSite.SiteContext;
        mRoll := mContext.GetRoll('LM4QIDOZNW44B2MVGMX1GQP3KS', 0);
        mRoll.ReLoad;
        mParams.NewFromDataType(dtString, '_Allowed').AsString := mProjectPerson.OID;
        ShowMessage('Vazba založena, doplňte a opravte údaje');
        NxShowRoll(NxCreateContext(TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace), 'LM4QIDOZNW44B2MVGMX1GQP3KS', mParams, 0, '', mSite);

    //msite.('FNI41BZNYPK4FJYNTNOMOMN5YC', mParams2, Nil, False, 'DoNewOnly');
     end;
    end;
   end;

end;

Procedure MultiLogos(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mStoreCard_ID: string;
    mBusBO, mProjectPerson : TNxCustomBusinessObject;
    mParams: TNxParameters;
    mTemplates: TNxParameters;
    mContext: TNxContext;
    mRoll: TNxBusinessRoll;
    mOS : TNxCustomObjectSpace;
    l:TStringList;
const
  cSQL = 'SELECT ID FROM DefRollData DRD WHERE DRD.CLSID=''PTJZB4QXGPY4HCGCR1UXXDNYGC'' AND DRD.X_Storecard_ID=''%s'' and drd.x_logo_id is not null ';
begin

   mSite := NxFindSiteForm(TComponent(Sender));
   if Assigned(mSite) then begin
    if mSite is TBusRollSiteForm then begin
     mBusBO:=TBusRollSiteForm(msite).DataSet.CurrentObject;
     mStoreCard_ID:=mbusbo.oid;

     if Index=0 then begin

        mParams := TNxParameters.Create;
        L := TStringList.Create;

      mOS := mBusBO.ObjectSpace;
      mOS.SQLSelect(Format(cSQL, [mStoreCard_ID]), L);
      if L.Count > 0 then begin
        L.Delimiter := ';';
        mParams.NewFromDataType(dtString, '_Allowed').AsString := L.DelimitedText;
        NxShowRoll(NxCreateContext(TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace), '1EJKEZI3JTPOZGHWSSB30ROQDK', mParams, 0, '', mSite);
      end;
     end;
     if Index=1 then begin
        mProjectPerson:=TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace.CreateObject('PTJZB4QXGPY4HCGCR1UXXDNYGC');
        mProjectPerson.New;
        mProjectPerson.Prefill;
        mProjectPerson.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(msite).DataSet.CurrentObject.OID);
        mProjectPerson.Save;
        mParams := TNxParameters.Create;
        mContext := mSite.SiteContext;
        mRoll := mContext.GetRoll('1EJKEZI3JTPOZGHWSSB30ROQDK', 0);
        mRoll.ReLoad;
        mParams.NewFromDataType(dtString, '_Allowed').AsString := mProjectPerson.OID;
        ShowMessage('Vazba založena, doplňte a opravte údaje');
        NxShowRoll(NxCreateContext(TBusRollSiteForm(msite).DataSet.CurrentObject.ObjectSpace), '1EJKEZI3JTPOZGHWSSB30ROQDK', mParams, 0, '', mSite);

    //msite.('FNI41BZNYPK4FJYNTNOMOMN5YC', mParams2, Nil, False, 'DoNewOnly');
     end;
    end;
   end;

end;


begin
end.