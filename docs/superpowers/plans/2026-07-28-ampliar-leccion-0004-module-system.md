# Lesson 0004 Module System Mental Model Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ampliar la lección 0004 para que enseñe con calma cómo `configuration.nix` entra al NixOS module system, cómo se obtiene `config` y qué hace exactamente `import <nixpkgs/nixos> { ... }`.

**Architecture:** El laboratorio conservará `configuration.nix` y `evaluate.nix` como caso canónico, y añadirá dos configuraciones autocontenidas para observar un default y un error de tipo sin editar el caso correcto. La lección construirá el modelo mental de forma progresiva y la referencia 0005 comprimirá solo el pipeline y el vocabulario reutilizable. `lab/smoke-test.sh` verificará el import, el default, el resultado canónico y el fallo deliberado.

**Tech Stack:** Nix 2.x, NixOS module system de Nixpkgs, `nix-instantiate`, POSIX `sh`, Docker Compose, HTML5 estático, `assets/teach.css`, Prism.js 1.30.0.

## Global Constraints

- Seguir KISS y DRY; no introducir helpers o abstracciones que oculten el flujo didáctico.
- Escribir las explicaciones en español y conservar los términos técnicos reales en English.
- Reutilizar solo conocimientos ya demostrados: archivos como valores, `import`, funciones, aplicación y attribute sets.
- Cubrir module, option declaration, definition, default, combinación, validación de tipos y `config` final.
- No enseñar `lib.evalModules`, `specialArgs`, `_module.args`, `lib.mkOption`, `lib.mkDefault`, `lib.mkForce` ni internals de `eval-config.nix`.
- No introducir Flakes; mencionar únicamente que lookup paths no son el mecanismo de inputs de Flakes.
- Conservar exactamente `system.stateVersion = "24.11"` como fixture del laboratorio y advertir que no se copie sobre un host existente.
- No ejecutar SSH, `nixos-rebuild`, construcción ni activación de sistemas.
- Mantener intactos `START-HERE.md`, `RESOURCES.md`, la numeración y el siguiente tema del curso.
- Reutilizar `../assets/teach.css`; fijar Prism en 1.30.0 y declarar `language-nix`, `language-bash`, `language-typescript` o `language-plaintext` en cada bloque.
- No crear un learning record: publicar contenido no demuestra aprendizaje.
- Preservar cambios ajenos si aparecen; verificar rama y worktree antes de cada commit.
- Docker ya estaba activo antes de esta verificación. Si el servicio Nix necesita iniciarse, dejarlo activo al terminar y no ejecutar `docker compose down`.
- Conservar los commits convencionales de Tasks 1–3 y agrupar esta única ola de correcciones finales en un commit convencional; no hacer push, merge ni limpieza de ramas.

---

## File Map

- `lab/lesson-0004/configuration.nix`: caso canónico; no cambia.
- `lab/lesson-0004/evaluate.nix`: adapter canónico mostrado completo en la lección; no cambia.
- `lab/lesson-0004/configuration-default-ssh.nix`: nuevo módulo autocontenido que omite `services.openssh.enable` para observar `false`.
- `lab/lesson-0004/configuration-invalid-port.nix`: nuevo módulo autocontenido con `"22"` para provocar validación de tipos.
- `lab/smoke-test.sh`: prueba reproducible de tipo del import, default, resultado canónico y fallo previsto.
- `lessons/0004-leer-y-evaluar-configuration-nix.html`: recorrido pedagógico completo e interactivo.
- `reference/0005-configuration-nix-cheatsheet.html`: pipeline compacto, descomposición del import y glosario.

### Task 1: Añadir casos reproducibles al laboratorio

**Files:**
- Create: `lab/lesson-0004/configuration-default-ssh.nix`
- Create: `lab/lesson-0004/configuration-invalid-port.nix`
- Modify: `lab/smoke-test.sh:19-33`
- Verify: `lab/lesson-0004/configuration.nix`
- Verify: `lab/lesson-0004/evaluate.nix`

**Interfaces:**
- Consumes: `<nixpkgs/nixos>` resuelto por el `NIX_PATH` del contenedor y módulos NixOS recibidos mediante `configuration`.
- Produces: import type `"lambda"`, default SSH `false`, salida canónica existente y un fallo cuyo stderr contiene por separado `networking.firewall.allowedTCPPorts`, `"22"` y `16 bit unsigned integer`.

- [ ] **Step 1: Confirmar rama, worktree y estado del laboratorio**

Run:

```bash
git branch --show-current
git status --short
docker compose -f lab/docker-compose.yml ps --status running --services
```

Expected: la rama coincide con la rama aprobada para ejecutar el plan; revisar cualquier salida de `git status` antes de editar. Si `nix` no aparece como servicio activo, ejecutar:

```bash
docker compose -f lab/docker-compose.yml up -d
```

Dejar el servicio activo después de la verificación, incluso si fue necesario
iniciarlo en este paso.

- [ ] **Step 2: Añadir primero las comprobaciones que dependen de los fixtures aún inexistentes**

En `lab/smoke-test.sh`, después de `printf '%s\n' "$actual_lesson_0004_output"` y antes del siguiente `echo`, insertar exactamente:

```sh

echo

echo "== Inspect the NixOS evaluator from lesson 0004 =="
expected_lesson_0004_import_type='"lambda"'
actual_lesson_0004_import_type="$(nix-instantiate --eval --strict --expr 'builtins.typeOf (import <nixpkgs/nixos>)')"

if [ "$actual_lesson_0004_import_type" != "$expected_lesson_0004_import_type" ]; then
  echo "Lesson 0004 import did not evaluate to a function." >&2
  printf 'Expected: %s\n' "$expected_lesson_0004_import_type" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0004_import_type" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0004_import_type"

echo

echo "== Observe the OpenSSH default from lesson 0004 =="
expected_lesson_0004_ssh_default='false'
actual_lesson_0004_ssh_default="$(nix-instantiate --eval --strict --expr '
  let
    evaluatedSystem = import <nixpkgs/nixos> {
      configuration = /workspace/lab/lesson-0004/configuration-default-ssh.nix;
    };
  in
  evaluatedSystem.config.services.openssh.enable
')"

if [ "$actual_lesson_0004_ssh_default" != "$expected_lesson_0004_ssh_default" ]; then
  echo "Lesson 0004 OpenSSH default does not match the expected value." >&2
  printf 'Expected: %s\n' "$expected_lesson_0004_ssh_default" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0004_ssh_default" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0004_ssh_default"

echo

echo "== Reject the invalid port from lesson 0004 =="
invalid_lesson_0004_port_output=''

if invalid_lesson_0004_port_output="$(nix-instantiate --eval --strict --expr '
  let
    evaluatedSystem = import <nixpkgs/nixos> {
      configuration = /workspace/lab/lesson-0004/configuration-invalid-port.nix;
    };
  in
  evaluatedSystem.config.networking.firewall.allowedTCPPorts
' 2>&1)"; then
  echo "Lesson 0004 invalid port unexpectedly evaluated successfully." >&2
  exit 1
fi

assert_invalid_port_error_contains() {
  invalid_port_expected_text="$1"
  invalid_port_evidence_name="$2"

  case "$invalid_lesson_0004_port_output" in
    *"$invalid_port_expected_text"*)
      ;;
    *)
      printf 'Lesson 0004 invalid-port error did not include the expected %s: %s\n' \
        "$invalid_port_evidence_name" "$invalid_port_expected_text" >&2
      printf '%s\n' "$invalid_lesson_0004_port_output" >&2
      exit 1
      ;;
  esac
}

assert_invalid_port_error_contains 'networking.firewall.allowedTCPPorts' 'option'
assert_invalid_port_error_contains '"22"' 'value'
assert_invalid_port_error_contains '16 bit unsigned integer' 'type'

echo "Invalid port rejected with option, value and expected type evidence."
```

Actualizar el mensaje final a:

```sh
echo "Smoke test OK: Nix evaluó las lecciones 0002, 0003 y 0004, verificó defaults y tipos, y entró al shell.nix."
```

- [ ] **Step 3: Ejecutar el smoke test y observar el fallo rojo**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh /workspace/lab/smoke-test.sh
```

Expected: las evaluaciones existentes y el tipo `"lambda"` pasan; después falla porque `configuration-default-ssh.nix` todavía no existe.

- [ ] **Step 4: Crear la variante que deja actuar al default de OpenSSH**

Crear `lab/lesson-0004/configuration-default-ssh.nix` con exactamente:

```nix
{ ... }:

{
  networking.hostName = "homeserver-default-ssh";
  time.timeZone = "America/Bogota";
  networking.firewall.allowedTCPPorts = [ 22 ];

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}
```

- [ ] **Step 5: Crear la variante deliberadamente inválida**

Crear `lab/lesson-0004/configuration-invalid-port.nix` con exactamente:

```nix
{ ... }:

{
  networking.hostName = "homeserver-invalid-port";
  time.timeZone = "America/Bogota";
  services.openssh.enable = true;
  networking.firewall.allowedTCPPorts = [ "22" ];

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}
```

- [ ] **Step 6: Verificar los dos experimentos de forma aislada**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix nix-instantiate --eval --strict --expr 'let evaluatedSystem = import <nixpkgs/nixos> { configuration = /workspace/lab/lesson-0004/configuration-default-ssh.nix; }; in evaluatedSystem.config.services.openssh.enable'
```

Expected: `false`.

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix nix-instantiate --eval --strict --expr 'let evaluatedSystem = import <nixpkgs/nixos> { configuration = /workspace/lab/lesson-0004/configuration-invalid-port.nix; }; in evaluatedSystem.config.networking.firewall.allowedTCPPorts'
```

Expected: exit code distinto de cero; el error contiene `networking.firewall.allowedTCPPorts`, el valor `"22"` y el tipo `16 bit unsigned integer`.

- [ ] **Step 7: Ejecutar el smoke test verde**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh /workspace/lab/smoke-test.sh
```

Expected: exit 0 y última línea exacta:

```text
Smoke test OK: Nix evaluó las lecciones 0002, 0003 y 0004, verificó defaults y tipos, y entró al shell.nix.
```

- [ ] **Step 8: Revisar y comprometer el laboratorio**

Run:

```bash
git diff --check -- lab/smoke-test.sh
git diff --no-index --check /dev/null lab/lesson-0004/configuration-default-ssh.nix
git diff --no-index --check /dev/null lab/lesson-0004/configuration-invalid-port.nix
git diff -- lab/smoke-test.sh
sed -n '1,160p' lab/lesson-0004/configuration-default-ssh.nix
sed -n '1,160p' lab/lesson-0004/configuration-invalid-port.nix
git status --short
```

Expected: el primer check sale con 0; cada check `--no-index` sale con 1 y
no imprime errores, lo cual indica un archivo nuevo sin problemas de
whitespace. La inspección contiene solo los dos fixtures y las comprobaciones
descritas.

Commit:

```bash
git add lab/smoke-test.sh lab/lesson-0004/configuration-default-ssh.nix lab/lesson-0004/configuration-invalid-port.nix
git diff --cached --check
git diff --cached
git commit -m "test(course): add lesson 0004 module cases"
```

### Task 2: Reescribir la lección como recorrido progresivo

**Files:**
- Modify: `lessons/0004-leer-y-evaluar-configuration-nix.html:12-126`
- Reference: `lab/lesson-0004/configuration.nix`
- Reference: `lab/lesson-0004/evaluate.nix`
- Reference: `lab/lesson-0004/configuration-default-ssh.nix`
- Reference: `lab/lesson-0004/configuration-invalid-port.nix`

**Interfaces:**
- Consumes: los cuatro comportamientos verificados por Task 1 y los conocimientos previos de `import`, funciones y attribute sets.
- Produces: una página autocontenida con doce etapas, seis respuestas y una salida canónica en disclosures nativos, y comandos autocontenidos que apuntan a fixtures reproducibles.

- [ ] **Step 1: Ejecutar una comprobación de aceptación que falle con la lección actual**

Run:

```bash
for required_pattern in 'id="lookup-path"' 'id="module-system"' 'nix-instantiate --find-file nixpkgs' 'builtins.typeOf (import &lt;nixpkgs/nixos&gt;)' 'configuration-default-ssh.nix' 'configuration-invalid-port.nix' 'evaluar ≠ construir ≠ activar'; do
  rg -Fq "$required_pattern" lessons/0004-leer-y-evaluar-configuration-nix.html || exit 1
done
```

Expected: exit 1 porque la página actual no contiene el nuevo recorrido.

- [ ] **Step 2: Reemplazar el contenido de `main` con las doce etapas aprobadas**

Conservar sin cambios el `head`, las dos hojas de estilo y los scripts Prism. Dentro de `main`, usar este orden y estos IDs exactos:

```text
mission
recall-import
read-module
lookup-path
apply-import
module-system
javascript-analogy
read-configuration
read-evaluate
canonical-exercise
default-exercise
invalid-exercise
final-recall
safety-next-step
sources-navigation
```

El contenido obligatorio de cada bloque es:

- `mission`: mostrar el pipeline `configuration.nix -> módulos NixOS -> combinación y validación -> config final -> valores observables`; enumerar los conocimientos previos y marcar los internals fuera de alcance.
- `recall-import`: dos preguntas antes de sus respuestas. Explicar que `import ./archivo.nix` evalúa el archivo y devuelve su valor; si el valor es una función, el attribute set siguiente es una aplicación separada. Usar disclosures nativos con `<summary>Mostrar respuesta</summary>` y contenido con `id="a0"` e `id="a1"`.
- `read-module`: mostrar la firma completa y separar visualmente función, argumentos, attribute set devuelto y definitions. Explicar `config`, `pkgs`, `lib` y `...` sin afirmar que todos tienen que usarse.
- `lookup-path`: explicar angle bracket syntax, `builtins.nixPath`/`NIX_PATH`, el subdirectorio `nixos`, `default.nix`, la dependencia del entorno y el límite con Flakes.
- `apply-import`: mostrar la expresión compacta y su expansión con `let evaluateNixOS = import <nixpkgs/nixos>;`. Pedir predecir `builtins.typeOf` antes de revelar `"lambda"` mediante un disclosure nativo cuyo contenido tenga `id="a2"`.
- `module-system`: definir module, option declaration, definition, default opcional, combinación, validación de tipos y `config`; aclarar que una declaration puede incluir un default y que intentar usar una option sin default ni definition puede fallar. Las reglas de combinación pertenecen al tipo de cada option y no equivalen a `//`.
- `javascript-analogy`: usar la analogía exacta incluida en Step 5 y explicar su límite.
- `read-configuration`: mostrar completo el `configuration.nix` canónico; clasificar sus assignments como definitions y conservar la advertencia de `system.stateVersion`.
- `read-evaluate`: mostrar completo y sin cambios `evaluate.nix`; explicar el binding, la aplicación, `evaluatedSystem.config`, los lados derechos y la proyección/renombre de los lados izquierdos.
- `canonical-exercise`: pedir predicción de los cuatro valores, ejecutar `evaluate.nix` y ocultar la salida canónica en `<details><summary>Comparar después de ejecutar</summary>...`.
- `default-exercise`: pedir predecir el valor al omitir `services.openssh.enable`, ejecutar la variante separada y revelar `false` mediante un disclosure nativo cuyo contenido tenga `id="a3"`.
- `invalid-exercise`: pedir predecir si `[ "22" ]` es sintaxis Nix válida y si es una definition NixOS válida; ejecutar la variante y leer option, valor y tipo mediante un disclosure nativo cuyo contenido tenga `id="a4"`.
- `final-recall`: preguntar el recorrido completo y revelar una respuesta explicada mediante un disclosure nativo cuyo contenido tenga `id="a5"`.
- `safety-next-step`: mostrar `evaluar ≠ construir ≠ activar`, excluir SSH/`nixos-rebuild` y conservar `imports` como siguiente lección.
- `sources-navigation`: enlazar lookup paths, `import`, basic module, module deep dive, NixOS modules, NixOS Search, referencia 0005 y lección 0003.

Las seis respuestas usarán exactamente `<summary>Mostrar respuesta</summary>`.
No quedarán `onclick`, `style.display` ni contenido con `class="answer"`, porque
el CSS compartido oculta esa clase incluso dentro de un `<details>` abierto.

- [ ] **Step 3: Usar los snippets exactos de resolución y aplicación**

En `lookup-path`, incluir:

```html
<pre><code class="language-bash">nix-instantiate --find-file nixpkgs</code></pre>
```

Explicar que la salida concreta incluye una ruta del entorno y no debe copiarse como constante.

En `apply-import`, incluir:

```html
<pre><code class="language-nix">let
  evaluateNixOS = import &lt;nixpkgs/nixos&gt;;
in
evaluateNixOS {
  configuration = ./configuration.nix;
}</code></pre>
```

y:

```html
<pre><code class="language-bash">nix-instantiate --eval --expr \
  'builtins.typeOf (import &lt;nixpkgs/nixos&gt;)'</code></pre>
```

- [ ] **Step 4: Incluir el modelo mental central**

Usar este bloque sin añadir internals:

```html
<pre><code class="language-plaintext">módulos
  ├─ declaran options: nombre y tipo; pueden incluir default y descripción
  └─ aportan definitions: valores para esas options
             ↓
       combinación y validación
             ↓
          config final</code></pre>
```

Añadir inmediatamente después: una option declaration puede incluir un
default, pero no está obligada a tenerlo; si una option no tiene default ni
ninguna definition, intentar usar su valor puede fallar.

Añadir un ejemplo que identifique explícitamente:

```text
Option:     services.openssh.enable
Definition: services.openssh.enable = true;
Final:      evaluatedSystem.config.services.openssh.enable
```

- [ ] **Step 5: Añadir la analogía TypeScript y su límite explícito**

Usar este bloque `language-typescript`:

```html
<pre><code class="language-typescript">type ServerConfig = {
  sshEnabled: boolean;
  allowedTCPPorts: number[];
};

type ServerDefinitions = {
  sshEnabled?: unknown;
  allowedTCPPorts?: unknown;
};

const defaults: ServerConfig = {
  sshEnabled: false,
  allowedTCPPorts: [],
};

function evaluateConfig(definitions: ServerDefinitions): ServerConfig {
  const merged = { ...defaults, ...definitions };
  const sshEnabled = merged.sshEnabled;
  const ports = merged.allowedTCPPorts;

  if (typeof sshEnabled !== "boolean") {
    throw new TypeError("sshEnabled debe ser boolean");
  }

  if (
    !Array.isArray(ports) ||
    !ports.every((port: unknown) =&gt;
      typeof port === "number" &amp;&amp;
      Number.isInteger(port) &amp;&amp;
      port &gt;= 0 &amp;&amp;
      port &lt;= 65535
    )
  ) {
    throw new TypeError("cada port debe ser un entero entre 0 y 65535");
  }

  return { sshEnabled, allowedTCPPorts: ports };
}

const config = evaluateConfig({
  sshEnabled: true,
  allowedTCPPorts: [22],
});</code></pre>
```

Debajo, explicar que `unknown` obliga a validar antes de usar, y que las
anotaciones de TypeScript por sí solas no validan datos en runtime. Esto solo
aproxima la idea `defaults + definitions -> resultado`: NixOS no hace un simple
object spread, y la función no modela las prioridades de NixOS ni las reglas de
combinación propias de cada option.

- [ ] **Step 6: Añadir comandos reproducibles para los tres ejercicios**

El ejercicio canónico conserva:

```html
<pre><code class="language-bash">cd /workspace/lab/lesson-0004
nix-instantiate --eval --strict evaluate.nix</code></pre>
```

El default usa:

```html
<pre><code class="language-bash">cd /workspace/lab/lesson-0004
nix-instantiate --eval --strict --expr '
  let
    evaluatedSystem = import &lt;nixpkgs/nixos&gt; {
      configuration = ./configuration-default-ssh.nix;
    };
  in
  evaluatedSystem.config.services.openssh.enable
'</code></pre>
```

El error de tipo usa otro bloque copiable completo:

```html
<pre><code class="language-bash">cd /workspace/lab/lesson-0004
nix-instantiate --eval --strict --expr '
  let
    evaluatedSystem = import &lt;nixpkgs/nixos&gt; {
      configuration = ./configuration-invalid-port.nix;
    };
  in
  evaluatedSystem.config.networking.firewall.allowedTCPPorts
'</code></pre>
```

No mostrar un stack trace completo y dependiente de versión. Indicar que se busquen estas tres evidencias: `networking.firewall.allowedTCPPorts`, `"22"` y `16 bit unsigned integer`.

- [ ] **Step 7: Ejecutar las comprobaciones de estructura y cobertura**

Run:

```bash
for required_pattern in 'id="lookup-path"' 'id="module-system"' 'nix-instantiate --find-file nixpkgs' 'builtins.typeOf (import &lt;nixpkgs/nixos&gt;)' 'configuration-default-ssh.nix' 'configuration-invalid-port.nix' 'evaluar ≠ construir ≠ activar'; do
  rg -Fq "$required_pattern" lessons/0004-leer-y-evaluar-configuration-nix.html || exit 1
done

for answer_id in a0 a1 a2 a3 a4 a5; do
  test "$(rg -c "id=\"$answer_id\"" lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
done

test "$(rg -c '<summary>Mostrar respuesta</summary>' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 6
test "$(rg -c '<summary>Comparar después de ejecutar</summary>' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -Fc 'cd /workspace/lab/lesson-0004' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 3

if rg -q 'onclick=|style\.display|class="answer"' lessons/0004-leer-y-evaluar-configuration-nix.html; then
  exit 1
fi

rg -Fq 'class="language-typescript"' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'function evaluateConfig' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'por sí solas no validan' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'puede incluir un default' lessons/0004-leer-y-evaluar-configuration-nix.html

if rg --pcre2 -U '<pre><code(?! class="language-(nix|bash|typescript|plaintext)")' lessons/0004-leer-y-evaluar-configuration-nix.html; then
  exit 1
fi

test "$(rg -c 'prismjs@1\.30\.0' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 3
git diff --check -- lessons/0004-leer-y-evaluar-configuration-nix.html
```

Expected: exit 0, seis respuestas y una salida canónica en disclosures nativos,
tres comandos copiables, ninguna interacción inline, todos los bloques
clasificados —incluido TypeScript—, tres recursos Prism y whitespace limpio.

- [ ] **Step 8: Revisar y comprometer la lección**

Run:

```bash
git diff -- lessons/0004-leer-y-evaluar-configuration-nix.html
git status --short
```

Revisar que el HTML explica cada término antes de usarlo, conserva los archivos completos y no contiene comandos de activación.

Commit:

```bash
git add lessons/0004-leer-y-evaluar-configuration-nix.html
git commit -m "docs(course): deepen lesson 0004 module model"
```

### Task 3: Ampliar la referencia sin duplicar la lección

**Files:**
- Modify: `reference/0005-configuration-nix-cheatsheet.html:16-84`
- Reference: `lessons/0004-leer-y-evaluar-configuration-nix.html`

**Interfaces:**
- Consumes: terminología y pipeline fijados por la lección.
- Produces: una cheatsheet escaneable con descomposición del import, glosario y comandos; no contiene quizzes ni el recorrido narrativo.

- [ ] **Step 1: Ejecutar una comprobación que falle con la referencia actual**

Run:

```bash
for required_pattern in 'id="import-nixos"' 'id="glosario"' 'configuration = ./configuration.nix' '&lt;nixpkgs/nixos&gt;' 'Definition'; do
  rg -Fq "$required_pattern" reference/0005-configuration-nix-cheatsheet.html || exit 1
done
```

Expected: exit 1.

- [ ] **Step 2: Añadir la descomposición compacta del import**

Después de `id="forma"`, insertar `section.card#import-nixos` con este snippet:

```html
<pre><code class="language-nix">let
  evaluateNixOS = import &lt;nixpkgs/nixos&gt;;
in
evaluateNixOS {
  configuration = ./configuration.nix;
}</code></pre>
```

Debajo usar una lista de cuatro líneas:

```text
<nixpkgs>     -> lookup path resuelto por el entorno
/nixos        -> subdirectorio de Nixpkgs
import        -> evalúa nixos/default.nix y devuelve su valor
{ configuration = ...; } -> aplica la función importada
```

Añadir la advertencia compacta: lookup paths dependen del entorno y no son inputs de Flakes.

- [ ] **Step 3: Añadir el glosario y completar el pipeline**

Insertar `section.card#glosario` con exactamente estas distinciones conceptuales:

```text
Module: función o attribute set que declara options y/o aporta definitions.
Option declaration: contrato con nombre y tipo que puede incluir un default y reglas de combinación.
Definition: valor aportado por un módulo para una option.
Default: valor opcional usado cuando no existe otra definition.
config: valores finales después de combinar y validar todos los módulos.
```

Aclarar también que intentar usar una option sin default ni ninguna definition
puede fallar.

Actualizar `section#flujo` para mostrar:

```html
<pre><code class="language-plaintext">configuration.nix + módulos base de NixOS
                  ↓
       declarations + definitions
                  ↓
          combinación + tipos
                  ↓
             config final</code></pre>
```

Mantener las secciones actuales de argumentos, búsqueda de options, `system.stateVersion`, evaluación y errores.

- [ ] **Step 4: Actualizar fuentes primarias**

La lista debe incluir enlaces directos a:

```text
https://nix.dev/tutorials/nix-language.html#lookup-paths
https://nix.dev/manual/nix/latest/language/builtins.html#builtins-import
https://nix.dev/tutorials/module-system/a-basic-module/
https://nix.dev/tutorials/module-system/deep-dive.html
https://nixos.org/manual/nixos/stable/#sec-writing-modules
https://search.nixos.org/options
```

Conservar la navegación local a la referencia 0004 y a la lección 0004.

- [ ] **Step 5: Verificar que la referencia sigue siendo compacta**

Run:

```bash
for required_pattern in 'id="import-nixos"' 'id="glosario"' 'configuration = ./configuration.nix' '&lt;nixpkgs/nixos&gt;' 'Definition' 'puede incluir un default' 'sin default ni ninguna definition'; do
  rg -Fq "$required_pattern" reference/0005-configuration-nix-cheatsheet.html || exit 1
done

if rg -n 'Mostrar respuesta|onclick=|id="a[0-9]' reference/0005-configuration-nix-cheatsheet.html; then
  exit 1
fi

if rg --pcre2 -U '<pre><code(?! class="language-(nix|bash|typescript|plaintext)")' reference/0005-configuration-nix-cheatsheet.html; then
  exit 1
fi

test "$(rg -c 'prismjs@1\.30\.0' reference/0005-configuration-nix-cheatsheet.html)" -eq 3
git diff --check -- reference/0005-configuration-nix-cheatsheet.html
```

Expected: exit 0; no hay interacción de lección, todos los bloques están clasificados y Prism permanece fijado.

- [ ] **Step 6: Revisar y comprometer la referencia**

Run:

```bash
git diff -- reference/0005-configuration-nix-cheatsheet.html
git status --short
```

Commit:

```bash
git add reference/0005-configuration-nix-cheatsheet.html
git commit -m "docs(course): expand lesson 0004 reference"
```

### Task 4: Verificación integral y revisión pedagógica

**Files:**
- Verify: `lab/lesson-0004/*.nix`
- Verify: `lab/smoke-test.sh`
- Verify: `lessons/0004-leer-y-evaluar-configuration-nix.html`
- Verify: `reference/0005-configuration-nix-cheatsheet.html`
- Verify unchanged: `START-HERE.md`
- Verify unchanged: `RESOURCES.md`

**Interfaces:**
- Consumes: los entregables comprometidos por Tasks 1–3.
- Produces: evidencia fresca de ejecución, estructura HTML, límites de seguridad y worktree final.

- [ ] **Step 1: Ejecutar las observaciones básicas del import**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix nix-instantiate --find-file nixpkgs
docker compose -f lab/docker-compose.yml exec -T nix nix-instantiate --eval --expr 'builtins.typeOf (import <nixpkgs/nixos>)'
```

Expected: el primer comando imprime una ruta existente de Nixpkgs; el segundo imprime `"lambda"`.

- [ ] **Step 2: Ejecutar el smoke test completo**

Run:

```bash
docker compose -f lab/docker-compose.yml exec -T nix sh /workspace/lab/smoke-test.sh
```

Expected: exit 0; se imprimen la salida canónica, `"lambda"`, `false` y la
confirmación de que el stderr del puerto inválido contiene option, valor y tipo.

- [ ] **Step 3: Comprobar estructura, enlaces y seguridad del HTML**

Run:

```bash
test -f reference/0005-configuration-nix-cheatsheet.html
test -f lessons/0003-componer-y-consultar-configuraciones-nix.html
test -f reference/0004-funciones-argumentos-imports-cheatsheet.html

rg -Fq 'href="../reference/0005-configuration-nix-cheatsheet.html"' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'href="0003-componer-y-consultar-configuraciones-nix.html"' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'href="../lessons/0004-leer-y-evaluar-configuration-nix.html"' reference/0005-configuration-nix-cheatsheet.html
rg -Fq 'href="./0004-funciones-argumentos-imports-cheatsheet.html"' reference/0005-configuration-nix-cheatsheet.html

for answer_id in a0 a1 a2 a3 a4 a5; do
  test "$(rg -c "id=\"$answer_id\"" lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
done

test "$(rg -c '<summary>Mostrar respuesta</summary>' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 6
test "$(rg -c '<summary>Comparar después de ejecutar</summary>' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 1
test "$(rg -Fc 'cd /workspace/lab/lesson-0004' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 3

if rg -q 'onclick=|style\.display|class="answer"' lessons/0004-leer-y-evaluar-configuration-nix.html; then
  exit 1
fi

rg -Fq 'class="language-typescript"' lessons/0004-leer-y-evaluar-configuration-nix.html
if rg --pcre2 -U '<pre><code(?! class="language-(nix|bash|typescript|plaintext)")' lessons/0004-leer-y-evaluar-configuration-nix.html reference/0005-configuration-nix-cheatsheet.html; then
  exit 1
fi

test "$(rg -c 'prismjs@1\.30\.0' lessons/0004-leer-y-evaluar-configuration-nix.html)" -eq 3
test "$(rg -c 'prismjs@1\.30\.0' reference/0005-configuration-nix-cheatsheet.html)" -eq 3

if rg --pcre2 -U '<pre><code class="language-bash">[^<]*(ssh |nixos-rebuild|nix build)' lessons/0004-leer-y-evaluar-configuration-nix.html; then
  exit 1
fi
```

Expected: exit 0; los cuatro enlaces locales resuelven, las respuestas y la
salida usan disclosures nativos, los experimentos son copiables, Prism sigue
fijado y ningún bloque operacional activa o construye un sistema.

- [ ] **Step 4: Confirmar cobertura del modelo mental**

Run:

```bash
for term in 'module' 'option' 'definition' 'default' 'config final' 'validación de tipos' 'NIX_PATH' 'default.nix' 'evaluar ≠ construir ≠ activar'; do
  rg -Fqi "$term" lessons/0004-leer-y-evaluar-configuration-nix.html || exit 1
done

rg -Fq 'object spread' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -q 'no es.*object spread|no equivale.*object spread' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'puede incluir un default' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'sin default ni ninguna definition' reference/0005-configuration-nix-cheatsheet.html
rg -Fq 'por sí solas no validan' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'prioridades de NixOS' lessons/0004-leer-y-evaluar-configuration-nix.html
rg -Fq 'reglas de combinación propias de cada option' lessons/0004-leer-y-evaluar-configuration-nix.html
```

Expected: exit 0; aparecen todos los conceptos y el límite de la analogía es explícito.

- [ ] **Step 5: Verificar que no hubo deriva de alcance**

Run:

```bash
git diff 77c5b24 -- START-HERE.md RESOURCES.md lab/lesson-0004/configuration.nix lab/lesson-0004/evaluate.nix
git diff --check
git diff --check 77c5b24..HEAD
git status --short
git log --oneline --decorate -6
```

Expected: el primer comando no imprime cambios; ambos `git diff --check` no
informan errores; el worktree está limpio y el historial contiene los tres
commits de Tasks 1–3 y el único commit de correcciones finales.

- [ ] **Step 6: Conservar activo el laboratorio**

Docker estaba activo antes de esta verificación. No ejecutar
`docker compose down`; dejar el servicio Nix activo al terminar.
