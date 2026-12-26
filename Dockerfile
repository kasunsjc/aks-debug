FROM alpine:3.24

RUN apk upgrade --no-cache \
    && apk add --no-cache \
        bash \
        bind-tools \
        ca-certificates \
        curl \
        iproute2 \
        iputils-ping \
        jq \
        lsof \
        mtr \
        net-tools \
        netcat-openbsd \
        openssl \
        procps-ng \
        socat \
        strace \
        tcpdump \
        traceroute \
        vim \
        wget \
    && ln -sf vim /usr/bin/vi

CMD ["/bin/bash"]
