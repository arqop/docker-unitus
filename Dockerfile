FROM debian:trixie-slim AS fetch
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar  && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/bin
RUN curl -fsSL https://github.com/WikiMin3R/Unitus-Nouveau/releases/download/v13.15.1/Unitus-D-v13.15.1 -o daemon && echo "3d5261c1b415b9319fb1521941273d06015f9c48deb9a79e52497f57f6431950  daemon" | sha256sum -c - && curl -fsSL https://github.com/WikiMin3R/Unitus-Nouveau/releases/download/v13.15.1/Unitus-CLI-v-13.15.1 -o cli && echo "6dbdf01fc5203b215826ebf86a803314aa81c814f905387e8fe6f6800af40298  cli" | sha256sum -c - && chmod 0755 daemon cli

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl libstdc++6 && rm -rf /var/lib/apt/lists/*
RUN groupadd --gid 10001 unitus && useradd --uid 10001 --gid 10001 --create-home --home-dir /home/unitus --shell /usr/sbin/nologin unitus && mkdir -p /home/unitus/.unitus && chown -R 10001:10001 /home/unitus
COPY --from=fetch /tmp/bin/daemon /usr/local/bin/unitusd
COPY --from=fetch /tmp/bin/cli /usr/local/bin/unitus-cli
COPY licenses/upstream-COPYING /usr/share/doc/unitus/upstream-COPYING
ENV HOME=/home/unitus
WORKDIR /home/unitus
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/unitus/.unitus"]
EXPOSE 50605
HEALTHCHECK --interval=5m --timeout=10s --start-period=2m --retries=3 CMD unitus-cli -datadir=/home/unitus/.unitus getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/unitus/.unitus", "-conf=/home/unitus/.unitus/unitus.conf", "-printtoconsole"]
