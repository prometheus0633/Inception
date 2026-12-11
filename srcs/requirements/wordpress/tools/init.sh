#!/bin/bash

set -e

WP_PATH="/var/www/html"

mkdir -p "$WP_PATH"

WP_MYSQL_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

cd "$WP_PATH"

if [ ! -f "$WP_PATH/wp-load.php" ]; then
    echo "Downloading WordPress..."

    wp core download \
        --path="$WP_PATH" \
        --allow-root
fi

if [ ! -f "$WP_PATH/wp-config.php" ]; then
    echo "Creating wp-config.php..."

    wp config create \
        --path="$WP_PATH" \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
    --dbpass="$WP_MYSQL_PASSWORD" \
        --dbhost="$MYSQL_HOST" \
        --skip-check \
        --allow-root
fi

wp config set DB_NAME "$MYSQL_DATABASE" \
    --type=constant \
    --path="$WP_PATH" \
    --allow-root

wp config set DB_USER "$MYSQL_USER" \
    --type=constant \
    --path="$WP_PATH" \
    --allow-root

wp config set DB_PASSWORD "$WP_MYSQL_PASSWORD" \
    --type=constant \
    --path="$WP_PATH" \
    --allow-root

wp config set DB_HOST "$MYSQL_HOST" \
    --type=constant \
    --path="$WP_PATH" \
    --allow-root

echo "Waiting for MariaDB..."

until wp db check \
    --path="$WP_PATH" \
    --allow-root > /dev/null 2>&1
do
    sleep 2
done

if ! wp core is-installed \
    --path="$WP_PATH" \
    --allow-root > /dev/null 2>&1
then
    echo "Installing WordPress..."

    wp core install \
        --path="$WP_PATH" \
        --url="$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root
fi

if wp user get "$WP_ADMIN_USER" \
    --path="$WP_PATH" \
    --allow-root > /dev/null 2>&1
then
    echo "Refreshing WordPress admin password..."

    wp user update "$WP_ADMIN_USER" \
        --user_pass="$WP_ADMIN_PASSWORD" \
        --path="$WP_PATH" \
        --allow-root
fi

if ! wp plugin is-installed redis-cache \
    --path="$WP_PATH" \
    --allow-root > /dev/null 2>&1
then
    echo "Installing Redis Cache plugin..."

    wp plugin install redis-cache \
        --activate \
        --path="$WP_PATH" \
        --allow-root
fi

if ! wp config has WP_REDIS_HOST \
    --path="$WP_PATH" \
    --allow-root
then
    echo "Configuring Redis host..."

    wp config set WP_REDIS_HOST redis \
        --path="$WP_PATH" \
        --allow-root
fi

if ! wp config has WP_REDIS_PORT \
    --path="$WP_PATH" \
    --allow-root
then
    echo "Configuring Redis port..."

    wp config set WP_REDIS_PORT 6379 \
        --raw \
        --path="$WP_PATH" \
        --allow-root
fi

echo "Enabling Redis object cache..."

wp redis enable \
    --path="$WP_PATH" \
    --allow-root || true

if ! wp user get "$WP_USER" \
    --path="$WP_PATH" \
    --allow-root > /dev/null 2>&1
then
    echo "Creating WordPress user..."

    wp user create \
        "$WP_USER" \
        "$WP_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --path="$WP_PATH" \
        --allow-root
fi

chown -R www-data:www-data "$WP_PATH"

echo "WordPress is ready."

exec php-fpm8.2 -F