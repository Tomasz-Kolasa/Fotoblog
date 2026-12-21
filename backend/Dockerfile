# Stage 1: Building the application
FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src

# Copy .csproj files for all referenced projects and restore packages
COPY ["Fotoblog/Fotoblog.csproj", "Fotoblog/"]
COPY ["Fotoblog.BLL/Fotoblog.BLL.csproj", "Fotoblog.BLL/"]
COPY ["Fotoblog.DAL/Fotoblog.DAL.csproj", "Fotoblog.DAL/"]
COPY ["Fotoblog.Utils/Fotoblog.Utils.csproj", "Fotoblog.Utils/"]
RUN dotnet restore "Fotoblog/Fotoblog.csproj"

# Copy the rest of the code and publish
COPY . .
WORKDIR "/src/Fotoblog"
RUN dotnet publish "Fotoblog.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Stage 2: Runtime image
FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .

EXPOSE 5001
ENTRYPOINT ["dotnet", "Fotoblog.dll"]