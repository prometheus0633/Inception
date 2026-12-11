# Developer Documentation

## Prerequisites

Before building the project, make sure the following tools are installed on the development machine or virtual machine:

* Docker Engine
* Docker Compose plugin
* A Linux environment

## Configuration Files

The main configuration files are:

* `srcs/docker-compose.yml` for the stack definition
* `srcs/.env` for non-sensitive environment variables
* `secrets/*.txt` for passwords and other confidential values

The compose file expects the domain and host data path to match the login used in the environment, so the default setup in this repository targets `obouchou.42.fr` and `/home/obouchou/data`.

## Build and Launch

From the repository root, run:

```bash
make
```

This invokes Docker Compose and builds all images from the local Dockerfiles.

You can also launch the stack manually with:

```bash
docker compose -f srcs/docker-compose.yml up -d --build
```

## Container Management

Useful commands:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs
docker compose -f srcs/docker-compose.yml down
docker compose -f srcs/docker-compose.yml down -v
docker compose -f srcs/docker-compose.yml start
docker compose -f srcs/docker-compose.yml stop
```

The Makefile wraps the same actions with `make`, `make down`, `make stop`, `make clean`, `make fclean`, and `make re`.

## Persistent Data

The project uses named Docker volumes backed by host directories:

* `/home/obouchou/data/mariadb` for the MariaDB database
* `/home/obouchou/data/wordpress` for the WordPress website files
* `/home/obouchou/data/portainer` for the Portainer data volume

Because these directories are outside the container filesystem, the data remains available after container rebuilds or restarts.

## Secret Management

Passwords are loaded from the `secrets/` directory and mounted into the containers as Docker secrets. If you need to reset the environment, replace the local secret files and rebuild the stack.

## Notes

The stack does not use `latest` tags. Each service has its own Dockerfile and is built from Debian Bookworm images. NGINX is the only mandatory entrypoint exposed on port 443, while the bonus services open additional ports for their own use.