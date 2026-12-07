FROM debian:bookworm

# Seed trust for HTTPS before Debian's ca-certificates package is installed.
COPY --from=alpine:3.22 /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
RUN sed -i '/^URIs:/s|http://|https://|g' /etc/apt/sources.list.d/debian.sources \
    && apt-get -o APT::Update::Error-Mode=any update \
    && apt-get install -y ca-certificates nginx openssl wget \
    && rm -rf /var/lib/apt/lists/*

COPY default /etc/nginx/sites-available
RUN openssl req -x509 -newkey rsa:2048 -keyout /etc/ssl/private/nginx.key -out /etc/ssl/certs/nginx.crt -nodes -subj /
CMD ["nginx", "-g", "daemon off;"]
