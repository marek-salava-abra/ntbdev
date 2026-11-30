function CopyFiles(var aSourcePath,aDestPath:string):boolean;
var
 mFileList, mFileList2, mFileList3, mFileList4, mFileList5 :TStringList;
 i, j ,k ,l, m, aPointCount:integer;
 mPath, mPath2:String;

begin
         mpath:=aSourcePath;
         mpath2:=aDestPath;
         mFileList:=TStringList.Create;
 mFileList2:=TStringList.Create;
 mFileList3:=TStringList.Create;
 mFileList4:=TStringList.Create;
 mFileList5:=Tstringlist.Create;
 Try
   NxGetFileList(mPath, mFileList,'*.*');
   for i:=0 to mFileList.count-1 do begin
     if not(mFileList.strings[i] in ['.','..']) then begin
     //NxShowSimpleMessage('1 úroveň '+mFileList.strings[i]+#10+#13+mPath+'\'+mFileList.strings[i],mSite);
     aPointCount:=NxCharCount('.',mFileList.Strings[i]);
     CreateDirOrCopyFile(mPath+'\'+mFileList.strings[i],mPath2+'\'+mFileList.strings[i],aPointCount);
      if aPointCount=0 then begin
       mFileList2.Clear;
       NxGetFileList(mPath+'\'+mFileList.strings[i],mFileList2,'*.*');
           for j:=0 to mFileList2.count-1 do begin
             if not(mFileList2.strings[j] in ['.','..']) then begin
              // NxShowSimpleMessage('2 úroveň '+mFileList2.strings[j]+#10+#13+mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j],mSite);
               aPointCount:=NxCharCount('.',mFileList2.Strings[j]);
               CreateDirOrCopyFile(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j],mPath2+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j],aPointCount);
                if aPointCount=0 then begin
                 mFileList3.Clear;
                 NxGetFileList(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j],mFileList3,'*.*');
                 for k:=0 to mFileList3.count-1 do begin
                   if not(mFileList3.strings[k] in ['.','..']) then begin
                    //NxShowSimpleMessage('3 úroveň '+mFileList3.strings[k]+#10+#13+mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k],mSite);
                    aPointCount:=NxCharCount('.',mFileList3.Strings[k]);
                    CreateDirOrCopyFile(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k],mPath2+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k],aPointCount);
                      if aPointCount=0 then begin
                       mFileList4.Clear;
                       NxGetFileList(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k],mFileList4,'*.*');
                        for l:=0 to mFileList4.count-1 do begin
                          if not(mFileList4.strings[l] in ['.','..']) then begin

                           aPointCount:=NxCharCount('.',mFileList4.Strings[l]);
                           CreateDirOrCopyFile(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k]+'\'+mFileList4.strings[l],mPath2+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k]+'\'+mFileList4.strings[l],aPointCount);
                           if aPointCount=0 then begin
                       mFileList5.Clear;
                       NxGetFileList(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k]+'\'+mFileList4.strings[l],mFileList5,'*.*');
                        for m:=0 to mFileList5.count-1 do begin
                          if not(mFileList5.strings[m] in ['.','..']) then begin

                           aPointCount:=NxCharCount('.',mFileList5.Strings[m]);
                           CreateDirOrCopyFile(mPath+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k]+'\'+mFileList4.strings[l]+'\'+mFileList5.strings[m],mPath2+'\'+mFileList.strings[i]+'\'+mFileList2.strings[j]+'\'+mFileList3.strings[k]+'\'+mFileList4.strings[l]+'\'+mFileList5.strings[m],aPointCount);



                  end;
                 end;
               end;


                  end;
                 end;
               end;


                  end;
                 end;
               end;





             end;
           end;
       end;
     end;
   end;
 finally

 end;

end;


function CreateDirOrCopyFile(var mFrom,mTo:string;var mPointCount:integer):Boolean;
begin
 if mPointCount=0 then begin
   if not(DirectoryExists(mTo)) then CreateDir(mTo);

 end;
 if mPointCount>0 then begin
  NxCopyFile(mFrom,mTo);
  DeleteFile(mFrom);
 end;
 Result:=True;
end;

begin
end.