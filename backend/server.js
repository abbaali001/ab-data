
const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

const VTU_BASE_URL = "https://sandbox.vtu.ng/v1";

async function vtuRequest(endpoint) {
  const secretKey = process.env.VTU_SECRET_KEY;

  if (!secretKey) {
    throw new Error("VTU_SECRET_KEY is not configured");
  }

  const response = await fetch(`${VTU_BASE_URL}${endpoint}`, {
    method: "GET",
    headers: {
      Authorization: `Bearer ${secretKey}`,
      Accept: "application/json"
    }
  });

  const data = await response.json();

  return {
    status: response.status,
    data
  };
}

// Home
app.get("/", (req, res) => {
  res.json({
    success: true,
    name: "AB Data",
    message: "Welcome to AB Data VTU API",
    version: "1.0.0"
  });
});

// Health check
app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    server: "online",
    message: "AB Data backend is running"
  });
});

// Get all VTU services
app.get("/api/vtu/catalog", async (req, res) => {
  try {
    const result = await vtuRequest("/bills/catalog");
    res.status(result.status).json(result.data);
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Unable to retrieve VTU catalog"
    });
  }
});

// Get data plans for a network
app.get("/api/vtu/data-plans", async (req, res) => {
  try {
    const network = String(req.query.network || "mtn").toLowerCase();

    const allowedNetworks = [
      "mtn",
      "glo",
      "airtel",
      "t2mobile",
      "smile"
    ];

    if (!allowedNetworks.includes(network)) {
      return res.status(400).json({
        success: false,
        message: "Unsupported network"
      });
    }

    const result = await vtuRequest(
      `/bills/data-plans?network=${encodeURIComponent(network)}`
    );

    return res.status(result.status).json(result.data);

  } catch (error) {
    return res.status(500).json({
      success: false,
      message: "Unable to retrieve data plans"
    });
  }
});

// Unknown routes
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
