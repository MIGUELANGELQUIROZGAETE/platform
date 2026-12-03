# SonarQube como código (OpenTofu)

Configura el SonarQube local del laboratorio (`http://localhost:9000`) con el provider `jdamata/sonarqube`.

## Qué gestiona

| Recurso | Descripción |
|---|---|
| `sonarqube_qualitygate.lab` | Quality gate **Lab Gate**, marcado como predeterminado. Condiciones sobre el código completo: `vulnerabilities` > 0, `security_rating` > 1 (peor que A), `duplicated_lines_density` > 3, `coverage` < 70 |
La asociación del gate con cada proyecto no se gestiona aquí: los proyectos sin gate propio usan el predeterminado.

No hay webhook hacia Jenkins: SonarQube bloquea las URL privadas o de loopback como protección contra SSRF, y el scanner espera el resultado del gate con `sonar.qualitygate.wait=true`.

## Requisitos

- OpenTofu `~> 1.13` (el laboratorio lo instala en `.tools\bin`).
- SonarQube arriba y sano (`docker compose up -d` en `repos/platform/compose`).
- Archivo `.env` local (ignorado por git) en esta carpeta con:

```
TF_VAR_state_passphrase=<frase de al menos 16 caracteres>
SONARQUBE_HOST=http://localhost:9000
SONARQUBE_USER=admin
SONARQUBE_PASS=<SONAR_ADMIN_PASSWORD de compose/.env>
```

Cargarlo en la sesión:

```bash
# Git Bash
set -a; . ./.env; set +a
```
```powershell
# PowerShell
Get-Content .env | ForEach-Object { $k, $v = $_ -split '=', 2; Set-Item "env:$k" $v }
```

## Comandos

```bash
tofu init
tofu plan
tofu apply
```

### Adoptar configuración que ya existe

Si el gate ya fue creado a mano o por API, se importa antes del primer `plan` en lugar de borrarlo (conserva la asociación con los proyectos):

```bash
tofu import sonarqube_qualitygate.lab "Lab Gate"
tofu plan      # muestra las diferencias contra lo definido en main.tf
tofu apply
```

El ID de importación es el nombre del gate.

## Frase de paso y estado

El estado (`terraform.tfstate`) y los planes se cifran con AES-GCM; la clave se deriva con PBKDF2 de `TF_VAR_state_passphrase` y `enforced = true` impide guardar o leer algo sin cifrar. Tanto `.env` como el estado están en `.gitignore`.

> **Si se pierde la frase de paso, el estado queda ilegible.** Guardarla en un gestor de contraseñas. La recuperación consiste en borrar `terraform.tfstate*` y volver a importar cada recurso. Cambiarla exige un bloque `fallback` temporal en `versions.tf`; no basta con editar el `.env`.

`.terraform.lock.hcl` sí se versiona: fija la versión y los checksums del provider.
