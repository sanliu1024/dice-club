#Requires -Version 7.0
param(
    [string]$Sdk = $env:ANDROID_HOME,
    [string]$Jdk = $env:JAVA_HOME,
    [string]$D8,[string]$ToolsVersion = "35.0.0"
)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot '..')
$tools = Join-Path $Sdk "build-tools/$ToolsVersion"
$platform = Join-Path $Sdk "platforms/android-35/android.jar"
if (Test-Path "$Sdk/android-15/aapt.exe") {
    $tools = "$Sdk/android-15"
    $platform = "$Sdk/android-35/android.jar"
}
$java = "$Jdk/bin/java.exe"
$src = 'android/app/src/main'
function Invoke-BuildTool ($program, [string[]]$arguments) {
    & $program @arguments
    if ($LASTEXITCODE -ne 0) { throw "Failed: $program" }
}
New-Item -Force -ItemType Directory build/res/drawable-nodpi,build/classes,dist | Out-Null
Copy-Item web/icon.png build/res/drawable-nodpi/icon.png
Invoke-BuildTool "$tools/aapt.exe" @('package','-f','-M',"$src/AndroidManifest.xml",'-S','build/res','-A','web','-I',$platform,'-F','build/base.apk')
$files = (Get-ChildItem "$src/java" -Recurse -Filter '*.java').FullName
Invoke-BuildTool "$Jdk/bin/javac.exe" (@('-encoding','UTF-8','-source','8','-target','8','-bootclasspath',$platform,'-d','build/classes') + $files)
if (!$D8) { $D8 = "$tools/lib/d8.jar" }
$classes = (Get-ChildItem build/classes -Recurse -Filter '*.class').FullName
Invoke-BuildTool $java (@('-cp',$D8,'com.android.tools.r8.D8','--release','--min-api','26','--no-desugaring','--output','build') + $classes)
Push-Location build
try { Invoke-BuildTool "$tools/aapt.exe" @('add','base.apk','classes.dex') } finally { Pop-Location }
Invoke-BuildTool "$tools/zipalign.exe" @('-f','4','build/base.apk','build/aligned.apk')
$key = '.tools/release.jks'
if (!(Test-Path $key)) {
    New-Item -Force -ItemType Directory .tools | Out-Null
    if (Test-Path .tools/key.txt) { throw "Restore existing signing key before building" }
    $env:DICE_PASS = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
    Set-Content .tools/key.txt $env:DICE_PASS -NoNewline
    Invoke-BuildTool "$Jdk/bin/keytool.exe" @('-genkeypair','-alias','dice','-keyalg','RSA','-keysize','3072','-validity','10000','-keystore',$key,'-storepass:env','DICE_PASS','-keypass:env','DICE_PASS','-dname','CN=Dice Club')
}
$env:DICE_PASS = Get-Content .tools/key.txt -Raw
Invoke-BuildTool $java @('-jar',"$tools/lib/apksigner.jar",'sign','--ks',$key,'--ks-pass','env:DICE_PASS','--out','dist/dice-cup.apk','build/aligned.apk')
Remove-Item Env:DICE_PASS
Invoke-BuildTool $java @('-jar',"$tools/lib/apksigner.jar",'verify','--verbose','dist/dice-cup.apk')
Invoke-BuildTool "$tools/aapt.exe" @('dump','badging','dist/dice-cup.apk')


