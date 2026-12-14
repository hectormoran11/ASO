# UT3 - Actividad 2: Estructura del Directorio

## 1. Comprobación de Unidades Organizativas

Comando ejecutado:

    Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName

Salida obtenida:

    Name         DistinguishedName
    ----         -----------------
    Profesorado  OU=Profesorado,DC=hmm,DC=internal
    Usuarios     OU=Usuarios,OU=Profesorado,DC=hmm,DC=internal
    Equipos      OU=Equipos,OU=Profesorado,DC=hmm,DC=internal
    Grupos       OU=Grupos,OU=Profesorado,DC=hmm,DC=internal
    Secretaria   OU=Secretaria,DC=hmm,DC=internal
    Usuarios     OU=Usuarios,OU=Secretaria,DC=hmm,DC=internal
    Equipos      OU=Equipos,OU=Secretaria,DC=hmm,DC=internal
    Grupos       OU=Grupos,OU=Secretaria,DC=hmm,DC=internal

---

## 2. Comprobación de Usuarios

Comando ejecutado:

    Get-ADUser -Filter * -SearchBase "OU=Profesorado,DC=hmm,DC=internal" -Properties Department, Title | Select-Object Name, Department, Title, Enabled

Salida obtenida:

    Name        Department  Title             Enabled
    ----        ----------  -----             -------
    Marta López Profesorado Profesora            True
    Jorge Sanz  Profesorado Profesor             True
    Pablo Ruiz  Profesorado Profesor (de baja)  False

---

## 3. Comprobación de Grupos y Anidación (AGDLP)

Comando ejecutado:

    Get-ADGroupMember DL_Materiales_M

Salida obtenida:

    distinguishedName : CN=G_Profesorado,OU=Grupos,OU=Profesorado,DC=hmm,DC=internal
    name              : G_Profesorado
    objectClass       : group
    objectGUID        : f2b73174-90af-4fb9-bc7a-192518fc7562
    SamAccountName    : G_Profesorado
    SID               : S-1-5-21-849220966-234226500-1708103629-1115

---

## 4. Comprobación del Equipo Cliente y Redirección

Comandos ejecutados:

    redircmp "OU=Equipos,OU=Profesorado,DC=hmm,DC=internal"
    Get-ADComputer PC-HMM-02 | Select-Object DistinguishedName

Salida obtenida:

    La redirección se realizó con éxito.

    DistinguishedName
    -----------------
    CN=PC-HMM-02,OU=Equipos,OU=Profesorado,DC=hmm,DC=internal

---

## 5. Problemas encontrados y soluciones


* **Política de complejidad de contraseñas:** Al intentar crear los usuarios de `Profesorado` con una contraseña corta Active Directory me rechazó la operación por no cumplir los requisitos mínimos de longitud y complejidad. **Solución:** Eliminé las cuentas creadas que se habian quedado incompletas y puse una contraseña mas fuerte.
* **Pérdida de variable de sesión:** Al abrir una nueva ventana de PowerShell, la variable `$dom` se me quedó vacía y las rutas `"OU=Profesorado,$dom"` me fallaron al no tener el sufijo `DC=hmm,DC=internal`. **Solución:** Volví a declarar `$dom = "DC=hmm,DC=internal"` al inicio de la sesión.
* **Autenticación al unir el equipo cliente al dominio:** Al unir `PC-HMM-02` al dominio `hmm.internal`, me dio error de credenciales al introducir solo el nombre de usuario sin el dominio. **Solución:** Especifiqué el usuario con formato completo (`HMM\Administrador`) y me aseguré de que el DNS primario del cliente apuntaba a la IP del server (`PC-HMM-01`).
