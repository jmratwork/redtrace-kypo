Import-Module ActiveDirectory
Set-ADAccountPassword `
  -Identity "Administrator" `
  -NewPassword (ConvertTo-SecureString "P@ssw0rd!" -AsPlainText -Force) `
  -Reset
