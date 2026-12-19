<#
.SYNOPSIS
    Assemble le guide d'utilisation HTML a partir des sources Markdown.

.DESCRIPTION
    Source unique : docs/guide-utilisation/src/
      chapitres/*.md   contenu, un fichier par chapitre, avec en-tete YAML
      diagrammes/*.svg diagrammes vectoriels inseres tels quels
      gabarit.html     coque partagee (styles, rail, script)

    Le script genere :
      - la numerotation des chapitres et leurs ancres
      - les ancres des sous-sections
      - le sommaire lateral avec ses groupes et ses sous-menus
      - les liens « chapitre suivant »

    Rien de tout cela n'est a maintenir a la main.

.PARAMETER Inline
    Produit en plus une version autonome (captures encodees en data URI),
    adaptee a une publication ou a un envoi par courriel.

.EXAMPLE
    powershell -File scripts/build-guide.ps1
    powershell -File scripts/build-guide.ps1 -Inline
#>
[CmdletBinding()]
param(
    [ValidateSet('all', 'complete', 'administrateur', 'comptable', 'proprietaire', 'utilisateur')]
    [string]$Profile = 'all',
    [switch]$Inline,
    [string]$OutFile,
    [string]$InlineOutFile
)

$ErrorActionPreference = 'Stop'

if ($Profile -eq 'all') {
    foreach ($name in @('complete', 'administrateur', 'comptable', 'proprietaire', 'utilisateur')) {
        if ($name -eq 'complete') {
            & $PSCommandPath -Profile $name -Inline:$Inline -OutFile $OutFile -InlineOutFile $InlineOutFile
        } else {
            & $PSCommandPath -Profile $name -Inline:$Inline
        }
    }
    return
}

$root      = Split-Path -Parent $PSScriptRoot
$guideDir  = Join-Path $root 'docs\guide-utilisation'
$srcDir    = Join-Path $guideDir 'src'
$chapDir   = Join-Path $srcDir 'chapitres'
$diagDir   = Join-Path $srcDir 'diagrammes'
$template  = Join-Path $srcDir 'gabarit.html'

$stem = if ($Profile -eq 'complete') { 'guide-resido' } else { "guide-$Profile" }
if (-not $OutFile)       { $OutFile       = Join-Path $guideDir "$stem.html" }
if (-not $InlineOutFile) { $InlineOutFile = Join-Path $guideDir "$stem-autonome.html" }

foreach ($p in @($chapDir, $diagDir, $template)) {
    if (-not (Test-Path $p)) { throw "Source introuvable : $p" }
}

# ── Outils de conversion ────────────────────────────────────────────────

# Les tables de hachage PowerShell ignorent la casse : on passe le texte en
# minuscules d'abord, la table ne contient donc que des minuscules.
$script:AccentMap = @{
    'à'='a';'â'='a';'ä'='a';'é'='e';'è'='e';'ê'='e';'ë'='e';'î'='i';'ï'='i'
    'ô'='o';'ö'='o';'ù'='u';'û'='u';'ü'='u';'ç'='c';'œ'='oe'
}

function ConvertTo-Slug {
    param([string]$Text, [int]$MaxWords = 3)
    $t = ($Text -replace '<[^>]+>', '').ToLowerInvariant()
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $t.ToCharArray()) {
        $k = [string]$ch
        if ($script:AccentMap.ContainsKey($k)) { [void]$sb.Append($script:AccentMap[$k]) }
        else { [void]$sb.Append($k) }
    }
    $t = $sb.ToString()
    $t = $t -replace '[^a-z0-9]+', '-'
    $t = $t.Trim('-')
    $words = $t -split '-' | Where-Object { $_ }
    if ($words.Count -gt $MaxWords) { $words = $words[0..($MaxWords - 1)] }
    return ($words -join '-')
}

function Convert-Inline {
    <#  Gras, code, liens, italique. Le HTML brut passe tel quel :
        c'est ainsi qu'on garde les pastilles de statut dans les tableaux. #>
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return '' }

    # Le contenu des `code` est mis de cote pour echapper aux autres regles.
    $stash = @{}
    $n = 0
    $Text = [regex]::Replace($Text, '`([^`]+)`', {
        param($m)
        $key = "%%CODE$script:stashIndex%%"
        $script:stashIndex++
        $script:stashTable[$key] = '<code>' + $m.Groups[1].Value + '</code>'
        return $key
    })

    $Text = $Text -replace '\*\*([^*]+)\*\*', '<strong>$1</strong>'
    $Text = [regex]::Replace($Text, '\[([^\]]+)\]\((https?://[^)\s]+)\)',
        '<a href="$2" target="_blank" rel="noopener noreferrer">$1</a>')
    $Text = [regex]::Replace($Text, '\[([^\]]+)\]\((#[^)\s]+)\)', '<a href="$2">$1</a>')
    $Text = [regex]::Replace($Text, '(?<![\w*])\*([^*]+)\*(?![\w*])', '<em>$1</em>')

    foreach ($k in $script:stashTable.Keys) { $Text = $Text.Replace($k, $script:stashTable[$k]) }
    $script:stashTable.Clear()

    return $Text
}

function Test-NumericCell {
    param([string]$Html)
    $plain = ($Html -replace '<[^>]+>', '').Trim()
    if ($plain -eq '') { return $false }
    if ($plain -match '^[\d\s.,%€+\-]+$') { return $true }
    # Cellule reduite a un unique <code> COURT : valeur de reference, alignee.
    # La limite evite d'appliquer « nowrap » a de longs identifiants, ce qui
    # elargirait inutilement le tableau.
    if ($Html -match '^\s*<code>([^<]*)</code>\s*$' -and $Matches[1].Length -le 12) { return $true }
    return $false
}

# ── Analyse d'un chapitre ───────────────────────────────────────────────

function Read-Chapter {
    param([string]$Path)

    $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $raw = $raw -replace "`r`n", "`n"
    if ($raw -notmatch '(?s)^---\n(.*?)\n---\n(.*)$') {
        throw "En-tete YAML absent ou malforme : $Path"
    }
    # $Matches est ecrase par le premier -match de la boucle : on met de cote.
    $metaBlock = $Matches[1]
    $bodyText  = $Matches[2]

    $meta = @{}
    foreach ($line in ($metaBlock -split "`n")) {
        if ($line -match '^\s*([A-Za-z_]+)\s*:\s*(.*)$') {
            $meta[$Matches[1]] = $Matches[2].Trim()
        }
    }
    foreach ($k in @('id', 'titre')) {
        if (-not $meta.ContainsKey($k)) { throw "Champ '$k' manquant dans $Path" }
    }
    return [pscustomobject]@{
        Meta  = $meta
        Body  = $bodyText
        Path  = $Path
    }
}

function Convert-Body {
    <# Transforme le corps Markdown d'un chapitre en HTML.
       Renvoie le HTML ; alimente $Subs avec les sous-sections rencontrees. #>
    param([string]$Body, [string]$ChapterId, [System.Collections.ArrayList]$Subs)

    $lines = $Body -split "`n"
    $out   = New-Object System.Collections.ArrayList
    $i     = 0
    $usedSlugs = @{}

    while ($i -lt $lines.Count) {
        $line = $lines[$i]

        if ($line.Trim() -eq '') { $i++; continue }

        # ── Bloc de code encadre par ``` ─────────────────────────────────
        if ($line -match '^[`]{3}') {
            $i++
            $buf = New-Object System.Collections.ArrayList
            while ($i -lt $lines.Count -and $lines[$i] -notmatch '^```') {
                [void]$buf.Add($lines[$i]); $i++
            }
            $i++
            $code = ($buf -join "`n").Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
            [void]$out.Add('  <pre class="code"><code>' + $code + '</code></pre>')
            continue
        }

        # ── Directives :::xxx ────────────────────────────────────────────
        if ($line -match '^:::(\S+)\s*(.*)$') {
            $kind = $Matches[1]
            $directiveArgs = $Matches[2]
            $i++
            $buf = New-Object System.Collections.ArrayList
            while ($i -lt $lines.Count -and $lines[$i].Trim() -ne ':::') {
                [void]$buf.Add($lines[$i]); $i++
            }
            $i++   # saute le ::: de fermeture
            $inner = ($buf -join "`n").Trim()

            switch ($kind) {
                'note' {
                    $cls = ''; $label = ''
                    if ($directiveArgs -match '^(.*?)\|(.*)$') {
                        $cls = $Matches[1].Trim(); $label = $Matches[2].Trim()
                    } else { $cls = $directiveArgs.Trim() }
                    $paras = @(($inner -split "`n`n") | ForEach-Object {
                        '      <p>' + (Convert-Inline ($_ -replace "`n", ' ')) + '</p>'
                    })
                    $c = if ($cls) { ' ' + $cls } else { '' }
                    [void]$out.Add("  <div class=`"note$c`">")
                    if ($label) { [void]$out.Add("    <span class=`"label`">$label</span>") }
                    [void]$out.AddRange($paras)
                    [void]$out.Add('  </div>')
                }
                'capture' {
                    $src = ''; $alt = ''
                    if ($directiveArgs -match '^(.*?)\|(.*)$') {
                        $src = $Matches[1].Trim(); $alt = $Matches[2].Trim()
                    } else { $src = $directiveArgs.Trim() }
                    $cap = Convert-Inline ($inner -replace "`n", ' ')
                    [void]$out.Add('  <figure class="shot">')
                    # Les guides par profil utilisent exclusivement les vues de
                    # production rendues avec le jeu de donnees fictives.
                    $name = [IO.Path]::GetFileNameWithoutExtension($src)
                    $light = "captures/documentation/$name-clair.png"
                    $dark = "captures/documentation/$name-sombre.png"
                    if (!(Test-Path (Join-Path $guideDir $light)) -or !(Test-Path (Join-Path $guideDir $dark))) {
                        throw "Paire de captures fictives manquante : $name"
                    }
                    [void]$out.Add("    <button class=`"capture-link capture-light`" type=`"button`" aria-haspopup=`"dialog`" aria-controls=`"captureZoom`"><img src=`"$light`" alt=`"$alt - theme clair, donnees fictives`" loading=`"lazy`"></button>")
                    [void]$out.Add("    <button class=`"capture-link capture-dark`" type=`"button`" aria-haspopup=`"dialog`" aria-controls=`"captureZoom`"><img src=`"$dark`" alt=`"$alt - theme sombre, donnees fictives`" loading=`"lazy`"></button>")
                    [void]$out.Add("    <figcaption>$cap</figcaption>")
                    [void]$out.Add('  </figure>')
                }
                'diagramme' {
                    $file = ''; $aria = ''
                    if ($directiveArgs -match '^(.*?)\|(.*)$') {
                        $file = $Matches[1].Trim(); $aria = $Matches[2].Trim()
                    } else { $file = $directiveArgs.Trim() }
                    $svgPath = Join-Path $diagDir $file
                    if (-not (Test-Path $svgPath)) { throw "Diagramme introuvable : $svgPath" }
                    $svg = (Get-Content -LiteralPath $svgPath -Raw -Encoding UTF8).Trim()
                    # L'attribut aria-label du .md fait foi.
                    if ($aria) {
                        $svg = [regex]::Replace($svg, 'aria-label="[^"]*"',
                                                'aria-label="' + ($aria -replace '"', '&quot;') + '"', 1)
                    }
                    $cap = Convert-Inline ($inner -replace "`n", ' ')
                    [void]$out.Add('  <figure class="diagram">')
                    [void]$out.Add('    <div class="diagram-frame">')
                    [void]$out.Add($svg)
                    [void]$out.Add('    </div>')
                    [void]$out.Add("    <figcaption>$cap</figcaption>")
                    [void]$out.Add('  </figure>')
                }
                'pieddepage' {
                    $paras = @(($inner -split "`n`n") | ForEach-Object {
                        '    <p>' + (Convert-Inline ($_ -replace "`n", ' ')) + '</p>'
                    })
                    [void]$out.Add('  <footer class="doc">')
                    [void]$out.AddRange($paras)
                    [void]$out.Add('  </footer>')
                }
                default { throw "Directive inconnue « :::$kind » dans $ChapterId" }
            }
            continue
        }

        # ── Titres ───────────────────────────────────────────────────────
        if ($line -match '^###\s+(.*)$') {
            [void]$out.Add('  <h4>' + (Convert-Inline $Matches[1].Trim()) + '</h4>')
            $i++; continue
        }
        if ($line -match '^##\s+(.*)$') {
            $title = $Matches[1].Trim()
            $slug  = "$ChapterId-" + (ConvertTo-Slug $title)
            $u = $slug; $c = 2
            while ($usedSlugs.ContainsKey($u)) { $u = "$slug-$c"; $c++ }
            $usedSlugs[$u] = $true
            [void]$Subs.Add([pscustomobject]@{ Id = $u; Titre = (Convert-Inline $title) })
            [void]$out.Add("  <h3 id=`"$u`">" + (Convert-Inline $title) + '</h3>')
            $i++; continue
        }

        # ── Tableau ──────────────────────────────────────────────────────
        if ($line -match '^\s*\|' -and ($i + 1) -lt $lines.Count -and $lines[$i + 1] -match '^\s*\|[\s:-]+\|') {
            $header = $line
            $i += 2
            $rows = New-Object System.Collections.ArrayList
            while ($i -lt $lines.Count -and $lines[$i] -match '^\s*\|') {
                [void]$rows.Add($lines[$i]); $i++
            }
            function Split-Row([string]$r) {
                $r = $r.Trim().Trim('|')
                # Une barre echappee \| reste dans la cellule.
                $parts = [regex]::Split($r, '(?<!\\)\|')
                return $parts | ForEach-Object { ($_ -replace '\\\|', '|').Trim() }
            }
            [void]$out.Add('  <div class="table-scroll">')
            [void]$out.Add('    <table>')
            [void]$out.Add('      <thead><tr>' +
                (( Split-Row $header | ForEach-Object { '<th>' + (Convert-Inline $_) + '</th>' }) -join '') +
                '</tr></thead>')
            [void]$out.Add('      <tbody>')
            foreach ($r in $rows) {
                $cells = Split-Row $r | ForEach-Object {
                    $h = Convert-Inline $_
                    if (Test-NumericCell $h) { '<td class="num-col">' + $h + '</td>' }
                    else { '<td>' + $h + '</td>' }
                }
                [void]$out.Add('        <tr>' + ($cells -join '') + '</tr>')
            }
            [void]$out.Add('      </tbody>')
            [void]$out.Add('    </table>')
            [void]$out.Add('  </div>')
            continue
        }

        # ── Sequence numerotee ───────────────────────────────────────────
        if ($line -match '^\d+\.\s') {
            $items = New-Object System.Collections.ArrayList
            while ($i -lt $lines.Count) {
                if ($lines[$i] -match '^(\d+)\.\s+(.*)$') {
                    $first = $Matches[2]
                    $i++
                    $cont = New-Object System.Collections.ArrayList
                    while ($i -lt $lines.Count -and ($lines[$i] -match '^\s{2,}\S' -or $lines[$i].Trim() -eq '')) {
                        if ($lines[$i].Trim() -eq '') {
                            # une ligne vide ne termine l'item que si la suivante n'est pas indentee
                            if (($i + 1) -ge $lines.Count -or $lines[$i + 1] -notmatch '^\s{2,}\S') { break }
                        } else { [void]$cont.Add($lines[$i].Trim()) }
                        $i++
                    }
                    $body = ($cont -join ' ').Trim()
                    if ($first -match '^\*\*([^*]+)\*\*\s*$') {
                        $t = Convert-Inline $Matches[1]
                        [void]$items.Add("      <li>`n        <span class=`"t`">$t</span>`n        " +
                                         (Convert-Inline $body) + "`n      </li>")
                    } else {
                        $all = (($first + ' ' + $body)).Trim()
                        [void]$items.Add('      <li>' + (Convert-Inline $all) + '</li>')
                    }
                    while ($i -lt $lines.Count -and $lines[$i].Trim() -eq '') {
                        if (($i + 1) -lt $lines.Count -and $lines[$i + 1] -match '^\d+\.\s') { $i++ }
                        else { break }
                    }
                } else { break }
            }
            [void]$out.Add('  <ol class="steps">')
            [void]$out.AddRange($items)
            [void]$out.Add('  </ol>')
            continue
        }

        # ── Liste a puces ────────────────────────────────────────────────
        if ($line -match '^-\s+(.*)$') {
            $items = New-Object System.Collections.ArrayList
            while ($i -lt $lines.Count) {
                if ($lines[$i] -match '^-\s+(.*)$') {
                    $first = $Matches[1]
                    $i++
                    $cont = New-Object System.Collections.ArrayList
                    while ($i -lt $lines.Count -and $lines[$i] -match '^\s{2,}\S') {
                        [void]$cont.Add($lines[$i].Trim()); $i++
                    }
                    $all = (($first + ' ' + ($cont -join ' '))).Trim()
                    [void]$items.Add('    <li>' + (Convert-Inline $all) + '</li>')
                } elseif ($lines[$i].Trim() -eq '' -and ($i + 1) -lt $lines.Count -and $lines[$i + 1] -match '^-\s') {
                    $i++
                } else { break }
            }
            [void]$out.Add('  <ul class="plain">')
            [void]$out.AddRange($items)
            [void]$out.Add('  </ul>')
            continue
        }

        # ── Paragraphes ──────────────────────────────────────────────────
        $paras = New-Object System.Collections.ArrayList
        while ($i -lt $lines.Count) {
            $chunk = New-Object System.Collections.ArrayList
            while ($i -lt $lines.Count -and $lines[$i].Trim() -ne '' -and
                   $lines[$i] -notmatch '^(:::|[`]{3}|#{2,3}\s|\d+\.\s|-\s|\s*\|)') {
                [void]$chunk.Add($lines[$i].Trim()); $i++
            }
            if ($chunk.Count -gt 0) {
                [void]$paras.Add('    <p>' + (Convert-Inline ($chunk -join ' ')) + '</p>')
            }
            if ($i -lt $lines.Count -and $lines[$i].Trim() -eq '') {
                $i++
                if ($i -lt $lines.Count -and $lines[$i] -match '^(:::|[`]{3}|#{2,3}\s|\d+\.\s|-\s|\s*\|)') { break }
            } else { break }
        }
        if ($paras.Count -gt 0) {
            [void]$out.Add('  <div class="prose">')
            [void]$out.AddRange($paras)
            [void]$out.Add('  </div>')
        }
    }

    return ($out -join "`n")
}

# ── Assemblage ──────────────────────────────────────────────────────────

$script:stashTable = @{}
$script:stashIndex = 0

$files = Get-ChildItem -LiteralPath $chapDir -Filter '*.md' | Sort-Object Name
$profileDir = Join-Path $srcDir 'profils'
$profiles = Get-Content (Join-Path $profileDir 'guides.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$configuration = $profiles.$Profile
if ($Profile -ne 'complete') {
    $files = @($configuration.chapitres | ForEach-Object {
        $file = if ($_ -like 'profils/*') { Join-Path $srcDir $_ } else { Join-Path $chapDir $_ }
        Get-Item -LiteralPath $file
    })
}
if ($files.Count -eq 0) { throw "Aucun chapitre dans $chapDir" }

$chapters = New-Object System.Collections.ArrayList
foreach ($f in $files) {
    $ch = Read-Chapter $f.FullName
    $subs = New-Object System.Collections.ArrayList
    $html = Convert-Body -Body $ch.Body -ChapterId $ch.Meta['id'] -Subs $subs
    [void]$chapters.Add([pscustomobject]@{
        Id          = $ch.Meta['id']
        Numero      = $(if ($ch.Meta.ContainsKey('numero')) { $ch.Meta['numero'] } else { '' })
        Titre       = $ch.Meta['titre']
        Emplacement = $(if ($ch.Meta.ContainsKey('emplacement')) { $ch.Meta['emplacement'] } else { '' })
        Groupe      = $(if ($ch.Meta.ContainsKey('groupe')) { $ch.Meta['groupe'] } else { '' })
        Menu        = $(if ($ch.Meta.ContainsKey('menu')) { $ch.Meta['menu'] } else { $ch.Meta['titre'] })
        Html        = $html
        Subs        = $subs
        Fichier     = $f.Name
    })
}

# ── Sommaire lateral ────────────────────────────────────────────────────
$nav = New-Object System.Collections.ArrayList
$currentGroup = $null
foreach ($c in $chapters) {
    if ($c.Groupe -and $c.Groupe -ne $currentGroup) {
        if ($null -ne $currentGroup) { [void]$nav.Add('') }
        [void]$nav.Add("    <div class=`"group`">$($c.Groupe)</div>")
        $currentGroup = $c.Groupe
    }
    $num = if ($c.Numero) { $c.Numero } else { '&mdash;' }
    [void]$nav.Add("    <div class=`"item`" data-chapter=`"$($c.Id)`">")
    [void]$nav.Add("      <a href=`"#$($c.Id)`"><span class=`"num`">$num</span><span>$($c.Menu)</span></a>")
    if ($c.Subs.Count -gt 0) {
        [void]$nav.Add('      <div class="sub">')
        foreach ($s in $c.Subs) {
            [void]$nav.Add("        <a href=`"#$($s.Id)`">$($s.Titre)</a>")
        }
        [void]$nav.Add('      </div>')
    }
    [void]$nav.Add('    </div>')
}

# ── Sections de chapitre ────────────────────────────────────────────────
$body = New-Object System.Collections.ArrayList
for ($k = 0; $k -lt $chapters.Count; $k++) {
    $c = $chapters[$k]
    $num = if ($c.Numero) { $c.Numero } else { '&mdash;' }
    [void]$body.Add("<section class=`"chapter`" id=`"$($c.Id)`">")
    [void]$body.Add('  <div class="chapter-head">')
    [void]$body.Add("    <span class=`"n`">$num</span>")
    [void]$body.Add("    <h2>$($c.Titre)</h2>")
    if ($c.Emplacement) { [void]$body.Add("    <span class=`"loc`">$($c.Emplacement)</span>") }
    [void]$body.Add('  </div>')
    [void]$body.Add('')
    [void]$body.Add($c.Html)
    # Pas de pagination de chapitre : la navigation passe par le sommaire,
    # qui suit la lecture et reste visible en permanence.
    [void]$body.Add('</section>')
    [void]$body.Add('')
}

$page = Get-Content -LiteralPath $template -Raw -Encoding UTF8
$title = if ($Profile -eq 'complete') { "Guide d'utilisation" } else { $configuration.titre }
$description = if ($Profile -eq 'complete') { 'Toutes les procedures de Resido.' } else { $configuration.description }
$page = $page.Replace('{{TITRE}}', $title).Replace('{{DESCRIPTION}}', $description)
$page = $page.Replace('{{NOMBRE}}', [string]$chapters.Count)
$page = $page.Replace('{{SOMMAIRE}}',  ($nav  -join "`n"))
$page = $page.Replace('{{CHAPITRES}}', ($body -join "`n"))
# Un guide est autonome : les renvois vers des chapitres reserves a un autre
# profil deviennent du texte, jamais des liens internes sans destination.
$ids = @{}
foreach ($match in [regex]::Matches($page, '\bid="([^"]+)"')) { $ids[$match.Groups[1].Value] = $true }
$page = [regex]::Replace($page, '<a href="#([^"]+)">(.*?)</a>', {
    param($match)
    if ($ids.ContainsKey($match.Groups[1].Value)) { return $match.Value }
    return $match.Groups[2].Value
})

$utf8 = New-Object System.Text.UTF8Encoding $false
$page = [regex]::Replace($page, '(?m)^[ \t]+(?=\r?$)', '')
[System.IO.File]::WriteAllText($OutFile, $page, $utf8)

$subTotal = ($chapters | ForEach-Object { $_.Subs.Count } | Measure-Object -Sum).Sum
Write-Output "Chapitres     : $($chapters.Count)"
Write-Output "Sous-sections : $subTotal"
Write-Output "Genere        : $OutFile ($([math]::Round((Get-Item $OutFile).Length / 1KB)) Ko)"

# ── Version autonome ────────────────────────────────────────────────────
if ($Inline) {
    $count = 0
    $inlined = [regex]::Replace($page, 'src="(captures/[^"]+)"', {
        param($m)
        $rel  = $m.Groups[1].Value
        $path = Join-Path $guideDir ($rel -replace '/', '\')
        if (-not (Test-Path $path)) { throw "Capture introuvable : $path" }
        $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
        $script:inlineCount++
        return 'src="data:image/png;base64,' + $b64 + '"'
    })
    [System.IO.File]::WriteAllText($InlineOutFile, $inlined, $utf8)
    $mb = [math]::Round((Get-Item $InlineOutFile).Length / 1MB, 2)
    Write-Output "Autonome      : $InlineOutFile ($mb Mo, $script:inlineCount captures integrees)"
    if ((Get-Item $InlineOutFile).Length -gt 16MB) {
        Write-Warning 'La version autonome depasse 16 Mo.'
    }
}
