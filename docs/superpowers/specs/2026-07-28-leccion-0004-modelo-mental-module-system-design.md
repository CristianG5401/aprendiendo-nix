# Diseño: ampliar la lección 0004 y su modelo mental

**Fecha:** 2026-07-28

## Contexto

La lección 0004 actual presenta una `configuration.nix` y la evalúa con:

```nix
import <nixpkgs/nixos> {
  configuration = ./configuration.nix;
}
```

Sin embargo, pasa de esa expresión al resultado evaluado sin explicar qué
representa `<nixpkgs/nixos>`, qué valor produce `import`, por qué aparece un
attribute set después del import ni cómo interviene el module system. Esto deja
un salto conceptual precisamente en el centro de la lección.

La revisión construirá con calma el modelo mental práctico completo. Será una
lección extensa, pero no entrará en los detalles de implementación interna del
module system.

## Objetivo didáctico

Al completar la lección, Cristian podrá explicar con sus propias palabras este
recorrido:

```text
configuration.nix
  -> módulo aportado por el usuario
  -> evaluación junto con los módulos base de NixOS
  -> declaración, combinación y validación de options
  -> config final
  -> valores observados mediante evaluatedSystem.config
```

También podrá descomponer y explicar cada parte de:

```nix
import <nixpkgs/nixos> {
  configuration = ./configuration.nix;
}
```

## Límites conceptuales

La lección enseñará un modelo práctico de:

- módulos NixOS;
- option declarations;
- definitions;
- defaults;
- combinación de definiciones;
- validación de tipos;
- `config` como resultado final evaluado;
- diferencia entre evaluar, construir y activar.

Quedan fuera de alcance:

- la implementación de `eval-config.nix`;
- `lib.evalModules`;
- `specialArgs` y `_module.args`;
- módulos personalizados y `lib.mkOption`;
- reglas avanzadas de prioridad como `lib.mkDefault` y `lib.mkForce`;
- Flakes y la resolución de inputs;
- construcción o activación mediante `nixos-rebuild`.

## Progresión pedagógica

La lección seguirá una narración progresiva:

1. Recuperar que un archivo Nix produce un valor, que `import` evalúa otro
   archivo y que una función puede recibir un attribute set.
2. Mostrar completa la expresión `import <nixpkgs/nixos> { ... }` como el
   problema que la lección aprenderá a leer.
3. Desarmar la expresión de izquierda a derecha.
4. Construir el modelo de module, option, definition, default opcional, merge y
   validación.
5. Volver a `evaluate.nix` y explicar cada línea con el nuevo modelo.
6. Predecir y ejecutar evaluaciones controladas.
7. Observar un default y un error de tipo.
8. Explicar el recorrido completo con palabras propias.

La progresión reutilizará únicamente conocimientos ya demostrados del lenguaje
Nix: archivos como valores, `import`, funciones, aplicación y attribute sets.

## Estructura de la lección

### 1. Mapa de la lección

Presentar el objetivo, los conocimientos previos que se reutilizan y los temas
que no se cubrirán todavía.

### 2. Recuperación activa

Preguntar, antes de mostrar respuestas:

- qué produce `import ./archivo.nix`;
- qué ocurre si el valor importado es una función y se escribe
  `import ./archivo.nix { ... }`.

### 3. Leer `configuration.nix` antes de evaluarla

Explicar la firma `{ config, pkgs, lib, ... }:` y distinguir:

- los argumentos recibidos por la función;
- el attribute set devuelto;
- las definitions escritas por el usuario;
- las options que los módulos de NixOS declararon previamente.

La explicación aclarará que escribir
`services.openssh.enable = true;` no crea libremente una ruta: aporta una
definition para una option existente.

### 4. Desarmar `<nixpkgs/nixos>`

Explicar que:

- `<nixpkgs>` usa el Nix search path del entorno;
- `/nixos` selecciona un subdirectorio dentro de la ruta encontrada;
- importar un directorio evalúa su `default.nix`;
- el entorno Docker de la lección proporciona esa entrada de `NIX_PATH`;
- esta sintaxis no es el mecanismo de inputs usado por Flakes.

La ruta se observará sin modificar el entorno:

```bash
nix-instantiate --find-file nixpkgs
```

### 5. Desarmar la aplicación

Conectar la expresión compacta con funciones ya conocidas mediante esta
reescritura mental:

```nix
let
  evaluateNixOS = import <nixpkgs/nixos>;
in
evaluateNixOS {
  configuration = ./configuration.nix;
}
```

Antes de ejecutar, el estudiante predecirá el tipo del valor importado. Después
lo comprobará con:

```bash
nix-instantiate --eval --expr \
  'builtins.typeOf (import <nixpkgs/nixos>)'
```

La salida esperada será `"lambda"`.

### 6. Modelo mental del module system

Usar este flujo como referencia recurrente:

```text
módulos
  |- declaran options: nombre y tipo; pueden incluir default y descripción
  `- aportan definitions: valores para esas options
             |
             v
       combinación y validación
             |
             v
          config final
```

Una option declaration puede incluir un default, pero no está obligada a
tenerlo. Si una option no tiene default ni ninguna definition, intentar usar su
valor puede fallar.

Se explicará que no todas las options se combinan como un attribute set con
`//`: cada option tiene un tipo y reglas de combinación controladas por el
module system.

### 7. Analogía JavaScript/TypeScript

Incluir una analogía compacta en un bloque `language-typescript`, con una
función `evaluateConfig(definitions)` que aplica defaults, valida en runtime
`sshEnabled` y cada port, y devuelve un resultado normalizado. Aclarar que las
anotaciones de TypeScript por sí solas no validan datos recibidos en runtime.

La lección marcará expresamente el límite de la analogía: el module system no
es solo object spread. La función no modela las prioridades de NixOS ni las
reglas de combinación propias de cada option.

### 8. Regresar a `evaluate.nix`

Mostrar el archivo completo y explicar línea por línea:

- qué valor se enlaza a `evaluatedSystem`;
- qué papel cumple `configuration`;
- qué representa `evaluatedSystem.config`;
- por qué los lados derechos consultan options evaluadas;
- por qué los lados izquierdos proyectan y renombran cuatro valores para el
  ejercicio.

La explicación podrá mencionar que el resultado contiene más información que
`config`, sin convertir esos otros atributos en materia nueva.

### 9. Evaluación guiada

Mantener la predicción de los cuatro valores antes de ejecutar:

```bash
cd /workspace/lab/lesson-0004
nix-instantiate --eval --strict evaluate.nix
```

Después se comparará la predicción con la salida canónica.
La salida permanecerá oculta en un disclosure nativo
`<details><summary>Comparar después de ejecutar</summary>...` para no adelantar
la respuesta.

### 10. Experimentos reproducibles

Añadir dos configuraciones separadas para no modificar ni tener que restaurar
el archivo canónico:

- una variante que omita `services.openssh.enable` para observar su default;
- una variante con `networking.firewall.allowedTCPPorts = [ "22" ];` para
  producir un error de tipo deliberado.

Los dos bloques Bash comenzarán con
`cd /workspace/lab/lesson-0004`, de modo que cada experimento pueda copiarse y
ejecutarse de manera independiente. El experimento del default deberá mostrar
el valor efectivo. El error se leerá en tres capas:

1. la option que falló;
2. el valor que recibió;
3. el tipo que esperaba el module system.

### 11. Comprobación final

Cerrar con preguntas de recuperación que exijan explicar:

- qué representa `<nixpkgs/nixos>`;
- por qué el import produce una función;
- qué diferencia hay entre una option y una definition;
- cómo se obtiene `config`;
- por qué `[ "22" ]` es Nix válido pero una definition NixOS inválida.

### 12. Seguridad y siguiente paso

Distinguir de forma explícita:

```text
evaluar != construir != activar
```

La lección no usará SSH, `nixos-rebuild` ni comandos de activación. La
separación de capacidades mediante `imports` seguirá siendo el tema siguiente.

## Archivos afectados

### `lessons/0004-leer-y-evaluar-configuration-nix.html`

Reescribir la explicación siguiendo la estructura aprobada. Conservar el CSS
compartido, Prism 1.30.0, las clases de lenguaje explícitas, la navegación y las
fuentes oficiales. Las seis respuestas usarán disclosures nativos
`<details><summary>Mostrar respuesta</summary>...` y conservarán IDs únicos
`a0` a `a5` en su contenido. Ese contenido no usará `class="answer"`, que el
CSS compartido oculta. No habrá `onclick` ni manipulación manual de
`style.display`.

### `reference/0005-configuration-nix-cheatsheet.html`

Ampliar únicamente con:

- el pipeline completo de evaluación;
- la descomposición compacta de `import <nixpkgs/nixos> { ... }`;
- un glosario breve de module, option, definition, default opcional y `config`.

La referencia seguirá siendo una cheatsheet y no repetirá el recorrido guiado.

### `lab/lesson-0004/`

Conservar `configuration.nix` y `evaluate.nix` como casos canónicos. Añadir dos
configuraciones autocontenidas:

- `configuration-default-ssh.nix`, que omitirá
  `services.openssh.enable`;
- `configuration-invalid-port.nix`, que usará el string `"22"` como puerto.

### `lab/smoke-test.sh`

Mantener la comprobación exacta del resultado canónico y añadir:

- una comprobación del default observado;
- una comprobación de que la configuración inválida falla;
- comprobaciones independientes de que el stderr identifica la option
  `networking.firewall.allowedTCPPorts`, el valor `"22"` y el tipo
  `16 bit unsigned integer`; si falta una evidencia, la prueba imprimirá un
  mensaje útil y el stderr capturado.

No se modificarán `START-HERE.md`, la numeración del curso ni el siguiente tema.

## Manejo de errores

La lección distinguirá:

- error al resolver `<nixpkgs>`: problema del search path o del entorno;
- error de sintaxis Nix: el archivo no puede evaluarse como expresión;
- error de module system: una definition no satisface la declaración de su
  option.

Los mensajes se explicarán mediante evidencia visible del comando, sin enseñar
todavía tracing interno ni opciones avanzadas de depuración.

## Verificación

La implementación se comprobará mediante:

- evaluación estricta del caso canónico;
- comprobación del tipo `"lambda"` del import en el contenedor;
- evaluación de la variante que usa el default;
- fallo esperado de la variante con tipo incorrecto;
- ejecución completa de `lab/smoke-test.sh` dentro de Docker;
- validación de enlaces locales y estructura HTML;
- comprobación de disclosures nativos, IDs únicos y ausencia de contenido
  oculto o handlers inline;
- comprobación de clases Prism explícitas, incluido `language-typescript`;
- `git diff --check`.

Docker ya estaba activo antes de esta verificación. Si el servicio Nix necesita
iniciarse para ejecutar las pruebas, se dejará activo al finalizar y no se
ejecutará `docker compose down`. Los errores de acceso al Docker socket se
tratarán como un bloqueo de infraestructura, no como un fallo del contenido.

## Criterios de aceptación

La ampliación estará completa cuando:

1. un lector pueda explicar cada parte de
   `import <nixpkgs/nixos> { configuration = ...; }`;
2. la lección distinga con ejemplos module, option, definition, default
   opcional y `config`, y explique el caso sin default ni definition;
3. la analogía TypeScript aplique defaults, valide datos en runtime y ayude sin
   presentar object spread como una equivalencia semántica ni modelar
   prioridades o merges por option;
4. cada etapa importante incluya predicción o recuperación activa;
5. los experimentos de default y error sean copiables de forma independiente
   sin alterar el caso canónico;
6. el smoke test valide tanto el resultado correcto como las tres evidencias
   del fallo esperado;
7. quede clara la diferencia entre evaluar, construir y activar;
8. no se introduzcan internals ni temas avanzados fuera del alcance aprobado;
9. las respuestas y la salida canónica permanezcan ocultas mediante
   disclosures nativos accesibles, sin JavaScript inline.

## Fuentes primarias

- [nix.dev — Lookup paths](https://nix.dev/tutorials/nix-language.html#lookup-paths)
- [Nix Reference Manual — `import`](https://nix.dev/manual/nix/latest/language/builtins.html#builtins-import)
- [nix.dev — A basic module](https://nix.dev/tutorials/module-system/a-basic-module/)
- [nix.dev — Module system deep dive](https://nix.dev/tutorials/module-system/deep-dive.html)
- [NixOS Manual — Writing NixOS Modules](https://nixos.org/manual/nixos/stable/#sec-writing-modules)
- [NixOS Search — Options](https://search.nixos.org/options)
