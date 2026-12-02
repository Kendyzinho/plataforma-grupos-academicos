#!/usr/bin/env bash
#
# crear-ramas.sh
# Genera un repositorio nuevo a partir de este repo de referencia con:
#   - main  : estructura base, enrutamiento y documentación
#   - 5 ramas feature/* (una por integrante) con commits propios y merge a main
#
# Uso:
#   1) Edita el bloque CONFIGURACION (nombres y correos reales de GitHub).
#   2) bash scripts/crear-ramas.sh
#
# Variables de entorno opcionales:
#   REF=/ruta/al/repo/referencia   (por defecto: raíz de este repo)
#   NEW=/ruta/al/repo/nuevo        (por defecto: <REF>-v2)
#   FORCE=1                        (borra NEW si ya existe)
#
set -euo pipefail

# ---------------------------------------------------------------------------
# CONFIGURACION: completa con los datos reales de cada integrante.
# El correo debe ser el de la cuenta de GitHub para que se registre la autoría.
# ---------------------------------------------------------------------------
NOMBRES=(
  "Integrante 1"
  "Integrante 2"
  "Integrante 3"
  "Integrante 4"
  "Integrante 5"
)
EMAILS=(
  "integrante1@alumnos.uta.cl"
  "integrante2@alumnos.uta.cl"
  "integrante3@alumnos.uta.cl"
  "integrante4@alumnos.uta.cl"
  "integrante5@alumnos.uta.cl"
)

# ---------------------------------------------------------------------------
# Rutas
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REF="${REF:-$(cd "$SCRIPT_DIR/.." && pwd)}"
NEW="${NEW:-${REF}-v2}"
FORCE="${FORCE:-0}"

if [ ! -f "$REF/README.md" ] || [ ! -d "$REF/backend" ]; then
  echo "ERROR: REF no parece ser el repo de referencia: $REF" >&2
  exit 1
fi
if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git no está instalado." >&2
  exit 1
fi

if [ -e "$NEW" ] && [ -n "$(ls -A "$NEW" 2>/dev/null || true)" ]; then
  if [ "$FORCE" = "1" ]; then
    echo "==> FORCE=1: eliminando $NEW"
    rm -rf -- "$NEW"
  else
    echo "ERROR: $NEW ya existe y no está vacío. Usa FORCE=1 para sobrescribir." >&2
    exit 1
  fi
fi
mkdir -p "$NEW"

echo "==> Referencia : $REF"
echo "==> Repo nuevo : $NEW"

# ---------------------------------------------------------------------------
# Archivos por rama (rutas relativas a la raíz del repo)
# ---------------------------------------------------------------------------
AUTH_BE=(
  "backend/app/Http/Controllers/Api/AuthController.php"
  "backend/app/Http/Requests/Auth"
  "backend/app/Http/Middleware/EnsureRole.php"
  "backend/app/Http/Resources/UserResource.php"
  "backend/database/migrations/*personal_access_tokens*"
  "backend/database/migrations/*add_role_to_users*"
)
AUTH_FE=(
  "frontend/src/app/core/auth.service.ts"
  "frontend/src/app/core/auth.interceptor.ts"
  "frontend/src/app/core/guards.ts"
  "frontend/src/app/core/api-error.ts"
  "frontend/src/app/pages/auth"
  "frontend/src/app/pages/unauthorized"
  "frontend/src/app/layout"
  "frontend/src/app/shared/role-label.pipe.ts"
)

CAT_BE_DATA=(
  "backend/app/Models/Subject.php"
  "backend/app/Models/Section.php"
  "backend/database/migrations/*create_subjects_table*"
  "backend/database/migrations/*create_sections_table*"
)
CAT_BE_API=(
  "backend/app/Http/Controllers/Api/SubjectController.php"
  "backend/app/Http/Controllers/Api/SectionController.php"
  "backend/app/Http/Resources/SubjectResource.php"
  "backend/app/Http/Resources/SectionResource.php"
)
CAT_FE=(
  "frontend/src/app/core/catalog.service.ts"
  "frontend/src/app/pages/subjects"
  "frontend/src/app/pages/section"
)

GRP_BE_DATA=(
  "backend/app/Models/Group.php"
  "backend/app/Models/GroupMember.php"
  "backend/app/Policies/GroupPolicy.php"
  "backend/app/Http/Requests/StoreGroupRequest.php"
  "backend/app/Http/Resources/GroupResource.php"
  "backend/app/Http/Resources/GroupMemberResource.php"
  "backend/database/migrations/*create_groups_table*"
  "backend/database/migrations/*create_group_members_table*"
)
GRP_BE_API=(
  "backend/app/Http/Controllers/Api/GroupController.php"
)
GRP_FE=(
  "frontend/src/app/core/group.service.ts"
  "frontend/src/app/pages/dashboard"
  "frontend/src/app/pages/my-groups"
  "frontend/src/app/pages/group"
  "frontend/src/app/shared/group-form-dialog.component.ts"
  "frontend/src/app/shared/confirm-dialog.component.ts"
)

APP_BE_DATA=(
  "backend/app/Models/Application.php"
  "backend/app/Policies/ApplicationPolicy.php"
  "backend/app/Http/Requests/StoreApplicationRequest.php"
  "backend/app/Http/Resources/ApplicationResource.php"
  "backend/database/migrations/*create_applications_table*"
)
APP_BE_NOTIF=(
  "backend/app/Http/Controllers/Api/ApplicationController.php"
  "backend/app/Http/Controllers/Api/NotificationController.php"
  "backend/app/Notifications"
  "backend/database/migrations/*create_notifications_table*"
)
APP_FE=(
  "frontend/src/app/core/application.service.ts"
  "frontend/src/app/core/notification.service.ts"
  "frontend/src/app/pages/my-applications"
  "frontend/src/app/pages/notifications"
  "frontend/src/app/shared/apply-dialog.component.ts"
)

ADM_BE=(
  "backend/app/Http/Controllers/Api/Admin"
  "backend/app/Http/Requests/Admin"
)
DOC_BE=(
  "backend/app/Http/Controllers/Api/Teacher"
  "backend/database/seeders/DatabaseSeeder.php"
)
ADM_FE=(
  "frontend/src/app/core/admin.service.ts"
  "frontend/src/app/core/teacher.service.ts"
  "frontend/src/app/pages/admin"
  "frontend/src/app/pages/teacher"
  "frontend/src/app/shared/user-form-dialog.component.ts"
  "frontend/src/app/shared/subject-form-dialog.component.ts"
  "frontend/src/app/shared/section-form-dialog.component.ts"
)

ALL_BRANCH_FILES=(
  "${AUTH_BE[@]}" "${AUTH_FE[@]}"
  "${CAT_BE_DATA[@]}" "${CAT_BE_API[@]}" "${CAT_FE[@]}"
  "${GRP_BE_DATA[@]}" "${GRP_BE_API[@]}" "${GRP_FE[@]}"
  "${APP_BE_DATA[@]}" "${APP_BE_NOTIF[@]}" "${APP_FE[@]}"
  "${ADM_BE[@]}" "${DOC_BE[@]}" "${ADM_FE[@]}"
)

# ---------------------------------------------------------------------------
# Utilidades
# ---------------------------------------------------------------------------
copy_one() {
  local rel="$1"
  local srcs found=0 src relpath dest
  shopt -s nullglob
  srcs=( "$REF"/$rel )
  shopt -u nullglob
  for src in "${srcs[@]}"; do
    found=1
    relpath="${src#"$REF"/}"
    dest="$NEW/$relpath"
    if [ -d "$src" ]; then
      mkdir -p "$dest"
      cp -a "$src/." "$dest/"
    else
      mkdir -p "$(dirname "$dest")"
      cp -a "$src" "$dest"
    fi
  done
  if [ "$found" -eq 0 ]; then
    echo "   AVISO: no se encontró '$rel' en la referencia" >&2
  fi
}

copy_list() {
  local rel
  for rel in "$@"; do copy_one "$rel"; done
}

remove_one() {
  local rel="$1"
  local matches
  shopt -s nullglob
  matches=( "$NEW"/$rel )
  shopt -u nullglob
  local p
  for p in "${matches[@]}"; do rm -rf -- "$p"; done
}

remove_list() {
  local rel
  for rel in "$@"; do remove_one "$rel"; done
}

commit_as() {
  local idx="$1"; shift
  local msg="$1"; shift
  git -C "$NEW" add -A
  if git -C "$NEW" diff --cached --quiet; then
    echo "   (sin cambios para: $msg)"
    return 0
  fi
  git -C "$NEW" \
    -c user.name="${NOMBRES[$idx]}" \
    -c user.email="${EMAILS[$idx]}" \
    commit -q -m "$msg"
  echo "   commit [${NOMBRES[$idx]}]: $msg"
}

start_branch() {
  git -C "$NEW" checkout -q main
  git -C "$NEW" checkout -q -b "$1"
  echo "==> Rama $1"
}

merge_branch() {
  local branch="$1" msg="$2"
  git -C "$NEW" checkout -q main
  git -C "$NEW" \
    -c user.name="${NOMBRES[0]}" \
    -c user.email="${EMAILS[0]}" \
    merge -q --no-ff "$branch" -m "$msg"
  echo "   merge -> main: $branch"
}

# ---------------------------------------------------------------------------
# 1) Copiar referencia (sin artefactos ni historial)
# ---------------------------------------------------------------------------
echo "==> Copiando archivos del proyecto..."
if command -v rsync >/dev/null 2>&1; then
  rsync -a \
    --exclude='.git/' \
    --exclude='.opencode/' \
    --exclude='scripts/' \
    --exclude='backend/vendor/' \
    --exclude='backend/node_modules/' \
    --exclude='frontend/node_modules/' \
    --exclude='frontend/.angular/' \
    --exclude='frontend/dist/' \
    --exclude='backend/.env' \
    --exclude='backend/database/database.sqlite' \
    --exclude='backend/.phpunit.result.cache' \
    "$REF"/ "$NEW"/
else
  cp -a "$REF/." "$NEW"/
  rm -rf "$NEW/.git" "$NEW/.opencode" "$NEW/scripts" \
         "$NEW/backend/vendor" "$NEW/backend/node_modules" \
         "$NEW/frontend/node_modules" "$NEW/frontend/.angular" \
         "$NEW/frontend/dist" "$NEW/backend/.env" \
         "$NEW/backend/database/database.sqlite" \
         "$NEW/backend/.phpunit.result.cache"
fi

# ---------------------------------------------------------------------------
# 2) main: quitar archivos de módulos y dejar solo la base
# ---------------------------------------------------------------------------
echo "==> Construyendo commit base en main..."
remove_list "${ALL_BRANCH_FILES[@]}"

git -C "$NEW" init -q -b main
commit_as 0 "chore: estructura base, enrutamiento y documentación de HU"

# ---------------------------------------------------------------------------
# 3) Ramas por integrante (commits + merge a main)
# ---------------------------------------------------------------------------
start_branch "feature/auth-y-roles"
copy_list "${AUTH_BE[@]}"
commit_as 0 "feat(auth): autenticación Sanctum, roles y recursos de usuario (HU-01, HU-02)"
copy_list "${AUTH_FE[@]}"
commit_as 0 "feat(auth): login, registro, guards, interceptor y shell autenticado (HU-02)"
merge_branch "feature/auth-y-roles" "merge: autenticación y roles (HU-01, HU-02)"

start_branch "feature/catalogo-academico"
copy_list "${CAT_BE_DATA[@]}"
commit_as 1 "feat(catalogo): modelos y migraciones de asignaturas y secciones (HU-03)"
copy_list "${CAT_BE_API[@]}"
commit_as 1 "feat(catalogo): API pública de asignaturas y secciones (HU-03)"
copy_list "${CAT_FE[@]}"
commit_as 1 "feat(catalogo): vistas de exploración y detalle de sección (HU-03)"
merge_branch "feature/catalogo-academico" "merge: catálogo académico (HU-03)"

start_branch "feature/grupos"
copy_list "${GRP_BE_DATA[@]}"
commit_as 2 "feat(grupos): modelos, políticas y recursos de grupos (HU-04, HU-05)"
copy_list "${GRP_BE_API[@]}"
commit_as 2 "feat(grupos): API de creación, edición, salida y gestión de integrantes (HU-04, HU-05)"
copy_list "${GRP_FE[@]}"
commit_as 2 "feat(grupos): mis grupos, detalle de grupo y diálogos de gestión (HU-04, HU-05)"
merge_branch "feature/grupos" "merge: grupos e integrantes (HU-04, HU-05)"

start_branch "feature/postulaciones"
copy_list "${APP_BE_DATA[@]}"
commit_as 3 "feat(postulaciones): modelo, política y recurso de postulaciones (HU-06)"
copy_list "${APP_BE_NOTIF[@]}"
commit_as 3 "feat(postulaciones): aceptar/rechazar y notificaciones por database (HU-07, HU-08)"
copy_list "${APP_FE[@]}"
commit_as 3 "feat(postulaciones): vistas de postulaciones, notificaciones y postulación (HU-06, HU-08)"
merge_branch "feature/postulaciones" "merge: postulaciones y notificaciones (HU-06, HU-07, HU-08)"

start_branch "feature/docente-admin"
copy_list "${ADM_BE[@]}"
commit_as 4 "feat(admin): CRUD de usuarios, asignaturas y secciones (HU-10)"
copy_list "${DOC_BE[@]}"
commit_as 4 "feat(docente): panel de secciones, exportación CSV y datos de demostración (HU-09)"
copy_list "${ADM_FE[@]}"
commit_as 4 "feat(admin): vistas de administración y panel docente (HU-09, HU-10)"
merge_branch "feature/docente-admin" "merge: panel docente y administración (HU-09, HU-10)"

# ---------------------------------------------------------------------------
# 4) Resultado
# ---------------------------------------------------------------------------
echo
echo "==> Listo. Ramas creadas en $NEW:"
git -C "$NEW" branch --list
echo
echo "==> Historial:"
git -C "$NEW" log --oneline --graph --all --decorate
echo
echo "Siguientes pasos:"
echo "  git -C \"$NEW\" remote add origin <URL-del-nuevo-repo>"
echo "  git -C \"$NEW\" push -u origin main"
echo "  git -C \"$NEW\" push origin --all   # sube las 5 ramas feature/*"
echo "  # Luego abre los Pull Request en el orden 1 -> 5 (o ya están mergeadas en local)."
