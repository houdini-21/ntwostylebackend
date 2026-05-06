# Imagen base para la ejecución
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base
WORKDIR /app
EXPOSE 8080

# Configuración de la cadena de conexión a la base de datos
ENV DB_CONNECTION_STRING="Data Source=sqlserver,1433;Initial Catalog=NTwoStyleDB;User ID=sa;Password=YourStrong!Passw0rd;Encrypt=False;"
ENV ASPNETCORE_URLS="http://0.0.0.0:8080"

# Optimización de memoria para entornos con recursos limitados
ENV DOTNET_RUNNING_IN_CONTAINER=true
ENV DOTNET_gcServer=0
ENV DOTNET_GCHeapHardLimitPercent=20

# Imagen para la compilación
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src
COPY ["APIProcedimientos.csproj", "."]
RUN dotnet restore "./APIProcedimientos.csproj"
COPY . .
WORKDIR "/src/."
RUN dotnet build "./APIProcedimientos.csproj" -c $BUILD_CONFIGURATION -o /app/build

# Imagen para la publicación
FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "./APIProcedimientos.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

# Imagen final para producción
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .

# 👇 crea la carpeta que tu app espera
RUN mkdir -p /app/uploads
ENTRYPOINT ["dotnet", "APIProcedimientos.dll"]
