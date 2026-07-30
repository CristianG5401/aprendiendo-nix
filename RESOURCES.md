# Recursos para aprender Nix

## Fuentes primarias

1. [nix.dev — Declarative shell environments with `shell.nix`](https://nix.dev/tutorials/first-steps/declarative-shell.html)
   - Uso: primera lección sobre entornos reproducibles.
   - Motivo: documentación oficial orientada a aprendizaje práctico.

2. [nix.dev — Nix language basics](https://nix.dev/tutorials/nix-language.html)
   - Uso: lección 0002 sobre lectura básica del lenguaje Nix.
   - Motivo: introducción oficial enfocada en leer Nix y entender expresiones, nombres, valores, funciones y derivations.

3. [Nix manual — Nix Language](https://nix.dev/manual/nix/stable/language/)
   - Uso: referencia de respaldo para tipos, valores, funciones y propiedades del lenguaje.
   - Motivo: manual oficial; Nix se describe como lenguaje declarativo, puro, funcional, lazy y dinámicamente tipado.

4. [Nix manual — Syntax and semantics](https://nix.dev/manual/nix/stable/language/constructs)
   - Uso: detalles de `let ... in`, attribute sets, listas, comments, functions e `inherit`.
   - Motivo: referencia oficial de sintaxis.

5. [Nix manual — `nix flake`](https://nix.dev/manual/nix/stable/command-ref/new-cli/nix3-flake.html)
   - Uso: cuando pasemos de `shell.nix` a `flake.nix` y `flake.lock`.
   - Motivo: fuente oficial para semántica de flakes.

6. [Nixpkgs manual — `mkShell`](https://nixos.org/manual/nixpkgs/stable/#sec-pkgs-mkShell)
   - Uso: explicar `pkgs.mkShell`, `mkShellNoCC`, `packages`, `shellHook`.
   - Motivo: referencia oficial de Nixpkgs.

7. [Nix manual — Operators](https://nix.dev/manual/nix/stable/language/operators.html)
   - Uso: lección 0003 sobre attribute selection con `or`, comprobación con `?`, concatenación con `++` y actualización con `//`.
   - Motivo: referencia oficial de sintaxis, precedencia y semántica de operadores.

8. [NixOS Manual — Writing NixOS Modules](https://nixos.org/manual/nixos/stable/#sec-writing-modules)
   - Uso: lecciones sobre `configuration.nix`, módulos, opciones, definiciones e imports.
   - Motivo: documentación oficial del sistema modular que combina la configuración NixOS.

9. [NixOS Search — Options](https://search.nixos.org/options)
   - Uso: comprobar el nombre, tipo, default y descripción de una opción antes de añadirla.
   - Motivo: índice oficial y práctico de las opciones declaradas por los módulos NixOS.

10. [nix.dev — Module system: splitting modules](https://nix.dev/tutorials/module-system/deep-dive.html#splitting-modules)
    - Uso: lección 0005 sobre separar capacidades e incorporarlas mediante `imports`.
    - Motivo: ejemplo oficial de cómo varios archivos contribuyen a una sola configuración evaluada.

11. [NixOS Manual — Building Specific Parts of NixOS](https://nixos.org/manual/nixos/stable/)
    - Uso: lección 0006 sobre seleccionar y construir `config.system.build.etc` sin realizar un sistema completo.
    - Motivo: documentación oficial de los outputs construibles expuestos por una configuración NixOS evaluada.

12. [Nix 2.34.7 Manual — `nix-build`](https://nix.dev/manual/nix/latest/command-ref/nix-build.html)
    - Uso: lección 0006 sobre `--dry-run`, `--no-out-link` y `-o result-etc`.
    - Motivo: referencia oficial del comando que realiza derivations y crea out-links.

## Comunidades / sabiduría práctica

- [NixOS Discourse](https://discourse.nixos.org/)
- [NixOS Wiki](https://wiki.nixos.org/)
- [NixOS & Flakes Book](https://nixos-and-flakes.thiscute.world/)

Nota: las lecciones deben citar fuentes oficiales para conceptos básicos, y usar comunidades para patrones reales y casos de troubleshooting.
