
const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

const VTU_BASE_URL = "https://sandbox.vtu.ng/v1";

const allowedNetworks = [
  "mtn",
  "glo",
  "airtel",
  "t2mobile",
  "smile"
];

async function vtuRequest(endpoint, options = {}) {
  const secretKey = process.env.VTU_SECRET_KEY;

  if (!secretKey) {
    throw new Error("VTU_SECRET_KEY is not configured");
  }

  const headers = {
    Authorization: `Bearer ${secretKey}`,
    Accept: "application/json"
  };

  if (options.body) {
    headers["Content-Type"] = "application/json";
  }

  if (options.idempotencyKey) {
    headers["Idempotency-Key"] = options.idempotencyKey;
  }

  const response = await fetch(`${VTU_BASE_URL}${endpoint}`, {
    method: options.method || "GET",
    headers,
    body: options.body ? JSON.stringify(options.body) : undefined
  });

  const responseText = await response.text();

  let data;

  try {
    data = JSON.parse(responseText);
  } catch {
    data = { message: responseText };
  }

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
    return res.status(result.status).json(result.data);
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: "Unable to retrieve VTU catalog"
    });
  }
});

// Get data plans
app.get("/api/vtu/data-plans", async (req, res) => {
  try {
    const network = String(req.query.network || "mtn").toLowerCase();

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

// Purchase data
app.post("/api/vtu/purchase-data", async (req, res) => {
  try {
    const network = String(req.body.network || "").toLowerCase();
    const phone = String(req.body.phone || "").trim();
    const variationCode = String(
      req.body.variation_code || ""
    ).trim();

    const idempotencyKey = String(
      req.body.idempotencyKey || ""
    ).trim();

    if (!allowedNetworks.includes(network)) {
      return res.status(400).json({
        success: false,
        message: "Invalid network"
      });
    }

    if (!/^\+?[0-9]{10,14}$/.test(phone)) {
      return res.status(400).json({
        success: false,
        message: "Enter a valid phone number"
      });
    }

    if (!variationCode) {
      return res.status(400).json({
        success: false,
        message: "Select a data plan"
      });
    }

    if (idempotencyKey.length < 16 ||
        idempotencyKey.length > 128) {
      return res.status(400).json({
        success: false,
        message: "A valid unique idempotencyKey is required"
      });
    }

    const result = await vtuRequest("/bills/data", {
      method: "POST",
      idempotencyKey,
      body: {
        network,
        phone,
        variation_code: variationCode
      }
    });

    return res.status(result.status).json(result.data);

  } catch (error) {
    return res.status(500).json({
      success: false,
      message: "Unable to process data purchase"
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
