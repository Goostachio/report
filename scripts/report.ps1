[CmdletBinding()]
param(
    [ValidateSet('Build', 'Watch', 'Clean', 'Rebuild')]
    [string]$Action = 'Build'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$reportDirectory = Join-Path (Split-Path -Parent $PSScriptRoot) 'report'
$requiredCommands = @('latexmk')
if ($Action -ne 'Clean') {
    $requiredCommands += @('pdflatex', 'biber')
}

foreach ($commandName in $requiredCommands) {
    if (-not (Get-Command $commandName -ErrorAction SilentlyContinue)) {
        throw "Missing '$commandName' on PATH. Install the LaTeX toolchain described in README.md, then reopen the terminal."
    }
}

$latexmkArguments = @('-r', 'latexmkrc', '-outdir=build')
switch ($Action) {
    'Watch'   { $latexmkArguments += @('-pvc', '-view=none') }
    'Clean'   { $latexmkArguments += '-C' }
    'Rebuild' { $latexmkArguments += '-gg' }
}
$latexmkArguments += 'internship-report.tex'

Push-Location -LiteralPath $reportDirectory
try {
    & latexmk @latexmkArguments
    if ($LASTEXITCODE -ne 0) {
        throw "latexmk failed with exit code $LASTEXITCODE. Inspect report/build/internship-report.log."
    }

    if ($Action -in @('Build', 'Rebuild')) {
        $reportPdf = Join-Path $reportDirectory 'build\internship-report.pdf'
        if (-not (Test-Path -LiteralPath $reportPdf -PathType Leaf)) {
            throw "latexmk returned success, but the expected PDF was not found: $reportPdf"
        }
        Write-Output "PDF: $reportPdf"
    }
}
finally {
    Pop-Location
}
