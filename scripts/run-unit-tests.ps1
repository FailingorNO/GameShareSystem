$ErrorActionPreference = "Stop"

# 离线执行 JUnit Jupiter 单元测试。
# 该脚本不依赖完整的 Maven Surefire provider，使用 TestMain 反射运行 @Test 方法。
# 联网环境也可以直接执行 mvn test。

$root = Split-Path -Parent $PSScriptRoot
$maven = "C:\Users\lenovo\tools\apache-maven-3.8.8\bin\mvn.cmd"
if (-not (Test-Path $maven)) {
    $maven = "mvn"
}
$jdk = "C:\Users\lenovo\tools\jdk-11.0.33"
if (Test-Path (Join-Path $jdk "bin\java.exe")) {
    $env:JAVA_HOME = $jdk
    $env:Path = "$jdk\bin;$env:Path"
}

Push-Location $root
try {
    & $maven -o -q test-compile
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
    $repo = Join-Path $env:USERPROFILE ".m2\repository"
    $api = Join-Path $repo "org\junit\jupiter\junit-jupiter-api\5.10.2\junit-jupiter-api-5.10.2.jar"
    $openTest = Join-Path $repo "org\opentest4j\opentest4j\1.3.0\opentest4j-1.3.0.jar"
    $apiGuardian = Join-Path $repo "org\apiguardian\apiguardian-api\1.1.2\apiguardian-api-1.1.2.jar"
    $cp = "target\test-classes;target\classes;$api;$openTest;$apiGuardian"
    & java "-Dfile.encoding=UTF-8" -cp $cp com.gameshare.TestMain
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
