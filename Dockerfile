FROM registry.heroiclabs.com/heroiclabs/nakama:3.37.0

# Override the image entrypoint so we can run Nakama migrations before startup.
ENTRYPOINT ["/bin/sh", "/start.sh"]

COPY start.sh /start.sh
RUN chmod +x /start.sh
