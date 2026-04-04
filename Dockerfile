# Use Ubuntu as base image
FROM ubuntu:22.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# Install .NET SDK
RUN wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh && \
    chmod +x dotnet-install.sh && \
    ./dotnet-install.sh --version latest && \
    rm dotnet-install.sh

# Set PATH for .NET
ENV PATH="/root/.dotnet:${PATH}"

# Install Node.js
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

# Expose port 5017
EXPOSE 5017

# Set environment to Production and run the application
ENV ASPNETCORE_ENVIRONMENT=Production
CMD ["dotnet", "run", "-c", "Release", "--no-build", "--urls", "http://0.0.0.0:5017"]
