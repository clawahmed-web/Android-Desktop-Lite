$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeArguments\RuntimeArguments.psm1'
Import-Module $modulePath -Force

$fixtureRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('adl-launch-validator-' + [guid]::NewGuid().ToString('N'))
$runtimeRoot = Join-Path $fixtureRoot 'runtime'
$workingDirectory = Join-Path $runtimeRoot 'bin'
$guestImageRoot = Join-Path $fixtureRoot 'images'
$executablePath = Join-Path $workingDirectory 'runtime.exe'
$guestImagePath = Join-Path $guestImageRoot 'guest.img'
$outsideRoot = Join-Path $fixtureRoot 'outside'
$outsideExecutable = Join-Path $outsideRoot 'other.exe'
$outsideImage = Join-Path $outsideRoot 'other.img'
$createdDirectories = @($runtimeRoot, $workingDirectory, $guestImageRoot, $outsideRoot)
$createdFiles = @($executablePath, $guestImagePath, $outsideExecutable, $outsideImage)
try {
    foreach ($directory in $createdDirectories) { $null = New-Item -ItemType Directory -Path $directory -Force }
    foreach ($file in $createdFiles) { [System.IO.File]::WriteAllText($file, 'synthetic launch fixture') }

    $request = [pscustomobject]@{
        schemaVersion = 1
        runtimeRoot = $runtimeRoot
        executablePath = $executablePath
        workingDirectory = $workingDirectory
        guestImageRoot = $guestImageRoot
        guestImagePath = $guestImagePath
        arguments = [string[]]@('--headless', '--fixture-mode')
    }
    $allowed = [string[]]@('--headless', '--fixture-mode')
    $beforeHashes = @{}
    foreach ($file in $createdFiles) { $beforeHashes[$file] = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash }

    $valid = Test-AndroidDesktopLiteLaunchRequest -Request $request -AllowedArgumentTokens $allowed
    if (-not $valid.success -or $valid.code -ne 'OK' -or $valid.state -ne 'validated' -or
        $valid.request.executablePath -ne [System.IO.Path]::GetFullPath($executablePath) -or
        $valid.request.arguments.Count -ne 2) {
        throw 'A valid synthetic local request should pass without starting a process.'
    }

    $missing = [pscustomobject]@{ schemaVersion = 1; runtimeRoot = $runtimeRoot; executablePath = $executablePath; workingDirectory = $workingDirectory; guestImageRoot = $guestImageRoot; guestImagePath = $guestImagePath }
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $missing -AllowedArgumentTokens $allowed).code -ne 'INVALID_REQUEST') {
        throw 'A request missing its argument array must be rejected.'
    }

    $relative = $request | Select-Object *
    $relative.executablePath = '.\runtime.exe'
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $relative -AllowedArgumentTokens $allowed).code -ne 'INVALID_EXECUTABLE_PATH') {
        throw 'A relative executable path must be rejected.'
    }

    $missingRoot = $request | Select-Object *
    $missingRoot.runtimeRoot = Join-Path $fixtureRoot 'not-created'
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $missingRoot -AllowedArgumentTokens $allowed).code -ne 'INVALID_RUNTIME_ROOT') {
        throw 'A missing runtime root must be rejected.'
    }

    $network = $request | Select-Object *
    $network.executablePath = '\\server\share\runtime.exe'
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $network -AllowedArgumentTokens $allowed).code -ne 'PATH_NOT_LOCAL') {
        throw 'A network executable path must be rejected.'
    }

    $devicePath = $request | Select-Object *
    $devicePath.executablePath = '\\?\C:\device\runtime.exe'
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $devicePath -AllowedArgumentTokens $allowed).code -ne 'PATH_NOT_LOCAL') {
        throw 'A Windows device-namespace path must be rejected.'
    }

    $traversal = $request | Select-Object *
    $traversal.executablePath = (Join-Path $runtimeRoot '..\outside\other.exe')
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $traversal -AllowedArgumentTokens $allowed).code -ne 'PATH_TRAVERSAL') {
        throw 'A traversal path must be rejected before path resolution.'
    }

    $outsideExecutableRequest = $request | Select-Object *
    $outsideExecutableRequest.executablePath = $outsideExecutable
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $outsideExecutableRequest -AllowedArgumentTokens $allowed).code -ne 'EXECUTABLE_OUTSIDE_RUNTIME_ROOT') {
        throw 'An executable outside the selected runtime root must be rejected.'
    }

    $outsideImageRequest = $request | Select-Object *
    $outsideImageRequest.guestImagePath = $outsideImage
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $outsideImageRequest -AllowedArgumentTokens $allowed).code -ne 'GUEST_IMAGE_OUTSIDE_SELECTED_ROOT') {
        throw 'An image outside the separately selected image root must be rejected.'
    }

    $outsideWorkingRequest = $request | Select-Object *
    $outsideWorkingRequest.workingDirectory = $outsideRoot
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $outsideWorkingRequest -AllowedArgumentTokens $allowed).code -ne 'WORKING_DIRECTORY_OUTSIDE_RUNTIME_ROOT') {
        throw 'A working directory outside the runtime root must be rejected.'
    }

    $unsupported = $request | Select-Object *
    $unsupported.arguments = [string[]]@('--headless', '--unapproved')
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $unsupported -AllowedArgumentTokens $allowed).code -ne 'UNSUPPORTED_ARGUMENT') {
        throw 'An argument outside the adapter allowlist must be rejected.'
    }

    $scalarArgument = $request | Select-Object *
    $scalarArgument.arguments = '--headless'
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $scalarArgument -AllowedArgumentTokens $allowed).code -ne 'MALFORMED_ARGUMENTS') {
        throw 'A single command-line string must be rejected instead of a token array.'
    }

    $newlineArgument = $request | Select-Object *
    $newlineArgument.arguments = [string[]]@('--headless' + "`n" + '--unapproved')
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $newlineArgument -AllowedArgumentTokens $allowed).code -ne 'MALFORMED_ARGUMENTS') {
        throw 'An argument containing a newline must be rejected.'
    }

    $badSchema = $request | Select-Object *
    $badSchema.schemaVersion = 2
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $badSchema -AllowedArgumentTokens $allowed).code -ne 'INVALID_REQUEST') {
        throw 'Unsupported request versions must be rejected.'
    }

    $extraField = $request | Select-Object *
    $extraField | Add-Member -NotePropertyName shellCommand -NotePropertyValue 'must-not-be-accepted'
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $extraField -AllowedArgumentTokens $allowed).code -ne 'INVALID_REQUEST') {
        throw 'Unknown request fields must be rejected.'
    }
    if ((Test-AndroidDesktopLiteLaunchRequest -Request $request -AllowedArgumentTokens ([string[]]@('--headless', "bad`nflag"))).code -ne 'INVALID_ARGUMENT_ALLOWLIST') {
        throw 'Malformed adapter argument allowlists must be rejected.'
    }

    $moduleText = [System.IO.File]::ReadAllText($modulePath)
    if ($moduleText -match '(?i)Start-Process|ProcessStartInfo|System\.Diagnostics\.Process|Invoke-WebRequest|Invoke-RestMethod|HttpClient|WebClient') {
        throw 'Patch 014 must validate only and must not launch a process or use network APIs.'
    }
    foreach ($file in $createdFiles) {
        if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $beforeHashes[$file]) {
            throw 'Launch validation altered a fixture file.'
        }
    }
}
finally {
    foreach ($file in $createdFiles) { Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue }
    foreach ($directory in @($workingDirectory, $runtimeRoot, $guestImageRoot, $outsideRoot, $fixtureRoot)) {
        Remove-Item -LiteralPath $directory -Force -ErrorAction SilentlyContinue
    }
}

Write-Output 'PASS: local-root path checks, out-of-root rejection, argument allowlist, malformed requests, no launch/network APIs, and unchanged fixtures.'

