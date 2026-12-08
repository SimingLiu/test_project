# 1. 指定基础镜像（唯一必须有的指令）
FROM public.ecr.aws/docker/library/python:3.14-slim

# 2. 设置容器内的工作目录
WORKDIR /app

# 3. 将当前目录下的代码复制到容器内
COPY . .

# 4. 容器启动时默认执行的命令
CMD ["python", "app.py"]
