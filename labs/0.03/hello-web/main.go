// hello-web: a tiny HTTP server used in module 0.03 (Containers).
// It has no dependencies outside the Go standard library.
package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
)

const version = "1.0"

func main() {
	// Configuration comes from environment variables, with defaults.
	greeting := os.Getenv("GREETING")
	if greeting == "" {
		greeting = "Hello"
	}
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	// Inside a container the hostname is the container ID (or the Pod name in Kubernetes).
	hostname, _ := os.Hostname()

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		log.Printf("%s %s from %s", r.Method, r.URL.Path, r.RemoteAddr)
		fmt.Fprintf(w, "%s from %s (version %s)\n", greeting, hostname, version)
	})
	http.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, "ok")
	})

	log.Printf("hello-web %s listening on :%s", version, port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}
