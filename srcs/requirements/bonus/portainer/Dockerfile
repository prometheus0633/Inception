FROM debian:bookworm

ARG PORTAINER_VERSION=2.39.2

RUN apt-get update && \
    apt-get install -y \
        curl \
        tar && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN curl -L \
    -o /tmp/portainer.tar.gz \
    https://github.com/portainer/portainer/releases/download/${PORTAINER_VERSION}/portainer-${PORTAINER_VERSION}-linux-amd64.tar.gz && \
    mkdir -p /opt && \
    tar -xzf /tmp/portainer.tar.gz -C /opt && \
    chmod +x /opt/portainer/portainer && \
    rm /tmp/portainer.tar.gz

RUN mkdir -p /data

COPY tools/init.sh /init.sh

RUN chmod +x /init.sh

EXPOSE 9443

ENTRYPOINT ["/init.sh"]