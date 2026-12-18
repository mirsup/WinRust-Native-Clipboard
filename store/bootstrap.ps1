# Reviewable source for the one-file WinRust mod. Hashes are filled by the release build.
$ErrorActionPreference = 'Stop';
$app = 'NativeWinV';
$url = 'https://github.com/mirsup/WinRust-Native-Clipboard/releases/download/__VERSION__/NativeWinVSetup.exe';
$setupHash = '__SETUP_SHA256__';
$exeHash = '__EXE_SHA256__';
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value;
$name = 'WinRust-' + $app + '-' + $sid;
$exe = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) ($name + '\' + $app + '.exe');
function Ask {
    Add-Type -AssemblyName System.Windows.Forms;
    $text = 'Download NativeWinV __VERSION__ from GitHub? The unsigned Win+V hotkey listener will run as administrator so it also works over elevated windows. Windows will ask for UAC approval once. WinRust starts it at sign-in.';
    if ([cultureinfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'ru') { $text = 'Скачать NativeWinV __VERSION__ с GitHub? Неподписанная программа будет запускаться от имени администратора для перехвата Win+V поверх окон с повышенными правами. Подтвердите запрос Windows (UAC) один раз. WinRust запускает программу при входе.' };
    return [Windows.Forms.MessageBox]::Show(($text + [Environment]::NewLine + $url), 'WinRust - Native Clipboard', 'YesNo', 'Question', 'Button2') -eq 'Yes';
};
function Report($reason) { Add-Type -AssemblyName System.Windows.Forms; [void][Windows.Forms.MessageBox]::Show($reason, 'WinRust - Native Clipboard', 'OK', 'Error') };
function Install {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N') + '-NativeWinVSetup.exe');
    try {
        $ProgressPreference = 'SilentlyContinue';
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12;
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp -TimeoutSec 45 -MaximumRedirection 5;
        $stream = [IO.File]::OpenRead($tmp);
        try {
            if ((Get-FileHash -InputStream $stream -Algorithm SHA256).Hash -ne $setupHash) { throw 'Setup SHA-256 mismatch. Not run.' };
            $result = Start-Process -FilePath $tmp -Verb RunAs -ArgumentList @('--install',$sid) -WorkingDirectory ([Environment]::SystemDirectory) -Wait -PassThru;
            return $result.ExitCode -eq 0;
        } finally { $stream.Dispose() };
    } finally { [IO.File]::Delete($tmp) };
};
function StartListener {
    $scheduler = New-Object -ComObject Schedule.Service;
    $scheduler.Connect();
    $task = $scheduler.GetFolder('\').GetTask($name);
    $def = $task.Definition;
    if ($def.Triggers.Count -ne 0 -or $def.Actions.Count -ne 1 -or $def.Actions.Item(1).Path -ne $exe -or $def.Actions.Item(1).Arguments -or $def.Principal.RunLevel -ne 1) { throw 'Unexpected or legacy task. Remove the previous version first.' };
    if ($task.State -ne 4) { $null = $task.Run($null); Start-Sleep -Milliseconds 1500; if ($task.State -ne 4) { throw 'Listener did not start. Check hotkey conflicts.' } };
};
try {
    if (![IO.File]::Exists($exe)) {
        if (!(Ask)) { return };
        if (!(Install)) { return };
    };
    if ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $exeHash) { throw ('Helper SHA-256 mismatch. Not started: ' + $exe) };
    StartListener;
} catch { if ($_.Exception.NativeErrorCode -ne 1223) { Report $_.Exception.Message }; exit 1 }
