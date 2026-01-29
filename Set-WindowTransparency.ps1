param(
    [Parameter(Mandatory=$true)]
    [string]$WindowPattern,
    
    [Parameter(Mandatory=$true)]
    [ValidateRange(0, 255)]
    [int]$Transparency
)

Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public class WindowAPI {
    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc enumProc, IntPtr lParam);
    
    [DllImport("user32.dll")]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int count);
    
    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);
    
    [DllImport("user32.dll")]
    public static extern int GetWindowLong(IntPtr hWnd, int nIndex);
    
    [DllImport("user32.dll")]
    public static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);
    
    [DllImport("user32.dll")]
    public static extern bool SetLayeredWindowAttributes(IntPtr hWnd, uint crKey, byte bAlpha, uint dwFlags);
    
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    
    public const int GWL_EXSTYLE = -20;
    public const int WS_EX_LAYERED = 0x80000;
    public const int LWA_ALPHA = 0x2;
}
"@

$processedFile = "$env:TEMP\WindowTransparency_Processed.txt"

# 処理済みウィンドウIDを読み込む
$processedWindows = @()
if (Test-Path $processedFile) {
    $processedWindows = Get-Content $processedFile
}

$newProcessedWindows = @()
$windowsFound = 0
$windowsProcessed = 0

$callback = {
    param($hWnd, $lParam)
    
    if ([WindowAPI]::IsWindowVisible($hWnd)) {
        $length = 256
        $text = New-Object System.Text.StringBuilder $length
        [void][WindowAPI]::GetWindowText($hWnd, $text, $length)
        $title = $text.ToString()
        
        if ($title -and $title -imatch $WindowPattern) {
            $windowsFound++
            $windowId = $hWnd.ToString()
            
            # 既に処理済みかチェック
            if ($processedWindows -contains $windowId) {
                Write-Host "スキップ (処理済み): $title (ID: $windowId)"
                $newProcessedWindows += $windowId
                return $true
            }
            
            Write-Host "処理中: $title (ID: $windowId)"
            
            # ウィンドウスタイルを取得
            $exStyle = [WindowAPI]::GetWindowLong($hWnd, [WindowAPI]::GWL_EXSTYLE)
            
            # レイヤードウィンドウスタイルを追加
            $exStyle = $exStyle -bor [WindowAPI]::WS_EX_LAYERED
            [void][WindowAPI]::SetWindowLong($hWnd, [WindowAPI]::GWL_EXSTYLE, $exStyle)
            
            # 透明度を設定 (0=完全透明, 255=不透明)
            $result = [WindowAPI]::SetLayeredWindowAttributes($hWnd, 0, [byte]$Transparency, [WindowAPI]::LWA_ALPHA)
            
            if ($result) {
                Write-Host "  → 透明度を $Transparency に設定しました" -ForegroundColor Green
                $newProcessedWindows += $windowId
                $windowsProcessed++
            } else {
                Write-Host "  → 設定に失敗しました" -ForegroundColor Red
            }
        }
    }
    
    return $true
}

Write-Host "ウィンドウパターン: $WindowPattern"
Write-Host "透明度: $Transparency (0=完全透明, 255=不透明)"
Write-Host "----------------------------------------"

# すべてのウィンドウを列挙
[WindowAPI]::EnumWindows($callback, [IntPtr]::Zero)

Write-Host "----------------------------------------"
Write-Host "マッチしたウィンドウ数: $windowsFound"
Write-Host "新規処理したウィンドウ数: $windowsProcessed"

# 処理済みウィンドウIDを保存
if ($newProcessedWindows.Count -gt 0) {
    $newProcessedWindows | Set-Content $processedFile
    Write-Host "処理済みウィンドウIDを保存しました: $processedFile"
}
