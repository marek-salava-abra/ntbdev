uses '_GlobalSettings.Konstanty' ;


Function NxGetAPIHeadJSON(os:TNxCustomObjectSpace;self:TNxCustomBusinessObject;mTypImportu:string;mUser:string):string;
var
mquery:String;
i:integer;
mfind:boolean;
begin
 try
 mquery:='{'   +chr(10);

                                                                   // op
                                                                   if mTypImportu='OP' then begin
                                                                              mquery:=mquery + ' "input_document_clsid":"' +  '01CPMINJW3DL342X01C0CX3FCC'  +'", ';
                                                                              mquery:=mquery + ' "output_document_clsid":"' +  '01CPMINJW3DL342X01C0CX3FCC'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     'SOVG': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'OPpol'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '01003'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'N'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  'mskacel@lipoelastic.com;kondrickova@lipoelastic.sk;zorlikova@lipoelastic.sk'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  '1WI0000101'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  'Supervisor'  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;

                                                                                             end;
                                                                                      'SOVMat': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'OPLMAT'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '01003'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'N'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  'mskacel@lipoelastic.com;kondrickova@lipoelastic.sk;zorlikova@lipoelastic.sk'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  '1WI0000101'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  'Supervisor'  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;

                                                                                             end;


                                                                                   end;
                                                                                     if not mFind then begin
                                                                                          mquery:=mquery + ' "DocQueue_Code":"' +  'OP'  +'", ';
                                                                                           // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'N'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;

                                                                   end;

                                                                   // ov
                                                                   if mTypImportu='OV' then begin
                                                                              mquery:=mquery + ' "input_document_clsid":"' +  '01CPMINJW3DL342X01C0CX3FCC'  +'", ';
                                                                              mquery:=mquery + ' "output_document_clsid":"' +  'CDMK5QAWZZDL342X01C0CX3FCC'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     'SOVG': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'OV'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;



                                                                         end;




                                                                                     if not mFind then begin
                                                                                          mquery:=mquery + ' "DocQueue_Code":"' +  'OV'  +'", ';
                                                                                           // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  'mskacel@lipoelastic.com'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  '2NI0000101'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  'SUPER00000'  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;

                                                                   end;




                                                                   // pr
                                                                   if mTypImportu='PR' then begin
                                                                              //mquery:=mquery + ' "input_document_clsid":"' +  'CDMK5QAWZZDL342X01C0CX3FCC'  +'", ';
                                                                              //mquery:=mquery + ' "output_document_clsid":"' +  'E03ZNUMDTCC4PDAUIEY1MBTJC0'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     'SDV': begin
                                                                                               mquery:=mquery + ' "input_document_clsid":"' +  'E03ZNUMDTCC4PDAUIEY1MBTJC0'  +'", ';
                                                                                               mquery:=mquery + ' "output_document_clsid":"' +  'E03ZNUMDTCC4PDAUIEY1MBTJC0'  +'", '+chr(10);
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'PVVM'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  'LIPOELASTIC a.s.'  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '01003'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'No'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;

                                                                                   end;
                                                                                     if not mFind then begin
                                                                                          mquery:=mquery + ' "input_document_clsid":"' +  'CDMK5QAWZZDL342X01C0CX3FCC'  +'", ';
                                                                                          mquery:=mquery + ' "output_document_clsid":"' +  'E03ZNUMDTCC4PDAUIEY1MBTJC0'  +'", '+chr(10);
                                                                                          mquery:=mquery + ' "DocQueue_Code":"' +  'PVVM'  +'", ';
                                                                                           // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '01003'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  '0'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;

                                                                   end;

                                                                   // dl
                                                                   if mTypImportu='DL' then begin
                                                                              mquery:=mquery + ' "input_document_clsid":"' +  '01CPMINJW3DL342X01C0CX3FCC'  +'", ';
                                                                              mquery:=mquery + ' "output_document_clsid":"' +  '050I5SAOS3DL3ACU03KIU0CLP4'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     '': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'DLVS'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'TRUE'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;
                                                                                   end;




                                                                                   if not mfind then begin
                                                                                   case copy(self.GetFieldValueAsString('Description'),1,4) of
                                                                                              'SOVB': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'SDPE'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' + '' +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'TRUE'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;
                                                                                             'SOVE': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'SDPI'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'TRUE'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;
                                                                                         end;

                                                                                     end;
                                                                                     if not mFind then begin
                                                                                         mquery:=mquery + ' "DocQueue_Code":"' +  'SDPI'  +'", ';
                                                                                          // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;

                                                                   end;

                                                                   // prev
                                                                   if mTypImportu='PRV' then begin
                                                                              mquery:=mquery + ' "input_document_clsid":"' +  '01CPMINJW3DL342X01C0CX3FCC'  +'", ';
                                                                              mquery:=mquery + ' "output_document_clsid":"' +  '0P0I5SAOS3DL3ACU03KIU0CLP4'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     '': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'XPT'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;
                                                                                   end;
                                                                                     if not mFind then begin
                                                                                           mquery:=mquery + ' "DocQueue_Code":"' +  'XPT'  +'", ';
                                                                                           // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;

                                                                   end;
                                                                   // prep
                                                                   if mTypImportu='PRP' then begin
                                                                              mquery:=mquery + ' "input_document_clsid":"' +  '0P0I5SAOS3DL3ACU03KIU0CLP4'  +'", ';
                                                                              mquery:=mquery + ' "output_document_clsid":"' +  'E03ZNUMDTCC4PDAUIEY1MBTJC0'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     '': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'YPT'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;
                                                                                   end;
                                                                                     if not mFind then begin
                                                                                         mquery:=mquery + ' "DocQueue_Code":"' +  'YPT'  +'", ';
                                                                                          // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;

                                                                   end;
                                                                   if mTypImportu='FV' then begin
                                                                              mquery:=mquery + ' "input_document_clsid":"' +  '01CPMINJW3DL342X01C0CX3FCC'  +'", ';
                                                                              mquery:=mquery + ' "output_document_clsid":"' +  'O3BDOKTWEFD13ACM03KIU0CLP4'  +'", '+chr(10);
                                                                              mfind:=false;
                                                                                   case self.GetFieldValueAsString('DocQueue_ID.CODE') of
                                                                                     '': begin
                                                                                               mquery:=mquery + ' "DocQueue_Code":"' +  'FVT'  +'", ';
                                                                                                // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                             end;
                                                                                   end;
                                                                                     if not mFind then begin
                                                                                          mquery:=mquery + ' "DocQueue_Code":"' +  'FVT'  +'", ';
                                                                                           // nastavení
                                                                                                    mquery:=mquery + ' "User":"' +  mUser  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Firm_Name":"' +  self.GetFieldValueAsString('Firm_ID.name')  +'", ';
                                                                                                    mquery:=mquery + ' "Store_Code":"' +  '22'  +'", ';
                                                                                                    mquery:=mquery + ' "Division_Code":"' +  'O'  +'", '+chr(10);
                                                                                                // volby
                                                                                                    mquery:=mquery + ' "ImportAllDocument":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Import":"' +  'A'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "WithPrices":"' +  'True'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Sales":"' +  'False'  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "ImportBatches":"' +  'True'  +'", ';
                                                                                                // reporting
                                                                                                    mquery:=mquery + ' "Email":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Report_ID":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Msg":"' +  ''  +'",'+chr(10);
                                                                                                // lazení
                                                                                                    mquery:=mquery + ' "StoreDocQueue_Code":"' +  ''  +'", ';
                                                                                                    mquery:=mquery + ' "DocumentType":"' +  ''  +'",'+chr(10);
                                                                                                    mquery:=mquery + ' "Debug":"' +  'False'  +'",'+chr(10);
                                                                                                 mfind:=true;
                                                                                     end;


                                                                   end;

                                                                              mquery:=mquery + ' "InputDocuments":["' +  ''  +'" ' + '],';
                                                                              mquery:=mquery + ' "SelectedHeader":"' +  ''  +'" ,';
                                                                              mquery:=mquery + ' "SelectedRows":["' +  ''  +'" ' + '],'+chr(10);

                                                                              mquery:=mquery + ' "AbraDocuments":[';


       finally
            result:=mquery;
       end;
end;










begin
end.