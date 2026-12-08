FROM docker.io/library/debian:trixie-backports
LABEL maintainer="M. Edward (Ed) Borasky <znmeb@algocompsynth.com>"

ARG ADMIN_USER=$ADMIN_USER
ARG ADMIN_PASSWD=$ADMIN_PASSWD
ARG ADMIN_FULLNAME=$ADMIN_FULLNAME
ARG ADMIN_HOME="/home/${ADMIN_USER}"
ARG ADMIN_LOGFILES="${ADMIN_HOME}/Logfiles"
ARG ADMIN_PROJECTS="${ADMIN_HOME}/Projects"
ARG ADMIN_LOCALBIN="${ADMIN_HOME}/.local/bin"

ARG TIME_ZONE=$TIME_ZONE
RUN ln -sf /usr/share/zoneinfo/$TIME_ZONE /etc/localtime

# some scripts won't work without 'sudo'
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq \
  && apt-get install -qqy \
  sudo \
  > bootstrap.log 2>&1
RUN nvidia-smi || true

# create the admin user
RUN useradd \
    --comment "$ADMIN_FULLNAME" \
    --home-dir $ADMIN_HOME \
    --groups adm,sudo \
    --create-home \
    --shell /bin/bash \
    --user-group \
  $ADMIN_USER && \
  echo "${ADMIN_USER}:${ADMIN_PASSWD}" | chpasswd
RUN echo "%sudo ALL=(ALL:ALL) NOPASSWD: ALL" | tee /etc/sudoers.d/sudo-group && \
  chmod go-rwx /etc/sudoers.d/sudo-group

RUN mkdir -p $ADMIN_PROJECTS $ADMIN_LOGFILES $ADMIN_LOCALBIN && \
    chown -R "${ADMIN_USER}:${ADMIN_USER}" $ADMIN_HOME && \
    mkdir -p /home/linuxbrew/.linuxbrew/ && \
    chown -R "${ADMIN_USER}:${ADMIN_USER}" /home/linuxbrew/.linuxbrew/
COPY --parents --chown=$ADMIN_USER:$ADMIN_USER installers $ADMIN_HOME/

WORKDIR $ADMIN_HOME/installers
RUN ./1-root-scripts.sh

RUN mkdir --parents /home/linuxbrew/.linuxbrew \
  && chown -R $ADMIN_USER:$ADMIN_USER /home/linuxbrew
USER $ADMIN_USER
ARG USER=$ADMIN_USER
RUN ./2-user-scripts.sh

USER root
WORKDIR /

CMD /sbin/init
