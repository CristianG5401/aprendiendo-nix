# Notas de enseñanza

- Cristian completó la lección 0001.
- Tiene experiencia intermedia-avanzada con JavaScript/TypeScript.
- El chat compartido demuestra uso correcto de `let ... in`, attribute sets, listas, interpolación, condicionales, `++`, currying, aplicación parcial, defaults, `args@{ ... }`, `inherit` e `import`.
- Usar analogías con JavaScript/TypeScript, pero señalar dónde dejan de ser exactas.
- Favorecer ejercicios de traducción Nix ↔ JavaScript/TypeScript y predicción del resultado antes de evaluar.
- Mantener el ritmo incremental: una habilidad central nueva por lección.
- No registrar como aprendido un tema que solo fue explicado; exigir una solución, predicción o ejercicio correcto.
- Cristian completó la lección 0003 y demostró composición y consulta segura con `//`, `?`, `or` y `++`.
- Cristian completó la lección 0004: predijo la configuración evaluada, observó un default, distinguió sintaxis Nix de validación NixOS y explicó el recorrido hasta `config`.
- Cristian completó la lección 0005: predijo los resultados con y sin el módulo OpenSSH, explicó que un archivo no participa solo por existir y corrigió la confusión entre el atributo `imports` y una función.
- Meta actual: configurar un pequeño servidor NixOS empezando por NixOS normal, después Flakes y finalmente Dendritic Pattern sobre `flake-parts` cuando aporte valor.
- El servidor es accesible por SSH; validar primero localmente o en una VM y no ejecutar operaciones remotas sin autorización explícita.
- Próxima zona de desarrollo: comprobar y construir localmente una configuración NixOS antes de aprender a activarla.
- Después de comparar la construcción parcial de `config.system.build.etc` con una VM NixOS, Cristian eligió construir primero el `/etc` estático siguiendo la recomendación de mantener una habilidad central por lección; la VM queda para el paso siguiente.
- Desde la lección 0006, usar un lenguaje más explicativo, paciente y ameno: definir cada término, explicar cada línea y argumento, pedir predicción, mostrar el resultado y explicar por qué ocurrió, sin infantilizar ni comprimir por ahorrar palabras.
- No registrar derivations, builds o artifacts como aprendidos hasta que Cristian complete las predicciones y los explique con sus propias palabras.
