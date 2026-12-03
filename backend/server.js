
const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

// Home route
app.get("/", (req, res) => {
  res.status(200).json({
    success: true,
    name: "AB Data",
    message: "Welcome to AB Data VTU API",
    version: "1.0.0"
  });
});

// Health check
app.get("/api/health", (req, res) => {
  res.status(200).json({
    success: true,
    server: "online",
    message: "AB Data backend is running"
  });
});

// App information
app.get("/api/info", (req, res) => {
  res.status(200).json({
    app: "AB Data",
    services: [
      "Data",
      "Airtime",
      "Wallet",
      "Cable TV",
      "Electricity"
    ]
  });
});

// Unknown route
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "API route not found"
  });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, "0.0.0.0", () => {
  console.log(`AB Data API running on port ${PORT}`);
});
