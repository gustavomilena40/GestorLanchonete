object DatabaseManager: TDatabaseManager
  Height = 306
  Width = 459
  PixelsPerInch = 120
  object FDPhysSQLiteDriverLink1: TFDPhysSQLiteDriverLink
    Left = 110
    Top = 30
  end
  object FDGUIxWaitCursor1: TFDGUIxWaitCursor
    Provider = 'FMX'
    Left = 110
    Top = 150
  end
  object Conexao: TFDConnection
    Params.Strings = (
      
        'Database=C:\projetos\bbifood\trunk\TotemAutoAtendimento2\BancoIn' +
        'ternoAndroid.s3db'
      'LockingMode=Normal'
      'DriverID=SQLite')
    LoginPrompt = False
    Left = 360
    Top = 30
  end
  object FQuery: TFDQuery
    Connection = Conexao
    Left = 320
    Top = 180
  end
end
