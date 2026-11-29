uses 'eu.vpo.xml.importfile', 'eu.vpo.xml.importfile2', 'eu.vpo.xml.bomaimportfile';


procedure test(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
begin
  bomaImportfile(Directory+'\'+filename,os,nil, Directory);
  ProcessContinue := True;
end;

procedure Zpracujsoubor(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
begin
  importfile2(Directory+'\'+filename,os,nil, Directory);

  ProcessContinue := True;
  
end;

begin
end.