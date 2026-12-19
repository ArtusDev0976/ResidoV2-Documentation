[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$repository = 'ArtusDev0976/ResidoV2-Documentation'
$remote = "https://github.com/$repository.git"
gh api user --jq .login
if ($LASTEXITCODE -ne 0) { throw 'Connexion GitHub requise : gh auth login -h github.com -p https -w --scopes workflow' }
& (Join-Path $PSScriptRoot 'build-guide.ps1')
if (-not $?) { throw 'Generation des guides en echec' }
python scripts/verify-documentation.py
if ($LASTEXITCODE -ne 0) { throw 'Validation des guides en echec' }
if (Get-Command node -ErrorAction SilentlyContinue) {
    node scripts/verify-documentation-behavior.cjs
    if ($LASTEXITCODE -ne 0) { throw 'Validation des interactions en echec' }
} else {
    Write-Host 'Node.js absent sur ce poste : les tests des interactions seront executes sur GitHub avant le deploiement.'
}
# Windows PowerShell converts redirected native stderr into error records.
# A missing repository is expected here during the first publication.
$ErrorActionPreference = 'Continue'
gh repo view $repository --json nameWithOwner 2>$null
$repositoryExists = $LASTEXITCODE -eq 0
$ErrorActionPreference = 'Stop'
if (-not $repositoryExists) {
    gh repo create $repository --public --description 'Guides HTML de Resido : administrateur, comptable, proprietaire et utilisateur'
    if ($LASTEXITCODE -ne 0) { throw 'Creation du depot impossible' }
}
$visibility = gh repo view $repository --json isPrivate --jq .isPrivate
if ($LASTEXITCODE -ne 0 -or $visibility -ne 'false') { throw 'Le depot doit etre public pour cette publication' }
if (-not (Test-Path -LiteralPath '.git')) {
    git init -b main
    if ($LASTEXITCODE -ne 0) { throw 'Initialisation Git impossible' }
}
$ErrorActionPreference = 'Continue'
$existingRemote = git remote get-url origin 2>$null
$hasOrigin = $LASTEXITCODE -eq 0
$ErrorActionPreference = 'Stop'
if (-not $hasOrigin) { git remote add origin $remote }
elseif ($existingRemote -ne $remote) { throw "Depot origin inattendu : $existingRemote" }
if ($LASTEXITCODE -ne 0) { throw 'Configuration origin impossible' }
git add -- README.md .gitignore .github Resido.Documentation.csproj docs scripts
if ($LASTEXITCODE -ne 0) { throw 'Preparation du commit impossible' }
git diff --cached --quiet
if ($LASTEXITCODE -eq 1) {
    git commit -m 'Publier les guides HTML de Resido et leur generation'
    if ($LASTEXITCODE -ne 0) { throw 'Commit impossible' }
}
git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push -u origin main
if ($LASTEXITCODE -ne 0) { throw 'Publication Git impossible' }
$ErrorActionPreference = 'Continue'
$pages = gh api "repos/$repository/pages" --jq .build_type 2>$null
$pagesExists = $LASTEXITCODE -eq 0
$ErrorActionPreference = 'Stop'
if ($pagesExists) {
    gh api "repos/$repository/pages" --method PUT -f build_type=workflow --silent
} else {
    gh api "repos/$repository/pages" --method POST -f build_type=workflow --silent
}
if ($LASTEXITCODE -ne 0) { throw 'Activation de GitHub Pages impossible' }
gh workflow run documentation.yml --repo $repository --ref main
if ($LASTEXITCODE -ne 0) { throw 'Declenchement du deploiement impossible' }
Write-Output 'Publication demandee : https://artusdev0976.github.io/ResidoV2-Documentation/'
