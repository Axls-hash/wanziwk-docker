FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Shanghai \
    LANG=C.UTF-8

ARG JAR_URL=https://www.wanziwk.cn/wanzi/wangke-server-1.0.0-encrypted.jar

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openjdk-17-jre-headless \
        mariadb-server \
        mariadb-client \
        redis-server \
        curl \
        ca-certificates \
        tini \
        tzdata \
    && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime \
    && echo $TZ > /etc/timezone \
    && rm -rf /var/lib/apt/lists/*

# 下载实际后端程序（宝塔插件安装时下载的同一个加密 JAR）
RUN mkdir -p /opt/wanziwk \
    && curl -fSL --retry 5 --retry-delay 3 -o /opt/wanziwk/app.jar "$JAR_URL" \
    && test "$(stat -c%s /opt/wanziwk/app.jar)" -gt 1048576

COPY wanzi.sql /opt/wanziwk/wanzi.sql
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh \
    && mkdir -p /data/app /data/mysql /data/redis /data/logs /data/backups

WORKDIR /data/app
EXPOSE 8089
VOLUME ["/data"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
    CMD bash -c 'exec 3<>/dev/tcp/127.0.0.1/${APP_PORT:-8089}' || exit 1

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/docker-entrypoint.sh"]
