FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y \
        php \
        php-mysql \
        curl && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

RUN curl -L -o index.php https://github.com/vrana/adminer/releases/download/v5.5.1/adminer-5.5.1.php

COPY tools/init.sh /init.sh

RUN chmod +x /init.sh

EXPOSE 8080

ENTRYPOINT ["/init.sh"]