# windows-opacity

Windowsのウィンドウを指定したパターンで検索し、透明度（不透明度）を設定するPowerShellツール。

## 機能

- ウィンドウタイトルの正規表現パターンマッチング（大文字小文字を区別しない）
- 処理済みウィンドウIDを記憶して重複処理を防止
- 透明度を0-255で指定（0=完全透明、255=完全不透明）

## 必要な環境

- Windows 10/11
- PowerShell 7以降 (pwsh)

## セットアップ

### PowerShell 7のインストール

PowerShell 7がインストールされていない場合、以下のいずれかの方法でインストールしてください：

**WinGetを使う（推奨）：**
```powershell
winget install --id Microsoft.Powershell --source winget
```

**または、Microsoft Storeから：**
- Microsoft Storeで「PowerShell」を検索してインストール

**インストール後、新しいターミナルを開いて確認：**
```powershell
pwsh --version
# PowerShell 7.5.4 などと表示されればOK
```

## 使い方

```powershell
.\Set-WindowTransparency.ps1 -WindowPattern "<パターン>" -Transparency <0-255>
```

### 例

```powershell
# Vivaldiブラウザのウィンドウを透明度225に設定
.\Set-WindowTransparency.ps1 -WindowPattern "vivaldi" -Transparency 225

# Visual Studio Codeを透明度200に設定
.\Set-WindowTransparency.ps1 -WindowPattern "Visual Studio Code" -Transparency 200

# Notepadを透明度150に設定
.\Set-WindowTransparency.ps1 -WindowPattern "Notepad" -Transparency 150
```

### パラメータ

- **WindowPattern**: ウィンドウタイトルにマッチさせる正規表現パターン（大文字小文字を区別しない）
- **Transparency**: 透明度を表す0-255の値
  - `0` = 完全に透明
  - `255` = 完全に不透明
  - `200-230` = 実用的な透明度の範囲

## 仕組み

1. すべてのウィンドウを列挙
2. ウィンドウタイトルが指定パターンにマッチするか確認
3. マッチしたウィンドウのIDが処理済みリストにあるかチェック
4. 未処理の場合、Windows API経由で透明度を設定
5. 処理済みウィンドウIDを`%TEMP%\WindowTransparency_Processed.txt`に保存

## 注意事項

- 同じウィンドウに対して異なる透明度を設定したい場合は、処理済みファイル（`%TEMP%\WindowTransparency_Processed.txt`）を削除してください
- 一部のシステムウィンドウやアプリケーションでは透明度設定が効かない場合があります
