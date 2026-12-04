const
  c_FormFonts=['Arial','Times New Roman'];
  sDoubleBuff=false; // pouzivat DoubleBuffering na formulari?
  cc_RollVATs_CLSID='KE4KIBA3Y3CL33N2010DELDFKK';
  cc_RollCurs_CLSID='C3XF0UG5UNCL33N2010DELDFKK';
  cc_GlobalSettings_CLSID='54UQK50OEKGOJBINOV1U5OYSGK';

var
  gStopLooking, gStopRollLookUp: Boolean;
  gContext: TNxContext;
  gApp: Variant;
  gLKID: TNxOID;
  gOrigText: String;
  gLastDel: Boolean;
  gLastDelPtr: integer;

function GetFloatDef(str:string;default:Extended=0):Extended;
begin
  Result:=StrToFloatDef(StringReplace(StringReplace(str,'.',',',[rfReplaceAll]),' ','',[rfReplaceAll]),default);
end;

function ter(cond:Boolean;valT,valF:String):String;
begin
  if cond then Result:=valT else Result:=valF;
end;

function GetFormFont(Default:string):string;
var
  i, i1: integer;
begin
  Result:=Default;
  for i:=0 to Length(c_FormFonts)-1 do begin
    for i1:=0 to Screen.Fonts.Count-1 do if UpperCase(c_FormFonts[i])=UpperCase(Screen.Fonts[i1]) then begin
      Result:=Screen.Fonts[i1];
      exit;
    end;
  end;
end;

function FindForm(Sender:TObject):TForm;
begin
  Result:=nil;
  if not(Sender is TComponent) then exit;
  while Assigned(Sender) do begin
    if Sender is TForm then break;
    Sender:=TComponent(Sender).Owner;
  end;
  Result:=TForm(Sender);
end;

procedure SiteObjects(lmSite: TSiteForm;list:TStrings);
begin
  list.Clear;
  if lmSite is TDynSiteForm then begin
    TDynSiteForm(lmSite).FillListWithSelectedRows(list);
    if (list.Count=0) and Assigned(TDynSiteForm(lmSite).CurrentObject) then begin
      list.Add(TDynSiteForm(lmSite).CurrentObject.OID);
    end;
  end;
  if lmSite is TBusRollSiteForm then begin
    TBusRollSiteForm(lmSite).FillListWithSelectedRows(list);
    if (list.Count=0) and Assigned(TBusRollSiteForm(lmSite).CurrentObject) then begin
      list.Add(TBusRollSiteForm(lmSite).CurrentObject.OID);
    end;
  end;
end;

function SiteEdit(lmSite: TSiteForm):Boolean;
begin
  Result:=false;
  if lmSite is TDynSiteForm then Result:=TDynSiteForm(lmSite).Edit;
  if lmSite is TBusRollSiteForm then Result:=TBusRollSiteForm(lmSite).Edit;
end;

procedure SiteRefresh(lmSite: TSiteForm);
begin
  if lmSite is TBusRollSiteForm then TBusRollSiteForm(lmSite).RefreshData;
  if lmSite is TDynSiteForm then TDynSiteForm(lmSite).RefreshData;
end;

// kvuli chybe pageControlu
procedure DummyImageIndex(Sender: TObject; TabIndex: Integer; var ImageIndex: Integer);
begin
end;

function MakePage(pgC:TPageControl;Caption, Name:string;BColor:TColor=0;vpage:Boolean=true):TTabSheet;
begin
  Result:=TTabSheet.Create(pgC);
  Result.PageControl:=pgC;
  if Name<>'' then Result.Name:=Name
  else Result.Name:='Tab'+IntToStr(Result.PageIndex);
  Result.DoubleBuffered:=true;
  Result.Caption:=Caption;
  Result.ParentShowHint:=false;
  Result.ShowHint:=true;
  Result.ControlStyle:=[csOpaque];
//  Result.ControlStyle:=Result.ControlStyle+[csOpaque];
  if BColor<>0 then Result.Brush.Color:=BColor;
  Result.Hint:=Caption+' [F'+IntToStr(Result.PageIndex+4)+']';
  if not(vpage) then Result.TabVisible:=false;
end;

function CreateSel(parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string):TComboBox;
begin
  Result:=CreateSelP(parent,parent,Left,Top,Width,Name,Text,Hint);
end;

function CreateSelP(owner,parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string):TComboBox;
begin
  Result:=TComboBox.Create(owner);
  Result.Parent:=parent;
  Result.Name:=Name;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Width:=Width;
  Result.Style:=csDropDownList;
  Result.Items.CommaText:=Text;
  Result.ItemIndex:=0;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.DoubleBuffered:=sDoubleBuff;
  Result.Hint:=Hint;
end;

function CreateGroup(parent:TWinControl;Left,Top,Width,Height:integer;Name,Caption,Hint:string):TGroupBox;
begin
  Result:=CreateGroupP(parent,parent,Left,Top,Width,Height,Name,Caption,Hint);
end;

function CreateGroupP(owner,parent:TWinControl;Left,Top,Width,Height:integer;Name,Caption,Hint:string):TGroupBox;
begin
  Result:=TGroupBox.Create(owner);
  Result.Parent:=parent;
  Result.Name:=Name;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Width:=Width;
  Result.Height:=Height;
  Result.Caption:=Caption;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.DoubleBuffered:=sDoubleBuff;
  Result.Hint:=Hint;
end;

function CreateNumEdit(parent:TWinControl;Left,Top,Width:integer;Name:string;Value:Extended;Hint:string;precision:integer):TNumEdit;
begin
  Result:=CreateNumEditP(parent,parent,Left,Top,Width,Name,Value,Hint,precision);
end;

function CreateNumEditP(owner,parent:TWinControl;Left,Top,Width:integer;Name:string;Value:Extended;Hint:string;precision:integer):TNumEdit;
begin
  Result:=TNumEdit.Create(owner);
  Result.Parent:=parent;
  Result.Name:=Name;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Width:=Width;
  Result.HasButton:=true;
  Result.HasButton:=false;
  Result.DecimalPlaces:=precision;
  Result.Value:=Value;
  Result.Alignment:=taLeftJustify;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.DoubleBuffered:=sDoubleBuff;
  Result.Hint:=Hint;
end;

function CreateDateEdit(parent:TWinControl;Left,Top,Width:integer;Name:string;Value:TDateTime;Hint:string):TDateEdit;
begin
  Result:=CreateDateEditP(parent,parent,Left,Top,Width,Name,Value,Hint);
end;

function CreateDateEditP(owner,parent:TWinControl;Left,Top,Width:integer;Name:string;Value:TDateTime;Hint:string):TDateEdit;
begin
  Result:=TDateEdit.Create(owner);
  Result.Parent:=parent;
  Result.Name:=Name;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Width:=Width;
  Result.Date:=Value;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.DoubleBuffered:=false;//sDoubleBuff;
  Result.Hint:=Hint;
  Result.OnKeyDown:=@OnDateKeyDown;
end;

procedure OnDateKeyDown(Sender: TDateEdit; var Key: Word; Shift: TShiftState);
var
  aDate: TDateTime;
  i: integer;
begin
  if Key in [VK_DOWN,VK_UP] then begin
    i:=1;if Key=VK_DOWN then i:=-1;
    aDate:=Sender.Date;
    if aDate<1 then aDate:=Date;
    if ssCtrl in Shift then aDate:=IncYear(aDate,i)
    else if ssShift in Shift then aDate:=IncMonth(aDate,i)
    else aDate:=aDate+i;
    Sender.Date:=aDate;
  end;
end;

function CreateLabel(parent:TWinControl;Left,Top:integer;Name,Caption:string):TLabel;
begin
  Result:=CreateLabelP(parent,parent,Left,Top,Name,Caption);
end;

function CreateLabelP(owner, parent:TWinControl;Left,Top:integer;Name,Caption:string):TLabel;
begin
  Result:=TLabel.Create(owner);
  Result.Parent:=parent;
  Result.Name:=Name;
  Result.Caption:=Caption;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Visible:=false;
  Result.Visible:=true;
  Result.Transparent:=true;
end;

function CreateButton(parent:TWinControl;Left,Top:integer;Name,Caption,Hint:string):TButton;
begin
  Result:=CreateButtonP(parent,parent,Left,Top,Name,Caption,Hint);
end;

function CreateButtonP(owner, parent:TWinControl;Left,Top:integer;Name,Caption,Hint:string):TButton;
begin
  Result:=TButton.Create(owner);
  Result.Parent:=parent;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Name:=Name;
  Result.Width:=70;
  Result.DoubleBuffered:=false;
//  Result.DoubleBuffered:=sDoubleBuff;
  Result.Caption:=Caption;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.Hint:=Hint;
end;

function CreateCheck(parent:TWinControl;Left,Top,Width:integer;Name,Caption,Hint:string):TCheckBox;
begin
  Result:=CreateCheckP(parent,parent,Left,Top,Width,Name,Caption,Hint);
end;

function CreateCheckP(owner, parent:TWinControl;Left,Top,Width:integer;Name,Caption,Hint:string):TCheckBox;
begin
  Result:=TCheckBox.Create(owner);
  Result.Parent:=parent;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Name:=Name;
  Result.Width:=Width;
  Result.DoubleBuffered:=sDoubleBuff;
  Result.Caption:=Caption;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.Hint:=Hint;
end;

function CreateEdit(parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string):TEdit;
begin
  Result:=CreateEditP(parent, parent,Left,Top,Width,Name,Text,Hint);
end;

function CreateEditP(owner, parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string):TEdit;
begin
  Result:=TEdit.Create(owner);
  Result.Parent:=parent;
  Result.Name:=Name;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Width:=Width;
  Result.Text:=Text;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.DoubleBuffered:=sDoubleBuff;
  Result.Hint:=Hint;
end;

function GetLookUps(c:TObject):TStringList;
begin
  Result:=TStringList(GlobParams.ParamAsInteger('glLookUps'+IntToStr(ObjToInt(FindForm(c))),0));
  if not(Assigned(Result)) then begin
    Result:=TStringList.Create;
    gStopLooking:=false;
    gStopRollLookUp:=false;
    GlobParams.GetOrCreateParam(dtInteger,'glLookUps'+IntToStr(ObjToInt(FindForm(c)))).AsInteger:=ObjToInt(Result);
  end;
end;

function CreateEditLookUp(parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string;
                          prefix,LookUpField,RollCLSID,tableName:string;canHidden:Boolean;
                          mustExists:Boolean=true;WHERE:string='';Params:string='';
                          SortField:string=''):TEdit;
begin
  Result:=CreateEditLookUpP(parent,parent,Left,Top,Width,Name,Text,Hint,prefix,LookUpField,RollCLSID,tableName
    ,canHidden,mustExists,Params,SortField);
end;

function CreateEditLookUpP(owner,parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string;
                          prefix,LookUpField,RollCLSID,tableName:string;canHidden:Boolean;
                          mustExists:Boolean=true;WHERE:string='';Params:string='';
                          SortField:string=''):TEdit;
var
  BSel: TButton;
  list, gLookUps: TStringList;
  bW, i: integer;
  fieldName: string;
begin
  bW:=16;
  Result:=CreateEditP(owner,parent,Left,Top,Width-bW,Name,Text,Hint);
  Result.OnChange:=@RollLookUp;
  Result.OnKeyDown:=@LookUpKeyDown;
  Result.OnExit:=@LookUpExit;
  Result.OnEnter:=@LookUpEnter;
  BSel:=CreateButtonP(Result,parent,Left+Width-bW,Top,'Sel'+Name,'...','Výběr položky z číselníku');
  BSel.Height:=Result.Height-1;
  BSel.Width:=bW;
  BSel.OnClick:=@ShowRoll;
  BSel.TabStop:=false;
  gLookUps:=GetLookUps(parent);

  list:=TStringList.Create;
  try
    list.CommaText:=LookUpField;
    fieldName:='';
    if list.Count>0 then fieldName:=list[0];
    list.Clear;

    i:=gLookUps.IndexOfObject(Result);
    if i>0 then gLookUps.Delete(i);

    i:=gLookUps.IndexOfObject(BSel);
    if i>0 then gLookUps.Delete(i);

    list.Add(RollCLSID);
    list.Add(prefix);
    list.Add(LookUpField);
    list.Add(IntToStr(ObjToInt(Result)));
    list.Add(tableName);
    if canHidden then list.Add('A') else list.Add('N');
    if mustExists then list.Add('A') else list.Add('N');
    list.Add(WHERE);
    list.Add(Params);
    if SortField='' then SortField:=fieldName;
    if copy(SortField,1,1) in ['*','#'] then SortField:=copy(SortField,2,length(SortField));
    list.Add(SortField);
    gLookUps.AddObject(list.CommaText,BSel);
    list[3]:=IntToStr(ObjToInt(BSel));
    gLookUps.AddObject(list.CommaText,Result);
  finally
    list.Free;
  end;
end;

function CreateComboLookUp(parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string;
                          prefix,LookUpField,RollCLSID,tableName:string;canHidden:Boolean;
                          mustExists:Boolean=true;WHERE:string='';Params:string='';Prefill:Boolean=false;
                          SortField:string=''):TComboBox;
begin
  Result:=CreateComboLookUpP(parent,parent,Left,Top,Width,Name,Text,Hint,prefix,LookUpField,RollCLSID,tableName
    ,canHidden,mustExists,WHERE,Params,Prefill,SortField);
end;

function CreateComboLookUpP(owner,parent:TWinControl;Left,Top,Width:integer;Name,Text,Hint:string;
                            prefix,LookUpField,RollCLSID,tableName:string;canHidden:Boolean;
                            mustExists:Boolean=true;WHERE:string='';Params:string='';Prefill:Boolean=false;
                            SortField:string=''):TComboBox;
var
  BSel: TButton;
  list, gLookUps: TStringList;
  bW, i: integer;
  fieldName: string;
begin
  bW:=16;
  Result:=CreateSelP(owner,parent,Left,Top,Width-bW,Name,Text,Hint);
  Result.Style:=csDropDown;

  list:=TStringList.Create;
  try
    list.CommaText:=LookUpField;
    fieldName:='';
    if list.Count>0 then fieldName:=list[0];
  finally
    list.Free;
  end;

  if Prefill and (fieldName<>'') then RefillCombo(Result,tableName,fieldName,canHidden,WHERE);

  Result.OnChange:=@RollLookUp;
  Result.OnKeyDown:=@LookUpKeyDown;
  Result.OnExit:=@LookUpExit;
  Result.OnEnter:=@LookUpEnter;
  BSel:=CreateButtonP(Result,parent,Left+Width-bW,Top,'Sel'+Name,'...','Výběr položky z číselníku');
  BSel.Height:=Result.Height-1;
  BSel.Width:=bW;
  BSel.OnClick:=@ShowRoll;
  BSel.TabStop:=false;
  gLookUps:=GetLookUps(parent);

  list:=TStringList.Create;
  try
    i:=gLookUps.IndexOfObject(Result);
    if i>0 then gLookUps.Delete(i);

    i:=gLookUps.IndexOfObject(BSel);
    if i>0 then gLookUps.Delete(i);

    list.Add(RollCLSID);
    list.Add(prefix);
    list.Add(LookUpField);
    list.Add(IntToStr(ObjToInt(Result)));
    list.Add(tableName);
    if canHidden then list.Add('A') else list.Add('N');
    if mustExists then list.Add('A') else list.Add('N');
    list.Add(WHERE);
    list.Add(Params);
    if SortField='' then SortField:=fieldName;
    if copy(SortField,1,1) in ['*','#'] then SortField:=copy(SortField,2,length(SortField));
    list.Add(SortField);
    gLookUps.AddObject(list.CommaText,BSel);
    list[3]:=IntToStr(ObjToInt(BSel));
    gLookUps.AddObject(list.CommaText,Result);
  finally
    list.Free;
  end;
end;

procedure SetComboItem(comb:TComboBox);
begin
  try
    comb.Perform($0111 {WM_COMMAND},5 shl 16+0,comb.Handle);
    gStopLooking:=true;
    comb.Perform($0111 {WM_COMMAND},5 shl 16+0,comb.Handle);
  finally
    gStopLooking:=false;
  end;
end;

procedure RefillComboSet(comb:TComboBox;NewWHERE:string='DoNotSet';NewParams:string='DoNotSet');
var
  i: integer;
  list, pars, gLookUps: TStringList;
  text: string;
begin
  gLookUps:=GetLookUps(comb);
  i:=gLookUps.IndexOfObject(comb);
  if i<0 then exit;

  text:=comb.Text;
  list:=TStringList.Create;
  pars:=TStringList.Create;
  try
    pars.CommaText:=gLookUps[i];
    list.CommaText:=pars[2];
    if NewWHERE='DoNotSet' then NewWHERE:=pars[7];
    if NewParams='DoNotSet' then NewParams:=pars[8];
    RefillCombo(comb,pars[4],list[0],pars[5]='A',NewWHERE,pars[9]);
    pars[7]:=NewWHERE;
    pars[8]:=NewParams;
    gLookUps[i]:=pars.CommaText;
    i:=gLookUps.IndexOfObject(IntToObj(StrToInt(pars[3])));
    if i>=0 then begin
      pars.CommaText:=gLookUps[i];
      pars[7]:=NewWHERE;
      pars[8]:=NewParams;
      gLookUps[i]:=pars.CommaText;
    end;
    i:=comb.Items.IndexOf(text);
    if i>=0 then comb.ItemIndex:=i
    else comb.Text:='';
    SetComboItem(comb);
  finally
    list.Free;
    pars.Free;
  end;
end;

procedure RefillCombo(comb:TComboBox;tablename,fieldName:string;canHidden:Boolean;WHERE:string;SortField:string='');
var
  list, pars: TStringList;
  str: string;
  i: integer;
  isCIS, isNum: Boolean;
begin
  comb.Items.Clear;
  list:=TStringList.Create;
  pars:=TStringList.Create;
  pars.Delimiter:=';';
  pars.QuoteChar:='"';
  try
    isCIS:=copy(fieldName,1,1)='*';
    isNum:=copy(fieldName,1,1)='#';
    if isNum or isCIS then fieldName:=copy(fieldName,2,length(fieldName));

    str:='';
    if canHidden then str:=' AND A.Hidden=''N''';
    i:=pos(' ',tablename);
    if i>0 then begin
      str:=str+' AND A.CLSID='+QuotedStr(trim(copy(tablename,i+1,length(tablename))));
      tablename:=trim(copy(tablename,1,i-1));
    end;
    if WHERE<>'' then str:=str+' AND ('+WHERE+')';

    if SortField='' then SortField:=fieldName;
    gContext.SQLSelect('SELECT A.'+fieldName+' FROM '+tablename
      +' A WHERE A.'+fieldName+' IS NOT NULL'+ter(isNum,'',' AND A.'+fieldName+'<>'' ''')+str
      +' ORDER BY A.'+SortField,list);
    for i:=0 to list.Count-1 do begin
      pars.DelimitedText:=list[i];
      comb.Items.Add(pars[0]);
    end;
  finally
    pars.Free;
    list.Free;
  end;
end;

// ulozme si puvodni text
procedure LookUpEnter(Sender:TWinControl);
begin
  if Sender is TEdit then gOrigText:=TEdit(Sender).Text;
  if Sender is TComboBox then gOrigText:=TComboBox(Sender).Text;
end;

// kontrola slova ke konci
procedure LookUpExit(Sender:TWinControl);
var
  text, aText, id: string;
  len, i, lfld: integer;
  pars, llist, gLookUps: TStringList;
  Roll: Variant;
  change: Boolean;
begin
  if gStopLooking then exit;
  if not(Sender is TEdit) and not(Sender is TComboBox) then exit;
//  gLKID:='';
  gLookUps:=GetLookUps(Sender);
  i:=gLookUps.IndexOfObject(Sender);
  if i<0 then exit;

  if Sender is TEdit then text:=TEdit(Sender).Text;
  if Sender is TComboBox then text:=TComboBox(Sender).Text;
  aText:=text;

  pars:=TStringList.Create;
  llist:=TStringList.Create;
  try
    pars.CommaText:=gLookUps[i];
    change:=true;
    if pars[6]='A' then begin
      if (gLKID='') and (text<>'') then begin
        if Sender is TEdit then TEdit(Sender).Text:=gOrigText;
        if Sender is TComboBox then begin
          TComboBox(Sender).Text:=gOrigText;
          TComboBox(Sender).Perform($0111 {WM_COMMAND},5 shl 16+0,Sender.Handle);
        end;
        aText:=gOrigText;
        change:=false;
      end;
      if (gLKID<>'') and (text=gOrigText) then change:=false;
    end else begin
      change:=text<>gOrigText;
    end;

    if change then begin
      gStopRollLookUp:=true;
      try
        if text=aText then begin
          if aText='' then aText:='x' else aText:='';
          if Sender is TEdit then TEdit(Sender).Text:=aText;
          if Sender is TComboBox then TComboBox(Sender).Text:=aText;
        end;
        gStopLooking:=true;
        if Sender is TEdit then TEdit(Sender).Text:=text;
        if Sender is TComboBox then begin
          TComboBox(Sender).Text:=text;
          TComboBox(Sender).Perform($0111 {WM_COMMAND},5 shl 16+0,Sender.Handle);
        end;
        aText:=text;
      finally
        gStopLooking:=false;
        gStopRollLookUp:=false;
      end;
    end;
  finally
    llist.Free;
    pars.Free;
  end;
end;

// prubezne dohledavani slova
procedure RollLookUp(Sender:TWinControl);
var
  text, id: string;
  len, i, lfld, lastSel: integer;
  list, pars, llist, gLookUps: TStringList;
  Roll: Variant;
begin
  if gStopLooking then exit;
  if gStopRollLookUp then exit;
  if not(Sender is TEdit) and not(Sender is TComboBox) then exit;
  gLKID:='';
  gLookUps:=GetLookUps(Sender);
  i:=gLookUps.IndexOfObject(Sender);
  if i<0 then exit;

  if (gLastDelPtr=ObjToInt(Sender)) and gLastDel then begin
    gLKID:='';
    gLastDel:=false;
    exit;
  end;

  if Sender is TEdit then text:=TEdit(Sender).Text;
  if Sender is TComboBox then text:=TComboBox(Sender).Text;
  if text='' then exit;
  len:=length(text);
  if Sender is TEdit then lastSel:=TEdit(Sender).SelStart;
  if Sender is TComboBox then lastSel:=TComboBox(Sender).SelStart;

  pars:=TStringList.Create;
//  list:=TStringList.Create;
  llist:=TStringList.Create;
  try
{    list.Delimiter:=';';
    list.QuoteChar:='"'; }
    pars.CommaText:=gLookUps[i];
    if length(pars[1])>0 then begin
      if UpperCase(copy(text,1,length(pars[1])))<>UpperCase(pars[1]) then exit;
      text:=copy(text,length(pars[1])+1,length(text));
      if text='' then exit;
    end;

    Roll:=gApp.getRoll(pars[0],0);
    SetParamWHERE(Roll,pars[4],pars[5]='A',pars[7],pars[8]);

    llist.CommaText:=pars[2];
    for lfld:=0 to llist.Count-1 do begin
      id:=FindByPart(pars[4],llist[lfld],text,pars[5]='A',pars[7]);
      if id<>'' then break;
    end;
    if id='' then exit;
    gLKID:=id;
    text:=pars[1]+Roll.LookUp2(id,getLookUpField(llist[lfld]));
{      globContext.SQLSelect('SELECT '+pars[2]+' FROM '+pars[4]+' WHERE ID='+QuotedStr(id),list);
    if list.Count=0 then exit;
    list.DelimitedText:=list[0];
    text:=list[0];}
  finally
    llist.Free;
//    list.Free;
    pars.Free;
  end;

  if Sender is TEdit then TEdit(Sender).Text:=text;
  if Sender is TComboBox then TComboBox(Sender).Text:=text;
  if len<length(text) then begin
    if Sender is TEdit then TEdit(Sender).SelStart:=len;
    if Sender is TComboBox then TComboBox(Sender).SelStart:=len;

    if Sender is TEdit then TEdit(Sender).SelLength:=length(text)-len;
    if Sender is TComboBox then TComboBox(Sender).SelLength:=length(text)-len;
  end else begin
    if Sender is TEdit then TEdit(Sender).SelLength:=0;
    if Sender is TComboBox then TComboBox(Sender).SelLength:=0;

    if Sender is TEdit then TEdit(Sender).SelStart:=min(lastSel,length(text)+1);
    if Sender is TComboBox then TComboBox(Sender).SelStart:=min(lastSel,length(text)+1);
  end;
end;

function getLookUpField(str: string):string;
begin
  if copy(str,1,1) in ['*','#'] then Result:=copy(str,2,length(str)) else Result:=str;
end;

function FindByPart(tablename,fieldName,text:string;canHidden:Boolean;WHERE:string):string;
var
  list: TStringList;
  str, fieldNameN: string;
  i: integer;
  isCIS, isNum: Boolean;
begin
  Result:='';
  fieldNameN:='A.'+fieldName;
  list:=TStringList.Create;
  try
    isCIS:=copy(fieldName,1,1)='*';
    isNum:=copy(fieldName,1,1)='#';
    if isNum then begin
      fieldName:=copy(fieldName,2,length(fieldName));
      fieldNameN:=fieldName;
    end;
    if isCIS then begin
      fieldName:=copy(fieldName,2,length(fieldName));
      fieldNameN:='UPPER(A.'+fieldName+')';
      text:=AnsiUpperCase(text);
    end;

    text:=StringReplace(text,'\','\\',[rfReplaceAll]);
    text:=StringReplace(text,'_','\_',[rfReplaceAll]);
    text:=StringReplace(text,'%','\%',[rfReplaceAll]);
    str:='';
    if canHidden then str:=' AND A.Hidden=''N''';
    i:=pos(' ',tablename);
    if i>0 then begin
      str:=str+' AND A.CLSID='+QuotedStr(trim(copy(tablename,i+1,length(tablename))));
      tablename:=trim(copy(tablename,1,i-1));
    end;
    if WHERE<>'' then str:=str+' AND ('+WHERE+')';

    gContext.SQLSelect('SELECT A.ID FROM '+tablename
      +' A WHERE '+fieldNameN+' LIKE '+QuotedStr(text+'%')+' ESCAPE ''\'''+str+' ORDER BY A.'+fieldName,list);
    if list.Count>0 then Result:=list[0];
  finally
    list.Free;
  end;
end;

procedure SetParamWHERE(Roll:Variant;tablename:string;canHidden:Boolean;WHERE,Params:string);
var
  list: TStringList;
  str: string;
  i: integer;
  isCIS: Boolean;
begin
  Roll.Params.Clear;
  list:=TStringList.Create;
  try
    if Params<>'WHERE' then begin
      if Params<>'' then list.CommaText:=Params;
      for i:=0 to list.Count-1 do Roll.Params.Add(list[i]);
    end else begin
      str:='';
      if canHidden then str:=' AND A.Hidden=''N''';
      i:=pos(' ',tablename);
      if i>0 then begin
        str:=str+' AND A.CLSID='+QuotedStr(trim(copy(tablename,i+1,length(tablename))));
        tablename:=trim(copy(tablename,1,i-1));
      end;
      if WHERE<>'' then str:=str+' AND ('+WHERE+')';
      if str<>'' then str:=' WHERE'+copy(str,5,length(str));

      gContext.SQLSelect('SELECT A.ID FROM '+tablename+' A'+str,list);
      str:='';
      for i:=0 to list.Count-1 do str:=str+','+list[i];
      Roll.Params.Add('_Allowed='+copy(str,2,length(str)));
    end;
  finally
    list.Free;
  end;
end;

function isUnique(tablename,fieldName,text:string;canHidden:Boolean;WHERE:string):Boolean;
var
  list: TStringList;
  str: string;
  i: integer;
  isCIS, isNum: Boolean;
begin
  Result:=false;
  list:=TStringList.Create;
  try
    str:='';
    if canHidden then str:=' AND A.Hidden=''N''';
    isCIS:=copy(fieldName,1,1)='*';
    isNum:=copy(fieldName,1,1)='#';
    if isNum then fieldName:=copy(fieldName,2,length(fieldName));
    if isCIS then begin
      fieldName:='UPPER(A.'+copy(fieldName,2,length(fieldName))+')';
      text:=AnsiUpperCase(text);
    end else fieldName:='A.'+fieldName;

    i:=pos(' ',tablename);
    if i>0 then begin
      str:=str+' AND A.CLSID='+QuotedStr(trim(copy(tablename,i+1,length(tablename))));
      tablename:=trim(copy(tablename,1,i-1));
    end;
    if WHERE<>'' then str:=str+' AND ('+WHERE+')';

    {if not(isNum) then }text:=QuotedStr(text);
    gContext.SQLSelect('SELECT A.ID FROM '+tablename+' A WHERE '+fieldName+'='+text+str,list);
    Result:=list.Count=1;
  finally
    list.Free;
  end;
end;

// zobrazi ciselnik resitelu
procedure ShowRoll(Sender:TObject);
var
  id, text: string;
  llist, list, pars, gLookUps: TStringList;
  Roll: Variant;
  i, lfld: integer;
  edit: TWinControl;
begin
  if not(Sender is TButton) then exit;
  gLookUps:=GetLookUps(Sender);
  i:=gLookUps.IndexOfObject(Sender);
  if i<0 then exit;

  pars:=TStringList.Create;
  llist:=TStringList.Create;
  try
    pars.CommaText:=gLookUps[i];
    edit:=TEdit(IntToObj(StrToIntDef(pars[3],0)));
    if not(Assigned(edit)) then exit;
    if edit is TEdit then text:=TEdit(edit).Text;
    if edit is TComboBox then text:=TComboBox(edit).Text;

    if length(pars[1])>0 then begin
      if UpperCase(copy(text,1,length(pars[1])))<>UpperCase(pars[1]) then text:=''
      else text:=copy(text,length(pars[1])+1,length(text));
    end;

    Roll:=gApp.getRoll(pars[0],0);
    SetParamWHERE(Roll,pars[4],pars[5]='A',pars[7],pars[8]);

    llist.CommaText:=pars[2];
    id:='';
    if text<>'' then begin
      for lfld:=0 to llist.Count-1 do begin
        id:=FindByPart(pars[4],llist[lfld],text,pars[5]='A',pars[7]);
//        id:=Roll.Find2(llist[lfld],text,'');
        if id<>'' then break;
      end;
    end;

//      if id='' then exit;
    id:=Roll.SelectDialog2(true,id);
    if edit.Owner is TForm then TForm(edit.Owner).Invalidate;
    if id='' then exit;
    gLKID:=id;
    text:='';
    for lfld:=0 to llist.Count-1 do begin
      text:=Roll.LookUp2(id,getLookUpField(llist[lfld]));
      if trim(text)='' then continue;
      if not(isUnique(pars[4],llist[lfld],text,pars[5]='A',pars[7])) then continue;
      try
        gStopLooking:=true;
        gOrigText:=pars[1]+text;
        if edit is TEdit then TEdit(edit).Text:=pars[1]+text;
        if edit is TComboBox then begin
          TComboBox(edit).Text:=pars[1]+text;
          TComboBox(edit).Perform($0111 {WM_COMMAND},5 shl 16+0,edit.Handle);
//        edit.OnChange(edit);
        end;
      finally
        gStopLooking:=false;
      end;
      exit;
    end;

    // nenalezeno unikatni, najdem aspon neco
    for lfld:=llist.Count-1 downto 0 do begin
      text:=Roll.LookUp2(id,getLookUpField(llist[lfld]));
      if trim(text)='' then continue;
      try
        gStopLooking:=true;
        gOrigText:=pars[1]+text;
        if edit is TEdit then TEdit(edit).Text:=pars[1]+text;
        if edit is TComboBox then TComboBox(edit).Text:=pars[1]+text;
//        edit.OnChange(edit);
      finally
        gStopLooking:=false;
      end;
      exit;
    end;

  finally
    llist.Free;
    pars.Free;
  end;
end;

procedure LookUpKeyDown(Sender: TWinControl; var Key: Word; Shift: TShiftState);
var
  i, selLen: integer;
  pars, gLookUps: TStringList;
  but: TButton;
begin
  if not(Sender is TEdit) and not(Sender is TComboBox) then exit;
  gLastDel:=false;
  if Sender is TEdit then selLen:=TEdit(Sender).SelLength;
  if Sender is TComboBox then selLen:=TComboBox(Sender).SelLength;

  if (Key in [VK_DELETE]) and (selLen>0) then begin
    gLastDel:=true;
    gLastDelPtr:=ObjToInt(Sender);
  end;
  if Key in [VK_BACK] then begin
    gLastDel:=true;
    gLastDelPtr:=ObjToInt(Sender);
  end;
  if (Key=VK_DOWN) and (ssAlt in Shift) then begin
    gLookUps:=GetLookUps(Sender);
    i:=gLookUps.IndexOfObject(Sender);
    if i<0 then exit;

    pars:=TStringList.Create;
    try
      pars.CommaText:=gLookUps[i];
      but:=TButton(IntToObj(StrToIntDef(pars[3],0)));
      if but.Visible and but.Enabled then but.Click
      else ShowRoll(but);
    finally
      pars.Free;
    end;
  end;
end;

// multitlacitko, vybrana volba bude ulozena v Tag tlacitka
function CreateMultiButton(parent:TWinControl;Left,Top,Width:integer;Name,Caption,Text,Hint:string):TButton;
begin
  Result:=CreateMultiButtonP(parent,parent,Left,Top,Width,Name,Caption,Text,Hint);
end;

function CreateMultiButtonP(owner, parent:TWinControl;Left,Top,Width:integer;Name,Caption,Text,Hint:string):TButton;
var
  menu: TPopupMenu;
  list: TStringList;
  item: TMenuItem;
  i: integer;
  SB: TSpeedButton;
begin
  Result:=TButton.Create(owner);
  Result.Parent:=parent;
  Result.Left:=Left;
  Result.Top:=Top;
  Result.Name:=Name;
  Result.Width:=Width;
  Result.DoubleBuffered:=false;
//  Result.DoubleBuffered:=sDoubleBuff;
  Result.ParentShowHint:=false;
  Result.ShowHint:=Hint<>'';
  Result.Hint:=Hint;

  list:=TStringList.Create;
  list.CommaText:=Text;
  if Caption='' then Result.Caption:=list[0]
  else Result.Caption:=Caption;
  menu:=TPopupMenu.Create(Result);
  menu.OwnerDraw:=true;
  for i:=0 to list.Count-1 do begin
    item:=TMenuItem.Create(menu);
    item.Caption:=list[i];
    item.Tag:=i;
    item.OnClick:=@MultiMenuClick;
    if i=0 then item.Default:=true;
    menu.Items.Add(item);
  end;
  Result.PopupMenu:=menu;
  list.Free;
  SB:=TSpeedButton.Create(Result);
  SB.Parent:=parent;
  SB.Width:=12;
  SB.Height:=Result.Height;
  SB.Top:=Result.Top;
  SB.Left:=Result.Width+Result.Left;
  SB.Name:='SpeedB';
//  if Result.Name<>'' then SB.Name:='Speed'+Result.Name;
  SB.DropDownMenu:=menu;
end;

procedure MultiButtonReset(but:TButton;Caption,Text:string);
var
  menu: TPopupMenu;
  list: TStringList;
  item: TMenuItem;
  i: integer;
  SB: TSpeedButton;
begin
  list:=TStringList.Create;
  list.CommaText:=Text;
  if Caption='' then but.Caption:=list[0]
  else but.Caption:=Caption;
  SB:=nil;
  for i:=0 to but.ComponentCount-1 do if but.Components[i] is TSpeedButton then begin
    SB:=TSpeedButton(but.Components[i]);
    break;
  end;
  if not(Assigned(SB)) then exit;
  menu:=SB.DropDownMenu;

  for i:=menu.Items.Count-1 downto 0 do begin
    item:=menu.Items[i];
    menu.Items.Delete(i);
    item.Free;
  end;

  for i:=0 to list.Count-1 do begin
    item:=TMenuItem.Create(menu);
    item.Caption:=list[i];
    item.Tag:=i;
    item.OnClick:=@MultiMenuClick;
    if i=0 then item.Default:=true;
    menu.Items.Add(item);
  end;
  list.Free;
end;

procedure MultiMenuClick(Sender: TMenuItem);
var
  p: TButton;
  c: TComponent;
  i: integer;
begin
  c:=TPopupMenu(Sender.GetParentMenu).PopupComponent;
  if c is TSpeedButton then p:=TButton(TSpeedButton(c).Owner)
  else if c is TButton then p:=TButton(c)
  else exit;
  p.Tag:=Sender.Tag;
  try
    p.Click;
  finally
    p.Tag:=0;
  end;
end;

function GetGlobalSettingsDef(OS:TNxCustomObjectSpace; pcFieldName, default: String=''):string;
var
  list: TStringList;
begin
  Result:=default;
  list:=TStringList.Create;
  try
    OS.SQLSelect('SELECT UD.StringFieldValue FROM UserData UD JOIN UserFieldDefs UFD ON UD.CLSID = UFD.CLSID'
      +' JOIN UserFieldDefs2 UFD2 ON UFD.ID = UFD2.Parent_ID AND UD.FieldCode=UFD2.FieldCode'
      +' WHERE UFD.CLSID='+QuotedStr(cc_GlobalSettings_CLSID)+' AND UFD2.FieldName='+QuotedStr(pcFieldName),list);
    if list.Count>0 then
    begin
      list.Delimiter:=';';
      list.QuoteChar:='"';
      list.DelimitedText:=list[0];
      Result:=list[0];
    end;
  finally
    list.Free;
  end;
end;

begin
end.