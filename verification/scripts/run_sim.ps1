# run_sim.ps1 - Automated simulation runner for Windows
# Author: Hussin Abdullah

Write-Host "======================================" -ForegroundColor Green
Write-Host "  RISC-V SoC Simulation (Windows)" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green

# Navigate to sim directory
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$simDir = Join-Path $projectRoot "verification\sim"

if (-not (Test-Path $simDir)) {
    New-Item -ItemType Directory -Path $simDir -Force | Out-Null
}

Write-Host "Simulation directory: $simDir" -ForegroundColor Cyan
Set-Location $simDir

# Clean previous simulation
Write-Host ""
Write-Host "Cleaning previous simulation..." -ForegroundColor Yellow
if (Test-Path "work") { 
    Remove-Item -Recurse -Force "work" -ErrorAction SilentlyContinue
}
if (Test-Path "transcript") { 
    Remove-Item -Force "transcript" -ErrorAction SilentlyContinue
}
if (Test-Path "*.wlf") { 
    Remove-Item -Force "*.wlf" -ErrorAction SilentlyContinue
}

# Compile
Write-Host ""
Write-Host "Compiling design..." -ForegroundColor Yellow
$compileCmd = 'vsim -c -do "do ../scripts/compile.do; quit -f"'
Invoke-Expression $compileCmd

if (Test-Path "transcript") {
    $compileErrors = Select-String -Path "transcript" -Pattern "Error:|Fatal:" -CaseSensitive
    if ($compileErrors) {
        Write-Host ""
        Write-Host "COMPILATION FAILED!" -ForegroundColor Red
        Write-Host "Errors found:" -ForegroundColor Red
        $compileErrors | ForEach-Object { Write-Host $_.Line -ForegroundColor Red }
        exit 1
    }
}

Write-Host "Compilation successful!" -ForegroundColor Green

# Simulate
Write-Host ""
Write-Host "Running simulation..." -ForegroundColor Yellow
Remove-Item "transcript" -ErrorAction SilentlyContinue

$simCmd = 'vsim -c -do "do ../scripts/simulate.do; quit -f"'
Invoke-Expression $simCmd

Write-Host ""
Write-Host "Simulation complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green

# Check results
if (Test-Path "transcript") {
    Write-Host ""
    Write-Host "Checking results..." -ForegroundColor Cyan
    
    $simErrors = Select-String -Path "transcript" -Pattern "Error:|Fatal:" -CaseSensitive
    if ($simErrors) {
        Write-Host ""
        Write-Host "SIMULATION HAD ERRORS:" -ForegroundColor Red
        $simErrors | ForEach-Object { Write-Host $_.Line -ForegroundColor Red }
    }
    
    if (Select-String -Path "transcript" -Pattern "Test PASSED" -Quiet) {
        Write-Host ""
        Write-Host "TEST PASSED" -ForegroundColor Green
        Write-Host ""
        Write-Host "Waveform saved to: $simDir\vsim.wlf" -ForegroundColor Cyan
        Write-Host "To view: vsim -view vsim.wlf" -ForegroundColor Cyan
        exit 0
    } else {
        Write-Host ""
        Write-Host "TEST FAILED or DID NOT COMPLETE" -ForegroundColor Red
        Write-Host ""
        Write-Host "Check transcript for details:" -ForegroundColor Yellow
        Write-Host "  $simDir\transcript" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Last 20 lines of transcript:" -ForegroundColor Cyan
        Get-Content "transcript" -Tail 20
        exit 1
    }
} else {
    Write-Host ""
    Write-Host "No transcript file found!" -ForegroundColor Red
    exit 1
}