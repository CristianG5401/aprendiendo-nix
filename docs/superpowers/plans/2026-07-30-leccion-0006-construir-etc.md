# Lección 0006: Construir `/etc` sin activar NixOS Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Crear una lección práctica y paciente que permita construir el árbol estático de `/etc` de la configuración modular de la lección 0005, inspeccionar el artifact y explicar por qué construir no equivale a activar NixOS.

**Architecture:** Dos expresiones Nix pequeñas reutilizarán `lab/lesson-0005/configuration.nix`: una expondrá `config.system.build.etc` como derivation construible y la otra leerá dos evidencias del output realizado. `lab/smoke-test.sh` realizará el build sin crear symlinks en el workspace y comparará exactamente la inspección canónica. La lección HTML desarrollará el modelo mental completo; una referencia separada conservará el resumen operativo.

**Tech Stack:** Nix 2.34.7, Nixpkgs/NixOS module system, `nix-build`, `nix-instantiate`, POSIX `sh`, Docker Compose, HTML5 estático, `assets/teach.css`, Prism.js 1.30.0.

## Global Constraints

- Seguir KISS y DRY: reutilizar la configuración modular de la lección 0005 y evitar helpers que escondan el flujo didáctico.
- Escribir en español claro y conservar los términos técnicos reales en English.
- Explicar cada término antes de usarlo, cada línea Nix y cada argumento de los comandos.
- Mantener un tono paciente y ameno, como un profesor que no presupone conocimientos, sin infantilizar ni sacrificar precisión.
- Usar una idea principal por sección y el ciclo: qué haremos -> predicción -> comando -> resultado esperado -> explicación.
- Introducir una sola habilidad central: `config evaluado -> derivation -> build -> artifact inmutable -> symlink`.
- Definir `derivation`, `build`, `artifact`, `Nix store` y `symlink`, y señalar los límites de la analogía de la construcción de una casa.
- Pedir predicciones antes de revelar resultados y no registrar dominio de derivations o builds hasta recibir evidencia del estudiante.
- Reutilizar exactamente `lab/lesson-0005/configuration.nix`; no duplicar sus definitions.
- Usar exactamente `{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }` como resultado canónico de la inspección.
- Explicar que `\n` es el salto de línea final del archivo y no forma parte del hostname.
- El smoke test debe construir con `--no-out-link`; no debe crear `result`, `result-etc` ni otro symlink en el workspace.
- Documentar que la estimación de 211 derivations, 282 paths, 290.5 MiB de descarga y 967.4 MiB descomprimidos es una fotografía, no una promesa.
- Advertir antes del primer build que puede consumir tiempo, red y cerca de 1 GiB adicional en el Nix store persistente.
- No eliminar automáticamente un `result-etc` conflictivo; indicar que primero se inspeccione con `ls -ld result-etc`.
- No construir `system.build.toplevel`, declarar root filesystem, configurar bootloader, crear una VM ni introducir QEMU, KVM, kernel, initrd, discos virtuales o networking de VM.
- No ejecutar `nixos-rebuild`, `systemd`, SSH ni cambios sobre el servidor real.
- No introducir Flakes.
- No crear ni modificar archivos dentro de `learning-records/` durante esta implementación.
- Reutilizar `../assets/teach.css`, fijar Prism en 1.30.0 y clasificar cada bloque con `language-nix`, `language-bash` o `language-plaintext`.
- Usar `<details><summary>` para respuestas ocultas; no añadir handlers JavaScript ni estilos inline para mostrar respuestas.
- Preservar cambios ajenos si aparecen y verificar rama, HEAD y worktree antes de cada commit.

## File Structure

- `lab/lesson-0006/build-etc.nix`: adapta la configuración conocida y devuelve únicamente `config.system.build.etc`.
- `lab/lesson-0006/inspect-built-etc.nix`: observa el hostname y la presencia de `sshd_config` dentro del artifact.
- `lab/smoke-test.sh`: construye el artifact sin out-link y compara la inspección con el resultado canónico.
- `lessons/0006-construir-etc-sin-activar.html`: recorrido pedagógico completo, predicciones, comandos, resultados, seguridad y recuperación final.
- `reference/0007-evaluar-construir-activar-cheatsheet.html`: mapa compacto del flujo, vocabulario, comandos y troubleshooting.
- `lessons/0005-separar-openssh-con-imports.html`: añade navegación hacia la nueva lección.
- `START-HERE.md`: incorpora la lección 0006, la referencia 0007 y actualiza la lección actual.
- `NOTES.md`: conserva la decisión de progresión y la nueva preferencia de estilo pedagógico.
- `RESOURCES.md`: registra las dos fuentes oficiales utilizadas por la lección.
- `lab/README.md`: documenta el ejercicio, su costo inicial y la cobertura ampliada del smoke test.

---

### Task 1: Laboratorio construible y prueba canónica

**Files:**
- Create: `lab/lesson-0006/build-etc.nix`
- Create: `lab/lesson-0006/inspect-built-etc.nix`
- Modify: `lab/smoke-test.sh:135-146`
- Reference: `lab/lesson-0005/configuration.nix`

**Interfaces:**
- Consumes: `../lesson-0005/configuration.nix`, que el evaluador de NixOS recibe mediante el atributo `configuration`.
- Produces: `import ./build-etc.nix`, una derivation cuyo output contiene `etc/hostname` y `etc/ssh/sshd_config`.
- Produces: `import ./inspect-built-etc.nix`, el attribute set exacto `{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }` después del build.
- Produces: una sección del smoke test que realiza el output con `--no-out-link` antes de inspeccionarlo.

- [ ] **Step 1: Añadir primero la comprobación fallida de la lección 0006**

En `lab/smoke-test.sh`, insertar antes de la sección `Enter shell.nix from lesson 0001`:

```sh
echo
echo "== Build static /etc tree from lesson 0006 =="
nix-build --no-out-link /workspace/lab/lesson-0006/build-etc.nix

echo
echo "== Inspect static /etc tree from lesson 0006 =="
expected_lesson_0006_output='{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }'
actual_lesson_0006_output="$(nix-instantiate --eval --strict /workspace/lab/lesson-0006/inspect-built-etc.nix)"

if [ "$actual_lesson_0006_output" != "$expected_lesson_0006_output" ]; then
  echo "Lesson 0006 /etc inspection does not match the canonical result." >&2
  printf 'Expected: %s\n' "$expected_lesson_0006_output" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0006_output" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0006_output"
```

Reemplazar la última línea por:

```sh
echo "Smoke test OK: Nix evaluó las lecciones 0002 a 0005, construyó e inspeccionó el /etc estático de la lección 0006 y entró al shell.nix."
```

- [ ] **Step 2: Ejecutar el smoke test y comprobar que falla por el fixture ausente**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix \
  sh /workspace/lab/smoke-test.sh
```

Expected: FAIL en `Build static /etc tree from lesson 0006` porque `/workspace/lab/lesson-0006/build-etc.nix` todavía no existe. El fallo debe ocurrir antes de cualquier intento de inspección.

- [ ] **Step 3: Crear el adaptador que expone `system.build.etc`**

Crear `lab/lesson-0006/build-etc.nix` exactamente así:

```nix
let
  evaluatedSystem = import <nixpkgs/nixos> {
    configuration = ../lesson-0005/configuration.nix;
  };
in
evaluatedSystem.config.system.build.etc
```

El nombre `evaluatedSystem` conserva el vocabulario de las lecciones 0004 y 0005. No añadir parámetros ni copiar configuration definitions.

- [ ] **Step 4: Crear el inspector del artifact realizado**

Crear `lab/lesson-0006/inspect-built-etc.nix` exactamente así:

```nix
let
  builtEtc = import ./build-etc.nix;
in
{
  hostName = builtins.readFile "${builtEtc}/etc/hostname";
  sshdConfigExists = builtins.pathExists "${builtEtc}/etc/ssh/sshd_config";
}
```

`builtEtc` representa el output path de la derivation; no debe apuntar al symlink pedagógico `result-etc`.

- [ ] **Step 5: Validar parseo y previsualizar el trabajo sin construir**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh -c '
  nix-instantiate --parse /workspace/lab/lesson-0006/build-etc.nix >/dev/null
  nix-instantiate --parse /workspace/lab/lesson-0006/inspect-built-etc.nix >/dev/null
  nix-build /workspace/lab/lesson-0006/build-etc.nix \
    --dry-run \
    --no-out-link
'
```

Expected: exit code `0`; los dos archivos parsean y el dry run enumera work/downloads sin construir outputs ni crear un link. Las cantidades pueden cambiar con Nixpkgs y el contenido actual del store.

- [ ] **Step 6: Realizar el build sin ensuciar el workspace e inspeccionarlo**

Antes de ejecutar, informar que la primera realización puede descargar unos 290.5 MiB y ocupar aproximadamente 967.4 MiB descomprimidos según la medición del diseño; no presentar esas cifras como garantía.

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh -c '
  nix-build /workspace/lab/lesson-0006/build-etc.nix --no-out-link
  nix-instantiate --eval --strict \
    /workspace/lab/lesson-0006/inspect-built-etc.nix
'
```

Expected: `nix-build` imprime un path con forma `/nix/store/<hash>-etc`; la última línea es exactamente:

```nix
{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }
```

- [ ] **Step 7: Ejecutar toda la regresión del laboratorio**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix \
  sh /workspace/lab/smoke-test.sh
```

Expected: termina con:

```text
Smoke test OK: Nix evaluó las lecciones 0002 a 0005, construyó e inspeccionó el /etc estático de la lección 0006 y entró al shell.nix.
```

- [ ] **Step 8: Revisar el cambio y hacer commit del laboratorio**

Run:

```bash
git diff --check -- \
  lab/lesson-0006/build-etc.nix \
  lab/lesson-0006/inspect-built-etc.nix \
  lab/smoke-test.sh
git diff -- \
  lab/lesson-0006/build-etc.nix \
  lab/lesson-0006/inspect-built-etc.nix \
  lab/smoke-test.sh
git branch --show-current
git status --short --branch
```

Expected: whitespace limpio, solo los tres archivos previstos y la rama elegida por el usuario para la ejecución.

Commit:

```bash
git add \
  lab/lesson-0006/build-etc.nix \
  lab/lesson-0006/inspect-built-etc.nix \
  lab/smoke-test.sh
git commit -m "feat(course): add lesson 0006 build lab"
```

---

### Task 2: Lección pedagógica completa

**Files:**
- Create: `lessons/0006-construir-etc-sin-activar.html`
- Reference: `lessons/0005-separar-openssh-con-imports.html`
- Reference: `lab/lesson-0006/build-etc.nix`
- Reference: `lab/lesson-0006/inspect-built-etc.nix`

**Interfaces:**
- Consumes: los dos fixtures exactos de Task 1 y su salida canónica.
- Produces: una página navegable con IDs estables `mission`, `recall`, `where-we-are`, `mental-model`, `vocabulary`, `build-expression`, `dry-run`, `build`, `inspect`, `three-actions`, `errors`, `final-recall`, `safety-next-step` y `sources-navigation`.
- Produces: ocho respuestas recuperables con IDs únicos `a0` a `a7` dentro de disclosures nativos.

- [ ] **Step 1: Escribir una prueba de contrato que falle porque la página no existe**

Run:

```bash
lesson='lessons/0006-construir-etc-sin-activar.html'
test -f "$lesson"
for required_text in \
  'config evaluado' \
  'derivation' \
  'artifact' \
  'Nix store' \
  'symlink' \
  'nix-build build-etc.nix' \
  '--dry-run' \
  '--no-out-link' \
  '-o result-etc' \
  'homeserver-lab\n' \
  'construir no equivale a activar'
do
  rg -Fq -- "$required_text" "$lesson"
done
```

Expected: FAIL en `test -f` porque la página todavía no existe.

- [ ] **Step 2: Crear la estructura HTML y los recursos compartidos**

Usar este head y este cierre exactos:

```html
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>0006 — Construir /etc sin activar NixOS</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/themes/prism-okaidia.min.css">
  <link rel="stylesheet" href="../assets/teach.css">
</head>
<body>
<main>
  <p class="kicker">Lección 0006 · Evaluar, construir y activar</p>
  <h1>Construir <code>/etc</code> sin activar NixOS</h1>
  <p class="subtitle">Objetivo: convertir una parte del <code>config</code> evaluado en un artifact inspeccionable, sin modificar ningún sistema en ejecución.</p>
```

```html
</main>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/prism.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/plugins/autoloader/prism-autoloader.min.js"></script>
</body>
</html>
```

No añadir CSS local ni JavaScript propio.

- [ ] **Step 3: Desarrollar la misión y recuperar el punto de partida**

Dentro de `main`, escribir estas primeras secciones en este orden:

1. `mission` con clase `card`: victoria tangible, límites y el mapa completo.
2. `recall` con clase `recall`: recordar que 0005 produjo un `config` evaluado y preguntar si evaluar ya creó archivos de `/etc`; respuesta `a0`: no, evaluar calculó valores pero todavía no realizó el output.
3. `where-we-are` con clase `card`: aclarar que el laboratorio es un contenedor con Nix, no una instalación NixOS arrancada; el build guardará datos en el volumen `/nix`, no reemplazará `/etc` del contenedor ni del host.

Incluir en `mission` este mapa exacto:

```html
<pre><code class="language-plaintext">config evaluado
  -> derivation
  -> nix-build
  -> artifact inmutable en /nix/store
  -> symlink result-etc</code></pre>
```

- [ ] **Step 4: Presentar la analogía y definir el vocabulario técnico**

Escribir `mental-model` y `vocabulary`, ambas con clase `card`. La primera presenta la analogía; la segunda define los cinco términos antes del primer comando.

Incluir este mapa exacto en `mental-model`:

```html
<pre><code class="language-plaintext">configuration.nix = plano de una casa
derivation        = orden de construcción
nix-build         = los constructores trabajando
artifact          = la parte terminada
result-etc        = un letrero que señala dónde quedó</code></pre>
```

Las definiciones deben expresar exactamente estas ideas:

- `derivation`: receta técnica que describe cómo producir un output; no es todavía el output construido.
- `build`: realización de esa receta, reutilizando binary cache cuando existe o ejecutando pasos de construcción cuando hace falta.
- `artifact`: resultado concreto producido por el build.
- `Nix store`: `/nix/store`, ubicación de outputs identificados por paths y tratados como inmutables.
- `symlink`: enlace pequeño que apunta a otra ruta; `result-etc` no contiene una copia de todo `/etc`.

La analogía debe cerrar con una advertencia clara: no modela el cálculo de dependencias, los hashes de los store paths ni las garantías de inmutabilidad.

- [ ] **Step 5: Explicar la expresión construible línea por línea**

Crear `build-expression` con clase `card` e incluir el contenido real de `build-etc.nix`:

```html
<pre><code class="language-nix">let
  evaluatedSystem = import &lt;nixpkgs/nixos&gt; {
    configuration = ../lesson-0005/configuration.nix;
  };
in
evaluatedSystem.config.system.build.etc</code></pre>
```

Explicar por separado:

- `evaluatedSystem` conserva el sistema evaluado conocido en 0004 y 0005.
- `configuration = ...` reutiliza la configuración modular ya validada.
- `.config` entra en los valores finales del module system.
- `.system.build.etc` selecciona la derivation que produce el árbol estático de `/etc`.
- La expresión devuelve una derivation construible; todavía no la realiza.

Añadir una predicción y disclosure `a1`: evaluar el archivo puede mostrar una derivation, pero no significa que el árbol ya se haya copiado a `/etc`.

- [ ] **Step 6: Enseñar el dry run mediante predicción, comando y explicación**

Crear `dry-run` con clase `exercise`. Pedir primero: “¿Este comando construirá o descargará los outputs?” y “¿creará un symlink en el directorio actual?”. Después mostrar:

```html
<pre><code class="language-bash">cd /workspace/lab/lesson-0006
nix-build build-etc.nix \
  --dry-run \
  --no-out-link</code></pre>
```

Explicar cada parte:

- `nix-build`: evalúa la expresión hasta obtener una derivation y solicita realizarla.
- `build-etc.nix`: archivo que devuelve `system.build.etc`.
- `--dry-run`: calcula y muestra trabajo y descargas pendientes, pero no realiza esos outputs.
- `--no-out-link`: impide crear el symlink de salida; se incluye para que la previsualización no deje un `result`.

El disclosure `a2` debe decir que no construye ni descarga los outputs y no crea un out-link. Incluir la medición observada —211 derivations, 282 paths, 290.5 MiB de descarga y 967.4 MiB descomprimidos— junto a la advertencia de que cambia según Nixpkgs, cache y store.

- [ ] **Step 7: Enseñar el build real y distinguir output de symlink**

Crear `build` con clase `exercise`. Antes del comando pedir predicciones sobre la ubicación real del artifact, la naturaleza de `result-etc` y si cambiará el `/etc` en ejecución.

Mostrar:

```html
<pre><code class="language-bash">cd /workspace/lab/lesson-0006
nix-build build-etc.nix \
  -o result-etc</code></pre>
```

Explicar cada parte:

- Sin `--dry-run`, Nix sí asegura que el output exista.
- `-o` es la forma corta de `--out-link`.
- `result-etc` es el nombre legible del symlink que Nix creará en el directorio actual.
- El artifact real queda en un path con forma `/nix/store/<hash>-etc`.
- El comando no copia el artifact a `/etc` y no activa servicios.

Usar `a3` para el store path y `a4` para el symlink. Añadir esta comprobación no destructiva:

```html
<pre><code class="language-bash">ls -ld result-etc</code></pre>
```

Explicar que `->` en la salida de `ls -l` muestra el destino. Si `result-etc` ya es un directorio normal, no recomendar borrarlo: detenerse e inspeccionarlo primero.

- [ ] **Step 8: Inspeccionar dos evidencias del artifact**

Crear `inspect` con clase `exercise`. Explicar primero el fixture:

```html
<pre><code class="language-nix">let
  builtEtc = import ./build-etc.nix;
in
{
  hostName = builtins.readFile "${builtEtc}/etc/hostname";
  sshdConfigExists = builtins.pathExists "${builtEtc}/etc/ssh/sshd_config";
}</code></pre>
```

Definir `builtins.readFile` como lectura del contenido de un archivo y `builtins.pathExists` como pregunta booleana sobre la existencia de una ruta. Pedir predicción del hostname y de `sshdConfigExists` antes de mostrar:

```html
<pre><code class="language-bash">nix-instantiate \
  --eval \
  --strict \
  inspect-built-etc.nix</code></pre>
```

Explicar:

- `nix-instantiate` evalúa la expresión de inspección.
- `--eval` pide el valor evaluado en vez de una salida de bajo nivel.
- `--strict` fuerza los valores del attribute set para poder observarlos.
- El inspector funciona después de que el output fue realizado por el build.

Ocultar tras `a5` la salida exacta:

```html
<pre><code class="language-plaintext">{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }</code></pre>
```

Explicar que `\n` representa el salto de línea final habitual del archivo `hostname`; el hostname sigue siendo `homeserver-lab`.

- [ ] **Step 9: Cerrar el modelo con las tres acciones, errores y recuperación**

Crear las secciones restantes:

- `three-actions`, clase `card`: tabla o lista explícita con `evaluar` = calcular valores/recetas, `construir` = realizar outputs y `activar` = hacer que un sistema use una configuración. Incluir `evaluar != construir != activar` y disclosure `a6` explicando por qué esta lección no activó nada.
- `errors`, clase `card`: red/binary cache, espacio insuficiente, conflicto con `result-etc`, error de configuración/build e inspector antes del build. Para el conflicto, usar solamente `ls -ld result-etc`; no incluir comandos de borrado.
- `final-recall`, clase `recall`: pedir las seis predicciones del diseño y una explicación libre de derivation, store, artifact, symlink y build frente a activación. `a7` puede ofrecer un modelo de respuesta, pero debe recordar al estudiante responder antes de abrirlo.
- `safety-next-step`, clase `card`: indicar que no se ejecutó `nixos-rebuild`, no se arrancó `systemd`, no se abrió SSH y no se tocó el servidor. La VM headless será la siguiente lección después de demostrar comprensión.
- `sources-navigation`, clase `card small`: enlazar las dos fuentes oficiales, la referencia 0007 y la lección 0005.

Usar estos enlaces exactos:

```html
<ul>
  <li><a href="https://nixos.org/manual/nixos/stable/">NixOS Manual — Building Specific Parts of NixOS</a></li>
  <li><a href="https://nix.dev/manual/nix/latest/command-ref/nix-build.html">Nix 2.34.7 Manual — <code>nix-build</code></a></li>
  <li><a href="../reference/0007-evaluar-construir-activar-cheatsheet.html">Referencia 0007 — Evaluar, construir y activar</a></li>
  <li><a href="0005-separar-openssh-con-imports.html">← Volver a la lección 0005</a></li>
</ul>
```

- [ ] **Step 10: Ejecutar el contrato pedagógico y estructural**

Run:

```bash
lesson='lessons/0006-construir-etc-sin-activar.html'

for required_text in \
  'config evaluado' \
  'derivation' \
  'artifact' \
  'Nix store' \
  'symlink' \
  'nix-build build-etc.nix' \
  '--dry-run' \
  '--no-out-link' \
  '-o result-etc' \
  'homeserver-lab\n' \
  'construir no equivale a activar' \
  '211 derivations' \
  '290.5 MiB' \
  'no es una promesa'
do
  rg -Fq -- "$required_text" "$lesson" || exit 1
done

for section_id in \
  mission recall where-we-are mental-model vocabulary build-expression \
  dry-run build inspect three-actions errors final-recall safety-next-step \
  sources-navigation
do
  test "$(rg -c "id=\"$section_id\"" "$lesson")" -eq 1 || exit 1
done

for answer_id in a0 a1 a2 a3 a4 a5 a6 a7; do
  test "$(rg -c "id=\"$answer_id\"" "$lesson")" -eq 1 || exit 1
done

test "$(rg -c 'prismjs@1\.30\.0' "$lesson")" -eq 3

if rg --pcre2 -U '<pre><code(?! class="language-(nix|bash|plaintext)")' "$lesson"; then
  exit 1
fi

if rg -n 'onclick=|style\.display|class="answer"' "$lesson"; then
  exit 1
fi

git diff --check -- "$lesson"
```

Expected: exit code `0`; todos los conceptos, secciones y answers aparecen una vez, todos los bloques tienen lenguaje explícito, Prism aparece tres veces y no hay interactividad inaccesible ni errores de whitespace.

- [ ] **Step 11: Revisar la legibilidad y hacer commit de la lección**

Leer la página de principio a fin y comprobar manualmente:

- ningún término nuevo aparece antes de su definición;
- cada comando tiene una explicación línea por línea;
- cada resultado tiene una explicación causal;
- las respuestas aparecen después de la predicción;
- la analogía declara sus límites;
- no hay tono infantil, párrafos telegráficos ni saltos conceptuales;
- no hay comandos que activen NixOS o contacten el servidor.

Run:

```bash
git diff -- lessons/0006-construir-etc-sin-activar.html
git branch --show-current
git status --short --branch
```

Commit:

```bash
git add lessons/0006-construir-etc-sin-activar.html
git commit -m "docs(course): add lesson 0006 build guide"
```

---

### Task 3: Referencia rápida del flujo

**Files:**
- Create: `reference/0007-evaluar-construir-activar-cheatsheet.html`
- Reference: `lessons/0006-construir-etc-sin-activar.html`

**Interfaces:**
- Consumes: vocabulario, comandos y resultado canónico de Task 2.
- Produces: una hoja compacta que sirve para recordar, no para sustituir la explicación extensa.
- Produces: navegación hacia `reference/0006-modulos-nixos-imports-cheatsheet.html` y la lección 0006.

- [ ] **Step 1: Escribir una prueba fallida para la referencia ausente**

Run:

```bash
reference_page='reference/0007-evaluar-construir-activar-cheatsheet.html'
test -f "$reference_page"
for required_text in \
  'evaluar != construir != activar' \
  'config.system.build.etc' \
  '--dry-run' \
  '-o result-etc' \
  'builtins.readFile' \
  'builtins.pathExists'
do
  rg -Fq -- "$required_text" "$reference_page"
done
```

Expected: FAIL en `test -f`.

- [ ] **Step 2: Crear la referencia con la misma presentación del curso**

Usar:

```html
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Referencia — Evaluar, construir y activar NixOS</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/themes/prism-okaidia.min.css">
  <link rel="stylesheet" href="../assets/teach.css">
</head>
<body>
<main>
  <p class="kicker">Referencia rápida</p>
  <h1>Evaluar, construir y activar</h1>
  <p class="subtitle">Mapa corto para recordar qué produce cada paso y qué no cambia todavía.</p>
```

Cerrar exactamente con:

```html
</main>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/prism.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/plugins/autoloader/prism-autoloader.min.js"></script>
</body>
</html>
```

- [ ] **Step 3: Añadir el mapa, el glosario y la expresión de build**

Crear secciones `map`, `vocabulary` y `expression`, todas con clase `card`.

El mapa debe incluir:

```html
<pre><code class="language-plaintext">config evaluado
  -> derivation (receta)
  -> build (realización)
  -> artifact en /nix/store
  -> result-etc (symlink)

evaluar != construir != activar</code></pre>
```

El glosario debe resumir los cinco términos con la misma semántica de la lección. La expresión debe reproducir:

```html
<pre><code class="language-nix">let
  evaluatedSystem = import &lt;nixpkgs/nixos&gt; {
    configuration = ../lesson-0005/configuration.nix;
  };
in
evaluatedSystem.config.system.build.etc</code></pre>
```

- [ ] **Step 4: Añadir los tres comandos y la interpretación del resultado**

Crear secciones `commands` y `inspection` con estos bloques exactos:

```html
<pre><code class="language-bash">nix-build build-etc.nix --dry-run --no-out-link
nix-build build-etc.nix -o result-etc
nix-instantiate --eval --strict inspect-built-etc.nix</code></pre>
```

```html
<pre><code class="language-nix">let
  builtEtc = import ./build-etc.nix;
in
{
  hostName = builtins.readFile "${builtEtc}/etc/hostname";
  sshdConfigExists = builtins.pathExists "${builtEtc}/etc/ssh/sshd_config";
}</code></pre>
```

```html
<pre><code class="language-plaintext">{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }</code></pre>
```

Usar una lista que recuerde: dry run no realiza outputs; build sí asegura el artifact; `-o` crea un symlink; el inspector observa dos archivos; ninguno activa NixOS.

- [ ] **Step 5: Añadir troubleshooting, seguridad, fuentes y navegación**

Crear:

- `errors`: red/cache, espacio del store, `result-etc` conflictivo, evaluación/build fallido e inspección antes de realizar el output.
- `safety`: “construir no equivale a activar”; no modifica `/etc`, no arranca servicios y no contacta el servidor.
- `sources`: enlaces a `https://nixos.org/manual/nixos/stable/` y `https://nix.dev/manual/nix/latest/command-ref/nix-build.html` con los mismos títulos usados en la lección.
- un `nav` con `aria-label="Referencias relacionadas"` que enlace a `./0006-modulos-nixos-imports-cheatsheet.html` y `../lessons/0006-construir-etc-sin-activar.html`.

Para el conflicto incluir únicamente:

```html
<pre><code class="language-bash">ls -ld result-etc</code></pre>
```

- [ ] **Step 6: Validar y hacer commit de la referencia**

Run:

```bash
reference_page='reference/0007-evaluar-construir-activar-cheatsheet.html'

for required_text in \
  'evaluar != construir != activar' \
  'config.system.build.etc' \
  '--dry-run' \
  '-o result-etc' \
  'builtins.readFile' \
  'builtins.pathExists' \
  'homeserver-lab\n' \
  'construir no equivale a activar'
do
  rg -Fq -- "$required_text" "$reference_page" || exit 1
done

for section_id in map vocabulary expression commands inspection errors safety sources; do
  test "$(rg -c "id=\"$section_id\"" "$reference_page")" -eq 1 || exit 1
done

test "$(rg -c 'prismjs@1\.30\.0' "$reference_page")" -eq 3

if rg --pcre2 -U '<pre><code(?! class="language-(nix|bash|plaintext)")' "$reference_page"; then
  exit 1
fi

git diff --check -- "$reference_page"
git diff -- "$reference_page"
git branch --show-current
git status --short --branch
```

Expected: exit code `0`, estructura y vocabulario completos, lenguajes Prism explícitos y whitespace limpio.

Commit:

```bash
git add reference/0007-evaluar-construir-activar-cheatsheet.html
git commit -m "docs(course): add build flow reference"
```

---

### Task 4: Integración en el curso y registro de la decisión

**Files:**
- Modify: `lessons/0005-separar-openssh-con-imports.html:184-198`
- Modify: `START-HERE.md:36-103`
- Modify: `NOTES.md:13-15`
- Modify: `RESOURCES.md:44-51`
- Modify: `lab/README.md:30-78`
- Test: enlaces locales y contratos textuales de los cinco archivos.

**Interfaces:**
- Consumes: la lección 0006, referencia 0007 y fixtures creados en Tasks 1-3.
- Produces: navegación 0005 -> 0006, índices actualizados, documentación reproducible del lab y registro persistente de la decisión pedagógica.
- Preserves: la regla de no crear `learning-records/0011...` hasta que el estudiante demuestre comprensión.

- [ ] **Step 1: Ejecutar comprobaciones que fallen antes de integrar**

Run:

```bash
rg -Fq '0006-construir-etc-sin-activar.html' START-HERE.md
rg -Fq '0007-evaluar-construir-activar-cheatsheet.html' START-HERE.md
rg -Fq '0006-construir-etc-sin-activar.html' lessons/0005-separar-openssh-con-imports.html
rg -Fq 'build-etc.nix' lab/README.md
rg -Fq 'lenguaje más explicativo' NOTES.md
rg -Fq 'command-ref/nix-build.html' RESOURCES.md
```

Expected: al menos una comprobación falla porque los índices y notas aún describen la lección 0005 como actual.

- [ ] **Step 2: Enlazar la lección anterior con la nueva**

En `lessons/0005-separar-openssh-con-imports.html`, dentro de `sources-navigation`, conservar el enlace hacia 0004 y añadir:

```html
<li><a href="0006-construir-etc-sin-activar.html">Continuar a la lección 0006 →</a></li>
```

No modificar el contenido pedagógico ya completado de 0005.

- [ ] **Step 3: Actualizar el índice principal**

En `START-HERE.md`, después de la lección 0005 añadir:

```markdown
7. **Haz la sexta lección**
   - [Lección 0006 — Construir `/etc` sin activar NixOS](./lessons/0006-construir-etc-sin-activar.html)
   - Objetivo: convertir `config.system.build.etc` en un artifact del Nix store, inspeccionarlo y distinguir construir de activar.
```

Renumerar `Usa las referencias rápidas` a 8 y `Consulta fuentes oficiales` a 9. Añadir a las referencias:

```markdown
- [Referencia — evaluar, construir y activar](./reference/0007-evaluar-construir-activar-cheatsheet.html)
```

Reemplazar el bloque de estado por:

```markdown
## Estado al comenzar la lección 0006

- Lección 0005 completada: módulos importables y diferencia entre `import` e `imports` demostrados.
- Decisión de progresión: construir primero el `/etc` estático; la VM NixOS queda para la siguiente etapa.
- Objetivo actual: distinguir evaluación, build, artifact y activación sin modificar un sistema en ejecución.
- Ningún paso de esta lección se ejecutará sobre el servidor real.
```

Actualizar los dos ejemplos de apertura para apuntar a `lessons/0006-construir-etc-sin-activar.html`.

- [ ] **Step 4: Registrar decisión y preferencia pedagógica sin declarar aprendizaje**

Al final de `NOTES.md` añadir exactamente:

```markdown
- Después de comparar la construcción parcial de `config.system.build.etc` con una VM NixOS, Cristian eligió construir primero el `/etc` estático siguiendo la recomendación de mantener una habilidad central por lección; la VM queda para el paso siguiente.
- Desde la lección 0006, usar un lenguaje más explicativo, paciente y ameno: definir cada término, explicar cada línea y argumento, pedir predicción, mostrar el resultado y explicar por qué ocurrió, sin infantilizar ni comprimir por ahorrar palabras.
- No registrar derivations, builds o artifacts como aprendidos hasta que Cristian complete las predicciones y los explique con sus propias palabras.
```

No crear un learning record nuevo.

- [ ] **Step 5: Registrar las fuentes primarias**

En `RESOURCES.md`, continuar la lista numerada con:

```markdown
11. [NixOS Manual — Building Specific Parts of NixOS](https://nixos.org/manual/nixos/stable/)
    - Uso: lección 0006 sobre seleccionar y construir `config.system.build.etc` sin realizar un sistema completo.
    - Motivo: documentación oficial de los outputs construibles expuestos por una configuración NixOS evaluada.

12. [Nix 2.34.7 Manual — `nix-build`](https://nix.dev/manual/nix/latest/command-ref/nix-build.html)
    - Uso: lección 0006 sobre `--dry-run`, `--no-out-link` y `-o result-etc`.
    - Motivo: referencia oficial del comando que realiza derivations y crea out-links.
```

- [ ] **Step 6: Documentar el ejercicio y el costo del primer build**

En `lab/README.md`, después de la evaluación de 0005 añadir:

````markdown
Para construir e inspeccionar el árbol estático de `/etc` de la lección 0006:

```bash
cd /workspace/lab/lesson-0006
nix-build build-etc.nix --dry-run --no-out-link
nix-build build-etc.nix -o result-etc
nix-instantiate --eval --strict inspect-built-etc.nix
```

El primer comando solo previsualiza. El segundo deja el artifact real en `/nix/store` y crea `result-etc` como symlink; no reemplaza el `/etc` del contenedor, del host ni del servidor. La primera ejecución puede usar bastante red y cerca de 1 GiB en el Nix store persistente; las siguientes reutilizan outputs disponibles.
````

En la lista de cobertura del smoke test, insertar antes de `shell.nix`:

```markdown
5. que la lección 0006 construye el `/etc` estático sin out-link y obtiene el hostname y `sshd_config` esperados;
```

Renumerar las entradas posteriores. En `Notas`, aclarar que el contenedor ejecuta Nix sobre el kernel compartido con Docker y no es una instalación NixOS arrancada.

- [ ] **Step 7: Ejecutar los contratos de integración y enlaces locales**

Run:

```bash
rg -Fq '0006-construir-etc-sin-activar.html' START-HERE.md
rg -Fq '0007-evaluar-construir-activar-cheatsheet.html' START-HERE.md
rg -Fq '0006-construir-etc-sin-activar.html' lessons/0005-separar-openssh-con-imports.html
rg -Fq 'build-etc.nix --dry-run --no-out-link' lab/README.md
rg -Fq 'lenguaje más explicativo' NOTES.md
rg -Fq 'command-ref/nix-build.html' RESOURCES.md

node -e '
const fs = require("fs");
const path = require("path");
const files = [
  "START-HERE.md",
  "lessons/0005-separar-openssh-con-imports.html",
  "lessons/0006-construir-etc-sin-activar.html",
  "reference/0007-evaluar-construir-activar-cheatsheet.html"
];
let failed = false;
for (const file of files) {
  const text = fs.readFileSync(file, "utf8");
  const links = [...text.matchAll(/(?:href="|\]\()([^"#)]+)(?:#[^")]+)?[")]/g)]
    .map((match) => match[1])
    .filter((link) => !link.includes("://") && !link.startsWith("mailto:"));
  for (const link of links) {
    const target = path.resolve(path.dirname(file), link);
    if (!fs.existsSync(target)) {
      console.error(`${file}: enlace roto ${link}`);
      failed = true;
    }
  }
}
if (failed) process.exit(1);
console.log("Enlaces locales de la lección 0006 OK");
'

git diff --check -- \
  lessons/0005-separar-openssh-con-imports.html \
  START-HERE.md NOTES.md RESOURCES.md lab/README.md
```

Expected: todas las búsquedas pasan, el script imprime `Enlaces locales de la lección 0006 OK` y `git diff --check` no imprime errores.

- [ ] **Step 8: Revisar y hacer commit de la integración**

Run:

```bash
git diff -- \
  lessons/0005-separar-openssh-con-imports.html \
  START-HERE.md NOTES.md RESOURCES.md lab/README.md
git branch --show-current
git status --short --branch
```

Confirmar que `git status` no muestra cambios en `learning-records/`.

Commit:

```bash
git add \
  lessons/0005-separar-openssh-con-imports.html \
  START-HERE.md \
  NOTES.md \
  RESOURCES.md \
  lab/README.md
git commit -m "docs(course): integrate lesson 0006"
```

---

### Task 5: Verificación final de seguridad y regresión

**Files:**
- Verify: `lab/lesson-0006/build-etc.nix`
- Verify: `lab/lesson-0006/inspect-built-etc.nix`
- Verify: `lab/smoke-test.sh`
- Verify: `lessons/0005-separar-openssh-con-imports.html`
- Verify: `lessons/0006-construir-etc-sin-activar.html`
- Verify: `reference/0007-evaluar-construir-activar-cheatsheet.html`
- Verify: `START-HERE.md`
- Verify: `NOTES.md`
- Verify: `RESOURCES.md`
- Verify: `lab/README.md`

**Interfaces:**
- Consumes: todos los deliverables de Tasks 1-4.
- Produces: evidencia de que el curso, el build real, los enlaces, el HTML y las restricciones de seguridad funcionan juntos.
- Produces: un worktree limpio con cuatro commits de implementación revisables y sin learning record prematuro.

- [ ] **Step 1: Verificar el checkout antes de la prueba costosa**

Run:

```bash
git branch --show-current
git status --short --branch
git log -5 --oneline
docker compose -f lab/docker-compose.yml ps
```

Expected: los únicos commits nuevos son los cuatro del plan, no hay cambios inesperados y el servicio `nix` está disponible. Si está detenido, iniciarlo sin recrear el volumen:

```bash
docker compose -f lab/docker-compose.yml up -d nix
```

- [ ] **Step 2: Repetir el dry run y la inspección exacta**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh -c '
  cd /workspace/lab/lesson-0006
  nix-build build-etc.nix --dry-run --no-out-link
  nix-build build-etc.nix --no-out-link
  actual_output="$(nix-instantiate --eval --strict inspect-built-etc.nix)"
  expected_output='"'"'{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }'"'"'
  test "$actual_output" = "$expected_output"
  printf "%s\n" "$actual_output"
'
```

Expected: exit code `0` y salida canónica exacta. El segundo build puede reutilizar el store y terminar mucho más rápido.

- [ ] **Step 3: Ejecutar el smoke test completo**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix \
  sh /workspace/lab/smoke-test.sh
```

Expected: `Smoke test OK` con mención explícita de la construcción e inspección de la lección 0006.

- [ ] **Step 4: Validar HTML, Prism y enlaces como conjunto**

Run:

```bash
for page in \
  lessons/0005-separar-openssh-con-imports.html \
  lessons/0006-construir-etc-sin-activar.html \
  reference/0007-evaluar-construir-activar-cheatsheet.html
do
  test "$(rg -c 'prismjs@1\.30\.0' "$page")" -eq 3 || exit 1
  if rg --pcre2 -U '<pre><code(?! class="language-(nix|bash|typescript|plaintext)")' "$page"; then
    exit 1
  fi
done

node -e '
const fs = require("fs");
const path = require("path");
const files = [
  "START-HERE.md",
  "lessons/0005-separar-openssh-con-imports.html",
  "lessons/0006-construir-etc-sin-activar.html",
  "reference/0007-evaluar-construir-activar-cheatsheet.html"
];
for (const file of files) {
  const text = fs.readFileSync(file, "utf8");
  for (const match of text.matchAll(/(?:href="|\]\()([^"#)]+)(?:#[^")]+)?[")]/g)) {
    const link = match[1];
    if (link.includes("://") || link.startsWith("mailto:")) continue;
    const target = path.resolve(path.dirname(file), link);
    if (!fs.existsSync(target)) throw new Error(`${file}: enlace roto ${link}`);
  }
}
console.log("HTML y enlaces locales OK");
'
```

Expected: exit code `0` y `HTML y enlaces locales OK`.

- [ ] **Step 5: Auditar las fronteras de seguridad y aprendizaje**

Run:

```bash
if rg -n \
  'nixos-rebuild|system\.build\.toplevel|qemu|/dev/kvm|run-.*-vm' \
  lab/lesson-0006 lab/smoke-test.sh
then
  exit 1
fi

if git diff --name-only origin/main...HEAD | rg '^learning-records/'; then
  exit 1
fi

if find lab -maxdepth 2 -type l \( -name result -o -name 'result-*' \) -print -quit | rg -q .; then
  echo 'Unexpected result symlink in lab/' >&2
  exit 1
fi
```

Expected: exit code `0`; los archivos ejecutables no construyen un sistema completo ni una VM, no hay learning record nuevo y la verificación automatizada no dejó out-links.

- [ ] **Step 6: Verificar el diff acumulado y el worktree final**

Run:

```bash
git diff --check origin/main...HEAD
git diff --stat origin/main...HEAD
git log --oneline origin/main..HEAD
git status --short --branch
```

Expected:

- `git diff --check` no imprime errores.
- El diff incluye el diseño y plan, los dos fixtures, una lección, una referencia y las actualizaciones documentales previstas.
- No incluye archivos dentro de `learning-records/`.
- El worktree está limpio.

No crear un commit de learning record ni marcar la lección como completada. La siguiente interacción debe comenzar con las predicciones del estudiante y ejecutar la lección paso a paso.
