#!/bin/bash

# Script d'initialisation de la base de données pour le déploiement

echo "🚀 Initialisation de la base de données..."

# Attendre que la base de données soit disponible
echo "⏳ Attente de la base de données..."
until php bin/console doctrine:database:create --if-not-exists --no-interaction; do
  echo "Base de données non disponible - attente..."
  sleep 2
done

echo "✅ Base de données disponible"

# Exécuter les migrations
echo "📊 Exécution des migrations..."
php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration

# Nettoyer le cache de production
echo "🧹 Nettoyage du cache..."
php bin/console cache:clear --env=prod
php bin/console cache:warmup --env=prod

echo "🎉 Initialisation terminée avec succès !"
