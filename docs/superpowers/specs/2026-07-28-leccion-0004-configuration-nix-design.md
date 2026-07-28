# Diseño: lección 0004 sobre `configuration.nix`

**Fecha:** 2026-07-28

## Contexto

Cristian ya demostró la base necesaria del lenguaje Nix: expresiones, funciones, attribute sets, listas, imports y operadores de composición. La ruta de aprendizaje acordada es NixOS normal, después Flakes y finalmente Dendritic Pattern cuando la configuración tenga suficiente complejidad para reconocer sus beneficios.

La lección 0004 será el primer contacto directo con una configuración NixOS. Debe usar el laboratorio Docker actual y no debe conectarse al servidor real ni aplicar cambios remotos.

## Objetivo didáctico

Al completar la lección, Cristian podrá reconocer una `configuration.nix` como un módulo NixOS que define opciones existentes y podrá evaluar localmente algunos valores finales de esa configuración.

La única habilidad central nueva es seguir este flujo:

```text
configuration.nix -> evaluación de módulos NixOS -> config final -> valores observables
```

## Alcance

La lección explicará:

- la firma `{ config, pkgs, lib, ... }:` de un módulo NixOS;
- que `networking.hostName`, `time.timeZone`, `services.openssh.enable` y `networking.firewall.allowedTCPPorts` son opciones declaradas por módulos de NixOS;
- la diferencia entre definir opciones en un módulo y consultar sus valores en la configuración evaluada;
- cómo localizar una opción en la documentación oficial antes de usarla;
- por qué `system.stateVersion` es una decisión de compatibilidad y no un número que deba actualizarse mecánicamente.

La lección no enseñará todavía:

- módulos personalizados ni `lib.mkOption`;
- separación mediante `imports`;
- `nixos-rebuild` o activación de configuraciones;
- Flakes;
- `flake-parts`, `deferredModule` ni Dendritic Pattern;
- acceso o cambios por SSH en el servidor real.

## Material que se creará

### Lección principal

Crear `lessons/0004-leer-y-evaluar-configuration-nix.html` con:

1. recuperación breve de funciones y attribute sets;
2. explicación de la firma de un módulo;
3. lectura guiada de la configuración del laboratorio;
4. predicción del resultado antes de evaluar;
5. comando real de evaluación;
6. el contenido completo y exacto de `evaluate.nix`, con la explicación de que `evaluatedSystem.config` contiene los valores evaluados, los lados derechos leen opciones originales y los lados izquierdos proyectan o renombran el resultado didáctico;
7. experimento controlado de error de tipos;
8. instrucciones para restaurar el valor correcto y repetir la validación;
9. enlace a la referencia rápida, a la lección anterior y a fuentes oficiales;
10. recordatorio de preguntar al agente cuando algo no esté claro.

El HTML reutilizará `assets/teach.css` y la integración Prism 1.30.0 existente. Los bloques declararán explícitamente `language-nix`, `language-bash` o `language-plaintext`.

### Referencia rápida

Crear `reference/0005-configuration-nix-cheatsheet.html` como referencia imprimible de:

- forma mínima de un módulo NixOS;
- firma y argumentos comunes;
- opciones frente a valores evaluados;
- búsqueda de opciones;
- regla de seguridad de `system.stateVersion`;
- comandos de evaluación usados en la lección.

La referencia no duplicará la explicación paso a paso de la lección.

### Laboratorio

Crear `lab/lesson-0004/configuration.nix`:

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

Crear `lab/lesson-0004/evaluate.nix` para importar `<nixpkgs/nixos>` con `configuration.nix` y proyectar únicamente los valores observados por el ejercicio:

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

La salida canónica de esa expresión será:

```nix
{
  allowedTCPPorts = [ 22 ];
  hostName = "homeserver-lab";
  sshEnabled = true;
  timeZone = "America/Bogota";
}
```

La evaluación será estricta y no construirá, creará ni activará una configuración o un sistema NixOS; `evaluate.nix` solo observa los valores ya evaluados:

```bash
nix-instantiate --eval --strict /workspace/lab/lesson-0004/evaluate.nix
```

## Feedback loop

Antes de ejecutar Nix, el estudiante escribirá su predicción de los cuatro atributos proyectados. Después comparará su predicción con la salida canónica.

Para comprobar la validación de tipos, cambiará temporalmente el puerto `22` por el string `"22"` y repetirá la evaluación. La lección explicará cómo identificar la opción y el tipo esperado en el error. Luego restaurará el integer y ejecutará nuevamente la evaluación correcta.

El smoke test detectará si el valor incorrecto queda sin restaurar.

## Integración con el curso

Actualizar `START-HERE.md` para:

- incluir la lección 0004 en la ruta recomendada;
- enlazar la referencia 0005;
- establecer como siguiente paso la separación de una configuración mediante `imports`;
- actualizar el comando y la URL de la lección actual.

Actualizar `RESOURCES.md` con:

- la guía oficial para escribir módulos NixOS;
- la búsqueda oficial de opciones NixOS;
- una anotación de cuándo usar cada recurso.

No se añadirá un learning record por publicar la lección. Ese registro solo se creará cuando Cristian demuestre la habilidad mediante una predicción o ejercicio correcto.

## Validación

Extender `lab/smoke-test.sh` para capturar la evaluación estricta de `lab/lesson-0004/evaluate.nix` y compararla exactamente con `{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }`. Ante una diferencia, mostrará el resultado esperado y el real, y fallará; cuando coincida, imprimirá la salida. Su encabezado nombrará `evaluate.nix`, que es el archivo realmente ejecutado.

Además se comprobará:

- evaluación directa de las lecciones 0002, 0003 y 0004;
- entrada correcta al `shell.nix` de la lección 0001;
- ausencia de errores de whitespace;
- enlaces locales y estructura básica de los nuevos HTML;
- inclusión de Prism y clases de lenguaje explícitas;
- ausencia de modificaciones remotas o comandos de activación.

## Manejo de errores y seguridad

- Si `<nixpkgs/nixos>` no está disponible en el contenedor, se corregirá el entorno reproducible del laboratorio en vez de introducir un fetch no fijado dentro del ejercicio.
- El experimento de tipo incorrecto será manual y reversible; el resultado inválido no formará parte del smoke test esperado.
- `system.stateVersion = "24.11"` será presentado únicamente como fixture del laboratorio. La lección advertirá que el servidor real debe conservar el valor definido cuando fue instalado, salvo una migración deliberada basada en las release notes.
- Ningún comando usará SSH, `nixos-rebuild switch` ni otra operación que modifique el servidor.

## Criterios de aceptación

La implementación estará completa cuando:

1. la lección enseñe una sola habilidad central y pueda completarse rápidamente;
2. todos los snippets Nix publicados sean expresiones completas o archivos completos;
3. la evaluación correcta produzca exactamente los cuatro valores canónicos y el smoke test rechace una deriva válida de esos valores;
4. el error deliberado muestre validación de tipos y pueda revertirse siguiendo la lección;
5. el smoke test anterior continúe pasando junto con la nueva evaluación;
6. la navegación del curso apunte a la lección 0004;
7. no se haya conectado ni aplicado ningún cambio al servidor real.

## Fuentes primarias

- [nix.dev — Module system](https://nix.dev/tutorials/module-system/)
- [NixOS Manual — Writing NixOS Modules](https://nixos.org/manual/nixos/stable/#sec-writing-modules)
- [NixOS Search — Options](https://search.nixos.org/options)
