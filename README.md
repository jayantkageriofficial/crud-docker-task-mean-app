MEAN CRUD app (MongoDB, Express, Angular 15, Node.js) with Docker, Nginx reverse proxy, and CI/CD workflow for containerized deployment.

## Architecture

- Angular static build served by Nginx on port 80
- Nginx proxies `/api` to the Node/Express backend
- MongoDB runs as a container via Docker Compose

## Local development (non-containerized)

### Backend

```bash
cd backend
npm install
node server.js
```

### Frontend

```bash
cd frontend
npm install
ng serve --port 8081
```

Navigate to `http://localhost:8081/`.
The dev server proxies `/api` to `http://localhost:8080` via [frontend/proxy.conf.json](frontend/proxy.conf.json).

## Containerization

Dockerfiles are in [backend/Dockerfile](backend/Dockerfile) and [frontend/Dockerfile](frontend/Dockerfile). Nginx config is in [frontend/nginx.conf](frontend/nginx.conf).

### Build and run locally with Docker Compose

```bash
copy .env.example .env
```

Update `DOCKERHUB_USERNAME` in `.env`.

```bash
docker compose build
docker compose up -d
```

App will be available at `http://localhost/`.

## Cloud VM setup (Ubuntu on AWS)

1. Create an Ubuntu VM (t2.micro or similar) and open inbound port 80.
2. Install Docker and Docker Compose plugin:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo \
	"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
	$(. /etc/os-release && echo $VERSION_CODENAME) stable" | \
	sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
```

3. Create an app directory and copy compose files:

```bash
sudo mkdir -p /opt/mean-app
sudo chown $USER:$USER /opt/mean-app
```

Copy these files into `/opt/mean-app` on the VM:

- [docker-compose.yml](docker-compose.yml)
- `.env`

4. Run the stack:

```bash
cd /opt/mean-app
docker compose pull
docker compose up -d
```

## CI/CD (GitHub Actions)

Workflow file: [.github/workflows/ci-cd.yml](.github/workflows/ci-cd.yml)

### Required GitHub secrets

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `VM_HOST`
- `VM_USER`
- `VM_SSH_KEY`

On each push to `main`, the workflow builds and pushes updated images and then SSHes into the VM to pull and restart containers.

## Nginx reverse proxy

Nginx runs inside the frontend container and serves the Angular build. It proxies API requests under `/api` to the backend container. The reverse proxy configuration is in [frontend/nginx.conf](frontend/nginx.conf).

## Notes

- Backend reads MongoDB URL from `MONGO_URI` and defaults to `mongodb://localhost:27017/dd_db` if not set.
- Frontend uses a relative API base path, so it works behind the Nginx proxy.
