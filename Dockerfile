FROM php:8.4-fpm-alpine

# System packages and PHP extensions required by the app
# mbstring bundles oniguruma since PHP 7.4, so no oniguruma package is needed
RUN apk add --no-cache bash nginx supervisor libpq libzip icu-libs \
    && apk add --no-cache --virtual .build-deps $PHPIZE_DEPS postgresql-dev libzip-dev icu-dev \
    && docker-php-ext-install pdo_pgsql pdo_mysql mbstring intl zip opcache bcmath \
    && apk del .build-deps

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# PHP, php-fpm, nginx and supervisor configuration
RUN cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini
COPY docker-php.ini /usr/local/etc/php/conf.d/docker-vars.ini
COPY docker-fpm.conf /usr/local/etc/php-fpm.d/zz-overrides.conf
COPY docker-nginx.conf /etc/nginx/http.d/default.conf
COPY docker-supervisor.conf /etc/supervisord.conf
COPY docker-start.sh /start.sh
RUN chmod +x /start.sh

WORKDIR /var/www/html
COPY . .

# Vite assets are committed in public/build, so Node is not needed at deploy time
ENV APP_ENV=production \
    APP_DEBUG=false \
    LOG_CHANNEL=stderr \
    VIEW_COMPILED_PATH=/tmp \
    COMPOSER_ALLOW_SUPERUSER=1 \
    APP_KEY=base64:AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=

RUN composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 80

CMD ["/start.sh"]
