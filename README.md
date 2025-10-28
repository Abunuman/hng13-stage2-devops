# HNG13 DevOps Stage 2 — Blue/Green Deployment with Nginx Upstreams (Auto-Failover + Manual Toggle)

This setup implements a Blue/Green deployment with Nginx as a load balancer.  
When the active app (blue or green) becomes unhealthy, Nginx automatically switches traffic to the standby app.

---

## Setup

**1. Clone the repository**

`git clone https://github.com/Abunuman/hng13-stage2-devops.git`

`cd hng13-stage2-devops`

**2. Build and Push Your Images**

Replace <your-dockerhub-username> with your actual Docker Hub username.

- Build blue image

`docker build -t <your-dockerhub-username>/hng-blue:latest .`

- Push blue image

`docker push <your-dockerhub-username>/hng-blue:latest`

- Tag and push green image

`docker tag <your-dockerhub-username>/hng-blue:latest <your-dockerhub-username>/hng-green:latest`

`docker push <your-dockerhub-username>/hng-green:latest`

**3. Copy Example Environment File**

`cp .env.example .env`

Then edit your .env file to include your own images and release IDs:

BLUE_IMAGE=<your-dockerhub-username>/hng-blue:latest
GREEN_IMAGE=<your-dockerhub-username>/hng-green:latest
RELEASE_ID_BLUE=v1
RELEASE_ID_GREEN=v2
ACTIVE_POOL=<active-pool>
PORT=3000

**4. Start the Services**

`docker-compose up -d`

**5. Verify Baseline (Blue Active)**

`curl -i http://localhost:8080/version`

You should see:

HTTP/1.1 200 OK
Server: nginx/1.25.5
X-Powered-By: Express
X-App-Pool: blue
X-Release-Id: <release id in .env>

**6. Induce Chaos on Blue**

`curl -X POST "http://localhost:8081/chaos/start?mode=error"`

**7. Observe Auto-Failover**

Run this loop to watch requests automatically switch to the green app:

`for i in $(seq 1 30); do curl -s -D - http://localhost:8080/version -o /dev/null | sed -n '1,10p'; sleep 0.3; done`

You should see the header X-App-Pool change from blue to green while all responses remain 200 OK.

HTTP/1.1 200 OK
Server: nginx/1.25.5
X-Powered-By: Express
X-App-Pool: green
X-Release-Id: <release id in .env>

**8. Stop Chaos**

`curl -X POST "http://localhost:8081/chaos/stop"`

## Expected Behavior

- Blue app handles traffic initially.

- When chaos mode starts, Nginx automatically routes to Green.

- When chaos stops, Blue can be toggled back manually.
