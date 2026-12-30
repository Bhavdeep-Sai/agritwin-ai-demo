$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter SDK is not in PATH. Install Flutter stable and run flutter doctor first."
}
if (-not (Test-Path "android")) {
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ("agritwin_scaffold_" + [Guid]::NewGuid())
    try {
        New-Item -ItemType Directory -Path $temp | Out-Null
        & flutter create --no-pub --platforms=android --org com.agritwin --project-name agritwin_ai_demo (Join-Path $temp "agritwin_ai_demo")
        if ($LASTEXITCODE -ne 0) { throw "Flutter Android scaffold failed." }
        Copy-Item -Recurse (Join-Path $temp "agritwin_ai_demo/android") "."
        Copy-Item (Join-Path $temp "agritwin_ai_demo/.metadata") "." -Force
        $manifest = "android/app/src/main/AndroidManifest.xml"
        (Get-Content $manifest -Raw).Replace('android:label="agritwin_ai_demo"', 'android:label="AgriTwin AI"') | Set-Content $manifest -Encoding UTF8
    } finally {
        Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
    }
}
Copy-Item -Path "android_branding/*" -Destination "android/app/src/main/res" -Recurse -Force
& flutter pub get
if ($LASTEXITCODE -ne 0) { throw "Dependency setup failed." }
Write-Host "Setup completed. Next: flutter analyze; flutter test; flutter run"
