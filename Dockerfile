# 1. 指定基础镜像（唯一必须有的指令）
FROM registry.cn-qingdao.aliyuncs.com/from_docker_hub/golang:1.26-alpine

# 2. 将当前目录下的代码复制到容器内
COPY . .

# 4. 容器启动时默认执行的命令
RUN --mount=type=secret,id=netrc,target=/root/.netrc go mod download
RUN go buld -o app .
