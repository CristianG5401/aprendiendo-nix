# Lectura y evaluación del NixOS module system demostradas

Cristian completó la lección 0004. Predijo exactamente los cuatro valores de la
configuración canónica y comprobó el resultado real de `evaluate.nix`. También
predijo y observó el default `false` de OpenSSH cuando no existe otra definition.

En el caso inválido, distinguió correctamente que `[ "22" ]` es sintaxis Nix
válida, pero no una definition válida para
`networking.firewall.allowedTCPPorts`. Identificó en el error la option, el valor
`"22"` y el tipo esperado `16 bit unsigned integer`.

Finalmente explicó que `configuration.nix` aporta definitions para options ya
declaradas y que el module system las combina y reconcilia para obtener el
`config` final. La precisión añadida es que esa combinación sigue las reglas de
cada option, aplica defaults y valida tipos; no es una simple unión con `//`.

## Implications

Las próximas lecciones pueden asumir el modelo práctico
`módulos -> combinación y validación -> config final` y avanzar a separar
capacidades mediante `imports` sin volver a enseñar options y definitions desde
cero.
