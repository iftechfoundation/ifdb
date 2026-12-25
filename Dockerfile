ARG PHP_VERSION=8.6.1
ARG PHP_APACHE_IMAGE=php:${PHP_VERSION}-apache

FROM php:${PHP_VERSION}-cli AS php-composer
RUN apt-get update -y && apt-get install -y unzip
RUN docker-php-ext-configure mbstring --disable-mbregex && docker-php-ext-install -j2 mbstring
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

FROM php-composer AS builder
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader --no-interaction

FROM ${PHP_APACHE_IMAGE} AS runtime

RUN docker-php-ext-configure mbstring --disable-mbregex && docker-php-ext-install -j2 mysqli mbstring
RUN apt-get update -y && apt-get install -y zlib1g-dev libpng-dev libjpeg-dev libfreetype-dev
RUN docker-php-ext-configure gd --with-jpeg --with-freetype
RUN docker-php-ext-install -j2 gd
RUN a2enmod rewrite headers
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

FROM runtime AS backend
RUN a2enmod remoteip && a2dissite 000-default
COPY docker/backend.conf /etc/apache2/ports.conf
COPY docker/backend.ini $PHP_INI_DIR/conf.d/ifdb.ini

FROM backend AS prod-runtime
RUN apt-get update && apt-get install -y --no-install-recommends msmtp && rm -rf /var/lib/apt/lists/*
COPY docker/prod.conf /etc/apache2/conf-enabled/ifdb.conf
COPY docker/prod.ini $PHP_INI_DIR/conf.d/mail.ini

FROM backend AS dev-runtime
COPY docker/dev.conf /etc/apache2/conf-enabled/ifdb.conf
COPY docker/dev.ini $PHP_INI_DIR/conf.d/mail.ini

FROM runtime AS web
COPY --from=builder /app/vendor /opt/vendor
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

CMD ["apache2-foreground"]
