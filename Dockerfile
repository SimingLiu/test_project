# 1. 指定基础镜像（唯一必须有的指令）
FROM registry.cn-qingdao.aliyuncs.com/from_docker_hub/python:3.13-alpine

# 2. 设置容器内的工作目录
WORKDIR /app

# 3. 将当前目录下的代码复制到容器内
COPY . .

# 4. 容器启动时默认执行的命令
CMD ["python", "app.py"]
