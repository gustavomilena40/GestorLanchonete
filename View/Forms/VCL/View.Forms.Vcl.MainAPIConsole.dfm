object FormAPIConsole: TFormAPIConsole
  Left = 0
  Top = 0
  Caption = 'API Lanchonete - Painel de Controle'
  ClientHeight = 561
  ClientWidth = 784
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 784
    Height = 57
    Align = alTop
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 782
    object LblStatus: TLabel
      Left = 320
      Top = 19
      Width = 118
      Height = 21
      Caption = 'Status: OFFLINE'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clRed
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object BtnStart: TButton
      Left = 16
      Top = 14
      Width = 130
      Height = 33
      Caption = 'Iniciar Servidor'
      TabOrder = 0
      OnClick = BtnStartClick
    end
    object BtnStop: TButton
      Left = 160
      Top = 14
      Width = 130
      Height = 33
      Caption = 'Parar Servidor'
      Enabled = False
      TabOrder = 1
      OnClick = BtnStopClick
    end
  end
  object MemoLogs: TMemo
    Left = 0
    Top = 57
    Width = 784
    Height = 485
    Align = alClient
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clLime
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 1
    ExplicitWidth = 782
    ExplicitHeight = 477
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 542
    Width = 784
    Height = 19
    Panels = <>
    SimplePanel = True
    SimpleText = 'Parado'
    ExplicitTop = 534
    ExplicitWidth = 782
  end
end
