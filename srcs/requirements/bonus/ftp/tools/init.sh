#!/bin/bash

set -e

FTP_PASSWORD=$(cat /run/secrets/ftp_password)

if ! id "$FTP_USER" >/dev/null 2>&1; then
    useradd -m -d /var/www/html -s /bin/bash "$FTP_USER"
    echo "${FTP_USER}:${FTP_PASSWORD}" | chpasswd
fi

usermod -aG www-data "$FTP_USER"
chmod -R 775 /var/www/html
find /var/www/html -type d -exec chmod g+s {} \;

mkdir -p /var/run/vsftpd/empty
chmod 555 /var/run/vsftpd/empty

exec /usr/sbin/vsftpd /etc/vsftpd.conf