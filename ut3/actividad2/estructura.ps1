$dom = "DC=hmm,DC=internal"

# 1. Unidades Organizativas
New-ADOrganizationalUnit -Name "Secretaria" -Path $dom
"Usuarios","Equipos","Grupos" | ForEach-Object { New-ADOrganizationalUnit -Name $_ -Path "OU=Secretaria,$dom" }

New-ADOrganizationalUnit -Name "Profesorado" -Path $dom
"Usuarios","Equipos","Grupos" | ForEach-Object { New-ADOrganizationalUnit -Name $_ -Path "OU=Profesorado,$dom" }

# 2. Usuarios
$pw = Read-Host -AsSecureString "Contraseña inicial"
$ouSec = "OU=Usuarios,OU=Secretaria,$dom"
$ouProf = "OU=Usuarios,OU=Profesorado,$dom"

New-ADUser -Name "Rosa Díaz" -GivenName "Rosa" -Surname "Díaz" -SamAccountName "rdiaz" -UserPrincipalName "rdiaz@hmm.internal" -Department "Secretaría" -Title "Responsable de Secretaría" -Path $ouSec -AccountPassword $pw -Enabled $true
New-ADUser -Name "Iván Gil" -GivenName "Iván" -Surname "Gil" -SamAccountName "igil" -UserPrincipalName "igil@hmm.internal" -Department "Secretaría" -Title "Administrativo" -Path $ouSec -AccountPassword $pw -ChangePasswordAtLogon $true -Enabled $true

New-ADUser -Name "Marta López" -GivenName "Marta" -Surname "López" -SamAccountName "mlopez" -UserPrincipalName "mlopez@hmm.internal" -Department "Profesorado" -Title "Profesora" -Path $ouProf -AccountPassword $pw -Enabled $true
New-ADUser -Name "Jorge Sanz" -GivenName "Jorge" -Surname "Sanz" -SamAccountName "jsanz" -UserPrincipalName "jsanz@hmm.internal" -Department "Profesorado" -Title "Profesor" -Path $ouProf -AccountPassword $pw -Enabled $true
New-ADUser -Name "Pablo Ruiz" -GivenName "Pablo" -Surname "Ruiz" -SamAccountName "pruiz" -UserPrincipalName "pruiz@hmm.internal" -Department "Profesorado" -Title "Profesor (de baja)" -Path $ouProf -AccountPassword $pw -Enabled $true
Disable-ADAccount -Identity "pruiz"

# 3. Grupos y anidación AGDLP
$gProf = "OU=Grupos,OU=Profesorado,$dom"
New-ADGroup -Name "G_Secretaria" -GroupScope Global -GroupCategory Security -Path $gProf
New-ADGroup -Name "G_Profesorado" -GroupScope Global -GroupCategory Security -Path $gProf
New-ADGroup -Name "DL_Materiales_M" -GroupScope DomainLocal -GroupCategory Security -Path $gProf
New-ADGroup -Name "DL_Materiales_L" -GroupScope DomainLocal -GroupCategory Security -Path $gProf

Add-ADGroupMember -Identity "G_Secretaria" -Members "rdiaz","igil"
Add-ADGroupMember -Identity "G_Profesorado" -Members "mlopez","jsanz","pruiz"
Add-ADGroupMember -Identity "DL_Materiales_M" -Members "G_Profesorado"
Add-ADGroupMember -Identity "DL_Materiales_L" -Members "G_Secretaria"

# 4. Equipo cliente y redirección
Get-ADComputer -Identity "PC-HMM-02" | Move-ADObject -TargetPath "OU=Equipos,OU=Profesorado,$dom"
redircmp "OU=Equipos,OU=Profesorado,$dom"