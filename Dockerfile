# 构建阶段：下载依赖并编译
FROM registry.cn-qingdao.aliyuncs.com/from_docker_hub/golang:1.26-alpine-git AS builder

WORKDIR /src
COPY . .

ENV GO111MODULE=on
ENV GOPROXY=https://goproxy.cn,direct
# 私有包（github.com/linketech/microg）必须绕过公共代理与校验库
ENV GOPRIVATE="github.com/dbjtech/*,github.com/linketech/*"
# 下面的 环境变量必须加，否则go mod 会报 terminal prompts disabled 的错
ENV GIT_TERMINAL_PROMPT=1

RUN --mount=type=secret,id=netrc,target=/root/.netrc go mod download
# 静态链接，避免运行阶段缺少动态库
RUN CGO_ENABLED=0 go build -o /src/app .

# 运行阶段：只保留编译产物
FROM registry.cn-qingdao.aliyuncs.com/from_docker_hub/alpine:3.24

WORKDIR /app
COPY --from=builder /src/app /app/app
EXPOSE 18000

CMD ["./app"]
