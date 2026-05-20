FROM eclipse-temurin:17-jdk-jammy AS build

RUN apt-get update \
	&& apt-get install -y --no-install-recommends git \
	&& rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .
RUN ./gradlew --no-daemon :client:shadowJar -x test

FROM eclipse-temurin:17-jre-jammy

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		ca-certificates \
		fluxbox \
		fonts-dejavu \
		fonts-liberation \
		libasound2 \
		libxcomposite1 \
		libxcursor1 \
		libxdamage1 \
		libxext6 \
		libxfixes3 \
		libxi6 \
		libxinerama1 \
		libxrandr2 \
		libxrender1 \
		libxss1 \
			libxtst6 \
			novnc \
			websockify \
			x11vnc \
			xdg-utils \
			xvfb \
	&& rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 1000 runelite \
	&& mkdir -p /app /opt/runelite-novnc /home/runelite/.runelite \
	&& cp -R /usr/share/novnc/. /opt/runelite-novnc/ \
	&& chown -R runelite:runelite /app /opt/runelite-novnc /home/runelite

WORKDIR /app
COPY --from=build /src/runelite-client/build/libs/client-*-shaded.jar /app/runelite.jar
COPY web/entrypoint.sh /usr/local/bin/runelite-web
COPY web/index.html /opt/runelite-novnc/index.html

RUN chmod +x /usr/local/bin/runelite-web \
	&& chown runelite:runelite /app/runelite.jar /usr/local/bin/runelite-web /opt/runelite-novnc/index.html

USER runelite

ENV DISPLAY=:99 \
	SCREEN_WIDTH=1280 \
	SCREEN_HEIGHT=800 \
	SCREEN_DEPTH=24 \
	VNC_PORT=5900 \
	WEB_PORT=6080 \
	RUNELITE_ARGS="--safe-mode --noupdate" \
	JAVA_ARGS="-Dsun.java2d.xrender=false"

EXPOSE 6080
VOLUME ["/home/runelite/.runelite"]

ENTRYPOINT ["runelite-web"]
