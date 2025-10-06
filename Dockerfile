# Imagen base para la ejecución
FROM mcr.microsoft.com/dotnet/aspnet:7.0 AS base
WORKDIR /app
EXPOSE 80
EXPOSE 443

# Configuración de la cadena de conexión a la base de datos
ENV DB_CONNECTION_STRING="Data Source=localhost,1433;Initial Catalog=NTwoStyleDB;User ID=sa;Password=YourStrong!Passw0rd;Encrypt=False;"

# Imagen para la compilación
FROM mcr.microsoft.com/dotnet/sdk:7.0 AS build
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
ENTRYPOINT ["dotnet", "APIProcedimientos.dll"]

# Imagen final
FROM mcr.microsoft.com/dotnet/aspnet:7.0 AS final
WORKDIR /app
COPY --from=publish /app/publish .

# 👇 crea la carpeta que tu app espera
RUN mkdir -p /app/uploads

<<<<<<< HEAD
ENTRYPOINT ["dotnet", "APIProcedimientos.dll"]

=======
ENTRYPOINT ["dotnet", "APIProcedimientos.dll"]
>>>>>>> d90e80781f9da4e20f6bd214eea74747c50b6cca
