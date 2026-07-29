# Módulos NixOS importables demostrados

Cristian predijo correctamente el `config` evaluado con y sin el módulo de
OpenSSH importado. Demostró que un archivo no participa solo por existir y que
`imports` no es una función, sino un atributo especial del module system cuyo
valor es una lista de módulos que participarán en la evaluación conjunta.

También distinguió `imports` del builtin `import`: este último evalúa un archivo
Nix y devuelve su valor. Las próximas lecciones pueden asumir esta distinción y
avanzar a comprobar localmente una configuración antes de activarla.
