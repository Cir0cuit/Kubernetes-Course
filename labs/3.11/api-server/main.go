// api-server: a tiny HTTP service used in module 3.11 (minimal images and Dockerfile hardening).
// It uses only the Go standard library, so it compiles to one static binary with CGO_ENABLED=0.
package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
)

func main() {
	mux := http.NewServeMux()

	// GET / reports which user and group the process runs as, so you can prove the image is non-root.
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		host, _ := os.Hostname()
		fmt.Fprintf(w, "api-server on %s running as uid=%d gid=%d\n", host, os.Getuid(), os.Getgid())
	})

	// GET /healthz is used by the liveness and readiness probes.
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, "ok")
	})

	// 8080 is above 1024, so a non-root process can bind it without extra capabilities.
	addr := ":8080"
	log.Printf("api-server listening on %s", addr)
	log.Fatal(http.ListenAndServe(addr, mux))
}
