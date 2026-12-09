# Generate-KvmCert.ps1
$ip     = "192.168.0.20"
$outDir = "C:\Development"          # change if the folder name is different
$days   = 825

New-Item -ItemType Directory -Path $outDir -Force | Out-Null

# Create certificate (with IP in Subject Alternative Name)
$cert = New-SelfSignedCertificate `
    -Subject "CN=$ip" `
    -TextExtension @("2.5.29.17={text}IPAddress=$ip&DNS=localhost") `
    -KeyAlgorithm RSA -KeyLength 2048 -HashAlgorithm SHA256 `
    -KeyExportPolicy Exportable `
    -NotAfter (Get-Date).AddDays($days) `
    -CertStoreLocation "Cert:\CurrentUser\My"

function ConvertTo-Pem([byte[]]$bytes, [string]$label) {
    $b64 = [Convert]::ToBase64String($bytes, [Base64FormattingOptions]::InsertLineBreaks)
    "-----BEGIN $label-----`n$b64`n-----END $label-----`n"
}

# Certificate -> PEM
$certPem = ConvertTo-Pem $cert.RawData "CERTIFICATE"

# Private key (PKCS#8) -> PEM
$rsa = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
try   { $keyBytes = $rsa.ExportPkcs8PrivateKey() }   # PowerShell 7+
catch { $keyBytes = $rsa.Key.Export([System.Security.Cryptography.CngKeyBlobFormat]::Pkcs8PrivateBlob) }  # Windows PowerShell 5.1
$keyPem = ConvertTo-Pem $keyBytes "PRIVATE KEY"

# Save files (no BOM, LF line endings)
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText("$outDir\kvm.crt", $certPem.Replace("`r",""), $utf8)
[IO.File]::WriteAllText("$outDir\kvm.key", $keyPem.Replace("`r",""),  $utf8)

# Remove from the Windows store (files are all you need)
Remove-Item "Cert:\CurrentUser\My\$($cert.Thumbprint)"

Write-Host "Done:`n  $outDir\kvm.crt`n  $outDir\kvm.key"