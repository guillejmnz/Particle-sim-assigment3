[CmdletBinding()]
param(
    [switch]$Run,
    [switch]$OpenVisualStudio,
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Release'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$projectRoot = $PSScriptRoot

function Get-VerifiedArchive {
    param([string]$Url, [string]$Destination, [string]$Sha256)

    if (Test-Path -LiteralPath $Destination) {
        if ((Get-FileHash -LiteralPath $Destination -Algorithm SHA256).Hash -eq $Sha256) {
            return
        }
    }

    $partialPath = $Destination + '.partial'
    Write-Host ('Downloading ' + [IO.Path]::GetFileName($Destination))
    Invoke-WebRequest -Uri $Url -OutFile $partialPath -UseBasicParsing -TimeoutSec 180

    if ((Get-FileHash -LiteralPath $partialPath -Algorithm SHA256).Hash -ne $Sha256) {
        throw ('Download checksum failed: ' + [IO.Path]::GetFileName($Destination))
    }

    Move-Item -LiteralPath $partialPath -Destination $Destination -Force
}

Push-Location -LiteralPath $projectRoot

try {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (-not (Test-Path -LiteralPath $vswhere)) {
        throw 'Visual Studio Installer was not found. Install Visual Studio with Desktop development with C++.'
    }

    $visualStudios = @(& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -format json | ConvertFrom-Json)
    if ($visualStudios.Count -eq 0) {
        throw 'MSVC was not found. Add Desktop development with C++ in Visual Studio Installer.'
    }

    $visualStudio = $visualStudios[0]
    $majorVersion = ([version]$visualStudio.installationVersion).Major
    if ($majorVersion -ge 18) {
        $generator = 'vs2026'
    } elseif ($majorVersion -eq 17) {
        $generator = 'vs2022'
    } else {
        throw 'This setup requires Visual Studio 2022 or newer.'
    }

    $msbuild = Join-Path $visualStudio.installationPath 'MSBuild\Current\Bin\MSBuild.exe'
    if (-not (Test-Path -LiteralPath $msbuild)) {
        throw 'MSBuild was not found. Add the C++ workload in Visual Studio Installer.'
    }

    Write-Host ('Using ' + $visualStudio.displayName + ', MSVC, x64')
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $dependencyRoot = Join-Path $projectRoot '.dependencies'
    $toolRoot = Join-Path $projectRoot '.tools'
    New-Item -ItemType Directory -Path $dependencyRoot, $toolRoot -Force | Out-Null

    $raylibArchive = Join-Path $dependencyRoot 'raylib-6.2_win64_msvc16.zip'
    Get-VerifiedArchive -Url 'https://github.com/raysan5/raylib/releases/download/6.2/raylib-6.2_win64_msvc16.zip' -Destination $raylibArchive -Sha256 '8467b5dd6db4d7ab942f3148a3d30d93be6ed9b2fab88069d177e59604268ebd'

    $raylibRoot = Join-Path $dependencyRoot 'raylib-6.2_win64_msvc16'
    if (-not ((Test-Path -LiteralPath (Join-Path $raylibRoot 'include\raylib.h')) -and (Test-Path -LiteralPath (Join-Path $raylibRoot 'lib\raylib.lib')))) {
        Expand-Archive -LiteralPath $raylibArchive -DestinationPath $dependencyRoot -Force
    }

    if (-not ((Test-Path -LiteralPath (Join-Path $raylibRoot 'include\raylib.h')) -and (Test-Path -LiteralPath (Join-Path $raylibRoot 'lib\raylib.lib')))) {
        throw 'The Raylib archive did not contain the expected include and lib folders.'
    }

    $premakeRoot = Join-Path $toolRoot 'premake-5.0.0'
    $premake = Join-Path $projectRoot 'premake5.exe'
    if (-not (Test-Path -LiteralPath $premake)) {
        $installedPremake = Get-Command premake5.exe -ErrorAction SilentlyContinue
        if ($null -ne $installedPremake) {
            $premake = $installedPremake.Source
        } else {
            $premake = Join-Path $premakeRoot 'premake5.exe'
        }
    }

    $supportedGenerator = $false
    if (Test-Path -LiteralPath $premake) {
        $premakeHelp = & $premake --help | Out-String
        $supportedGenerator = $premakeHelp -match ('(?m)^\s*' + $generator + '\s')
    }

    if (-not $supportedGenerator) {
        $premakeArchive = Join-Path $toolRoot 'premake-5.0.0-windows.zip'
        Get-VerifiedArchive -Url 'https://github.com/premake/premake-core/releases/download/v5.0.0/premake-5.0.0-windows.zip' -Destination $premakeArchive -Sha256 '15e63506eed5dfd526b96c8e957a7feff2be6cfe70f46e353bfe4813b82e2fdc'
        Expand-Archive -LiteralPath $premakeArchive -DestinationPath $premakeRoot -Force
        $premake = Join-Path $premakeRoot 'premake5.exe'
    }
    if (-not (Test-Path -LiteralPath $premake)) {
        throw 'The Premake archive did not contain premake5.exe.'
    }

    Write-Host 'Generating the Visual Studio project...'
    & $premake ('--raylib=' + $raylibRoot) $generator
    if ($LASTEXITCODE -ne 0) {
        throw 'Premake could not generate the project.'
    }

    $projectFile = Join-Path $projectRoot 'build\ParticleSimulation.vcxproj'
    Write-Host ('Building ' + $Configuration + ' x64...')
    & $msbuild $projectFile /m /nologo /verbosity:minimal ('/p:Configuration=' + $Configuration) /p:Platform=x64
    if ($LASTEXITCODE -ne 0) {
        throw 'The MSVC build failed. Read the compiler or linker errors above.'
    }

    $executable = Join-Path $projectRoot ('bin\' + $Configuration + '\ParticleSimulation.exe')
    if (-not (Test-Path -LiteralPath $executable)) {
        throw 'The build finished without producing the expected executable.'
    }

    Write-Host ('Built successfully: ' + $executable)

    if ($OpenVisualStudio) {
        $solution = Join-Path $projectRoot 'build\ParticleSimulation.sln'
        $newSolution = Join-Path $projectRoot 'build\ParticleSimulation.slnx'
        if ($generator -eq 'vs2026' -and (Test-Path -LiteralPath $newSolution)) {
            $solution = $newSolution
        }
        if (-not (Test-Path -LiteralPath $solution)) {
            throw 'The generated Visual Studio solution was not found.'
        }
        $devenv = Join-Path $visualStudio.installationPath 'Common7\IDE\devenv.exe'
        Start-Process -FilePath $devenv -ArgumentList ('"' + $solution + '"')
    }

    if ($Run) {
        Start-Process -FilePath $executable -WorkingDirectory $projectRoot
    }
} catch {
    Write-Host ('Setup failed: ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
