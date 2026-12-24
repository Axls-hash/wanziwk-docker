#!/bin/bash
set -euo pipefail

APP_HOME=/opt/wanziwk
DATA_DIR=${DATA_DIR:-/data}
APP_DIR="$DATA_DIR/app"
MYSQL_DATA="$DATA_DIR/mysql"
REDIS_DATA="$DATA_DIR/redis"
LOG_DIR="$DATA_DIR/logs"
BACKUP_DIR="$DATA_DIR/backups"
MYSQL_SOCKET=/run/mysqld/mysqld.sock

APP_PORT=${APP_PORT:-8089}
DB_NAME=${DB_NAME:-wanziwk}
DB_USER=${DB_USER:-wanzi}
DB_PASS=${DB_PASS:-wanziwk_change_me}
DB_HOST=${DB_HOST:-127.0.0.1}
DB_PORT=${DB_PORT:-3306}
EMBED_MYSQL=${EMBED_MYSQL:-true}

REDIS_HOST=${REDIS_HOST:-127.0.0.1}
REDIS_PORT=${REDIS_PORT:-6379}
REDIS_PASSWORD=${REDIS_PASSWORD:-}
EMBED_REDIS=${EMBED_REDIS:-true}

FORCE_IMPORT_DB=${FORCE_IMPORT_DB:-false}
JAVA_OPTS=${JAVA_OPTS:--Xms256m -Xmx512m}

if [[ ! "$DB_NAME" =~ ^[A-Za-z0-9_]+$ ]] || [[ ! "$DB_USER" =~ ^[A-Za-z0-9_]+$ ]]; then
    echo "[wanziwk] DB_NAME 和 DB_USER 只能包含字母、数字、下划线" >&2
    exit 1
fi
if [[ ! "$DB_PASS" =~ ^[A-Za-z0-9_.@%+=,:~-]+$ ]]; then
    echo "[wanziwk] DB_PASS 只能包含字母、数字和 _ . @ % + = , : ~ -，不能有空格、引号、反斜杠或 \$" >&2
    exit 1
fi
if [ -n "$REDIS_PASSWORD" ] && [[ ! "$REDIS_PASSWORD" =~ ^[A-Za-z0-9_.@%+=,:~-]+$ ]]; then
    echo "[wanziwk] REDIS_PASSWORD 含有不支持的字符（空格、引号、反斜杠或 \$）" >&2
    exit 1
fi

mkdir -p "$APP_DIR" "$MYSQL_DATA" "$REDIS_DATA" "$LOG_DIR" "$BACKUP_DIR"
chown -R mysql:mysql "$MYSQL_DATA"

# 兼容程序可能写死的宝塔网站路径
mkdir -p /www/wwwroot
ln -sfn "$APP_DIR" /www/wwwroot/wanziwk

mysql_socket_exec() {
    mariadb --protocol=socket --socket="$MYSQL_SOCKET" -uroot "$@"
}

if [ "$EMBED_MYSQL" = "true" ]; then
    echo "[wanziwk] 启动内部 MySQL..."
    mariadb-install-db --user=mysql --datadir="$MYSQL_DATA" \
        --auth-root-authentication-method=normal >/dev/null 2>&1 || true
    mkdir -p /run/mysqld
    chown mysql:mysql /run/mysqld
    mariadbd --user=mysql --datadir="$MYSQL_DATA" \
        --socket="$MYSQL_SOCKET" --pid-file=/run/mysqld/mysqld.pid \
        --bind-address=127.0.0.1 --port="$DB_PORT" \
        --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci \
        --innodb-buffer-pool-size=256M --max-connections=100 \
        --log-error="$LOG_DIR/mysql.log" &
    MYSQL_PID=$!

    for _ in $(seq 1 60); do
        if mariadb-admin --protocol=socket --socket="$MYSQL_SOCKET" -uroot ping >/dev/null 2>&1; then
            break
        fi
        sleep 2
    done
    if ! mariadb-admin --protocol=socket --socket="$MYSQL_SOCKET" -uroot ping >/dev/null 2>&1; then
        echo "[wanziwk] MySQL 启动失败，日志：" >&2
        tail -n 50 "$LOG_DIR/mysql.log" >&2 || true
        exit 1
    fi

    mysql_socket_exec <<SQL
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
ALTER USER '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
ALTER USER '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'127.0.0.1';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
SQL

    TABLE_COUNT=$(mysql_socket_exec -N -s -e \
        "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DB_NAME}'")
    if [ "$TABLE_COUNT" -gt 0 ] && [ "$FORCE_IMPORT_DB" = "true" ]; then
        BACKUP_FILE="$BACKUP_DIR/${DB_NAME}-$(date +%Y%m%d-%H%M%S).sql"
        echo "[wanziwk] 强制重新导入前备份数据库到 $BACKUP_FILE"
        mariadb-dump --protocol=socket --socket="$MYSQL_SOCKET" -uroot "$DB_NAME" > "$BACKUP_FILE"
        TABLE_COUNT=0
    fi
    if [ "$TABLE_COUNT" -eq 0 ]; then
        echo "[wanziwk] 首次导入数据库 wanzi.sql"
        mysql_socket_exec "$DB_NAME" < "$APP_HOME/wanzi.sql"
    fi
else
    echo "[wanziwk] 等待外部 MySQL ${DB_HOST}:${DB_PORT}..."
    for _ in $(seq 1 60); do
        if MYSQL_PWD="$DB_PASS" mariadb --protocol=tcp -h "$DB_HOST" -P "$DB_PORT" \
            -u "$DB_USER" -e 'SELECT 1' >/dev/null 2>&1; then
            break
        fi
        sleep 2
    done
fi

if [ "$EMBED_REDIS" = "true" ]; then
    echo "[wanziwk] 启动 Redis..."
    redis-server --bind 127.0.0.1 --port "$REDIS_PORT" --dir "$REDIS_DATA" \
        --appendonly yes --save 60 1 --daemonize no \
        --logfile "$LOG_DIR/redis.log" &
    REDIS_PID=$!
    for _ in $(seq 1 30); do
        if redis-cli -h 127.0.0.1 -p "$REDIS_PORT" ping 2>/dev/null | grep -q PONG; then
            break
        fi
        sleep 1
    done
fi

REDIS_PASSWORD_YAML="password:"
if [ -n "$REDIS_PASSWORD" ]; then
    REDIS_PASSWORD_YAML="password: \"${REDIS_PASSWORD}\""
fi

cat > "$APP_DIR/application-prod.yml" <<EOF
server:
  port: ${APP_PORT}

spring:
  datasource:
    driver-class-name: com.mysql.cj.jdbc.Driver
    url: jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?useUnicode=true&characterEncoding=utf-8&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
    username: "${DB_USER}"
    password: "${DB_PASS}"
  data:
    redis:
      host: "${REDIS_HOST}"
      port: ${REDIS_PORT}
      ${REDIS_PASSWORD_YAML}
      database: 0

logging:
  level:
    root: INFO
    com.wanzi: INFO
EOF

APP_PID=""
cleanup() {
    local rc=${1:-0}
    trap - TERM INT
    if [ -n "$APP_PID" ] && kill -0 "$APP_PID" 2>/dev/null; then
        kill -TERM "$APP_PID" 2>/dev/null || true
        wait "$APP_PID" 2>/dev/null || true
    fi
    if [ -n "${REDIS_PID:-}" ] && kill -0 "$REDIS_PID" 2>/dev/null; then
        redis-cli -h 127.0.0.1 -p "$REDIS_PORT" shutdown nosave >/dev/null 2>&1 || kill "$REDIS_PID" 2>/dev/null || true
    fi
    if [ -n "${MYSQL_PID:-}" ] && kill -0 "$MYSQL_PID" 2>/dev/null; then
        mariadb-admin --protocol=socket --socket="$MYSQL_SOCKET" -uroot shutdown >/dev/null 2>&1 || \
            kill "$MYSQL_PID" 2>/dev/null || true
    fi
    exit "$rc"
}
trap 'cleanup 143' TERM
trap 'cleanup 130' INT

echo "[wanziwk] 启动 Java 服务：端口 ${APP_PORT}"
cd "$APP_DIR"
java $JAVA_OPTS -Duser.timezone=Asia/Shanghai \
    -javaagent:"$APP_HOME/app.jar" -jar "$APP_HOME/app.jar" \
    --spring.profiles.active=prod --server.port="$APP_PORT" &
APP_PID=$!
set +e
wait "$APP_PID"
RC=$?
set -e
cleanup "$RC"
