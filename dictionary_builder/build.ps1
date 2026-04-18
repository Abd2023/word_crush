# Builds and runs the dictionary pipeline using Android Studio's bundled JBR.
# No Maven required — all JARs are pre-downloaded into lib/.

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$jbr = "C:\Program Files\Android\Android Studio\jbr\bin"
if (-not (Test-Path "$jbr\javac.exe")) {
    Write-Error "Android Studio JBR not found at $jbr. Install Android Studio or adjust path."
    exit 1
}

$jars = @(
    "lib/zemberek-morphology-0.17.1.jar",
    "lib/zemberek-core-0.17.1.jar",
    "lib/zemberek-tokenization-0.17.1.jar",
    "lib/zemberek-lm-0.17.1.jar",
    "lib/caffeine-2.6.2.jar",
    "lib/protobuf-java-3.9.0.jar",
    "lib/antlr4-runtime-4.7.jar",
    "lib/guava-27.0.1-jre.jar",
    "lib/failureaccess-1.0.1.jar"
)
$cp = $jars -join ";"

if (Test-Path classes) { Remove-Item -Recurse -Force classes }
New-Item -ItemType Directory -Path classes | Out-Null

Write-Host "[compile] javac"
& "$jbr\javac.exe" -encoding UTF-8 -d classes -cp $cp (Get-ChildItem -Recurse src\main\java -Filter *.java).FullName
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[run] dictionary pipeline"
& "$jbr\java.exe" "-Dfile.encoding=UTF-8" -cp "classes;$cp" com.wordcrush.dict.Main
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$asset = "..\word_crush\assets\dictionary\turkish_words.txt.gz"
Copy-Item -Force outputs\turkish_words.txt.gz $asset
Write-Host "[copy] asset -> $asset"
