FROM php:8.2-apache

# Installation des extensions PHP nécessaires
RUN docker-php-ext-install mysqli pdo pdo_mysql

# Installation de Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Installation d'outils système
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Configuration Git pour éviter l'erreur "dubious ownership"
RUN git config --global --add safe.directory /var/www/html

# Configuration Apache
RUN a2enmod rewrite
COPY apache-vhost.conf /etc/apache2/sites-available/000-default.conf

# Définir le répertoire de travail
WORKDIR /var/www/html

# Copier les fichiers de configuration Composer d'abord (pour le cache Docker)
COPY composer.json composer.lock symfony.lock ./

# Installation des dépendances (sans les dev dependencies)
RUN composer install --no-dev --optimize-autoloader --no-scripts

# Copie du code source
COPY . .

# Installation finale sans les scripts automatiques et nettoyage du cache
RUN composer dump-autoload --optimize \
    && APP_ENV=prod php bin/console cache:clear \
    && APP_ENV=prod php bin/console cache:warmup

# Configuration des permissions
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html \
    && chmod -R 777 /var/www/html/var

# Variables d'environnement par défaut
ENV APP_ENV=prod
ENV DATABASE_URL="mysql://symfony:symfony@database:3306/symfony_db"

EXPOSE 80

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/health.php || exit 1
