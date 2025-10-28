# Dockerfile (place in the root of your repo)
FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y zip unzip git \
  && rm -rf /var/lib/apt/lists/*

# Enable Apache mod_rewrite (for clean URLs)
RUN a2enmod rewrite

# Set document root to /var/www/html/public
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Install Composer
COPY --from=composer:2.6 /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www/html

# Copy composer files first for dependency caching
COPY composer.json composer.lock* ./

# Install dependencies (if composer.json exists)
RUN composer install --no-dev --optimize-autoloader --no-interaction || true

# Copy the rest of the app
COPY . .

# Set proper permissions
RUN chown -R www-data:www-data /var/www/html \
 && find /var/www/html -type d -exec chmod 755 {} \; \
 && find /var/www/html -type f -exec chmod 644 {} \;

EXPOSE 80

CMD ["apache2-foreground"]
