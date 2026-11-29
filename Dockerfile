FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Jakarta

RUN apt-get update && apt-get install -y --no-install-recommends \
    xfce4 \
    xfce4-goodies \
    tigervnc-standalone-server \
    tigervnc-common \
    novnc \
    websockify \
    dbus-x11 \
    x11-utils \
    x11-xserver-utils \
    x11-apps \
    xterm \
    sudo \
    vim \
    net-tools \
    curl \
    wget \
    git \
    tzdata \
    firefox \
    && rm -rf /var/lib/apt/lists/*

RUN touch /root/.Xauthority && \
    mkdir -p /root/.vnc

RUN printf '#!/bin/bash\n\
unset SESSION_MANAGER\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
exec dbus-launch --exit-with-session startxfce4\n' > /root/.vnc/xstartup && \
    chmod +x /root/.vnc/xstartup

EXPOSE 6080

CMD bash -c '\
    rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 && \
    vncserver :1 \
        -localhost yes \
        -SecurityTypes None \
        -geometry 1024x768 \
        -depth 24 && \
    exec websockify \
        --web /usr/share/novnc/ \
        0.0.0.0:${PORT:-6080} \
        localhost:5901 \
'
