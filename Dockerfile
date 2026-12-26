FROM dhi.io/debian-base:trixie-dev

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        dnsutils \
        iproute2 \
        iputils-ping \
        jq \
        lsof \
        mtr-tiny \
        net-tools \
        netcat-openbsd \
        openssl \
        procps \
        socat \
        strace \
        tcpdump \
        traceroute \
        vim-tiny \
        wget \
    && rm -rf /var/lib/apt/lists/*

CMD ["/bin/bash"]
