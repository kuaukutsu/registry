FROM ghcr.io/kuaukutsu/agent-skills:perplexity-python3 AS build

# Arguments
ARG UID=10001
ARG WORKDIR="/src"

# Add user
RUN <<EOF
    useradd -u ${UID} -g sudo -s /bin/sh -m node
    sed -i 's/^\([[:space:]]*\)PS1=/\1: # PS1=/' /home/node/.bashrc
EOF

RUN <<EOF
    mkdir -p /home/node/.docker
    chown -R ${UID} /home/node
EOF

FROM build AS agent

USER $UID
WORKDIR $WORKDIR

ENV PATH="/home/node/.local/bin:${PATH}"

# herdr
RUN curl -fsSL https://releases.herdr.dev/app/install.sh | sh

RUN <<EOF
  git config --global user.name "Dmitriy Krivopalov"
  git config --global user.email "dimarik82@gmail.com"
EOF

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
