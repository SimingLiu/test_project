# 1. 指定基础镜像（唯一必须有的指令）
FROM registry.cn-qingdao.aliyuncs.com/from_docker_hub/golang:1.26-alpine-git

# 2. 将当前目录下的代码复制到容器内
COPY . .

ENV GO111MODULE=on
ENV GOPROXY=https://goproxy.cn,direct
# 私有包（github.com/linketech/microg）必须绕过公共代理与校验库
ENV GOPRIVATE="github.com/dbjtech/*,github.com/linketech/*"
# 下面的 环境变量必须加，否则go mod 会报 terminal prompts disabled 的错
ENV GIT_TERMINAL_PROMPT=1

# 4. 容器启动时默认执行的命令
RUN --mount=type=secret,id=netrc,target=/root/.netrc go mod download
RUN go buld -o app .
