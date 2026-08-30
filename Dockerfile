FROM python:3.10-slim

WORKDIR /app

# Instalar dependencias de ODBC para SQL Server
RUN apt-get update && apt-get install -y \
    unixodbc \
    unixodbc-dev \
    curl \
    gnupg \
    && curl https://packages.microsoft.com/keys/microsoft.asc | apt-key add - \
    && curl https://packages.microsoft.com/config/debian/11/prod.list > /etc/apt/sources.list.d/mssql-release.list \
    && apt-get update \
    && ACCEPT_EULA=Y apt-get install -y msodbcsql17 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY src/ /app/src/

# Variables de Entorno por defecto (serán sobreescritas por docker-compose / .env)
ENV PUSHINTERVALOSEGUNDOS=60
ENV PULLINTERVALOSEGUNDOS=300
ENV OMETAHOST=http://localhost:8585/api
ENV GOBHOST=127.0.0.1
ENV GOBPORT=1434

CMD ["python", "src/main.py"]
