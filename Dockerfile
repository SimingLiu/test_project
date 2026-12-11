# 1. 指定基础镜像（唯一必须有的指令）
FROM registry.cn-qingdao.aliyuncs.com/from_docker_hub/golang:1.26-alpine-git

# 2. 将当前目录下的代码复制到容器内
COPY . .

ENV GO111MODULE=on
ENV GOPROXY=https://goproxy.cn,direct
# 私有包（github.com/linketech/microg/v4）必须绕过公共代理与校验库，与 wcg-gateway / hive-eventer 口径一致
ENV GOPRIVATE="github.com/dbjtech/*,github.com/linketech/*"

# 4. 容器启动时默认执行的命令
RUN --mount=type=secret,id=netrc,target=/root/.netrc go mod download
RUN go buld -o app .
