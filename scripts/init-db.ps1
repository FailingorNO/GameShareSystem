param(
    [string]$Mysql = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe",
    [string]$DbUser = "root",
    [string]$DbPassword = "123456"
)

# 重建 game_share 数据库并导入演示数据（会清空该库原有数据）。
# 用法：powershell -ExecutionPolicy Bypass -File scripts\init-db.ps1

$ErrorActionPreference = "Continue"
if (-not (Test-Path $Mysql)) {
    Write-Error "找不到 mysql.exe：$Mysql。请通过 -Mysql 参数指定路径。"
    exit 1
}
$root = Split-Path -Parent $PSScriptRoot
$schema = (Resolve-Path (Join-Path $root "sql\schema.sql")).Path.Replace('\', '/')
$seed = (Resolve-Path (Join-Path $root "sql\seed.sql")).Path.Replace('\', '/')

& $Mysql --default-character-set=utf8mb4 "-u$DbUser" "-p$DbPassword" -e "source $schema" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Error "建表脚本执行失败，请确认 MySQL 8.0 已启动且账号密码正确。"
    exit $LASTEXITCODE
}
& $Mysql --default-character-set=utf8mb4 "-u$DbUser" "-p$DbPassword" -e "source $seed" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Error "演示数据脚本执行失败。"
    exit $LASTEXITCODE
}

Write-Host "数据库 game_share 已重建并导入演示数据。"
Write-Host "管理员：admin / Admin@123456；普通用户：linxiaoyu 等 / User@123456"
