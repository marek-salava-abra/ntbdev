procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mAttachs:TNxCustomBusinessMonikerCollection;
 i:integer;
 mFileName:string;
 mM:TMemoryStream;
begin
 if self.GetFieldValueAsString('MsgSubject')='Export dat' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky
      mFileName := '\\172.22.1.21\server-data\AMBG, LTD s.r.o\PowerBI\Zavazky_ambg\zavazky.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      mM.Position:=0;

      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
  if self.GetFieldValueAsString('MsgSubject')='Export dat2' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\server-data\AMBG, LTD s.r.o\PowerBI\Pohledavky_ambg\pohledavky.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 if self.GetFieldValueAsString('MsgSubject')='Export dat3' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\373905013-0300.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 if self.GetFieldValueAsString('MsgSubject')='Export dat4' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\9798813-0300.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 //107-3026580297/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat5' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\107-3026580297-0100.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;

 //107-3026590217/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat6' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\107-3026590217-0100.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 //107-3026590217/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat7' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\107-3026610257-0100.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 //107-3026590217/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat8' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\188549977-0300.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 if self.GetFieldValueAsString('MsgSubject')='Export dat9' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\76105014031000002354424372.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 //107-3026590217/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat10' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\44105014031000002350862526.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 //89105014031000002350862492
 if self.GetFieldValueAsString('MsgSubject')='Export dat11' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\89105014031000002350862492.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;

  end;
 end;
 //79870200860030216555
 if self.GetFieldValueAsString('MsgSubject')='Export dat12' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\79870200860030216555.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //4001631945/7500
 if self.GetFieldValueAsString('MsgSubject')='Export dat13' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\4001631945-7500.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //284412858/0300
 if self.GetFieldValueAsString('MsgSubject')='Export dat14' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\284412858-0300.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //12092000-01653699-00200009
 if self.GetFieldValueAsString('MsgSubject')='Export dat15' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\12092000-01653699-00200009.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //12092000-01653699-00100002
 if self.GetFieldValueAsString('MsgSubject')='Export dat16' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\12092000-01653699-00100002.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //123-8945760267/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat17' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\123-8945760267-0100.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //284412858/0300
 if self.GetFieldValueAsString('MsgSubject')='Export dat18' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\284412858-0300.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
 //123-8945750237/0100
 if self.GetFieldValueAsString('MsgSubject')='Export dat19' then begin
  mAttachs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Attachments'));
  for i:=0 to mAttachs.count-1 do begin
     mM:= TMemoryStream.Create;
    try
      // Uložím CSV soubor z přílohy emailu do složky

      mFileName := '\\172.22.1.21\SERVER-DATA\AMBG, LTD s.r.o\PowerBI\Bankovní účty\123-8945750237-0100.csv';
      mM.SetBytes(mAttachs.BusinessObject[i].GetFieldValueAsBytes('Content_ID.BlobData'));
      //SaveTextStreamAsAnsi(mM,mFileName);
      mM.SaveToFile(mFileName);
    finally
      mM.Free;
    end;
  end;
 end;
end;

begin
end.