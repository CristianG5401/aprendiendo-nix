# Lesson 0004 `configuration.nix` Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a short Spanish lesson that teaches how a normal NixOS `configuration.nix` defines existing options and how to evaluate selected results safely in the Docker lab.

**Architecture:** The executable core is a two-file lab: `configuration.nix` defines four observable NixOS options and `evaluate.nix` evaluates the NixOS module system and projects those values. The lesson shows the complete `evaluate.nix` adapter and explains its read-only projections; the smoke test asserts its exact canonical output. A separate reference HTML compresses the reusable rules, and the existing course index integrates the new material.

**Tech Stack:** Nix/NixOS module evaluation, `nix-instantiate`, POSIX `sh`, Docker Compose, static HTML5, shared `assets/teach.css`, Prism.js 1.30.0 CDN.

## Global Constraints

- Follow KISS and DRY; teach one central skill: `configuration.nix -> NixOS module evaluation -> config values`.
- Write explanations in Spanish while preserving real English technical terms.
- Explain every new Nix construct before using it; use JavaScript/TypeScript analogies only where they clarify the model.
- Use exactly `system.stateVersion = "24.11"` as a lab fixture and explicitly warn never to copy it over an existing host value.
- Do not use SSH, `nixos-rebuild switch`, `nixos-rebuild boot`, or any command that changes the real server.
- Do not add a learning record merely because the lesson is published; wait for a correct user prediction or exercise.
- Reuse `assets/teach.css`; pin Prism to 1.30.0 and classify every block as `language-nix`, `language-bash`, or `language-plaintext`.
- Show the complete, exact `evaluate.nix` in the lesson. Explain that `evaluatedSystem.config` contains the evaluated configuration, each right-hand side reads an original option path, and each left-hand side projects or renames it into the didactic result; it does not create or activate configuration.
- Preserve existing worktree changes in `MISSION.md`, `NOTES.md`, learning records, and the approved design specification.
- Do not commit, push, merge, or otherwise change Git history unless the user explicitly authorizes it. Commit steps are intentionally omitted from this plan.
- Run repository-relative checks from the repository root. Use `git diff --no-index --check /dev/null <file>` for untracked files.

---

## File Map

- `lab/lesson-0004/configuration.nix`: normal NixOS module containing the lab's option definitions.
- `lab/lesson-0004/evaluate.nix`: evaluation adapter that returns only the four values used by the exercise.
- `lab/smoke-test.sh`: regression entrypoint for lessons 0001 through 0004; captures and exactly asserts the canonical lesson 0004 result.
- `lessons/0004-leer-y-evaluar-configuration-nix.html`: short guided lesson and interactive feedback loop.
- `reference/0005-configuration-nix-cheatsheet.html`: printable lookup for module anatomy, option lookup, evaluation, and safety.
- `START-HERE.md`: course order, current lesson, and completion instructions.
- `RESOURCES.md`: annotated official NixOS module and option sources.

### Task 1: Executable NixOS configuration lab

**Files:**
- Create: `lab/lesson-0004/configuration.nix`
- Create: `lab/lesson-0004/evaluate.nix`
- Modify: `lab/smoke-test.sh:14-25`

**Interfaces:**
- Consumes: `<nixpkgs/nixos>` from the lab's existing `NIX_PATH`; `configuration.nix` as the `configuration` argument.
- Produces: an evaluated attribute set with `allowedTCPPorts :: [Int]`, `hostName :: String`, `sshEnabled :: Bool`, and `timeZone :: String`.

- [ ] **Step 1: Add the failing lesson 0004 smoke-test section**

Replace `lab/smoke-test.sh` with this complete content before creating the lesson files:

```sh
#!/usr/bin/env sh
set -eu

echo "== Nix version =="
nix --version

echo

echo "== Eval basics.nix from lesson 0002 =="
nix-instantiate --eval --strict /workspace/lab/lesson-0002/basics.nix

echo

echo "== Eval operators.nix from lesson 0003 =="
nix-instantiate --eval --strict /workspace/lab/lesson-0003/operators.nix

echo

echo "== Eval evaluate.nix from lesson 0004 =="
expected_lesson_0004_output='{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }'
actual_lesson_0004_output="$(nix-instantiate --eval --strict /workspace/lab/lesson-0004/evaluate.nix)"

if [ "$actual_lesson_0004_output" != "$expected_lesson_0004_output" ]; then
  echo "Lesson 0004 output does not match the canonical result." >&2
  printf 'Expected: %s\n' "$expected_lesson_0004_output" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0004_output" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0004_output"

echo

echo "== Enter shell.nix from lesson 0001 and test tools =="
cd /workspace/lab/lesson-0001
nix-shell --run 'echo "LAB_NAME=$LAB_NAME"; command -v jq; jq --version; command -v curl; command -v git'

echo

echo "Smoke test OK: Nix evaluó las lecciones 0002, 0003 y 0004, y entró al shell.nix."
```

- [ ] **Step 2: Run the smoke test and verify the new check fails**

Run:

```bash
docker compose -f lab/docker-compose.yml up -d
docker compose -f lab/docker-compose.yml exec -T nix sh /workspace/lab/smoke-test.sh
```

Expected: lessons 0002 and 0003 pass, then evaluation stops with a message equivalent to `path '/workspace/lab/lesson-0004/evaluate.nix' does not exist`.

- [ ] **Step 3: Create the minimal normal NixOS module**

Create `lab/lesson-0004/configuration.nix` with exactly:

```nix
{ config, pkgs, lib, ... }:

{
  networking.hostName = "homeserver-lab";
  time.timeZone = "America/Bogota";
  services.openssh.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}
```

- [ ] **Step 4: Create the evaluation adapter**

Create `lab/lesson-0004/evaluate.nix` with exactly:

```nix
let
  evaluatedSystem = import <nixpkgs/nixos> {
    configuration = ./configuration.nix;
  };
in
{
  allowedTCPPorts = evaluatedSystem.config.networking.firewall.allowedTCPPorts;
  hostName = evaluatedSystem.config.networking.hostName;
  sshEnabled = evaluatedSystem.config.services.openssh.enable;
  timeZone = evaluatedSystem.config.time.timeZone;
}
```

- [ ] **Step 5: Evaluate the projection directly**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix \
  nix-instantiate --eval --strict /workspace/lab/lesson-0004/evaluate.nix
```

Expected:

```text
{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }
```

- [ ] **Step 6: Prove that the smoke test detects a valid-value drift**

Temporarily change only this line in `configuration.nix`:

```diff
-  networking.hostName = "homeserver-lab";
+  networking.hostName = "homeserver-drift";
```

- [ ] **Step 7: Run the complete smoke test and verify the exact assertion fails**

Run the smoke command from Step 2. Expected: non-zero exit after lesson 0004, with the canonical expected output and the actual output containing `hostName = "homeserver-drift"`.

- [ ] **Step 8: Restore the canonical host name and run the smoke test**

Restore exactly:

```nix
  networking.hostName = "homeserver-lab";
```

Run the smoke command from Step 2. Expected: exit 0, the canonical result printed under `Eval evaluate.nix from lesson 0004`, and the normal final smoke message.

- [ ] **Step 9: Prove that NixOS validates the port type**

Temporarily change only this line in `configuration.nix`:

```diff
-  networking.firewall.allowedTCPPorts = [ 22 ];
+  networking.firewall.allowedTCPPorts = [ "22" ];
```

- [ ] **Step 10: Run the invalid evaluation and verify it fails usefully**

Run the direct evaluation command from Step 5.

Expected: non-zero exit; the error names `networking.firewall.allowedTCPPorts`, identifies the incompatible string value `"22"`, and reports an integer/port type requirement. Do not require an exact version-specific sentence.

- [ ] **Step 11: Restore the valid integer**

Restore exactly:

```nix
  networking.firewall.allowedTCPPorts = [ 22 ];
```

- [ ] **Step 12: Run the complete smoke test**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh /workspace/lab/smoke-test.sh
```

Expected: all lesson evaluations pass and the last line is:

```text
Smoke test OK: Nix evaluó las lecciones 0002, 0003 y 0004, y entró al shell.nix.
```

- [ ] **Step 13: Check the lab files before the next task**

Run:

```bash
git diff --check -- lab/smoke-test.sh
git diff --no-index --check /dev/null lab/lesson-0004/configuration.nix
git diff --no-index --check /dev/null lab/lesson-0004/evaluate.nix
```

Expected: the tracked-file check exits 0; each `--no-index` check exits 1 with no output, meaning the file is new but has no whitespace errors.

### Task 2: Guided HTML lesson

**Files:**
- Create: `lessons/0004-leer-y-evaluar-configuration-nix.html`

**Interfaces:**
- Consumes: the exact lab files and canonical output from Task 1; shared `../assets/teach.css`.
- Produces: a self-contained lesson that shows the complete `evaluate.nix` adapter, explains its read-only `evaluatedSystem.config` projections, and links to `../reference/0005-configuration-nix-cheatsheet.html` and the official NixOS sources.

- [ ] **Step 1: Run the missing-lesson acceptance check**

Run:

```bash
test -f lessons/0004-leer-y-evaluar-configuration-nix.html
```

Expected: exit 1 because the lesson does not exist yet.

- [ ] **Step 2: Create the complete lesson page**

Create `lessons/0004-leer-y-evaluar-configuration-nix.html` with exactly:

```html
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>0004 — Leer y evaluar tu primera configuration.nix</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/themes/prism-okaidia.min.css">
  <link rel="stylesheet" href="../assets/teach.css">
</head>
<body>
<main>
  <p class="kicker">Lección 0004 · NixOS normal</p>
  <h1>Leer y evaluar tu primera <code>configuration.nix</code></h1>
  <p class="subtitle">Objetivo: reconocer un módulo NixOS, definir opciones existentes y observar sus valores evaluados sin construir ni activar un sistema.</p>

  <section class="card">
    <h2>Tu misión en esta lección</h2>
    <p>Configurarás la identidad básica y el acceso SSH de un servidor de laboratorio. El resultado solo se evaluará dentro de Docker: no se conectará ni aplicará nada a tu servidor real.</p>
    <p><a href="../reference/0005-configuration-nix-cheatsheet.html">Abre la referencia rápida de <code>configuration.nix</code></a>.</p>
  </section>

  <section class="recall">
    <h2>Recuperación: ¿qué valor produce este archivo?</h2>
    <pre><code class="language-nix">{ config, pkgs, lib, ... }:
{
  networking.hostName = "homeserver-lab";
}</code></pre>
    <p>Antes de mostrar la respuesta, recuerda cómo se leen las funciones Nix.</p>
    <button onclick="document.querySelector('#a0').style.display='block'">Mostrar respuesta</button>
    <p id="a0" class="answer">El archivo produce una función. El module system la llama con argumentos como <code>config</code>, <code>pkgs</code> y <code>lib</code>; la función devuelve un attribute set.</p>
  </section>

  <section class="card">
    <h2>1. <code>configuration.nix</code> es un módulo</h2>
    <p>Un módulo NixOS puede ser un attribute set o una función que devuelve uno. La forma de función permite que el module system proporcione valores compartidos:</p>
    <pre><code class="language-nix">{ config, pkgs, lib, ... }:
{
  # Definiciones de opciones NixOS
}</code></pre>
    <ul class="checklist">
      <li><code>config</code>: valores finales producidos al combinar los módulos.</li>
      <li><code>pkgs</code>: paquetes de Nixpkgs disponibles para el sistema.</li>
      <li><code>lib</code>: funciones auxiliares del Nixpkgs module system.</li>
      <li><code>...</code>: acepta otros argumentos suministrados por el evaluador.</li>
    </ul>
  </section>

  <section class="card">
    <h2>2. Los attribute paths son opciones declaradas</h2>
    <pre><code class="language-nix">services.openssh.enable = true;</code></pre>
    <p>No estás inventando libremente ese path. Un módulo de NixOS declaró la opción, su tipo y su comportamiento. Tu <code>configuration.nix</code> aporta un valor.</p>
    <p>Antes de usar una opción, búscala en <a href="https://search.nixos.org/options">NixOS Search — Options</a> y revisa su tipo, default y descripción.</p>
  </section>

  <section class="card">
    <h2>3. Configuración del servidor de laboratorio</h2>
    <pre><code class="language-nix">{ config, pkgs, lib, ... }:

{
  networking.hostName = "homeserver-lab";
  time.timeZone = "America/Bogota";
  services.openssh.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}</code></pre>
    <p><code>system.stateVersion</code> conserva defaults compatibles con el momento en que nació una instalación. No representa la versión actual de NixOS y no debe aumentarse mecánicamente. En un servidor existente, conserva su valor salvo que realices una migración deliberada siguiendo las release notes.</p>
  </section>

  <section class="card">
    <h2>4. Cómo <code>evaluate.nix</code> observa <code>config</code></h2>
    <p>Este es el archivo completo que ejecuta el comando de la lección:</p>
    <pre><code class="language-nix">let
  evaluatedSystem = import &lt;nixpkgs/nixos&gt; {
    configuration = ./configuration.nix;
  };
in
{
  allowedTCPPorts = evaluatedSystem.config.networking.firewall.allowedTCPPorts;
  hostName = evaluatedSystem.config.networking.hostName;
  sshEnabled = evaluatedSystem.config.services.openssh.enable;
  timeZone = evaluatedSystem.config.time.timeZone;
}</code></pre>
    <p><code>evaluatedSystem</code> contiene el resultado de evaluar los módulos NixOS, incluido <code>evaluatedSystem.config</code>. A la derecha, cada línea lee la ruta original de una opción; a la izquierda, proyecta o renombra ese valor para formar el resultado didáctico de cuatro valores.</p>
    <p>El archivo no crea una configuración nueva ni activa nada: solo consulta los valores ya evaluados. No usa SSH, <code>nixos-rebuild</code>, activación ni un servidor real.</p>
  </section>

  <section class="exercise">
    <h2>5. Ejercicio: predice y evalúa</h2>
    <p>Sin ejecutar Nix, predice <code>allowedTCPPorts</code>, <code>hostName</code>, <code>sshEnabled</code> y <code>timeZone</code> en la salida de <code>evaluate.nix</code>.</p>
    <p>Después ejecuta dentro del contenedor:</p>
    <pre><code class="language-bash">cd /workspace/lab/lesson-0004
nix-instantiate --eval --strict evaluate.nix</code></pre>
    <p>Resultado esperado:</p>
    <pre><code class="language-plaintext">{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }</code></pre>
  </section>

  <section class="exercise">
    <h2>Feedback inmediato: provoca un error de tipo</h2>
    <p>En <code>configuration.nix</code>, cambia temporalmente <code>[ 22 ]</code> por <code>[ "22" ]</code> y repite la evaluación. Observa que el error señala <code>networking.firewall.allowedTCPPorts</code> y el tipo esperado.</p>
    <p>Luego restaura <code>[ 22 ]</code> y vuelve a ejecutar. El ejercicio termina únicamente cuando recuperas la salida correcta.</p>
  </section>

  <section class="recall">
    <h2>Comprueba tu modelo mental</h2>
    <p>¿Por qué NixOS rechaza <code>[ "22" ]</code> si el lenguaje Nix sí permite listas de strings?</p>
    <button onclick="document.querySelector('#a1').style.display='block'">Mostrar respuesta</button>
    <p id="a1" class="answer">Porque el lenguaje acepta ese valor, pero el módulo que declaró <code>networking.firewall.allowedTCPPorts</code> exige una lista de ports. La validación pertenece al module system.</p>
  </section>

  <section class="card">
    <h2>Siguiente paso</h2>
    <p>Cuando completes el ejercicio, vuelve al chat y escribe <code>completé la lección 0004</code>. Incluye tu predicción, el resultado real y cualquier error que no hayas entendido.</p>
    <p>La próxima lección separará una capacidad del servidor en un módulo importable mediante <code>imports</code>. Pregunta al agente antes de continuar si alguna parte del flujo no está clara.</p>
  </section>

  <section class="card small">
    <h2>Fuentes y navegación</h2>
    <ul>
      <li><a href="https://nixos.org/manual/nixos/stable/#sec-writing-modules">NixOS Manual — Writing NixOS Modules</a></li>
      <li><a href="https://search.nixos.org/options">NixOS Search — Options</a></li>
      <li><a href="../reference/0005-configuration-nix-cheatsheet.html">Referencia 0005 — <code>configuration.nix</code></a></li>
      <li><a href="0003-componer-y-consultar-configuraciones-nix.html">Volver a la lección 0003</a></li>
    </ul>
  </section>
</main>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/prism.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/plugins/autoloader/prism-autoloader.min.js"></script>
</body>
</html>
```

- [ ] **Step 3: Run lesson structure checks**

Run:

```bash
test -f lessons/0004-leer-y-evaluar-configuration-nix.html
test "$(rg -c 'prism\.min\.js' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -c 'prism-autoloader\.min\.js' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
rg -n 'language-(nix|bash|plaintext)' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -n '0005-configuration-nix-cheatsheet\.html|0003-componer-y-consultar-configuraciones-nix\.html' lessons/0004-leer-y-evaluar-configuration-nix.html
```

Expected: all `test` commands exit 0; `rg` lists the classified blocks and both local navigation targets.

- [ ] **Step 4: Check lesson whitespace**

Run:

```bash
git diff --no-index --check /dev/null lessons/0004-leer-y-evaluar-configuration-nix.html
```

Expected: exit 1 with no output.

### Task 3: Printable `configuration.nix` reference

**Files:**
- Create: `reference/0005-configuration-nix-cheatsheet.html`

**Interfaces:**
- Consumes: terminology and commands from Tasks 1 and 2; shared `../assets/teach.css`.
- Produces: the stable quick-reference target linked by the lesson and `START-HERE.md`.

- [ ] **Step 1: Run the missing-reference acceptance check**

Run:

```bash
test -f reference/0005-configuration-nix-cheatsheet.html
```

Expected: exit 1 because the reference does not exist yet.

- [ ] **Step 2: Create the complete reference page**

Create `reference/0005-configuration-nix-cheatsheet.html` with exactly:

```html
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Referencia — configuration.nix y opciones NixOS</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/themes/prism-okaidia.min.css">
  <link rel="stylesheet" href="../assets/teach.css">
</head>
<body>
<main>
  <p class="kicker">Referencia rápida</p>
  <h1><code>configuration.nix</code> y opciones NixOS</h1>
  <p class="subtitle">Anatomía, consulta y evaluación segura de una configuración NixOS normal.</p>

  <section class="card" id="forma">
    <h2>Forma mínima de un módulo</h2>
    <pre><code class="language-nix">{ config, pkgs, lib, ... }:
{
  networking.hostName = "homeserver";
}</code></pre>
    <ul class="checklist">
      <li>El archivo produce una función que devuelve un attribute set.</li>
      <li>El module system llama la función y combina su resultado con otros módulos.</li>
      <li><code>...</code> acepta argumentos adicionales proporcionados por el evaluador.</li>
    </ul>
  </section>

  <section class="card" id="argumentos">
    <h2>Argumentos comunes</h2>
    <ul class="checklist">
      <li><code>config</code>: valores finales de todas las opciones combinadas.</li>
      <li><code>pkgs</code>: paquetes disponibles para el sistema evaluado.</li>
      <li><code>lib</code>: helpers del Nixpkgs module system.</li>
      <li>Un módulo no necesita nombrar argumentos que no usa; puede comenzar con <code>{ ... }:</code>.</li>
    </ul>
  </section>

  <section class="card" id="opciones">
    <h2>Definir una opción no es inventar un atributo</h2>
    <pre><code class="language-nix">services.openssh.enable = true;
networking.firewall.allowedTCPPorts = [ 22 ];</code></pre>
    <p>Los módulos de NixOS declararon previamente esos paths, sus tipos, defaults y descripciones. Consulta <a href="https://search.nixos.org/options">NixOS Search — Options</a> antes de añadir una opción.</p>
  </section>

  <section class="card" id="flujo">
    <h2>Flujo de evaluación</h2>
    <pre><code class="language-plaintext">módulos -> declaraciones y definiciones -> merge y tipos -> config final</code></pre>
    <p>Una expresión puede ser válida en el lenguaje Nix y aun así ser rechazada por el tipo de una opción NixOS.</p>
  </section>

  <section class="card" id="state-version">
    <h2><code>system.stateVersion</code>: regla de seguridad</h2>
    <ul class="checklist">
      <li>Conserva defaults compatibles con la instalación original.</li>
      <li>No indica qué versión de NixOS está instalada.</li>
      <li>No la aumentes mecánicamente al actualizar paquetes o canales.</li>
      <li>Cámbiala solo como una migración deliberada basada en release notes.</li>
    </ul>
  </section>

  <section class="card" id="evaluar">
    <h2>Evaluar el laboratorio sin activar un sistema</h2>
    <pre><code class="language-bash">cd /workspace/lab/lesson-0004
nix-instantiate --eval --strict evaluate.nix</code></pre>
    <p>Este comando evalúa valores. No ejecuta <code>nixos-rebuild</code>, no activa una generación y no modifica el servidor.</p>
  </section>

  <section class="card" id="errores">
    <h2>Lectura mínima de un error de opción</h2>
    <ol class="checklist">
      <li>Localiza el attribute path mencionado.</li>
      <li>Identifica el valor definido y su archivo de origen.</li>
      <li>Compara el tipo recibido con el tipo esperado.</li>
      <li>Corrige el valor y vuelve a evaluar.</li>
    </ol>
  </section>

  <section class="card small">
    <h2>Fuentes primarias</h2>
    <ul>
      <li><a href="https://nixos.org/manual/nixos/stable/#sec-writing-modules">NixOS Manual — Writing NixOS Modules</a></li>
      <li><a href="https://search.nixos.org/options">NixOS Search — Options</a></li>
    </ul>
  </section>

  <nav aria-label="Referencias relacionadas">
    <a href="./0004-funciones-argumentos-imports-cheatsheet.html">← Funciones e imports</a>
    · <a href="../lessons/0004-leer-y-evaluar-configuration-nix.html">Lección 0004</a>
  </nav>
</main>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/prism.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/prismjs@1.30.0/plugins/autoloader/prism-autoloader.min.js"></script>
</body>
</html>
```

- [ ] **Step 3: Run reference structure checks**

Run:

```bash
test -f reference/0005-configuration-nix-cheatsheet.html
test "$(rg -c 'prism\.min\.js' reference/0005-configuration-nix-cheatsheet.html)" -eq 1
test "$(rg -c 'prism-autoloader\.min\.js' reference/0005-configuration-nix-cheatsheet.html)" -eq 1
rg -n 'language-(nix|bash|plaintext)' reference/0005-configuration-nix-cheatsheet.html
rg -n '0004-funciones-argumentos-imports-cheatsheet\.html|0004-leer-y-evaluar-configuration-nix\.html' reference/0005-configuration-nix-cheatsheet.html
```

Expected: all `test` commands exit 0; `rg` lists every classified block and both local navigation targets.

- [ ] **Step 4: Check reference whitespace**

Run:

```bash
git diff --no-index --check /dev/null reference/0005-configuration-nix-cheatsheet.html
```

Expected: exit 1 with no output.

### Task 4: Course navigation and trusted resources

**Files:**
- Modify: `START-HERE.md:32-94`
- Modify: `RESOURCES.md:3-39`

**Interfaces:**
- Consumes: filenames created in Tasks 2 and 3; next lesson topic `imports` from the approved specification.
- Produces: one current course route with lesson 0004 and two annotated official NixOS sources.

- [ ] **Step 1: Run failing navigation checks**

Run:

```bash
rg -n '0004-leer-y-evaluar-configuration-nix\.html' START-HERE.md
rg -n '0005-configuration-nix-cheatsheet\.html' START-HERE.md
rg -n 'Writing NixOS Modules|search\.nixos\.org/options' RESOURCES.md
```

Expected: all three commands exit 1 because the new routes and resources are absent.

- [ ] **Step 2: Add lesson 0004 and make it the current lesson**

Apply these exact changes to `START-HERE.md`:

```diff
@@
 4. **Haz la tercera lección**
    - [Lección 0003 — Componer y consultar configuraciones Nix](./lessons/0003-componer-y-consultar-configuraciones-nix.html)
    - Objetivo: combinar defaults y overrides con `//`, comprobar atributos con `?` y seleccionar valores opcionales con `or`.

-5. **Usa las referencias rápidas cuando te atasques**
+5. **Haz la cuarta lección**
+   - [Lección 0004 — Leer y evaluar tu primera `configuration.nix`](./lessons/0004-leer-y-evaluar-configuration-nix.html)
+   - Objetivo: reconocer una configuración NixOS normal, definir opciones existentes y observar sus valores evaluados.
+
+6. **Usa las referencias rápidas cuando te atasques**
    - [Referencia — `shell.nix` básico](./reference/0001-shell-nix-cheatsheet.html)
    - [Referencia — lenguaje Nix mínimo](./reference/0002-nix-language-minimum-cheatsheet.html)
    - [Referencia — operadores de composición](./reference/0003-operadores-composicion-cheatsheet.html)
    - [Referencia — funciones, argumentos e imports](./reference/0004-funciones-argumentos-imports-cheatsheet.html)
+   - [Referencia — `configuration.nix` y opciones NixOS](./reference/0005-configuration-nix-cheatsheet.html)

-6. **Consulta fuentes oficiales**
+7. **Consulta fuentes oficiales**
@@
-## Después de completar la lección 0003
+## Después de completar la lección 0004

- Vuelve al chat y dime: `completé la lección 0003`.
-- Incluye tu predicción del resultado de `operators.nix`.
+- Vuelve al chat y dime: `completé la lección 0004`.
+- Incluye tu predicción y el resultado real de `evaluate.nix`.
 - Si falló algo, pega el error exacto.
-- Siguiente tema sugerido: funciones de listas y attribute sets (`map`, `builtins.filter` y consultas dinámicas).
+- Siguiente tema sugerido: separar una capacidad del servidor en un módulo importable mediante `imports`.
@@
-xdg-open ~/estudio/linux/nix/lessons/0003-componer-y-consultar-configuraciones-nix.html
+xdg-open ~/estudio/linux/nix/lessons/0004-leer-y-evaluar-configuration-nix.html
@@
-http://IP_DEL_SERVIDOR:8000/lessons/0002-lectura-basica-del-lenguaje-nix.html
+http://IP_DEL_SERVIDOR:8000/lessons/0004-leer-y-evaluar-configuration-nix.html
```

- [ ] **Step 3: Add the official module and option resources**

Insert these entries after resource 7 and before `## Comunidades / sabiduría práctica` in `RESOURCES.md`:

```markdown
8. [NixOS Manual — Writing NixOS Modules](https://nixos.org/manual/nixos/stable/#sec-writing-modules)
   - Uso: lecciones sobre `configuration.nix`, módulos, opciones, definiciones e imports.
   - Motivo: documentación oficial del sistema modular que combina la configuración NixOS.

9. [NixOS Search — Options](https://search.nixos.org/options)
   - Uso: comprobar el nombre, tipo, default y descripción de una opción antes de añadirla.
   - Motivo: índice oficial y práctico de las opciones declaradas por los módulos NixOS.
```

- [ ] **Step 4: Run course navigation checks**

Run:

```bash
rg -n '0004-leer-y-evaluar-configuration-nix\.html' START-HERE.md
rg -n '0005-configuration-nix-cheatsheet\.html' START-HERE.md
rg -n 'Después de completar la lección 0004|evaluate\.nix|módulo importable' START-HERE.md
rg -n 'Writing NixOS Modules|search\.nixos\.org/options' RESOURCES.md
test -f lessons/0004-leer-y-evaluar-configuration-nix.html
test -f reference/0005-configuration-nix-cheatsheet.html
```

Expected: `rg` prints every new route and resource; both target files exist; all commands exit 0.

- [ ] **Step 5: Check Markdown whitespace**

Run:

```bash
git diff --check -- START-HERE.md RESOURCES.md
```

Expected: exit 0 with no output.

### Task 5: Full regression and scope verification

**Files:**
- Verify only; no new files.

**Interfaces:**
- Consumes: all outputs from Tasks 1 through 4.
- Produces: evidence that the new lesson is executable, navigable, styled consistently, and isolated from the real server.

- [ ] **Step 1: Run the full Docker smoke test**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh /workspace/lab/smoke-test.sh
```

Expected: lessons 0002, 0003, and 0004 evaluate; lesson 0001 enters its shell; final line reports `Smoke test OK`.

- [ ] **Step 2: Verify every new code block has an explicit supported language**

Run:

```bash
rg --pcre2 -n '<pre><code(?! class="language-(nix|bash|plaintext)")' \
  lessons/0004-leer-y-evaluar-configuration-nix.html \
  reference/0005-configuration-nix-cheatsheet.html
```

Expected: exit 1 with no output because there are no unclassified blocks.

- [ ] **Step 3: Verify Prism and the shared stylesheet once per page**

Run:

```bash
test "$(rg -c 'prism-okaidia\.min\.css' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -c 'prism\.min\.js' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -c 'prism-autoloader\.min\.js' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -c '\.\./assets/teach\.css' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -c 'prism-okaidia\.min\.css' reference/0005-configuration-nix-cheatsheet.html)" -eq 1
test "$(rg -c 'prism\.min\.js' reference/0005-configuration-nix-cheatsheet.html)" -eq 1
test "$(rg -c 'prism-autoloader\.min\.js' reference/0005-configuration-nix-cheatsheet.html)" -eq 1
test "$(rg -c '\.\./assets/teach\.css' reference/0005-configuration-nix-cheatsheet.html)" -eq 1
```

Expected: every command exits 0.

- [ ] **Step 4: Verify the safety boundary in published commands**

Run:

```bash
rg -n '<pre><code class="language-bash">' \
  lessons/0004-leer-y-evaluar-configuration-nix.html \
  reference/0005-configuration-nix-cheatsheet.html
rg -n 'nix-instantiate --eval --strict' \
  lessons/0004-leer-y-evaluar-configuration-nix.html \
  reference/0005-configuration-nix-cheatsheet.html
```

Expected: the only operational lesson command is local `nix-instantiate`; visual inspection confirms no SSH or activation command appears inside a bash block.

- [ ] **Step 5: Run all whitespace checks**

Run:

```bash
git diff --check
git diff --no-index --check /dev/null lab/lesson-0004/configuration.nix
git diff --no-index --check /dev/null lab/lesson-0004/evaluate.nix
git diff --no-index --check /dev/null lessons/0004-leer-y-evaluar-configuration-nix.html
git diff --no-index --check /dev/null reference/0005-configuration-nix-cheatsheet.html
```

Expected: `git diff --check` exits 0. Each `--no-index` command exits 1 with no output because its target is untracked and clean.

- [ ] **Step 6: Inspect final scope and preserve unrelated changes**

Run:

```bash
git status --short
git diff -- lab/smoke-test.sh START-HERE.md RESOURCES.md
```

Expected lesson implementation scope:

```text
 M lab/smoke-test.sh
 M START-HERE.md
 M RESOURCES.md
?? lab/lesson-0004/configuration.nix
?? lab/lesson-0004/evaluate.nix
?? lessons/0004-leer-y-evaluar-configuration-nix.html
?? reference/0005-configuration-nix-cheatsheet.html
```

Existing mission, notes, learning-record, specification, and plan changes remain present and untouched. No commit is created.

- [ ] **Step 7: Restore Docker lab state**

Run:

```bash
docker compose -f lab/docker-compose.yml down
```

Expected: the `nix` container and Compose network stop cleanly; the named `nix-store` volume is preserved.
