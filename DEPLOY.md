# 部署说明

本项目是一个 Go HTTP 服务，容器内监听端口固定为 `18000`（代码中的 `PORT` 常量）。

## 镜像构成

Dockerfile 采用两阶段构建：

- 构建阶段：`registry.cn-qingdao.aliyuncs.com/from_docker_hub/golang:1.26-alpine-git`，下载依赖并编译出静态二进制 `/src/app`（`CGO_ENABLED=0`）。
- 运行阶段：`registry.cn-qingdao.aliyuncs.com/from_docker_hub/alpine:3.24`，只把二进制复制到 `/app/app` 并运行。

最终镜像不含 Go 工具链、源码和依赖缓存，也不需要 `.netrc`。容器内 `/app` 是工作目录，服务日志会写到 `/app/app.log`，容器重建后不保留。

## 前置条件

- Docker Engine 20.10+，且启用 BuildKit（构建阶段的 `RUN --mount=type=secret` 依赖它）
- Docker Compose v2（命令为 `docker compose`，不是旧版 `docker-compose`）
- 能拉取 `github.com/linketech/microg/v5` 的 GitHub 访问令牌；私有模块凭据只在构建阶段使用，不进入运行镜像
- 能访问 `registry.cn-qingdao.aliyuncs.com` 和 `goproxy.cn`

## 1. 准备构建凭据

在项目根目录创建 `.netrc`：

```text
machine github.com
login <GitHub 用户名>
password <个人访问令牌>
```

`.dockerignore` 已将其排除，它只作为构建密钥挂载，不会写进镜像。当前 `.gitignore` 尚未忽略 `.netrc`，提交时不要执行 `git add .` 把凭据带进去。

如果令牌放在别处，可修改 `docker-compose.yml` 底部的 `secrets.netrc.file` 指向实际路径。

## 2. 构建并启动

```bash
docker compose up -d --build
```

首次构建会挂载 `.netrc` 拉取私有模块；之后代码没变时可直接 `docker compose up -d`。

改动 `main.go`、`go.mod` 或 Dockerfile 后必须带 `--build` 重新构建：运行镜像里没有 Go 工具链，无法在容器内编译。

## 3. 验证

```bash
curl http://127.0.0.1:18000/
curl http://127.0.0.1:18000/health
docker compose logs -f app
```

首页响应示例：`Hello, World! 这是首页。Go 版本: go1.26.x`
启动日志示例：`服务已启动，正在监听端口 18000... Go 版本: go1.26.x`

版本号来自 `runtime.Version()`，显示的是编译时的 Go 版本（构建阶段用 `golang:1.26-alpine-git`）；最终运行镜像是 `alpine:3.24`，不含 Go 工具链，所以这个版本可能与本机不同。

## 4. 常用操作

```bash
docker compose ps              # 查看状态
docker compose restart app     # 重启服务
docker compose down            # 停止并移除容器
```

## 5. 修改宿主机端口

容器内端口由代码常量固定为 `18000`。宿主机 `18000` 被占用时，只改 `docker-compose.yml` 中 `ports` 的左侧：

```yaml
ports:
  - "18080:18000"
```

然后执行 `docker compose up -d`，访问 `http://127.0.0.1:18080/`。

## 6. 故障排查

- 构建报 `terminal prompts disabled` 或 401：检查 `.netrc` 是否包含 `machine github.com`，令牌是否有效。
- 构建报 `unknown mount type "secret"`：Docker 版本过旧或 BuildKit 未启用，升级 Docker 或设置 `DOCKER_BUILDKIT=1`。
- 容器反复退出：先看 `docker compose logs app`，确认镜像是按当前 Dockerfile 重建过（`--build`）。
- 容器内找不到 `go` 命令是正常现象：运行阶段是纯 alpine，只有 `/app/app`，编译请在宿主机完成。
