# Review copy for the single-line WinRust startup command. Each non-comment line
# is joined with spaces by scripts/store-mod.ps1. No second script is fetched.
$ErrorActionPreference = 'Stop';
$app = 'NativeWinV';
$url = 'https://github.com/mirsup/WinRust-Native-Clipboard/releases/download/v1.0.0/NativeWinV.exe';
$expected = 'ed45523a6f52d006f7af712a5be6a6bb2fb36ef01d90e6ed2c560a42f5dd51e6';
$dir = Join-Path $env:LOCALAPPDATA 'WinRust\NativeWinV';
$exe = Join-Path $dir 'NativeWinV.exe';
function ConfirmDownload {
    Add-Type -AssemblyName System.Windows.Forms;
    $message = 'Download and run the unsigned NativeWinV v1.0.0 from ' + $url + ' ?' + [Environment]::NewLine + 'SHA-256: ' + $expected + [Environment]::NewLine + 'WinRust will start the verified copy at sign-in. Choose No to cancel.';
    return [Windows.Forms.MessageBox]::Show($message, 'WinRust - Native Clipboard', 'YesNo', 'Question', 'Button2') -eq 'Yes';
};
function ReportError($reason) {
    Add-Type -AssemblyName System.Windows.Forms;
    [void][Windows.Forms.MessageBox]::Show($reason, 'WinRust - Native Clipboard', 'OK', 'Error');
};
try {
    if (![IO.File]::Exists($exe)) {
        if (!(ConfirmDownload)) { return };
        $null = [IO.Directory]::CreateDirectory($dir);
        $tmp = Join-Path $dir ([IO.Path]::GetRandomFileName());
        try {
            $ProgressPreference = 'SilentlyContinue';
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12;
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp -TimeoutSec 45 -MaximumRedirection 5;
            if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash -ne $expected) { throw 'Download failed SHA-256 verification. Not installed.' };
            [IO.File]::Move($tmp, $exe);
        } finally { [IO.File]::Delete($tmp) };
    };
    # File.OpenRead allows other readers but denies writes and deletes through launch.
    $stream = [IO.File]::OpenRead($exe);
    try {
        if ((Get-FileHash -InputStream $stream -Algorithm SHA256).Hash -ne $expected) { throw ('Unexpected SHA-256. Not started or replaced: ' + $exe) };
        Start-Process -FilePath $exe -WorkingDirectory $dir;
    } finally { $stream.Dispose() };
} catch { ReportError $_.Exception.Message; exit 1 }
