function ListToSQLIn(var AStringlist: TStringList):string; // vrátí tstringlist (marek, alex, martin)
var                                                        // jako string 'marek','alex','martin'
  mInText: String;
begin
  AStringlist.Delimiter:=',' ;
  AStringlist.StrictDelimiter:=True;

  mInText:=AStringlist.DelimitedText;
  mInText:=''''+NxSearchReplace(mInText,',',''',''',[srAll])+'''';

  Result:=mInText;
end;

function ListToDynSQL(var AStringlist: TStringList):string; // vrátí tstringlist (marek, alex, martin)
var                                                        // jako string 'marek';'alex';'martin;'
  mInText: String;
  i: Integer;
begin
  mInText:=';';
  for i:=0 to AStringlist.Count - 1 do begin
    mInText:=mInText+''''+AStringlist[i]+''''+',';
  end;

  SetLength(mInText, Length(mInText) -1);
  Result:=mInText;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string; AType: Integer) : String; // type 0 = report
const                                                                                         // type 1 = export
  cSQL0 = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
  cSQL1 = 'SELECT DataSource FROM Exports WHERE ID=''%s'' ';
var
  mList : TStringList;
  mSQL: String;
begin
  mList := TStringList.Create;
  try
    Result:='';
    if Atype = 0 then mSQL := cSQL0;
    if AType = 1 then mSQL := cSQL1;

    AOS.SQLSelect(Format(mSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function CharReplacement(var AInput: String): String;
var
  i: Integer;
begin
  Result := AInput;

  for i := 1 to Length(Result) do begin
    case Result[i] of
      '<': Result[i] := '(';
      '>': Result[i] := ')';
      ':': Result[i] := '-';
      '"': Result[i] := '''';
      '/': Result[i] := '-'; // ,
      '\': Result[i] := '-'; // ;
      '|': Result[i] := '-';
      '?': Result[i] := '-';
      '*': Result[i] := '-';
      '.': Result[i] := '-';
      ' ': Result[i] := '-';
      '#': Result[i] := '-';
      '+': Result[i] := '-';

      #0..#31: Result[i] := '-';
    end;
  end;

  while (Length(Result) > 0) and (Result[Length(Result)] in [' ', '.']) do
    Result[Length(Result)] := '-';
end;

function ObjectExists(AOS: TNxCustomObjectSpace; AID: String; AClsid: String):Boolean;
var
  mBO: TNxCustomBusinessObject;
begin
  Result:=False;
  try
    try
      mBO:=AOS.CreateObject(AClsid);
      mBO.Load(AID, nil);
      Result:=True;
    except
    end;
  finally
    mBO.Free;
  end;
end;

begin
end.
