uses 'abra.eu.mask_import.LipoElasticjenpr.Prijemka',
          '_Knihovny_ALL.head','_Knihovny_ALL.head', '_Knihovny_ALL.Progress','_Knihovny_ALL.Parse';

const
    mFilter='*.xml';








{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
begin
  mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'Import z LIPA';
          mMAction.Caption := 'Import z Lipoelastik výroba bez OV';
          mMAction.Items.Add('Import z Lipoelastik nečerpání OV');
          mMAction.Items.Add('Aktualizace cen z XML');
          mMAction.Items.Add('Aktualizace Výrobvních cen z SK');
          mMAction.Items.Add('Hromadny import');
          mMAction.Items.Add('Hromadny import DPPO');
          mMAction.Items.Add('Hromadny import DMA');
          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnExec;



end;

procedure OnExec(Sender: TComponent;index:integer);
var

  zadej:string;
  mfilename:string;
  mdir,mfile:string;
  mFileList:tstringlist;
begin
  //mSite := NxFinddySiteForm(Sender);
  msite:=TComponent(Sender).DynSite;

  if index<3 then begin
                mdir:='';
                     if PromptForFileName(mFileName, mfilter, '', 'Soubor z Lipoelastik', '\\CZVS0006\Slovensko\DL\', False) then begin
                      mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
                      mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
                     end;
              if (index=0) or (index=1) then begin
                    //ImportFile(TDynSiteForm(mSite).CurrentObject.ObjectSpace, mfilename, mdir,mfile);
                    if index=0 then ImportFile2(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                    if index=1 then ImportFile3(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
             end;
             if index=2 then ImportFile3(TDynSiteForm(mSite).BaseObjectSpace, '*', '*','*',msite,true,false,index);
   end;
   if index=3 then begin
        mFileList:=TStringList.create;
        try
                mdir:= '\\CZVS0006\Slovensko\DL\Hromadne';
                NxGetFileList(mdir,mfilelist,'*.xml',true);
                     ProgressInit(msite, 'Načtení souboru ' + '', 100);
                                for i:=0 to mFileList.count-1 do begin
                                     ProgressSetPos(1+NxFloor(i/mfilelist.Count*99), inttostr(i) +' z '+inttostr(mfilelist.Count));

                                     mFile:=copy(mFileList.Strings[i],1+NxCharPosR('\',mFileList.Strings[i]),Length(mFileList.Strings[i]))+'.xml';
                                     mfilename:=mdir+'\' + mfile;
                                     //NxShowSimpleMessage(mfilename + ' - '+ mdir+' - ' +mfile,nil);
                                     ImportFile2(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                                end;
                     ProgressDispose()   ;
        finally
            mFileList.free;

        end;
  end;

  if index=4 then begin
        mFileList:=TStringList.create;
        try
                mdir:= '\\CZVS0006\AbraExport\SK_Lipoelastic\DL\DPPO';
                NxGetFileList(mdir,mfilelist,'*.xml',true);
                     ProgressInit(msite, 'Načtení souboru ' + '', 100);
                                for i:=0 to mFileList.count-1 do begin
                                     ProgressSetPos(1+NxFloor(i/mfilelist.Count*99), inttostr(i) +' z '+inttostr(mfilelist.Count));

                                     mFile:=copy(mFileList.Strings[i],1+NxCharPosR('\',mFileList.Strings[i]),Length(mFileList.Strings[i]))+'.xml';
                                     mfilename:=mdir+'\' + mfile;
                                     //NxShowSimpleMessage(mfilename + ' - '+ mdir+' - ' +mfile,nil);
                                     ImportFile2(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                                end;
                     ProgressDispose()   ;
        finally
            mFileList.free;

        end;
  end;
  if index=5 then begin
        mFileList:=TStringList.create;
        try
                mdir:= '\\CZVS0006\AbraExport\SK_Lipoelastic\DL\DMA';
                NxGetFileList(mdir,mfilelist,'*.xml',true);
                     ProgressInit(msite, 'Načtení souboru ' + '', 100);
                                for i:=0 to mFileList.count-1 do begin
                                     ProgressSetPos(1+NxFloor(i/mfilelist.Count*99), inttostr(i) +' z '+inttostr(mfilelist.Count));

                                     mFile:=copy(mFileList.Strings[i],1+NxCharPosR('\',mFileList.Strings[i]),Length(mFileList.Strings[i]))+'.xml';
                                     mfilename:=mdir+'\' + mfile;
                                     //NxShowSimpleMessage(mfilename + ' - '+ mdir+' - ' +mfile,nil);
                                     ImportFile2(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                                end;
                     ProgressDispose()   ;
        finally
            mFileList.free;

        end;
  end;
  //TDynSiteForm(mSite).Refreshdata;
  //msite.activedataset.RefreshCurrentItem;
  //msite.activedataset.RefreshAndRestoreLastSelectedItem;
end;








begin
end.
