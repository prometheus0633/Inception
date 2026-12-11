*This project has been created as part of the 42 curriculum by obouchou.*

# Inception

## Description

Inception is a system administration project built around Docker and Docker Compose. The goal is to deploy a small but complete web infrastructure made of isolated services that communicate through a dedicated network while keeping persistent data on the host.

The mandatory stack contains:

* NGINX with TLSv1.2 or TLSv1.3 only
* WordPress running with PHP-FPM
* MariaDB

The bonus stack currently includes:

* Redis cache
* FTP server
* Adminer
* A static website
* Portainer

## Project Description

This project uses Docker to package each service into its own image and container. The services are configured independently and connected through a private Docker bridge network. WordPress data and the MariaDB database are stored in named volumes backed by host paths under `/home/obouchou/data` so the data survives container recreation.

The source tree is organized under `srcs/` as required by the subject. Each service has its own Dockerfile, configuration files, and initialization script so the stack can be rebuilt from scratch with one command.

### Virtual Machines vs Docker

Virtual machines emulate complete hardware and run a full guest operating system. Docker containers share the host kernel and isolate processes at the operating-system level. For this project, Docker is the better fit because the stack is lightweight, reproducible, and fast to rebuild.

### Secrets vs Environment Variables

Environment variables are used for non-sensitive configuration such as the domain name, usernames, and database names. Secrets are used for confidential values such as passwords. This separation keeps sensitive data out of the Docker images and avoids hardcoding credentials in Dockerfiles.

### Docker Network vs Host Network

A dedicated bridge network isolates the stack and allows containers to reach each other using service names. The host network was intentionally avoided because it removes network isolation and makes port management harder.

### Docker Volumes vs Bind Mounts

Named volumes are used for MariaDB and WordPress persistence. This is preferred over bind mounts because the storage is managed by Docker, survives container rebuilds, and stays independent from the application code tree.

## Instructions

### Prerequisites

* Linux host or virtual machine
* Docker Engine
* Docker Compose plugin

### Setup

1. Create your environment file and fill in the values (the host name should match your login, for example `obouchou.42.fr`):

```bash
cp srcs/.env.example srcs/.env
```
2. Create the host data directories if they do not already exist:

```bash
mkdir -p /home/obouchou/data/mariadb /home/obouchou/data/wordpress /home/obouchou/data/portainer
```

3. Create the secret files and put your own passwords in them. They are listed in `.gitignore`, so they are never committed:

```bash
for f in secrets/*.example; do cp "$f" "${f%.example}"; done
```

### Build and Run

```bash
make
```

This builds the images and starts the stack with Docker Compose.

### Stop and Clean

```bash
make stop
make down
make clean
make fclean
```

### Rebuild

```bash
make re
```

## Resources

### References

* Docker documentation: https://docs.docker.com/
* Docker Compose documentation: https://docs.docker.com/compose/
* NGINX documentation: https://nginx.org/en/docs/
* MariaDB documentation: https://mariadb.com/kb/en/documentation/
* WordPress documentation: https://wordpress.org/documentation/
* PHP-FPM configuration guide: https://www.php.net/manual/en/install.fpm.php
* Docker secrets: https://docs.docker.com/engine/swarm/secrets/

### AI Usage

AI was used to review the repository structure against the subject, identify missing documentation files, and draft the initial README and user/developer guides. The final content was checked and adjusted manually to match the actual project layout and configuration.