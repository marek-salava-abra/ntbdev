function fce(AHodnoty : TStrings; ANazev : string) : string;
Var
  i : integer;
begin
  for i := 0 to AHodnoty.Count -1 do begin
    if copy(AHodnoty.Strings[i], Pos('|', AHodnoty.Strings[i]) +1, Length(AHodnoty.Strings[i])) = ANazev then begin
      Result := Trim(copy(AHodnoty.Strings[i], 1, Pos('|', AHodnoty.Strings[i])- 1 ));
      exit;
    end;
  end;
end;


function ConvertUTF8toString(aString: String): String;
var
  mUnicodeBites: TBytes;
begin
  mUnicodeBites := TEncoding.CP852.GetBytes(aString);
  mUnicodeBites := TEncoding.Convert(mUnicodeBites,Encoding_cp852,Encoding_cpUTF_16);
  Result := TEncoding.Unicode.GetString(mUnicodeBites);
end;

begin
end.