var
  gProgressForm: TForm;

procedure ProgressInit(mSiteForm: TSiteForm; mCaption: string; mMaxValue: Integer);
  begin
    gProgressForm:= TForm.Create(mSiteForm.GetSiteAppForm);
    gProgressForm.BorderStyle:= bsToolWindow;
    gProgressForm.Position:= poScreenCenter;
    gProgressForm.ClientWidth:= 220;
    gProgressForm.ClientHeight:= 25;
    gProgressForm.Caption:= mCaption;

    with TProgressBar.Create(gProgressForm) do
      begin
        Parent:= gProgressForm;
        Left:= 2;
        Top:= gProgressForm.ClientHeight - Height - 2;
        Width:= gProgressForm.ClientWidth - 4;
        Name:= 'prgBar';
        Max:= mMaxValue
      end;

    gProgressForm.Show();
    Application.ProcessMessages();
  end;

procedure ProgressDispose;
  begin
    gProgressForm.Close();
  end;

procedure ProgressSetPos(mValue: Integer);
  begin
    TProgressBar(gProgressForm.FindChildControl('prgBar')).Position:= mValue + 1;
    TProgressBar(gProgressForm.FindChildControl('prgBar')).Repaint;
    gProgressForm.Refresh();
    gProgressForm.BringToFront();
    Application.ProcessMessages();
  end;

begin
end.