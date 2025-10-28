const express = require("express");
const app = express();
const port = process.env.PORT || 3000;

const releaseId = process.env.RELEASE_ID || "v1";
const appPool = process.env.APP_POOL || "blue";
let chaosMode = false;

app.get("/", (req, res) => {
  res.send(`Hello from ${appPool} app!`);
});

app.get("/healthz", (req, res) => {
  if (chaosMode) return res.status(500).send("Unhealthy");
  res.status(200).send("OK");
});

app.get("/version", (req, res) => {
  if (chaosMode) return res.status(500).send("Chaos active");
  res.setHeader("X-App-Pool", appPool);
  res.setHeader("X-Release-Id", releaseId);
  res.status(200).json({
    version: releaseId,
    pool: appPool,
  });
});

// Optional: Chaos toggles for testing failover
app.post("/chaos/start", (req, res) => {
  chaosMode = true;
  res.send("Chaos started");
});

app.post("/chaos/stop", (req, res) => {
  chaosMode = false;
  res.send("Chaos stopped");
});

app.listen(port, () => {
  console.log(`App ${appPool} running on port ${port}`);
});
