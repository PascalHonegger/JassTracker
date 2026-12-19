FROM node:26-alpine AS build_frontend
COPY --from=ghcr.io/pnpm/pnpm:12-alpine /opt/pnpm /opt/pnpm
RUN for bin in pnpm pn pnpx pnx; do ln -s "/opt/pnpm/$bin" "/usr/local/bin/$bin"; done
COPY ./Frontend /home/node/src
WORKDIR /home/node/src
RUN pnpm i --frozen-lockfile
RUN pnpm build --outDir ./dist

FROM ghcr.io/graalvm/jdk-community:25 AS build_backend
COPY . /home/gradle/src
COPY --from=build_frontend /home/node/src/dist /home/gradle/src/Backend/bootstrap/src/main/resources/static
WORKDIR /home/gradle/src
RUN ./gradlew shadowJar --no-daemon

FROM ghcr.io/graalvm/jdk-community:25
EXPOSE 8080:8080
COPY --from=build_backend /home/gradle/src/Backend/bootstrap/build/libs/*-all.jar /app/jasstracker.jar
ENTRYPOINT ["java","-jar","/app/jasstracker.jar"]
