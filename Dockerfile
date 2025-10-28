# Dockerfile (place in repo root)
FROM php:8.2-apache

# system deps
RUN apt-get update && apt-get install -y zip unzip git \
  && rm -rf /var/lib/apt/lists/*

# enable apache rewrite
RUN a2enmod rewrite

# install Composer (copy from official Composer image)
COPY --from=composer:2.6 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# copy composer files first to use Docker cache
COPY composer.json composer.lock* ./

# install php extensions if needed (example: pdo, mbstring)
# RUN docker-php-ext-install pdo pdo_mysql mbstring

# install dependencies
RUN composer install --no-dev --optimize-autoloader --no-interaction || true

# copy the app
COPY . .

# adjust permissions (if needed)
RUN chown -R www-data:www-data /var/www/html \
 && find /var/www/html -type d -exec chmod 755 {} \; \
 && find /var/www/html -type f -exec chmod 644 {} \;

EXPOSE 80

CMD ["apache2-foreground"]
