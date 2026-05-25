FROM php:8.4-apache

ENV COMPOSER_ALLOW_SUPERUSER=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    libxml2-dev \
    libcurl4-openssl-dev \
    libzip-dev \
    libonig-dev \
    libicu-dev \
    unzip \
    && docker-php-ext-install xml curl zip mbstring bcmath intl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
RUN rm -f index.html \
    && composer create-project simplesamlphp/simplesamlphp:v2.5.0 . --no-interaction --prefer-dist \
    && mkdir -p log data \
    && chown -R www-data:www-data /var/www/html

RUN printf '<VirtualHost *:80>\n\
    DocumentRoot /var/www/html\n\
    <Directory /var/www/html>\n\
        AllowOverride All\n\
        Require all granted\n\
    </Directory>\n\
</VirtualHost>\n' > /etc/apache2/sites-available/000-default.conf \
    && a2enmod rewrite
    