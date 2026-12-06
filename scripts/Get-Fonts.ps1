$ErrorActionPreference = 'Stop'
$destination = Join-Path (Split-Path -Parent $PSScriptRoot) 'assets/fonts'
$null = New-Item -ItemType Directory -Path $destination -Force
$source = 'https://raw.githubusercontent.com/google/fonts/4662aa00aa3cbe69de11428b65ead922c2ab9683/ofl'
$fonts = @(
    @{ Path = 'cairo/Cairo%5Bslnt%2Cwght%5D.ttf'; Name = 'Cairo-Variable.ttf'; Hash = '667C987182391C91F4E57A2F455B1794FB5E3EE6CA4EF3383E86BB690FA9C964' }
    @{ Path = 'cairo/OFL.txt'; Name = 'Cairo-OFL.txt'; Hash = 'A4554E1799D42E1405924B61EB0E0722AE1623B1F1F07F995348F96C496362A9' }
    @{ Path = 'amiri/Amiri-Bold.ttf'; Name = 'Amiri-Bold.ttf'; Hash = 'CFCCB794268E7D573D857E6D6A67F89CF8A053E8FFD85DFA0C8EC1BB36FC4827' }
    @{ Path = 'amiri/OFL.txt'; Name = 'Amiri-OFL.txt'; Hash = '72DE68E5954F4FDD24702292EF5A32F003CA960EC9330DC86E5EEFB5DFFB9B22' }
)
foreach ($font in $fonts) {
    $file = Join-Path $destination $font.Name
    if ((Test-Path $file) -and (Get-FileHash $file).Hash -eq $font.Hash) { continue }
    $temporary = "$file.download"
    Invoke-WebRequest "$source/$($font.Path)" -OutFile $temporary
    if ((Get-FileHash $temporary).Hash -ne $font.Hash) {
        throw "Checksum mismatch for $($font.Name)."
    }
    Move-Item -LiteralPath $temporary -Destination $file -Force
}
