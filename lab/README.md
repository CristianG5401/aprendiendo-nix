# Lab Docker Compose para practicar Nix

Este directorio contiene un entorno aislado para practicar Nix sin depender de que Nix esté instalado directamente en el host.

## Arrancar el laboratorio

Desde esta carpeta:

```bash
cd ~/estudio/linux/nix/lab
docker compose up -d
```

## Entrar al contenedor

```bash
docker compose exec nix sh
```

Dentro del contenedor, el curso queda montado en:

```text
/workspace
```

Por ejemplo:

```bash
cd /workspace/lab/lesson-0002
nix-instantiate --eval --strict basics.nix
```

Para evaluar la configuración modular de la lección 0005:

```bash
cd /workspace/lab/lesson-0005
nix-instantiate --eval --strict evaluate.nix
```

Para construir e inspeccionar el árbol estático de `/etc` de la lección 0006:

```bash
cd /workspace/lab/lesson-0006
nix-build build-etc.nix --dry-run --no-out-link
nix-build build-etc.nix -o result-etc
nix-instantiate --eval --strict inspect-built-etc.nix
```

El primer comando solo previsualiza. El segundo deja el artifact real en `/nix/store` y crea `result-etc` como symlink; no reemplaza el `/etc` del contenedor, del host ni del servidor. La primera ejecución puede usar bastante red y cerca de 1 GiB en el Nix store persistente; las siguientes reutilizan outputs disponibles.

## Ejecutar verificación rápida

Desde el host:

```bash
cd ~/estudio/linux/nix/lab
docker compose exec nix sh /workspace/lab/smoke-test.sh
```

Ese script verifica:

1. que Nix responde con `nix --version`;
2. que puede evaluar los ejercicios de las lecciones 0002 y 0003;
3. que la lección 0004 produce los valores esperados y valida defaults y tipos;
4. que la lección 0005 conserva el resultado al importar el módulo SSH y usa defaults cuando se omite;
5. que la lección 0006 construye el `/etc` estático sin out-link y obtiene el hostname y `sshd_config` esperados;
6. que puede entrar al `shell.nix` de la lección 0001;
7. que `jq`, `curl` y `git` aparecen dentro de la shell reproducible.

## Apagar el laboratorio

```bash
cd ~/estudio/linux/nix/lab
docker compose down
```

## Borrar también el Nix store persistente

Esto libera espacio, pero perderás paquetes descargados por Nix dentro del lab:

```bash
cd ~/estudio/linux/nix/lab
docker compose down -v
```

## Notas

- El volumen `nix-store` persiste `/nix` para no descargar todo de nuevo cada vez.
- El archivo `nix.conf` activa `nix-command` y `flakes`, que usaremos en próximas lecciones.
- El contenedor ejecuta Nix sobre el kernel compartido con Docker; no es una instalación NixOS arrancada.
- Este entorno es para aprender y experimentar; no reemplaza todavía una instalación real de Nix en tu servidor.
