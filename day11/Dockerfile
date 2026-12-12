FROM debian:trixie-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends dosbox ca-certificates curl unzip \
 && rm -rf /var/lib/apt/lists/*

# Borland gave Turbo Pascal 5.5 away as "antique software"; the compiler and its units are all we need.
RUN curl -fsSL -o /tmp/tp55.zip https://altd.embarcadero.com/download/museum/tp55.zip \
 && echo "a04ff65555f88cd7714a11362c6f625f254932679ad5623b207015893ef638b6  /tmp/tp55.zip" | sha256sum -c - \
 && mkdir -p /opt/tp \
 && unzip -j /tmp/tp55.zip Disk1/TPC.EXE Disk1/TURBO.TPL -d /opt/tp \
 && rm /tmp/tp55.zip

COPY dosbox.conf dos.sh /opt/
ENV SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
ENTRYPOINT ["/opt/dos.sh"]
