# 丸子网课 Docker 版

这是把原宝塔插件里的程序重新打包成 Docker 镜像，不是重新编译源码：真实后端仍是
`wangke-server-1.0.0-encrypted.jar`（加密 JAR，由作者服务器提供）。

## 最省事：用 GitHub 自动构建（不用自己装 Docker）

项目里已经带了 `.github/workflows/docker.yml`，推到 GitHub 后会自动构建并推送到
GitHub Container Registry（GHCR）。

1. 在 GitHub 新建一个仓库（公开/私有都可以）。
2. 把 `wanziwk-docker` 里的**所有文件**上传到仓库根目录，确保有
   `Dockerfile`、`wanzi.sql`、`docker-entrypoint.sh` 和 `.github/workflows/docker.yml`。
3. 推送到 `main` 或 `master` 分支后，打开仓库的 **Actions** 页面，等待
   “Build and push Docker image” 跑完；也可以点 **Run workflow** 手动触发。
4. 构建完成后，镜像地址是：

   ```text
   ghcr.io/<GitHub用户名小写>/<仓库名小写>:latest
   ```

5. 如果你要用 Altare 拉取，建议先把这个包设为公开：
   打开 GitHub 个人主页的 **Packages** 页（或 **Settings → Packages**）→ 找到对应镜像包 →
   **Package settings** → **Change visibility** → **Public**。私有包需要在 Altare 里配置镜像仓库登录信息。
   如果推送时提示权限不足，去仓库 **Settings → Actions → General → Workflow permissions**，
   勾选 **Read and write permissions** 后重新运行。
6. 在 Altare 新建 **Docker App**：Image 填上面的镜像地址，端口 `8089`，
   Data folder `/data`，变量加 `DB_PASS`（换成强密码），启动命令留空。

之后每次修改了 `Dockerfile` 或 JAR 下载地址，推送到 GitHub 就会自动生成新镜像；
Altare 重新部署时拉取 `latest` 即可。

## 两种本地用法

### 1. 单容器（适合 Altare 这类只能暴露一个端口的容器平台）

镜像内同时跑 MySQL、Redis、Java，数据都在 `/data`。

```bash
docker build -t wanziwk:1.1.1 .
docker run -d --name wanziwk \
  -p 8089:8089 \
  -v wanziwk-data:/data \
  -e DB_PASS='换成你的数据库密码' \
  -e JAVA_OPTS='-Xms256m -Xmx1024m' \
  wanziwk:1.1.1
```

访问 `http://服务器IP:8089`。后台初始账号是 `admin`，初始密码是 `admin123`，
登录后请立即修改。

Altare 控制台建应用时：选择自定义镜像（把上面 build 的镜像推到可用的镜像仓库）、
内部端口填 `8089`、持久化目录填 `/data`、设置 `DB_PASS` 等环境变量；
如果只给一个公网端口，就直接映射 8089，域名/HTTPS 用平台自带反代或 Cloudflare Tunnel。

### 2. 多容器（有 Docker Compose 的平台）

`docker-compose.yml` 里是 app + MySQL 8 + Redis 7，数据库由 MySQL 容器首次启动时导入。

```bash
# 先修改 docker-compose.yml 里的所有默认密码
docker compose up -d --build
```

## 环境变量

| 变量 | 默认值 | 说明 |
|---|---|---|
| `APP_PORT` | `8089` | 应用监听端口 |
| `DB_NAME` | `wanziwk` | 数据库名 |
| `DB_USER` | `wanzi` | 数据库用户 |
| `DB_PASS` | `wanziwk_change_me` | 数据库密码，务必修改 |
| `DB_HOST` / `DB_PORT` | `127.0.0.1` / `3306` | 单容器默认用内部 MySQL |
| `EMBED_MYSQL` | `true` | `false` 表示连接外部 MySQL，不启动内部 MySQL |
| `REDIS_HOST` / `REDIS_PORT` | `127.0.0.1` / `6379` | Redis 地址 |
| `REDIS_PASSWORD` | 空 | Redis 密码，单容器内部 Redis 默认无密码 |
| `EMBED_REDIS` | `true` | `false` 表示连接外部 Redis |
| `FORCE_IMPORT_DB` | `false` | `true` 时备份后重新导入 `wanzi.sql`（会清空现有业务表） |
| `JAVA_OPTS` | `-Xms256m -Xmx512m` | JVM 内存，4GB 容器建议 `-Xmx1024m` 左右 |

`DB_PASS` / `REDIS_PASSWORD` 不要含空格、引号、反斜杠或 `$`；这是为了安全写入配置文件。

## 注意

- 首次启动要初始化 MySQL 并导入 18 张表，需要等 1～2 分钟。
- 单容器方案里数据都在 `/data`：`mysql/`、`redis/`、`app/`（含上传文件和配置）、`backups/`。
  备份时整目录打包即可；`docker compose` 方案用 volume。
- JAR 是加密发行版，无法确认内部实现或做二次开发；镜像只是省去宝塔和 systemd 依赖。
- Altare 免费容器资源有限，MySQL + Redis + JVM 同时跑建议至少确认有 2～3GB 可用内存。
