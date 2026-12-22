# Container registry

Базовые образы PHP (alpine, `cli` и `fpm`) для `linux/amd64` и `linux/arm64`,
публикуются в GitHub Container registry: `ghcr.io/kuaukutsu/php`.

[![Docker Image CI](https://github.com/kuaukutsu/registry/actions/workflows/docker-image.yml/badge.svg)](https://github.com/kuaukutsu/registry/actions/workflows/docker-image.yml)

## Структура

```
php/Dockerfile      # stages: base -> cli | fpm
php/cli/php.ini
php/fpm/php.ini
php/fpm/www.conf
```

Версия PHP передаётся через `--build-arg PHP_VERSION`, вариант - через `--target cli|fpm`
(и `--build-arg VARIANT` с тем же значением). Базовый образ - `php:<версия>-<вариант>-alpine`,
версия alpine не фиксируется и следует за upstream.

## Сборка

Для входа в ghcr.io нужен personal access token (classic):

```shell
echo $CR_PAT | docker login ghcr.io -u USERNAME --password-stdin
```

Эмуляция arm64 на linux:

```shell
docker run --privileged --rm tonistiigi/binfmt --install all
```

По умолчанию - PHP 8.4:

```shell
make fpm-build
PHP_VERSION=8.5 make cli-build
```

## CI

Сборка 8.3, 8.4 и 8.5 при публикации релиза, еженедельно по расписанию и вручную (`workflow_dispatch`).
Кеш GitHub Actions - отдельный scope на каждый образ (`<версия>-<вариант>`).
8.1 и 8.2 не входят в CI и собираются только вручную через make.

## Теги

- `ghcr.io/kuaukutsu/php:<major.minor>-<cli|fpm>` - обновляемый, например `8.4-fpm`;
- `ghcr.io/kuaukutsu/php:<major.minor.patch>-<cli|fpm>` - для фиксации версии, например `8.4.16-fpm` (только из CI).

```shell
docker pull ghcr.io/kuaukutsu/php:8.4-cli
docker pull ghcr.io/kuaukutsu/php:8.4-fpm
```

## PIE

В образах есть [PIE](https://github.com/php/pie), через него ставятся расширения в наследуемых образах:

```Dockerfile
RUN <<EOF
    set -eux;
    apk add --no-cache --virtual .pie-build-deps \
        $PHPIZE_DEPS \
        automake \
        libtool;
    pie install --no-interaction --no-cache iliaal/fast_uuid;
    apk del .pie-build-deps;
EOF
```

## Документация

- https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry
