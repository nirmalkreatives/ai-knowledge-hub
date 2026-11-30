$secret = Read-Host 'Enter existing AKH cloud password' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
try {
 $env:AKH_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
 node "$PSScriptRoot\run.mjs"
} finally {
 [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
 Remove-Item Env:AKH_PASSWORD -ErrorAction SilentlyContinue
}
