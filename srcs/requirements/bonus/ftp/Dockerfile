FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y \
        vsftpd \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*


COPY conf/vsftpd.conf /etc/vsftpd.conf
COPY tools/init.sh /usr/local/bin/init.sh

RUN chmod +x /usr/local/bin/init.sh

EXPOSE 21 30000-30009

ENTRYPOINT ["/usr/local/bin/init.sh"]