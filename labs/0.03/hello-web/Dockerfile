# ---- Stage 1: build ----------------------------------------------------
# A full Go toolchain. Nothing from this stage ships unless we copy it out.
FROM golang:1.27-alpine3.24 AS build
WORKDIR /src
COPY go.mod ./
COPY main.go ./
# CGO_ENABLED=0 gives a static binary that needs no C library at runtime.
# -trimpath and -ldflags "-s -w" drop local paths and debug symbols (smaller binary).
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /out/hello-web .

# ---- Stage 2: run ------------------------------------------------------
# distroless/static: CA certificates, /etc/passwd, tzdata and nothing else.
# No shell, no package manager. The :nonroot tag runs as UID 65532.
FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /out/hello-web /hello-web
# Repeat the non-root user explicitly so anyone reading the file sees it.
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/hello-web"]
