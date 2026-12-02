$ErrorActionPreference = 'Stop'
[void][System.Reflection.Assembly]::LoadWithPartialName('System.Windows.Forms')
[void][System.Reflection.Assembly]::LoadWithPartialName('System.Drawing')

Add-Type @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public static class HdrDisplay
{
    private const int QDC_ONLY_ACTIVE_PATHS = 2;
    private const int ERROR_SUCCESS = 0;
    private const int DISPLAYCONFIG_DEVICE_INFO_GET_ADVANCED_COLOR_INFO = 9;
    private const int DISPLAYCONFIG_DEVICE_INFO_SET_ADVANCED_COLOR_STATE = 10;

    [StructLayout(LayoutKind.Sequential)]
    private struct LUID
    {
        public uint LowPart;
        public int HighPart;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Header
    {
        public uint Type;
        public uint Size;
        public LUID AdapterId;
        public uint Id;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct AdvancedColorInfo
    {
        public Header Header;
        public uint Value;
        public int ColorEncoding;
        public uint BitsPerColorChannel;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct AdvancedColorState
    {
        public Header Header;
        public uint Value;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct SourceInfo
    {
        public LUID AdapterId;
        public uint Id;
        public uint ModeInfoIdx;
        public uint StatusFlags;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Rational
    {
        public uint Numerator;
        public uint Denominator;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct TargetInfo
    {
        public LUID AdapterId;
        public uint Id;
        public uint ModeInfoIdx;
        public uint OutputTechnology;
        public uint Rotation;
        public uint Scaling;
        public Rational RefreshRate;
        public uint ScanLineOrder;
        public int TargetAvailable;
        public uint StatusFlags;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct PathInfo
    {
        public SourceInfo SourceInfo;
        public TargetInfo TargetInfo;
        public uint Flags;
    }

    [StructLayout(LayoutKind.Sequential, Size = 64)]
    private struct ModeInfo { }

    [DllImport("user32.dll")]
    private static extern int GetDisplayConfigBufferSizes(
        uint flags, out uint pathCount, out uint modeCount);

    [DllImport("user32.dll")]
    private static extern int QueryDisplayConfig(
        uint flags, ref uint pathCount, [Out] PathInfo[] paths,
        ref uint modeCount, [Out] ModeInfo[] modes, IntPtr currentTopologyId);

    [DllImport("user32.dll")]
    private static extern int DisplayConfigGetDeviceInfo(ref AdvancedColorInfo info);

    [DllImport("user32.dll")]
    private static extern int DisplayConfigSetDeviceInfo(ref AdvancedColorState info);

    public sealed class DisplayState
    {
        public uint AdapterLow;
        public int AdapterHigh;
        public uint TargetId;
        public bool Enabled;
    }

    public static DisplayState[] GetStates()
    {
        PathInfo[] paths = GetPaths();
        Dictionary<string, bool> seen = new Dictionary<string, bool>();
        List<DisplayState> result = new List<DisplayState>();

        foreach (PathInfo path in paths)
        {
            TargetInfo target = path.TargetInfo;
            string key = target.AdapterId.LowPart + ":" +
                target.AdapterId.HighPart + ":" + target.Id;
            if (seen.ContainsKey(key))
                continue;
            seen[key] = true;

            AdvancedColorInfo info = new AdvancedColorInfo();
            info.Header.Type = DISPLAYCONFIG_DEVICE_INFO_GET_ADVANCED_COLOR_INFO;
            info.Header.Size = (uint)Marshal.SizeOf(typeof(AdvancedColorInfo));
            info.Header.AdapterId = target.AdapterId;
            info.Header.Id = target.Id;

            int status = DisplayConfigGetDeviceInfo(ref info);
            if (status != ERROR_SUCCESS)
                continue;

            bool supported = (info.Value & 1) != 0;
            if (!supported)
                continue;

            DisplayState state = new DisplayState();
            state.AdapterLow = target.AdapterId.LowPart;
            state.AdapterHigh = target.AdapterId.HighPart;
            state.TargetId = target.Id;
            state.Enabled = (info.Value & 2) != 0;
            result.Add(state);
        }

        return result.ToArray();
    }

    public static void SetStates(DisplayState[] states, bool enabled)
    {
        foreach (DisplayState display in states)
        {
            AdvancedColorState info = new AdvancedColorState();
            info.Header.Type = DISPLAYCONFIG_DEVICE_INFO_SET_ADVANCED_COLOR_STATE;
            info.Header.Size = (uint)Marshal.SizeOf(typeof(AdvancedColorState));
            info.Header.AdapterId.LowPart = display.AdapterLow;
            info.Header.AdapterId.HighPart = display.AdapterHigh;
            info.Header.Id = display.TargetId;
            info.Value = enabled ? 1u : 0u;

            int status = DisplayConfigSetDeviceInfo(ref info);
            if (status != ERROR_SUCCESS)
                throw new InvalidOperationException(
                    "Nie udało się zmienić HDR (kod błędu: " + status + ").");
        }
    }

    private static PathInfo[] GetPaths()
    {
        uint pathCount;
        uint modeCount;
        int sizeStatus = GetDisplayConfigBufferSizes(
            QDC_ONLY_ACTIVE_PATHS, out pathCount, out modeCount);
        if (sizeStatus != ERROR_SUCCESS || pathCount == 0)
            throw new InvalidOperationException(
                "Nie udało się odczytać konfiguracji ekranów (kod: " +
                sizeStatus + ").");

        PathInfo[] paths = new PathInfo[pathCount];
        ModeInfo[] modes = new ModeInfo[modeCount];
        int queryStatus = QueryDisplayConfig(
            QDC_ONLY_ACTIVE_PATHS, ref pathCount, paths, ref modeCount,
            modes, IntPtr.Zero);
        if (queryStatus != ERROR_SUCCESS)
            throw new InvalidOperationException(
                "Nie udało się pobrać aktywnych ekranów (kod: " +
                queryStatus + ").");

        return paths;
    }
}
"@

function Get-WinRtTaskResult {
    param(
        [Parameter(Mandatory = $true)] $Operation,
        [Parameter(Mandatory = $true)] [Type] $ResultType
    )

    $method = [System.WindowsRuntimeSystemExtensions].GetMethods() |
        Where-Object {
            $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
            $_.GetParameters().Count -eq 1
        } |
        Select-Object -First 1
    $task = $method.MakeGenericMethod($ResultType).Invoke($null, @($Operation))
    $task.GetAwaiter().GetResult()
}

function Get-MediaManager {
    try {
        $null = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
        [void][System.Reflection.Assembly]::LoadWithPartialName(
            'System.Runtime.WindowsRuntime'
        )
        $operation = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()
        Get-WinRtTaskResult -Operation $operation -ResultType (
            [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]
        )
    }
    catch {
        throw "Windows nie udostępnił interfejsu odtwarzania multimediów: $($_.Exception.Message)"
    }
}

function Test-MediaPlaying {
    param($Manager)
    foreach ($session in $Manager.GetSessions()) {
        if ($session.GetPlaybackInfo().PlaybackStatus.ToString() -eq 'Playing') {
            return $true
        }
    }

    foreach ($vlc in @(Get-Process -Name 'vlc' -ErrorAction SilentlyContinue)) {
        $title = $vlc.MainWindowTitle
        if (
            $vlc.MainWindowHandle -ne 0 -and
            -not [string]::IsNullOrWhiteSpace($title) -and
            $title -notmatch '^\s*VLC\s*media\s*player\s*$' -and
            $title -notmatch '^VLC$'
        ) {
            return $true
        }
    }
    return $false
}

function Show-Notification {
    param(
        [string]$Title,
        [string]$Text,
        [System.Windows.Forms.ToolTipIcon]$Icon = 'Info'
    )
    if ($script:tray) {
        $script:tray.ShowBalloonTip(3000, $Title, $Text, $Icon)
    }
}

function Set-HdrForPlayback {
    param([bool]$Enabled)

    if ($Enabled -and -not $script:hdrManagedByApp) {
        $script:originalStates = [HdrDisplay]::GetStates()
        if ($script:originalStates.Count -eq 0) {
            throw 'Nie znaleziono aktywnego ekranu z obsługą HDR.'
        }
        [HdrDisplay]::SetStates($script:originalStates, $true)
        $script:hdrManagedByApp = $true
        Show-Notification 'HDR-Auto' 'Włączono HDR na czas odtwarzania.'
    }
    elseif (-not $Enabled -and $script:hdrManagedByApp) {
        $alreadyDisabled = @($script:originalStates | Where-Object { -not $_.Enabled })
        if ($alreadyDisabled.Count -gt 0) {
            [HdrDisplay]::SetStates($alreadyDisabled, $false)
        }
        $script:hdrManagedByApp = $false
        Show-Notification 'HDR-Auto' 'Przywrócono wcześniejszy stan HDR.'
    }
}

function Stop-Application {
    try {
        if ($script:hdrManagedByApp) {
            Set-HdrForPlayback -Enabled $false
        }
    }
    finally {
        $script:timer.Stop()
        $script:tray.Visible = $false
        $script:tray.Dispose()
        [System.Windows.Forms.Application]::ExitThread()
    }
}

$mutex = New-Object System.Threading.Mutex($false, 'Local\HDR-Auto-Single-Instance')
if (-not $mutex.WaitOne(0, $false)) {
    [System.Windows.Forms.MessageBox]::Show(
        'HDR-Auto już działa.',
        'HDR-Auto',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    ) | Out-Null
    exit
}

$script:hdrManagedByApp = $false
$script:automatic = $true
$script:lastPlaybackState = $null
$script:originalStates = @()

try {
    $script:mediaManager = Get-MediaManager
    $states = [HdrDisplay]::GetStates()
    if ($states.Count -eq 0) {
        throw 'System nie wykrywa aktywnego ekranu z obsługą HDR. Sprawdź kabel, monitor i ustawienia wyświetlania.'
    }
}
catch {
    [System.Windows.Forms.MessageBox]::Show(
        $_.Exception.Message,
        'HDR-Auto - błąd',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    $mutex.ReleaseMutex()
    exit 1
}

$contextMenu = New-Object System.Windows.Forms.ContextMenuStrip
$autoItem = $contextMenu.Items.Add('Automatyczne przełączanie')
$autoItem.CheckOnClick = $true
$autoItem.Checked = $true
$autoItem.Add_Click({
    $script:automatic = $autoItem.Checked
    if (-not $script:automatic -and $script:hdrManagedByApp) {
        Set-HdrForPlayback -Enabled $false
    }
})

[void]$contextMenu.Items.Add('-')
$enableItem = $contextMenu.Items.Add('Włącz HDR teraz')
$enableItem.Add_Click({
    try { Set-HdrForPlayback -Enabled $true }
    catch { Show-Notification 'HDR-Auto - błąd' $_.Exception.Message 'Error' }
})

$disableItem = $contextMenu.Items.Add('Wyłącz HDR')
$disableItem.Add_Click({
    try {
        if ($script:originalStates.Count -gt 0) {
            Set-HdrForPlayback -Enabled $false
        }
        else {
            [HdrDisplay]::SetStates([HdrDisplay]::GetStates(), $false)
        }
    }
    catch { Show-Notification 'HDR-Auto - błąd' $_.Exception.Message 'Error' }
})

[void]$contextMenu.Items.Add('-')
$exitItem = $contextMenu.Items.Add('Zakończ')
$exitItem.Add_Click({ Stop-Application })

$script:tray = New-Object System.Windows.Forms.NotifyIcon
$script:tray.Icon = [System.Drawing.SystemIcons]::Application
$script:tray.Text = 'HDR-Auto - monitoruje odtwarzanie'
$script:tray.ContextMenuStrip = $contextMenu
$script:tray.Visible = $true

$script:timer = New-Object System.Windows.Forms.Timer
$script:timer.Interval = 1500
$script:timer.Add_Tick({
    try {
        if (-not $script:automatic) { return }
        $playing = Test-MediaPlaying -Manager $script:mediaManager
        if ($playing -ne $script:lastPlaybackState) {
            Set-HdrForPlayback -Enabled $playing
            $script:lastPlaybackState = $playing
        }
    }
    catch {
        $script:timer.Stop()
        Show-Notification 'HDR-Auto - błąd' $_.Exception.Message 'Error'
        Start-Sleep -Milliseconds 500
        $script:timer.Start()
    }
})

Show-Notification 'HDR-Auto' 'Aplikacja działa w zasobniku.'
$script:timer.Start()

try {
    [System.Windows.Forms.Application]::Run()
}
finally {
    if ($script:hdrManagedByApp) {
        Set-HdrForPlayback -Enabled $false
    }
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}
