# DeskTimer - 바탕화면 우측 하단 스톱워치 위젯
# 하는 일마다 시간을 따로 누적하고 %APPDATA%\DeskTimer\data.json 에 저장합니다.

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml

$script:SelfPath = $PSCommandPath
$dataDir   = Join-Path $env:APPDATA 'DeskTimer'
$dataFile  = Join-Path $dataDir 'data.json'
$logFile   = Join-Path $dataDir 'error.log'
$startupVbs = Join-Path ([Environment]::GetFolderPath('Startup')) 'DeskTimer.vbs'
New-Item -ItemType Directory -Force $dataDir | Out-Null

function Write-Log($msg) {
    try { Add-Content $logFile ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg) -Encoding UTF8 } catch {}
}

# 한 번에 하나만 실행
$created = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\DeskTimerWidget', [ref]$created)
if (-not $created) { exit }

try {

# ---------- 데이터 ----------
function ConvertTo-Hash($obj) {
    $h = @{}
    if ($obj) { foreach ($p in $obj.PSObject.Properties) { $h[$p.Name] = $p.Value } }
    return $h
}

$S = @{ current = '자바 공부'; running = $false; topmost = $true; totals = @{}; daily = @{}; recent = @() }

if (Test-Path $dataFile) {
    try {
        $j = Get-Content $dataFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($j.current) { $S.current = [string]$j.current }
        $S.running = [bool]$j.running
        if ($null -ne $j.topmost) { $S.topmost = [bool]$j.topmost }
        $t = ConvertTo-Hash $j.totals
        foreach ($k in @($t.Keys)) { $S.totals[$k] = [double]$t[$k] }
        $d = ConvertTo-Hash $j.daily
        foreach ($day in @($d.Keys)) {
            $inner = @{}; $x = ConvertTo-Hash $d[$day]
            foreach ($k in @($x.Keys)) { $inner[$k] = [double]$x[$k] }
            $S.daily[$day] = $inner
        }
        if ($j.recent) { $S.recent = @($j.recent | ForEach-Object { [string]$_ }) }
    } catch {
        Copy-Item $dataFile "$dataFile.broken" -Force
        Write-Log "data.json 읽기 실패, 백업 후 새로 시작: $_"
    }
}
if (-not $S.totals.ContainsKey($S.current)) { $S.totals[$S.current] = 0.0 }
if ($S.recent -notcontains $S.current) { $S.recent = @($S.current) + $S.recent }

function Save-State {
    $obj = [ordered]@{
        current = $S.current; running = $S.running; topmost = $S.topmost
        totals = $S.totals; daily = $S.daily; recent = @($S.recent)
    }
    $tmp = "$dataFile.tmp"
    ($obj | ConvertTo-Json -Depth 6) | Set-Content $tmp -Encoding UTF8
    Move-Item $tmp $dataFile -Force
}

function Format-Time([double]$sec) {
    $n = [int64][math]::Floor($sec)
    '{0:00}:{1:00}:{2:00}' -f [int64][math]::Floor($n / 3600), [int64][math]::Floor(($n % 3600) / 60), ($n % 60)
}

function Today { (Get-Date).ToString('yyyy-MM-dd') }

function Add-Time([double]$dt) {
    $k = $S.current
    $S.totals[$k] = [double]$S.totals[$k] + $dt
    $day = Today
    if (-not $S.daily.ContainsKey($day)) { $S.daily[$day] = @{} }
    $S.daily[$day][$k] = [double]$S.daily[$day][$k] + $dt
}

# ---------- 위젯 창 ----------
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="DeskTimer" WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ShowInTaskbar="False" ResizeMode="NoResize" SizeToContent="WidthAndHeight"
        Topmost="True" ShowActivated="False">
  <Border x:Name="Root" Background="#01000000" Padding="12,6,12,6" Cursor="Hand">
    <StackPanel x:Name="Panel" HorizontalAlignment="Right">
      <StackPanel.Effect>
        <DropShadowEffect Color="Black" BlurRadius="6" ShadowDepth="1" Opacity="0.7"/>
      </StackPanel.Effect>
      <TextBlock x:Name="TimeText" Text="00:00:00" Foreground="White"
                 FontFamily="Segoe UI Light" FontSize="34" HorizontalAlignment="Right"/>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,-2,2,0">
        <Ellipse x:Name="Dot" Width="8" Height="8" Fill="#888888" VerticalAlignment="Center" Margin="0,2,7,0"/>
        <TextBlock x:Name="LabelText" Foreground="White" FontFamily="Segoe UI, Malgun Gothic" FontSize="15"/>
      </StackPanel>
    </StackPanel>
  </Border>
</Window>
'@
$win   = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$root  = $win.FindName('Root')
$panel = $win.FindName('Panel')
$timeText  = $win.FindName('TimeText')
$labelText = $win.FindName('LabelText')
$dot   = $win.FindName('Dot')
$bc = New-Object System.Windows.Media.BrushConverter
$green = $bc.ConvertFromString('#3DDC84')
$grey  = $bc.ConvertFromString('#888888')
$win.Topmost = $S.topmost

function Place-Window {
    $wa = [System.Windows.SystemParameters]::WorkArea
    $win.Left = $wa.Right  - $win.ActualWidth  - 6
    $win.Top  = $wa.Bottom - $win.ActualHeight - 4
}

function Render {
    $timeText.Text  = Format-Time $S.totals[$S.current]
    $labelText.Text = $S.current
    if ($S.running) { $panel.Opacity = 1.0; $dot.Fill = $green }
    else            { $panel.Opacity = 0.5; $dot.Fill = $grey }
}

function Toggle-Run {
    $S.running = -not $S.running
    $script:last = [DateTime]::UtcNow
    Save-State; Render
}

function Switch-To([string]$name) {
    $name = $name.Trim()
    if (-not $name) { return }
    $S.current = $name
    if (-not $S.totals.ContainsKey($name)) { $S.totals[$name] = 0.0 }
    $S.recent = @(@($name) + @($S.recent | Where-Object { $_ -ne $name }) | Select-Object -First 8)
    $S.running = $true
    $script:last = [DateTime]::UtcNow
    Save-State; Render
}

# ---------- 하는 일 입력창 ----------
[xml]$askXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="DeskTimer" WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Topmost="True" ShowInTaskbar="False" SizeToContent="WidthAndHeight" ResizeMode="NoResize">
  <Border Background="#EE202024" CornerRadius="10" BorderBrush="#33FFFFFF" BorderThickness="1" Padding="14,12">
    <StackPanel Width="260">
      <TextBlock Text="지금 무엇을 하나요?" Foreground="#DDFFFFFF" FontSize="13" Margin="0,0,0,8"
                 FontFamily="Segoe UI, Malgun Gothic"/>
      <TextBox x:Name="Box" FontSize="15" Padding="6,4" Background="#33FFFFFF" Foreground="White"
               BorderThickness="0" CaretBrush="White" FontFamily="Segoe UI, Malgun Gothic"/>
      <TextBlock Text="Enter 시작 · Esc 취소 · 이전에 한 일 이름을 쓰면 이어서 기록" Foreground="#88FFFFFF"
                 FontSize="11" Margin="0,8,0,0" TextWrapping="Wrap" FontFamily="Segoe UI, Malgun Gothic"/>
    </StackPanel>
  </Border>
</Window>
'@

function Ask-Name {
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $askXaml))
    $box = $dlg.FindName('Box')
    $dlg.Add_Loaded({
        $dlg.Left = $win.Left + $win.ActualWidth - $dlg.ActualWidth - 8
        $dlg.Top  = $win.Top - $dlg.ActualHeight - 6
        $dlg.Activate() | Out-Null
        $box.Focus() | Out-Null
    })
    $box.Add_KeyDown({ param($src, $evt)
        if ($evt.Key -eq 'Return') { $dlg.Tag = $box.Text; $dlg.Close() }
        elseif ($evt.Key -eq 'Escape') { $dlg.Close() }
    })
    $dlg.Add_Deactivated({ try { $dlg.Close() } catch {} })
    $dlg.ShowDialog() | Out-Null
    if ($dlg.Tag) { Switch-To ([string]$dlg.Tag) }
}

# ---------- 기록 보기 ----------
function Show-Records {
    $day = Today
    $lines = @("오늘 ($day)")
    if ($S.daily.ContainsKey($day) -and $S.daily[$day].Count) {
        $S.daily[$day].GetEnumerator() | Sort-Object Value -Descending | ForEach-Object {
            $lines += ("   {0}   {1}" -f (Format-Time $_.Value), $_.Key)
        }
    } else { $lines += '   아직 기록이 없어요' }
    $lines += ''; $lines += '전체 누적'
    $S.totals.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object {
        $lines += ("   {0}   {1}" -f (Format-Time $_.Value), $_.Key)
    }
    [System.Windows.MessageBox]::Show(($lines -join "`n"), 'DeskTimer 기록') | Out-Null
}

# ---------- 자동 실행 ----------
function Test-AutoStart { Test-Path $startupVbs }
function Set-AutoStart([bool]$on) {
    if ($on) {
        $vbs = 'CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File ""' + $script:SelfPath + '""", 0'
        Set-Content $startupVbs $vbs -Encoding Unicode
    } elseif (Test-Path $startupVbs) { Remove-Item $startupVbs -Force }
}

# ---------- 오른쪽 클릭 메뉴 ----------
function New-MenuItem([string]$header, [scriptblock]$onClick, $tag = $null) {
    $mi = New-Object System.Windows.Controls.MenuItem
    $mi.Header = $header
    $mi.Tag = $tag
    if ($onClick) { $mi.Add_Click($onClick) }
    return $mi
}

function Show-Menu {
    $m = New-Object System.Windows.Controls.ContextMenu
    foreach ($name in $S.recent) {
        $mi = New-MenuItem ("{0}    {1}" -f $name, (Format-Time $S.totals[$name])) {
            param($src, $evt) try { Switch-To ([string]$src.Tag) } catch { Write-Log $_ }
        } $name
        $mi.IsChecked = ($name -eq $S.current)
        $m.Items.Add($mi) | Out-Null
    }
    $m.Items.Add((New-Object System.Windows.Controls.Separator)) | Out-Null
    $m.Items.Add((New-MenuItem '새 작업 시작...' { try { Ask-Name } catch { Write-Log $_ } })) | Out-Null
    $m.Items.Add((New-MenuItem $(if ($S.running) { '일시정지' } else { '시작' }) { try { Toggle-Run } catch { Write-Log $_ } })) | Out-Null
    $m.Items.Add((New-MenuItem '기록 보기' { try { Show-Records } catch { Write-Log $_ } })) | Out-Null
    $m.Items.Add((New-MenuItem '현재 작업 시간 0으로' {
        try {
            $r = [System.Windows.MessageBox]::Show("'$($S.current)'의 누적 시간을 0으로 만들까요?`n오늘 기록도 함께 지워집니다.", 'DeskTimer', 'YesNo')
            if ($r -eq 'Yes') {
                $S.totals[$S.current] = 0.0
                $day = Today
                if ($S.daily.ContainsKey($day)) { $S.daily[$day].Remove($S.current) }
                Save-State; Render
            }
        } catch { Write-Log $_ }
    })) | Out-Null
    $m.Items.Add((New-MenuItem '목록에서 이 작업 지우기' {
        try {
            if ($S.recent.Count -le 1) { return }
            $r = [System.Windows.MessageBox]::Show("'$($S.current)'을(를) 목록과 기록에서 지울까요?", 'DeskTimer', 'YesNo')
            if ($r -eq 'Yes') {
                $old = $S.current
                $S.totals.Remove($old)
                foreach ($d in @($S.daily.Keys)) { $S.daily[$d].Remove($old) }
                $S.recent = @($S.recent | Where-Object { $_ -ne $old })
                $S.current = $S.recent[0]; $S.running = $false
                Save-State; Render
            }
        } catch { Write-Log $_ }
    })) | Out-Null
    $m.Items.Add((New-Object System.Windows.Controls.Separator)) | Out-Null
    $top = New-MenuItem '항상 위에 표시' {
        try { $S.topmost = -not $S.topmost; $win.Topmost = $S.topmost; Save-State } catch { Write-Log $_ }
    }
    $top.IsChecked = $S.topmost
    $m.Items.Add($top) | Out-Null
    $auto = New-MenuItem '윈도우 시작 시 자동 실행' {
        try { Set-AutoStart (-not (Test-AutoStart)) } catch { Write-Log $_ }
    }
    $auto.IsChecked = (Test-AutoStart)
    $m.Items.Add($auto) | Out-Null
    $m.Items.Add((New-MenuItem '종료' { $win.Close() })) | Out-Null
    $m.PlacementTarget = $root
    $m.Placement = 'MousePoint'
    $root.ContextMenu = $m
    $m.IsOpen = $true
}

# ---------- 이벤트 ----------
$root.Add_MouseLeftButtonDown({ param($src, $evt)
    try {
        if ($evt.ClickCount -eq 1) { Toggle-Run }
        elseif ($evt.ClickCount -eq 2) { Toggle-Run; Ask-Name }   # 더블클릭: 첫 클릭 토글을 되돌리고 입력창
    } catch { Write-Log $_ }
})
$root.Add_MouseRightButtonUp({ param($src, $evt)
    try { $evt.Handled = $true; $win.Activate() | Out-Null; Show-Menu } catch { Write-Log $_ }
})
$win.Add_SizeChanged({ try { Place-Window } catch { Write-Log $_ } })
$win.Add_Closing({ try { Save-State } catch { Write-Log $_ } })

$script:last = [DateTime]::UtcNow
$script:sinceSave = 0.0
$script:ticks = 0
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(250)
$timer.Add_Tick({
    try {
        $now = [DateTime]::UtcNow
        $dt = ($now - $script:last).TotalSeconds
        $script:last = $now
        # 5초 넘게 비면 절전/최대절전으로 보고 그 시간은 빼기
        if ($S.running -and $dt -gt 0 -and $dt -lt 5) { Add-Time $dt; $script:sinceSave += $dt }
        if ($script:sinceSave -ge 5) { $script:sinceSave = 0.0; Save-State }
        $script:ticks++
        if ($script:ticks % 8 -eq 0) { Place-Window }   # 해상도/작업표시줄 변경 대응
        Render
    } catch { Write-Log $_ }
})

Render
$timer.Start()
$win.ShowDialog() | Out-Null

} catch {
    Write-Log "치명적 오류: $_`n$($_.ScriptStackTrace)"
} finally {
    $mutex.ReleaseMutex()
}
