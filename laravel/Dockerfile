FROM php:8.2-cli-alpine
WORKDIR /app
RUN apk add --no-cache unzip git oniguruma-dev $PHPIZE_DEPS && docker-php-ext-install pdo_mysql mbstring && apk del $PHPIZE_DEPS
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY . .
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader
EXPOSE 8000
CMD ["sh","-c","cp .env.example .env; php artisan key:generate --force && php artisan serve --host=0.0.0.0 --port=8000 --no-reload"]
