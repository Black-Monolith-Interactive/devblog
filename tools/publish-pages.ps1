$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $RepoRoot
try {
    $remoteUrl = git remote get-url origin
    if (-not $remoteUrl) { throw "No 'origin' remote configured." }

    Write-Host "Building site..."
    npm.cmd run build
    if ($LASTEXITCODE -ne 0) { throw "npm run build failed with exit code $LASTEXITCODE" }

    $distDir = Join-Path $RepoRoot "dist"
    if (-not (Test-Path $distDir)) { throw "dist/ folder not found after build." }

    $tmpDir = Join-Path ([IO.Path]::GetTempPath()) ("devblog-gh-pages-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tmpDir | Out-Null
    try {
        Copy-Item -Path (Join-Path $distDir "*") -Destination $tmpDir -Recurse -Force
        New-Item -ItemType File -Path (Join-Path $tmpDir ".nojekyll") -Force | Out-Null

        Push-Location $tmpDir
        try {
            git init | Out-Null
            git checkout -B gh-pages | Out-Null
            git config user.name (git -C $RepoRoot config user.name)
            git config user.email (git -C $RepoRoot config user.email)
            git add -A | Out-Null
            git commit -m "deploy: publish site to gh-pages" | Out-Null
            git remote add origin $remoteUrl
            git push -f origin gh-pages
            if ($LASTEXITCODE -ne 0) { throw "git push gh-pages failed with exit code $LASTEXITCODE" }
        } finally {
            Pop-Location
        }
    } finally {
        if (Test-Path $tmpDir) { Remove-Item -Path $tmpDir -Recurse -Force }
    }
    Write-Host "Published dist/ to origin gh-pages."
} finally {
    Pop-Location
}
