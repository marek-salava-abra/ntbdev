uses 'eu.vpo.xml.importfile';


procedure Zpracujsoubor (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
begin
  importfile(Directory+'\'+filename,os,nil, Directory);

  ProcessContinue := True;
  
end;

begin
end.