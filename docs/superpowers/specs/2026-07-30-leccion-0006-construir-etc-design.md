# Diseño: lección 0006 sobre construir `/etc` sin activar NixOS

**Fecha:** 2026-07-30

## Contexto

Cristian completó la lección 0005 y demostró que comprende cómo varios módulos
NixOS participan en una evaluación conjunta mediante `imports`. Puede explicar
que el module system combina y valida definitions para producir un `config`
final, y que un archivo no participa solo por existir.

La siguiente zona de desarrollo es distinguir con claridad tres acciones que
hasta ahora solo se han nombrado:

```text
evaluar != construir != activar
```

Antes de elegir el alcance, Cristian comparó dos caminos:

1. construir únicamente el árbol estático de `/etc` mediante
   `config.system.build.etc`;
2. construir y arrancar una VM NixOS mediante QEMU.

La conversación aclaró que el contenedor actual contiene Nix, pero no ejecuta
NixOS como sistema operativo. También comparó el costo y la carga conceptual de
ambos caminos. La primera opción introduce una sola habilidad nueva; la VM añade
simultáneamente QEMU, KVM, kernel, initrd, disco virtual, `systemd` y networking.

Cristian eligió la primera opción después de comprender ambas y siguiendo la
recomendación de mantener la progresión incremental. La VM queda como el
siguiente paso previsto después de esta lección.

## Objetivo didáctico

Al completar la lección, Cristian podrá explicar y ejecutar este flujo:

```text
config evaluado
  -> derivation
  -> nix-build
  -> artifact inmutable en /nix/store
  -> symlink result-etc
```

La victoria tangible será construir el árbol estático de `/etc`, inspeccionar
dos resultados concretos y explicar por qué esa construcción no modifica ni
activa ningún sistema.

## Modelo mental

La lección introducirá cada término antes de usarlo:

- una **derivation** es la receta técnica que describe cómo producir un output;
- un **build** realiza esa receta;
- un **artifact** es el resultado construido;
- el **Nix store** guarda outputs inmutables;
- un **symlink** como `result-etc` señala el output real sin copiarlo.

La analogía inicial será:

```text
configuration.nix = plano de una casa
derivation        = orden de construcción
nix-build         = los constructores trabajando
artifact          = la parte terminada
result-etc        = un letrero que señala dónde quedó
```

La lección aclarará que la analogía no representa el cálculo de dependencias,
los paths del Nix store ni la inmutabilidad de los outputs.

## Estilo pedagógico

Cristian pidió que las lecciones sean más amenas, claras y explicativas. Las
lecciones anteriores le parecieron demasiado comprimidas, como si intentaran
ahorrar palabras. A partir de esta lección se aplicarán estas reglas:

- explicar desde los fundamentos con paciencia, sin usar un tono infantil;
- conservar los términos técnicos reales, pero definirlos antes de usarlos;
- usar una idea principal por sección;
- explicar qué hace cada línea y cada argumento de los comandos;
- presentar primero una predicción y después el resultado;
- explicar por qué se obtuvo el resultado, no limitarse a mostrarlo;
- repetir el modelo mental cuando ayude a conectar dos pasos;
- señalar siempre los límites de las analogías;
- priorizar claridad y comprensión sobre brevedad.

Cada ejercicio seguirá este ciclo:

```text
qué vamos a hacer
  -> qué creemos que ocurrirá
  -> comando
  -> resultado esperado
  -> explicación del resultado
```

## Componentes del laboratorio

### `build-etc.nix`

`lab/lesson-0006/build-etc.nix` reutilizará la configuración modular de la
lección 0005 para evitar duplicarla:

```nix
let
  evaluatedSystem = import <nixpkgs/nixos> {
    configuration = ../lesson-0005/configuration.nix;
  };
in
evaluatedSystem.config.system.build.etc
```

El archivo hará visible la transición entre el `evaluatedSystem.config` ya
conocido y una derivation construible.

### `inspect-built-etc.nix`

`lab/lesson-0006/inspect-built-etc.nix` observará el output después del build:

```nix
let
  builtEtc = import ./build-etc.nix;
in
{
  hostName = builtins.readFile "${builtEtc}/etc/hostname";
  sshdConfigExists = builtins.pathExists "${builtEtc}/etc/ssh/sshd_config";
}
```

Este inspector evita depender de utilidades Unix que no forman parte del PATH
de la imagen mínima. También refuerza que una expresión Nix puede observar un
artifact que ya fue realizado.

## Flujo del ejercicio

La lección comenzará recuperando el modelo de 0005 y mostrará la derivation sin
construirla todavía. Después seguirá estos pasos.

### 1. Previsualizar el trabajo

```bash
nix-build build-etc.nix \
  --dry-run \
  --no-out-link
```

Se explicará que `--dry-run` enumera trabajo y descargas sin realizar los
outputs, mientras que `--no-out-link` evita crear un symlink.

### 2. Construir el artifact

```bash
nix-build build-etc.nix \
  -o result-etc
```

Se explicará que `-o result-etc` crea un symlink hacia un path inmutable del Nix
store. No copia el árbol sobre `/etc`.

### 3. Inspeccionar el resultado

```bash
nix-instantiate \
  --eval \
  --strict \
  inspect-built-etc.nix
```

El resultado canónico será:

```nix
{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }
```

La explicación indicará que `\n` representa el salto de línea final del archivo
`hostname`; no forma parte del nombre del servidor.

## Feedback loop

Antes de ejecutar, Cristian predecirá:

1. si `--dry-run` construirá o descargará los outputs;
2. dónde quedará el artifact real;
3. si `result-etc` será una copia o un symlink;
4. qué contendrá el archivo `hostname`;
5. si existirá `ssh/sshd_config`;
6. si el `/etc` del contenedor o del servidor cambiará.

La recuperación final le pedirá explicar con sus propias palabras:

- la diferencia entre evaluar y construir;
- qué representa la derivation;
- por qué el artifact está en `/nix/store`;
- qué función cumple `result-etc`;
- por qué construir no equivale a activar.

No se registrará dominio de derivations o builds hasta que las predicciones y la
explicación final demuestren comprensión.

## Errores y mensajes útiles

La lección explicará estos casos sin eliminar archivos automáticamente:

- **Fallo de red:** Nix no puede obtener paths desde el binary cache.
- **Espacio insuficiente:** el volumen persistente de `/nix` no puede guardar
  todos los outputs.
- **Conflicto con `result-etc`:** existe un directorio normal donde Nix necesita
  crear el symlink; primero debe inspeccionarse.
- **Error de configuración:** una option o derivation no puede evaluarse o
  construirse.
- **Inspector antes del build:** el output todavía no existe en el Nix store.

La estimación observada en el contenedor actual fue de 211 derivations y 282
paths, con aproximadamente 290.5 MiB de descarga y 967.4 MiB descomprimidos.
Estas cifras son una fotografía del Nixpkgs y del contenido actual del store, no
una promesa fija. El volumen Docker permitirá reutilizar los outputs en
ejecuciones posteriores.

## Material del curso

- Crear `lessons/0006-construir-etc-sin-activar.html`.
- Crear `reference/0007-evaluar-construir-activar-cheatsheet.html`.
- Crear `lab/lesson-0006/build-etc.nix`.
- Crear `lab/lesson-0006/inspect-built-etc.nix`.
- Enlazar las lecciones 0005 y 0006 en ambas direcciones.
- Añadir la lección y la referencia a `START-HERE.md`.
- Actualizar `NOTES.md` con la decisión de progresión y la preferencia de un
  lenguaje más explicativo.
- Añadir las fuentes oficiales a `RESOURCES.md`.
- Documentar el ejercicio en `lab/README.md`.
- Ampliar `lab/smoke-test.sh` con el build y la inspección canónica.

No se creará un learning record de finalización de la lección 0006 durante la
implementación. Se creará únicamente después de recibir evidencia de que
Cristian completó correctamente los ejercicios.

## Validación

La implementación se verificará mediante:

1. `nix-build --dry-run --no-out-link` para comprobar la planificación;
2. un build real de `build-etc.nix` con `--no-out-link`;
3. evaluación estricta de `inspect-built-etc.nix`;
4. comparación exacta con el resultado canónico;
5. ejecución completa de `lab/smoke-test.sh` dentro del contenedor;
6. comprobación de que las páginas enlazan archivos locales existentes;
7. estructura HTML, disclosures accesibles y clases Prism explícitas;
8. `git diff --check`;
9. revisión de que ningún comando active NixOS, use SSH o modifique el servidor.

El smoke test usará `--no-out-link` para no crear symlinks en el workspace. La
primera ejecución será más pesada; las siguientes reutilizarán el Nix store.

## Fuera de alcance

- construir `system.build.toplevel` completo;
- declarar el filesystem raíz o configurar un bootloader;
- construir o arrancar una VM;
- QEMU, KVM, kernel, initrd o discos virtuales;
- ejecutar `systemd` o comprobar servicios en runtime;
- configuración de red de una VM;
- Flakes;
- `nixos-rebuild test`, `boot` o `switch`;
- conexiones SSH o cambios sobre el servidor real.

## Próximo paso

Después de que Cristian complete y explique esta lección, la siguiente zona de
desarrollo será construir y arrancar una VM NixOS en modo headless. Esa lección
podrá concentrarse en el salto `artifact construido -> sistema arrancado`
porque la derivation y el build ya no serán piezas desconocidas.

## Fuentes primarias

- [NixOS Manual — Building Specific Parts of NixOS](https://nixos.org/manual/nixos/stable/)
- [Nix 2.34.7 Manual — `nix-build`](https://nix.dev/manual/nix/latest/command-ref/nix-build.html)
