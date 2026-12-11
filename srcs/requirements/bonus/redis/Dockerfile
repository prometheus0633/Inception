FROM debian:bookworm


RUN apt-get update && \
    apt-get install -y \
        redis-server \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*


 COPY tools/init.sh /usr/local/bin/init.sh
 COPY conf/redis.conf /etc/redis/redis.conf

 RUN chmod +x /usr/local/bin/init.sh

 EXPOSE 6379

ENTRYPOINT ["/usr/local/bin/init.sh"]