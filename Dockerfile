FROM python:3.12-alpine
# rclone is the backup engine; openssh-client for rclone sftp remotes.
RUN apk add --no-cache rclone openssh-client \
 && adduser -D -h /app kirra
WORKDIR /app
COPY app.py config.example.json ./
COPY assets ./assets
RUN chown -R kirra:kirra /app
USER kirra
EXPOSE 8766
# Mount config + data:
#   -v ./config.json:/app/config.json
#   -v /path/to/source:/data/source:ro -v /path/to/backup:/data/backup
CMD ["python3", "app.py", "--port", "8766"]
