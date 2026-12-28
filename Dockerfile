# syntax=docker/dockerfile:1
FROM ubuntu:26.04

ARG DEBIAN_FRONTEND=noninteractive
ARG PYTHON_VERSION=3.10.22

# 更新软件包列表并安装基本工具和 Python 编译依赖
RUN apt-get update && apt-get install -y \
    sudo \
    git \
    openssh-client \
    openssh-server \
    vim \
    wget \
    build-essential \
    libncurses-dev \
    libssl-dev \
    libsqlite3-dev \
    tk-dev \
    libgdbm-dev \
    libc6-dev \
    libbz2-dev \
    libffi-dev \
    zlib1g-dev \
    xz-utils \
    liblzma-dev \
    libreadline-dev \
    ca-certificates \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 下载并编译 Python 3.10.22
WORKDIR /tmp
RUN wget -q "https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz" \
    && tar -xf "Python-${PYTHON_VERSION}.tgz" \
    && cd "Python-${PYTHON_VERSION}" \
    && ./configure --enable-optimizations \
    && make -j"$(nproc)" \
    && make altinstall \
    && cd .. \
    && rm -rf "Python-${PYTHON_VERSION}" "Python-${PYTHON_VERSION}.tgz"

# 创建 python 和 pip 软链接
RUN ln -sf /usr/local/bin/python3.10 /usr/local/bin/python3 \
    && ln -sf /usr/local/bin/python3.10 /usr/local/bin/python \
    && ln -sf /usr/local/bin/pip3.10 /usr/local/bin/pip3 \
    && ln -sf /usr/local/bin/pip3.10 /usr/local/bin/pip

# 升级 pip
RUN python3.10 -m pip install --upgrade pip

# 配置 SSH 服务
RUN mkdir -p /var/run/sshd

# 设置 root 用户密码
RUN echo 'root:123456' | chpasswd

# 允许 root 通过 SSH 密码登录
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# 设置工作目录并暴露 SSH 端口
WORKDIR /app
EXPOSE 22

# 启动 SSH 服务
CMD ["/usr/sbin/sshd", "-D"]
