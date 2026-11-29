FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Jakarta
ENV VNC_PASSWORD=password123

RUN apt-get update && apt-get install -y --no-install-recommends \
    xfce4 \
    xfce4-goodies \
    tigervnc-standalone-server \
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
xrdb $HOME/.Xresources\n\
startxfce4 &\n' > /root/.vnc/xstartup && \
    chmod +x /root/.vnc/xstartup

EXPOSE 6080

CMD bash -c '\
    rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 && \
    echo "$VNC_PASSWORD" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd && \
    vncserver :1 \
        -localhost yes \
        -geometry 1024x768 \
        -depth 24 && \
    websockify \
        --web /usr/share/novnc/ \
        ${PORT:-6080} \
        localhost:5901 \
'
