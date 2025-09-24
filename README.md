# Microservices App (NGINX + Compose)
- Start: `docker compose up -d --build`
- Open: http://localhost , http://localhost/api/health , http://localhost:8080 (cAdvisor)
- Scale: `docker compose up -d --scale api=5`
- Tests: `bash scripts/test-scaling.sh` and `bash scripts/test-resilience.sh`
- Optional Swarm: see Implementation C.
