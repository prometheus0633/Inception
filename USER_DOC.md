# User Documentation

## Provided Services

The stack provides a WordPress website served through NGINX over HTTPS, a MariaDB database, and optional bonus services such as Redis caching, FTP, Adminer, a static website, and Portainer.

## Start and Stop

Start the project from the repository root with:

```bash
make
```

Stop the containers without removing volumes:

```bash
make down
```

Stop the containers and remove the named volumes:

```bash
make clean
```

## Access the Website

Open the main site in your browser at:

```text
https://obouchou.42.fr
```

Because the certificate is self-signed, the browser will likely show a security warning the first time.

The WordPress administration panel is available at:

```text
https://obouchou.42.fr/wp-admin
```

## Credentials

Credentials are stored locally in the `secrets/` directory:

* `secrets/db_root_password.txt`
* `secrets/db_password.txt`
* `secrets/wp_admin_password.txt`
* `secrets/wp_user_password.txt`
* `secrets/ftp_password.txt`

For routine use, read them directly from those files instead of copying them into the Dockerfiles or the README.

## Check That Everything Is Running

Use these commands to confirm the stack is healthy:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f
```

You can also check the main services individually with `docker compose ps` and by visiting the website in a browser.

## Data Persistence

WordPress files and MariaDB data are persisted on the host under:

```text
/home/obouchou/data/wordpress
/home/obouchou/data/mariadb
```

If the containers are recreated, the data remains available as long as these directories are preserved.