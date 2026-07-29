# Diseño: lección 0005 sobre módulos NixOS importables

**Fecha:** 2026-07-29

## Contexto

Cristian completó la lección 0004 y demostró que puede seguir una
`configuration.nix` hasta el `config` final, distinguir options de definitions,
observar un default y reconocer una definition cuyo tipo no satisface la option.

La siguiente habilidad de la ruta acordada es separar una capacidad del servidor
en un módulo NixOS importable. La lección seguirá usando el laboratorio Docker y
no construirá ni activará un sistema.

## Objetivo didáctico

Al completar la lección, Cristian podrá extraer las definitions de OpenSSH a
`modules/ssh.nix`, incluir ese módulo mediante `imports` y comprobar que la
configuración final conserva el mismo comportamiento.

La única habilidad central nueva será seguir este flujo:

```text
configuration.nix
  -> imports = [ ./modules/ssh.nix ];
  -> evaluación conjunta de los módulos
  -> config final equivalente
```

## Modelo mental

`imports` es un atributo especial del module system que enumera módulos
adicionales. No es el builtin `import` del lenguaje Nix:

- `import ./archivo.nix` evalúa inmediatamente una expresión Nix y devuelve su
  valor;
- `imports = [ ./modules/ssh.nix ];` entrega un módulo al module system para que
  participe en la misma evaluación.

Crear un archivo no lo incorpora automáticamente. El módulo solo aporta sus
definitions cuando forma parte de `imports`. La ruta relativa se resuelve desde
el archivo que contiene la lista.

La selección de `imports` ocurre antes de obtener el `config` final. La lección
usará rutas literales y no intentará calcular imports a partir de `config`.

## Laboratorio

La configuración canónica conservará hostname, zona horaria y
`system.stateVersion`, pero moverá OpenSSH y el puerto 22 a un módulo separado:

```nix
# configuration.nix
{ ... }:

{
  imports = [
    ./modules/ssh.nix
  ];

  networking.hostName = "homeserver-lab";
  time.timeZone = "America/Bogota";
  system.stateVersion = "24.11";
}
```

```nix
# modules/ssh.nix
{ ... }:

{
  services.openssh.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];
}
```

`evaluate.nix` proyectará los mismos cuatro valores de la lección 0004. Una
configuración paralela, `configuration-without-ssh-import.nix`, conservará las
definitions base sin incluir `ssh.nix`; su evaluación observará los defaults de
OpenSSH y del firewall.

## Feedback loop

Antes de evaluar, el estudiante predecirá:

1. si mover las definitions cambia el resultado canónico;
2. qué ocurre cuando `ssh.nix` existe pero no aparece en `imports`;
3. qué responsabilidad corresponde a `import` y cuál a `imports`.

Los resultados esperados serán:

```nix
{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }
```

```nix
{ allowedTCPPorts = [ ]; sshEnabled = false; }
```

## Material del curso

- Crear `lessons/0005-separar-openssh-con-imports.html`.
- Crear `reference/0006-modulos-nixos-imports-cheatsheet.html`.
- Crear el laboratorio autocontenido bajo `lab/lesson-0005/`.
- Añadir la lección 0005 y su referencia a `START-HERE.md`.
- Enlazar las lecciones 0004 y 0005 en ambas direcciones.
- Actualizar `NOTES.md`, `RESOURCES.md`, `lab/README.md` y
  `lab/smoke-test.sh`.
- Registrar por separado la habilidad demostrada en la lección 0004.

## Fuera de alcance

- declarar options propias con `lib.mkOption`;
- configuración condicional con `lib.mkIf`;
- prioridades como `lib.mkDefault` o `lib.mkForce`;
- internals del fixpoint, `specialArgs` o `_module.args`;
- Flakes, builds, activaciones o conexiones al servidor real.

## Validación

- Evaluar estrictamente ambos casos de la lección 0005.
- Comparar sus salidas completas con los resultados canónicos.
- Ejecutar el smoke test completo dentro del contenedor.
- Validar enlaces locales, estructura HTML, disclosures accesibles y clases
  Prism explícitas.
- Ejecutar `git diff --check` sin modificar `untitled.md`.

## Fuentes primarias

- [NixOS Manual — Writing NixOS Modules](https://nixos.org/manual/nixos/stable/#sec-writing-modules)
- [NixOS Manual — Importing Modules](https://nixos.org/manual/nixos/stable/)
- [nix.dev — Splitting modules](https://nix.dev/tutorials/module-system/deep-dive.html#splitting-modules)
