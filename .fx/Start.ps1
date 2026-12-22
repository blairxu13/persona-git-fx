$script:commitFxGit = (Get-Command git.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
Add-Type -AssemblyName PresentationFramework
if (-not ("CommitFxWindow" -as [type])) {
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class CommitFxWindow {
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr handle, out Rect rect);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr handle, IntPtr order, int x, int y, int width, int height, uint flags);
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr handle, int index);
    [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr handle, int index, int value);
}
"@
}
$script:fxRoot = $PSScriptRoot
$script:fxCache = @{}
function Show-CommitFxAnimation($target, $effect) {
    if (!$script:fxCache.ContainsKey($effect)) {
        $script:fxCache[$effect] = @(foreach ($file in Get-ChildItem -LiteralPath (Join-Path $script:fxRoot $effect) -Filter '*.png' | Sort-Object Name) {
            $bitmap = [Windows.Media.Imaging.BitmapImage]::new([Uri]$file.FullName)
            $bitmap.Freeze()
            $bitmap
        })
    }
    $frames = $script:fxCache[$effect]
    $rect = New-Object CommitFxWindow+Rect
    if ($target -eq [IntPtr]::Zero -or $target -ne [CommitFxWindow]::GetForegroundWindow() -or ![CommitFxWindow]::GetWindowRect($target,[ref]$rect)) { return }
    $width = [int][Math]::Min(630, ($rect.Right-$rect.Left)*0.595)
    if ($width -lt 40) { return }
    $height = [int]($width * 9/16)
    $window = New-Object Windows.Window
    $window.WindowStyle = 'None'
    $window.AllowsTransparency = $true
    $window.Background = [Windows.Media.Brushes]::Transparent
    $window.ShowInTaskbar = $false
    $window.ShowActivated = $false
    $window.Topmost = $true
    $window.ResizeMode = 'NoResize'
    $picture = New-Object Windows.Controls.Image
    $picture.Source = $frames[0]
    $window.Content = $picture
    $window.Width = $width
    $window.Height = $height
    $window.Add_SourceInitialized({
        $handle = ([Windows.Interop.WindowInteropHelper]::new($window)).Handle
        $style = [CommitFxWindow]::GetWindowLong($handle,-20)
        [void][CommitFxWindow]::SetWindowLong($handle,-20,($style -bor 0x08000020))
        [void][CommitFxWindow]::SetWindowPos($handle,[IntPtr](-1),[int](($rect.Left+$rect.Right-$width)/2),[int](($rect.Top+$rect.Bottom-$height)/2),$width,$height,16)
    })
    $timer = New-Object Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(15)
    $clock = [Diagnostics.Stopwatch]::new()
    $loop = New-Object Windows.Threading.DispatcherFrame
    $timer.Add_Tick({
        $index = [int][Math]::Floor($clock.Elapsed.TotalSeconds*20)
        if ($index -ge $frames.Count -or [CommitFxWindow]::GetForegroundWindow() -ne $target) {
            $loop.Continue = $false
        } else { $picture.Source = $frames[$index] }
    })
    try {
        $window.Show()
        $clock.Start()
        $timer.Start()
        [Windows.Threading.Dispatcher]::PushFrame($loop)
    } finally { $timer.Stop(); $window.Close() }
}
function global:git {
    $arguments = @($args)
    $actions = @{add='frames'; commit='commit'; switch='switch'; status='status-clean'}
    if (!$arguments.Count -or !$actions.ContainsKey($arguments[0])) {
        & $script:commitFxGit @arguments
        return
    }
    $action = $arguments[0]
    if ($action -ceq 'add' -and $arguments.Count -eq 1) { $arguments = @('add','.') }
    $target = [CommitFxWindow]::GetForegroundWindow()
    if ($action -eq 'commit') { $before = & $script:commitFxGit rev-parse --verify --quiet HEAD }
    & $script:commitFxGit @arguments
    $result = $LASTEXITCODE
    try {
        $play = $result -eq 0 -and '--help' -notin $arguments -and '--dry-run' -notin $arguments
        if ($action -eq 'add' -and '-n' -in $arguments) { $play = $false }
        if ($play -and $action -eq 'commit') {
            $after = & $script:commitFxGit rev-parse --verify --quiet HEAD
            $play = $after -and $before -ne $after
        }
        if ($play) { Show-CommitFxAnimation $target $actions[$action] }
    } catch { Write-Warning $_.Exception.Message }
    finally { $global:LASTEXITCODE = $result }
}
Write-Host 'Persona ready: git add | git status | git commit | git switch'

