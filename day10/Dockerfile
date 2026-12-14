FROM mcr.microsoft.com/dotnet/sdk:11.0 AS sdk
WORKDIR /day10
COPY src/IcyExpanse.vbproj src/
COPY tests/IcyExpanse.Tests.vbproj tests/
RUN dotnet restore tests
COPY . .
RUN dotnet build tests --no-restore -c Release

FROM sdk AS publish
RUN dotnet publish src --no-restore -c Release -o /app

FROM mcr.microsoft.com/dotnet/runtime:10.0 AS app
WORKDIR /data
COPY --from=publish /app /app
ENTRYPOINT ["dotnet", "/app/IcyExpanse.dll"]
