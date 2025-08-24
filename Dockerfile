FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

RUN apt-get update \
    && apt-get --yes upgrade

RUN apt-get install --yes python3 python3-pip \
    htop tree unzip ca-certificates iotop strace ltrace lsof openssl \
    bind9-dnsutils iproute2 nmap curl tcpdump iputils-ping mtr iperf3 whois net-tools \
    bridge-utils git neovim jq \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" \
    && chmod +x kubectl \
    && mv kubectl /usr/local/bin/

RUN curl -LO https://github.com/derailed/k9s/releases/latest/download/k9s_linux_amd64.deb \
    && dpkg -i ./k9s_linux_amd64.deb \
    && rm k9s_linux_amd64.deb

RUN useradd -m -s /bin/bash user \
    && usermod -aG sudo user \
    && echo "user ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN set -x; cd "$(mktemp -d)" \
    && curl -LO "https://github.com/kubernetes-sigs/krew/releases/latest/download/krew-linux_amd64.tar.gz" && \
    tar zxvf "krew-linux_amd64.tar.gz" && \
    mv ./krew-linux_amd64 /usr/local/bin/kubectl-krew

USER user

RUN echo 'alias ll="ls -la"' >> /home/user/.bashrc \
    && echo 'alias k="kubectl"' >> /home/user/.bashrc

RUN kubectl krew install tree

CMD ["sleep", "infinity"]

LABEL org.opencontainers.image.title="OCI Sandbox"
LABEL org.opencontainers.image.description="Ubuntu-based image with network and system testing tools"
LABEL org.opencontainers.image.source="https://github.com/sgodunov/oci-sandbox"
LABEL org.opencontainers.image.licenses="Apache-2.0"
