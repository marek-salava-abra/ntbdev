 uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';
var
     mBookmark : TBookmarkList;





     procedure Vratka(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mpomoclist:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;

  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;

  mMonBatches:TNxCustomBusinessMonikerCollection;
  mSelectedRows:TStrings;
mListError:tstringlist;
  mpocetdokladu:integer;
  mListNoBatches:tstringlist;
   mstringlist,mxlist,mxxx:tstringlist;
  mnote:string;
  mSTR:string;
begin
  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');

    mbo:= TDynSiteForm(mSite).CurrentObject;
    try
    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    //mB_Result:=InputQuery('aa','bb','SELECT X_parent_id||X_parent2_id||X_StoreCard_ID||X_Batches||X_vychystano FROM DefRollData A WHERE A.CLSID = '+quotedstr('')+ ' AND hidden=' + quotedstr('N') + ' and X_vychystano<>0');

 //                                   mStr:= xImportManager(TDynSiteForm(msite),mbo.oid,mnote) ;

  mInputParams := TNxParameters.Create;


                         // mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          //mParam.AsString := '2781000101';


                         //  mParam := mInputParams.GetOrCreateParam(dtBoolean, 'DoNotImportRowTypeText');
                         // mParam.AsBoolean := True;

                         //  mParam := mInputParams.GetOrCreateParam(dtBoolean, 'DoNotImportChargesSerialNumbers');
                         // mParam.AsBoolean := True;





        //              mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
        //              mParam.AsString := '9XETL00101';



                      mImportMan := NxCreateDocumentImportManager(TDynSiteForm(mSite).BaseObjectSpace, '1T0I5SAOS3DL3ACU03KIU0CLP4', 'W402MSU3BBDL3ACR03KIU0CLP4');
                      try


                         //    mImportMan.AddInputDocument('9XETL00101');

                             mImportMan.AddInputDocument('9XETL00101');



                    //   mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                       // mImportMan.CheckOutputDocument;

                       mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','2781000101');
                      // mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));

                      // for i:=0 to mRowsOutput.count-1 do begin
                      //      if mRowsOutput.BusinessObject[i].GetFieldValueAsString('ProvideRowDisplayName')='Bez čísla' then begin
                           //       mRowsOutput.BusinessObject[i].MarkForDelete;
                      //      end;
                      // end;



                       mImportMan.OutputDocument.ClearValidateErrors;
                                      if Not mImportMan.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mImportMan.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořendoklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);
                                             TDynSiteForm(msite).ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mImportMan.OutputDocument);
                                      end else begin
                                           TDynSiteForm(msite).ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mImportMan.OutputDocument);
                                           //mImportMan.OutputDocument.Save;
                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                          //NxShowSimpleMessage('Byl vytvořen doklad',nil);

                                      end;




                       finally

                       end;




      finally
      end;



end;



     procedure Dobropis(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mpomoclist:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;

  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;

  mMonBatches:TNxCustomBusinessMonikerCollection;
  mSelectedRows:TStrings;
mListError:tstringlist;
  mpocetdokladu:integer;
  mListNoBatches:tstringlist;
   mstringlist,mxlist,mxxx:tstringlist;
  mnote:string;
  mSTR:string;
begin
  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');

    mbo:= TDynSiteForm(mSite).CurrentObject;
    try
    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    //mB_Result:=InputQuery('aa','bb','SELECT X_parent_id||X_parent2_id||X_StoreCard_ID||X_Batches||X_vychystano FROM DefRollData A WHERE A.CLSID = '+quotedstr('')+ ' AND hidden=' + quotedstr('N') + ' and X_vychystano<>0');

 //                                   mStr:= xImportManager(TDynSiteForm(msite),mbo.oid,mnote) ;

  mInputParams := TNxParameters.Create;


                          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          mParam.AsString := '2781000101';

                           mParam := mInputParams.GetOrCreateParam(dtString, 'StoreDocQueue_ID');
                          mParam.AsString := 'PA10000101';

                           mParam := mInputParams.GetOrCreateParam(dtBoolean, 'DoNotImportRowTypeText');
                          mParam.AsBoolean := True;

                           mParam := mInputParams.GetOrCreateParam(dtBoolean, 'DoNotImportChargesSerialNumbers');
                          mParam.AsBoolean := True;





                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                      mParam.AsString := '8Q64B00101';



                      mImportMan := NxCreateDocumentImportManager(TDynSiteForm(mSite).BaseObjectSpace, 'O3BDOKTWEFD13ACM03KIU0CLP4', 'W402MSU3BBDL3ACR03KIU0CLP4');
                      try


                             mImportMan.AddInputDocument('8Q64B00101');
                             mImportMan.AddInputDocument('WKZ2B00101');
                             mImportMan.AddInputDocument('KR34B00101');

                       mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                       // mImportMan.CheckOutputDocument;

                       mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','2781000101');
                       mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));

                       for i:=0 to mRowsOutput.count-1 do begin
                            if mRowsOutput.BusinessObject[i].GetFieldValueAsString('ProvideRowDisplayName')='Bez čísla' then begin
                           //       mRowsOutput.BusinessObject[i].MarkForDelete;
                            end;
                       end;



                       mImportMan.OutputDocument.ClearValidateErrors;
                                      if Not mImportMan.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mImportMan.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořendoklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);
                                             TDynSiteForm(msite).ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mImportMan.OutputDocument);
                                      end else begin
                                           TDynSiteForm(msite).ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mImportMan.OutputDocument);
                                           //mImportMan.OutputDocument.Save;
                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                          //NxShowSimpleMessage('Byl vytvořen doklad',nil);

                                      end;




                       finally

                       end;




      finally
      end;



end;






procedure InitSite_Hook(Self: TDynSiteForm);
var
mAction: TAction;
  mMAction: TMultiAction;
begin
//if (NxGetActualUserID(self.BaseObjectSpace)='SUPER00000') or (NxGetActualUserID(self.BaseObjectSpace)='1Z10000101') then begin
 //if (NxGetActualUserID(self.BaseObjectSpace)='SUPER00000') or (NxGetActualUserID(self.BaseObjectSpace)='1Z10000101') then begin
  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Z vratky';
  mmAction.Hint := 'Z vtratky';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Z vratky');
  mmAction.OnExecuteItem:= @vratka;


  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Dobropis';
  mmAction.Hint := 'Dobropis';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('DObropis');
  mmAction.OnExecuteItem:= @Dobropis;




end;






begin
end.