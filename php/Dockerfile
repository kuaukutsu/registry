# syntax=docker/dockerfile:1

ARG PHP_VERSION=8.4
ARG ALPINE_VERSION=3.25
ARG VARIANT=cli

################################
###    BASE LAYER            ###
################################
FROM php:${PHP_VERSION}-${VARIANT}-alpine${ALPINE_VERSION} AS base

LABEL org.opencontainers.image.source="https://github.com/kuaukutsu/registry" \
      org.opencontainers.image.licenses="Apache-2.0"

# https://github.com/mlocati/docker-php-extension-installer
COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/bin/

# PIE executable, available in inherited images https://github.com/php/pie
COPY --from=ghcr.io/php/pie:bin /pie /usr/local/bin/pie

# persistent / runtime deps
RUN apk add --no-cache --virtual .persistent-deps \
        ca-certificates \
        git \
        curl \
        wget \
        tar \
        freetype \
        openssl \
        unzip \
        zip

# install and remove building packages
RUN install-php-extensions \
    apcu \
    opcache \
    intl \
    pcntl \
    pdo_mysql \
    pdo_pgsql \
    redis \
    sockets \
    zip

################################
###    CLI                   ###
################################
FROM base AS cli

COPY ./cli/php.ini /usr/local/etc/php/php.ini

# profile
RUN <<EOF
  cat <<'INNER_EOF' >> /etc/profile

  # php version by login shell
  parse_php_version() {
      php -v | head -n 1 | awk '{print $2}'
  }

  if [ -n "$BASH_VERSION" ]; then
      PS1='[$(parse_php_version)] \[\033[0;34m\]\w\[\033[0m\] \$ '
  else
      PS1='[$(parse_php_version)] $PWD $ '
  fi
  export PS1
INNER_EOF
EOF

################################
###    FPM                   ###
################################
FROM base AS fpm

# fcgi provides cgi-fcgi for health checks
RUN apk add --no-cache fcgi

COPY ./fpm/php.ini /usr/local/etc/php/php.ini
COPY ./fpm/www.conf /usr/local/etc/php-fpm.d/www.conf

EXPOSE 9000
