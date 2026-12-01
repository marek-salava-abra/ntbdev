procedure correct (OS: TNxCustomObjectSpace;var Success: Boolean; var LogInfoStr: String);
var
   mrx,mr:tstringlist;
   x,i,mi:integer;
begin
  Success := True;
  LogInfoStr := '';
        mrx:=tstringlist.create;
        try
              os.SQLSelect('SELECT  a.id FROM StoreBatches A WHERE (A.Hidden = ' + QuotedStr('N') + ' ) AND (A.id in   (select sb.id from StoreBatches SB    joIn docrowbatches DRB on drb.Storebatch_id=sb.ID    JOIN STOREDOCUMENTS2 SD2 ON SD2.ID=DRB.pARENT_id    WHERE SD2.STORECARD_id<>SB.STORECARD_id     group by sb.id)) ',mrx);
              if mrx.count>0 then begin
                            for x:=0 to mrx.count-1 do begin
                                     mr:=tstringlist.create;
                                                       try
                                                          os.SQLSelect('Select sd2.storecard_ID from docrowbatches DRB join Storedocuments2 SD2 on sd2.id=drb.parent_ID where drb.storebatch_ID=' + QuotedStr(mrx.Strings[x]),mr) ;
                                                          if mr.count>0 then begin
                                                               //NxShowSimpleMessage(' SC Z ' + mobj.GetFieldValueAsString('Storecard_ID') + ' na ' + mr.Strings[0] ,nil);
                                                               mi:=os.SQLExecute('Update StoreBatches set storecard_ID=' + QuotedStr(mr.Strings[0]) + ' where id=' + QuotedStr(mrx.Strings[x])) ;
                                                          end;
                                                       finally
                                                           mr.free;
                                                       end;



                            end;
              end;

        finally
               mrx.free;
        end;
end;

begin
end.