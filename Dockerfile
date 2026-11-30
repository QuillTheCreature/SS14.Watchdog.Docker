FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base

RUN apt-get update \
 && apt-get install -y --no-install-recommends wget ca-certificates gnupg \
 && wget https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb -O /tmp/msp.deb \
 && dpkg -i /tmp/msp.deb \
 && rm -f /tmp/msp.deb \
 && apt-get update \
 && apt-get install -y aspnetcore-runtime-9.0 git \
 && rm -rf /var/lib/apt/lists/*

RUN dotnet --list-runtimes


FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /source

RUN git clone https://github.com/space-wizards/SS14.Watchdog.git && cd SS14.Watchdog
RUN dotnet publish -c Release -o /app


FROM base
WORKDIR /data
EXPOSE 5000

COPY --from=build /app /app
RUN chown -R $APP_UID /app

USER $APP_UID
ENTRYPOINT ["/app/SS14.Watchdog"]
