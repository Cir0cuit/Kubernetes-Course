# Lab 3.12 - tiny demo image that you build, push to a local registry, then sign with cosign.
FROM busybox:1.37
COPY index.html /www/index.html
USER 65534:65534
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
