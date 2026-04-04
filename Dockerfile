# Build stage
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS builder

# Install Node.js
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy the entire application
COPY . .

# Build the React app
WORKDIR /app/ClientApp
RUN npm install && npm run build

# Build the .NET application
WORKDIR /app/WebApi
RUN dotnet build -c Release
RUN dotnet publish -c Release -o /app/publish

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:9.0-bookworm-slim

# The official .NET runtime image already includes ICU support
WORKDIR /app

# Copy published application from builder
COPY --from=builder /app/publish .

# Expose port 5017
EXPOSE 5017

# Set environment to Production and run the application
ENV ASPNETCORE_ENVIRONMENT=Production
CMD ["dotnet", "WebApi.dll", "--urls", "http://0.0.0.0:5017"]
