$ErrorActionPreference = 'Stop'
$destination = Join-Path (Split-Path -Parent $PSScriptRoot) 'assets/fonts'
$null = New-Item -ItemType Directory -Path $destination -Force
$source = 'https://raw.githubusercontent.com/google/fonts/4662aa00aa3cbe69de11428b65ead922c2ab9683/ofl'
$fonts = @(
    @{ Path = 'cairo/Cairo%5Bslnt%2Cwght%5D.ttf'; Name = 'Cairo-Variable.ttf'; Hash = '667C987182391C91F4E57A2F455B1794FB5E3EE6CA4EF3383E86BB690FA9C964' }
    @{ Path = 'cairo/OFL.txt'; Name = 'Cairo-OFL.txt'; Hash = 'A4554E1799D42E1405924B61EB0E0722AE1623B1F1F07F995348F96C496362A9' }
    @{ Path = 'amiri/Amiri-Bold.ttf'; Name = 'Amiri-Bold.ttf'; Hash = 'CFCCB794268E7D573D857E6D6A67F89CF8A053E8FFD85DFA0C8EC1BB36FC4827' }
    @{ Path = 'amiri/OFL.txt'; Name = 'Amiri-OFL.txt'; Hash = '72DE68E5954F4FDD24702292EF5A32F003CA960EC9330DC86E5EEFB5DFFB9B22' }
    @{ Path = 'notonaskharabic/NotoNaskhArabic%5Bwght%5D.ttf'; Name = 'NotoNaskhArabic.ttf'; Hash = '67B5A525A661B607971FBD3F96A81B89D3A768E74534FCA84F18AC97E6FAB72F' }
    @{ Path = 'notonaskharabic/OFL.txt'; Name = 'NotoNaskhArabic-OFL.txt'; Hash = 'A7A5A25EB188BF1CD96982030D53E23C33485C69B1044A562254226857EE13AF' }
    @{ Path = 'roboto/Roboto%5Bwdth%2Cwght%5D.ttf'; Name = 'Roboto.ttf'; Hash = 'D7598E12C5DBEF095FF8272CFC55DA0250BD07FBDECBAC8A530B9B277872A134' }
    @{ Path = 'roboto/OFL.txt'; Name = 'Roboto-OFL.txt'; Hash = '061402327A96AADB0BFB694A960ED289ECD38D383E396243831AB81FEB109C41' }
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
