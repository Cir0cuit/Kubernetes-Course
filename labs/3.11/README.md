# Lab files for module 3.11 — Minimal images and Dockerfile hardening

Used by [level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md](../../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md).

| File | Purpose |
|---|---|
| `api-server/main.go`, `go.mod`, `go.sum` | Tiny Go HTTP service (standard library only; `go.sum` is intentionally empty) |
| `api-server/.dockerignore` | Keeps `.git`, keys, `.env` and tarballs out of the build context |
| `api-server/Dockerfile.vulnerable` | Deliberately bad single-stage build (root, full SDK, extra tools, `ADD`) |
| `api-server/Dockerfile.hardened` | Corrected source-guide Solved Lab 9 Part B: multi-stage, distroless `static-debian13:nonroot`, `USER 65532:65532` |
| `api-server-hardened.yaml` | Namespace `supply-chain` (Pod Security `restricted`), Deployment and Service for the hardened image |
| `legacy-api-insecure.yaml` | Deliberately insecure Deployment for Kubesec / KubeLinter / `trivy config`. Scan only, never apply |

Build and run (on your computer):

```bash
cd labs/3.11/api-server
docker build -f Dockerfile.hardened -t api-server:hardened .
kind load docker-image api-server:hardened --name course
kubectl apply -f ../api-server-hardened.yaml
```
