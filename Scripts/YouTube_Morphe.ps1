#Requires -Version 7.4

# Get the latest supported YouTube version to patch
# https://github.com/MorpheApp/morphe-patches/blob/main/patches-list.json
$Parameters = @{
	Uri             = "https://raw.githubusercontent.com/MorpheApp/morphe-patches/refs/heads/main/patches-list.json"
	UseBasicParsing = $true
	Verbose         = $true
}
$Patches = Invoke-RestMethod @Parameters
$MorpheYTdot = (($Patches.patches | Where-Object -FilterScript {($_.name -eq "Hide ads") -and ($_.compatiblePackages.packageName -eq "com.google.android.youtube")}).compatiblePackages.targets | Where-Object -FilterScript {-not $_.isExperimental}).version | Sort-Object -Descending -Unique | Select-Object -First 1
$MorpheYT = $MorpheYTdot.Replace(".", "-")

Write-Verbose -Message "Latest YouTube version supported by Morphe: $MorpheYTdot" -Verbose

# YouTube APK is put manually into the repository root
# https://www.apkmirror.com/apk/google-inc/youtube/youtube-21-35-448-release/youtube-21-35-448-android-apk-download/
$APK = Get-ChildItem -Path (Split-Path -Path $PSScriptRoot -Parent) -Filter *.apk -File | Select-Object -First 1

# Show APK checksum
$SHA256 = (Get-FileHash -LiteralPath $APK.FullName -Algorithm SHA256).Hash.ToLower()

Write-Verbose -Message "APK file: $($APK.Name)" -Verbose
Write-Verbose -Message "APK size: $([math]::Round($APK.Length / 1MB, 2)) MB ($($APK.Length) bytes)" -Verbose
Write-Verbose -Message "APK SHA256: $SHA256" -Verbose

# Copy APK to Morphe_Builder folder as youtube.apk
Copy-Item -LiteralPath $APK.FullName -Destination "Morphe_Builder\youtube.apk" -Force

if ($env:GITHUB_ENV)
{
	echo "MorpheYTdot=$MorpheYTdot" >> $env:GITHUB_ENV
}
