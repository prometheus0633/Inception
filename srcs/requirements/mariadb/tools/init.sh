#!/bin/bash

set -e

DATADIR="/var/lib/mysql"
SOCKET="/run/mysqld/mysqld.sock"

MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)

mkdir -p "$DATADIR" /run/mysqld
chown -R mysql:mysql "$DATADIR" /run/mysqld

if [ ! -d "$DATADIR/mysql" ]; then
    echo "Initializing MariaDB data directory..."

    mariadb-install-db \
        --user=mysql \
        --datadir="$DATADIR"
fi

echo "Starting temporary MariaDB..."

mysqld \
    --user=mysql \
    --datadir="$DATADIR" \
    --socket="$SOCKET" \
    --skip-networking &

until env -u MYSQL_HOST -u MYSQL_TCP_PORT mariadb-admin \
    --protocol=SOCKET \
    --socket="$SOCKET" \
    ping --silent
do
    sleep 1
done

echo "Creating WordPress database..."

env -u MYSQL_HOST -u MYSQL_TCP_PORT mariadb \
    --protocol=SOCKET \
    --socket="$SOCKET" \
    -uroot \
    -p"$MYSQL_ROOT_PASSWORD" <<EOF
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};

CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';

ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';

GRANT ALL PRIVILEGES
ON ${MYSQL_DATABASE}.*
TO '${MYSQL_USER}'@'%';

ALTER USER 'root'@'localhost'
IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';

FLUSH PRIVILEGES;
EOF

echo "Stopping temporary MariaDB..."

env -u MYSQL_HOST -u MYSQL_TCP_PORT mariadb-admin \
    --protocol=SOCKET \
    --socket="$SOCKET" \
    -uroot \
    -p"$MYSQL_ROOT_PASSWORD" \
    shutdown

echo "Starting MariaDB..."

exec mysqld \
    --user=mysql \
    --datadir="$DATADIR" \
    --socket="$SOCKET"