param(
    [string]$Assembly = (Join-Path $PSScriptRoot '../sim/processor_test.asm')
)

$ErrorActionPreference = 'Stop'
$assemblyPath = (Resolve-Path -LiteralPath $Assembly).Path
Push-Location -LiteralPath $PSScriptRoot
try {
    python ../assembler.py $assemblyPath --mif program.mif
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    quartus_sh --flow compile processor
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
