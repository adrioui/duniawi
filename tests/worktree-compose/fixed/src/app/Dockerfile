FROM docker.io/library/postgres:16-alpine
COPY migrate.sh serve.sh /app/
RUN chmod +x /app/migrate.sh /app/serve.sh
WORKDIR /app
