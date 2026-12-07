FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends chrony rsyslog iproute2 procps \
    && rm -rf /var/lib/apt/lists/* && mkdir -p /var/log/lab /var/lib/chrony /run/chrony
COPY chrony.conf /etc/chrony/chrony.conf
COPY rsyslog.conf /etc/rsyslog.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh
CMD ["/start.sh"]
