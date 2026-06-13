object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'Json4D - Form Usage Sample'
  ClientHeight = 600
  ClientWidth = 1000
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object splMain: TSplitter
    Left = 497
    Top = 89
    Height = 487
  end
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 1000
    Height = 89
    Align = alTop
    BevelOuter = bvNone
    ShowCaption = False
    TabOrder = 0
    object pnlButtons: TPanel
      Left = 0
      Top = 0
      Width = 1000
      Height = 57
      Align = alTop
      BevelOuter = bvNone
      ShowCaption = False
      TabOrder = 0
      object btnSample: TButton
        Left = 10
        Top = 14
        Width = 105
        Height = 30
        Caption = 'JSON de Exemplo'
        TabOrder = 0
        OnClick = btnSampleClick
      end
      object btnParse: TButton
        Left = 121
        Top = 14
        Width = 80
        Height = 30
        Caption = 'Parse'
        TabOrder = 1
        OnClick = btnParseClick
      end
      object btnPretty: TButton
        Left = 207
        Top = 14
        Width = 80
        Height = 30
        Caption = 'Pretty'
        TabOrder = 2
        OnClick = btnPrettyClick
      end
      object btnCompact: TButton
        Left = 293
        Top = 14
        Width = 80
        Height = 30
        Caption = 'Compact'
        TabOrder = 3
        OnClick = btnCompactClick
      end
      object btnReadValues: TButton
        Left = 379
        Top = 14
        Width = 110
        Height = 30
        Caption = 'Ler Valores'
        TabOrder = 4
        OnClick = btnReadValuesClick
      end
      object btnBuilder: TButton
        Left = 495
        Top = 14
        Width = 130
        Height = 30
        Caption = 'Construir (Fluent)'
        TabOrder = 5
        OnClick = btnBuilderClick
      end
      object btnClear: TButton
        Left = 631
        Top = 14
        Width = 80
        Height = 30
        Caption = 'Limpar'
        TabOrder = 6
        OnClick = btnClearClick
      end
    end
    object Panel1: TPanel
      Left = 0
      Top = 57
      Width = 1000
      Height = 32
      Align = alClient
      BevelOuter = bvNone
      ShowCaption = False
      TabOrder = 1
      object chkPretty: TCheckBox
        Left = 10
        Top = 7
        Width = 130
        Height = 17
        Caption = 'PrettyPrint'
        TabOrder = 0
        OnClick = chkPrettyClick
      end
      object chkAutoParse: TCheckBox
        Left = 150
        Top = 7
        Width = 130
        Height = 17
        Caption = 'AutoParse'
        Checked = True
        State = cbChecked
        TabOrder = 1
        OnClick = chkAutoParseClick
      end
    end
  end
  object pnlLeft: TPanel
    Left = 0
    Top = 89
    Width = 497
    Height = 487
    Align = alLeft
    BevelOuter = bvNone
    ShowCaption = False
    TabOrder = 1
    object lblInput: TLabel
      Left = 0
      Top = 0
      Width = 497
      Height = 15
      Align = alTop
      Alignment = taCenter
      Caption = 'JSON de Entrada'
      Layout = tlCenter
      ExplicitWidth = 87
    end
    object memInput: TMemo
      Left = 0
      Top = 15
      Width = 497
      Height = 472
      Align = alClient
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      ScrollBars = ssBoth
      TabOrder = 0
      WordWrap = False
    end
  end
  object pnlRight: TPanel
    Left = 500
    Top = 89
    Width = 500
    Height = 487
    Align = alClient
    BevelOuter = bvNone
    ShowCaption = False
    TabOrder = 2
    object lblOutput: TLabel
      Left = 0
      Top = 0
      Width = 500
      Height = 15
      Align = alTop
      Alignment = taCenter
      Caption = 'Resultado'
      Layout = tlCenter
      ExplicitWidth = 52
    end
    object memOutput: TMemo
      Left = 0
      Top = 15
      Width = 500
      Height = 472
      Align = alClient
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      ReadOnly = True
      ScrollBars = ssBoth
      TabOrder = 0
      WordWrap = False
    end
  end
  object stbStatus: TStatusBar
    Left = 0
    Top = 576
    Width = 1000
    Height = 24
    Panels = <>
    SimplePanel = True
  end
  object Json4D1: TJson4D
    OnParse = Json4D1Parse
    OnError = Json4D1Error
    OnChange = Json4D1Change
    Left = 920
    Top = 8
  end
end
