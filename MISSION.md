# Mission: servidor NixOS reproducible desde fundamentos hasta Dendritic Pattern

## Why

Cristian quiere mantener la configuración versionable de su pequeño servidor NixOS para poder reconstruirlo sin depender de pasos recordados manualmente. La ruta debe comenzar con NixOS normal, avanzar a Flakes y adoptar el Dendritic Pattern solo cuando pueda reconocer la complejidad que resuelve.

## Success looks like

- Leer, modificar y explicar una `configuration.nix` normal.
- Separar capacidades del servidor en módulos NixOS importables.
- Construir, probar y revertir cambios de configuración de forma segura.
- Fijar las dependencias de la configuración mediante `flake.nix` y `flake.lock`.
- Evaluar y adoptar el Dendritic Pattern sobre `flake-parts` cuando la configuración por hosts o features lo justifique.
- Reconstruir el servidor desde archivos versionados mediante pasos mínimos y predecibles.

## Constraints

- Avanzar incrementalmente, con una habilidad central nueva por lección.
- Explicar toda sintaxis nueva antes de usarla y relacionarla con JavaScript/TypeScript cuando la analogía sea útil.
- Validar localmente o en una VM antes de proponer cambios en el servidor real.
- No ejecutar operaciones remotas ni cambios críticos sin autorización explícita.

## Out of scope

- Introducir Flakes antes de comprender la configuración y los módulos NixOS normales.
- Adoptar el Dendritic Pattern antes de comprender el Nixpkgs module system y `deferredModule`.
- Diseñar despliegues distribuidos antes de administrar con seguridad una configuración NixOS.
