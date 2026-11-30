uses 'eu.abra.masa.tomek.TemplateDoc.Lib';

function AddMultiButton(ASite: TSiteForm; AShowControl, AShowMenuItem: Boolean; AFunctions: TStrings;AName,ACaption, AHint, ACategory: String; AOnExecute: Pointer;AOnUpdate:Pointer=null): TMultiAction;
var
  mAction: TMultiAction;
  i: Integer;
begin
  Result := nil;
  if Assigned(ASite) then begin
    mAction := ASite.GetNewMultiAction;
    if Assigned(mAction) then begin
      mAction.ShowControl := AShowControl;
      mAction.ShowMenuItem := AShowMenuItem;
      mAction.Name := aName;
      mAction.Caption := ACaption;
      mAction.Hint := AHint;
      mAction.Items.AddStrings(AFunctions);
      mAction.Category := ACategory;
      mAction.OnExecuteItem:= AOnExecute;
      if AOnUpdate <> null then
        mAction.OnUpdate := AOnUpdate;
    end;
    Result := mAction;
  end;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}

procedure InitSite_Hook(Self: TSiteForm);
var
 mStr : TStringList;
begin
  mStr := TStringList.Create;
  try
    mStr.Add('&Šablonář');
   // mStr.Add('&Odešli Emailem');
   try
      if not NxIsEmptyOID(GetTemplateID(Self)) then begin
        AddMultiButton(Self,true,true,mStr,'actTempateDoc' ,'&Šablonář', 'Vyplnění word šablony', 'tabList,tabDetail', @actTempateDoc);


    end;
    except end;
  finally
    mStr.Free;
  end;
end;
begin
end.