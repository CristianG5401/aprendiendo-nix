# Meta orientada al Dendritic Pattern en NixOS

Status: superseded by LR-0008

Cristian estableció como meta construir la configuración de un pequeño servidor NixOS con el Dendritic Pattern sobre `flake-parts`. Tiene acceso al servidor mediante SSH, por lo que las lecciones deben preparar features verificables localmente o en una VM antes de cualquier aplicación remota.

## Implications

La zona de desarrollo inmediata es el Nixpkgs module system; después se introducirá `flake-parts`, la configuración superior y los módulos inferiores necesarios para una arquitectura dendrítica.
