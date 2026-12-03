const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

const VTU_BASE_URL = "https://sandbox.vtu.ng/v1";

app.get("/", (req, res) => {
  res.json({
    success: true,
    name: "AB Data",
    message: "Welcome to AB Data VTU API"
  });
});

app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    server: "online",
    message: "AB Data backend is running"
  });
});

// VTU.ng catalog
app.get("/api/vtu/catalog", async (req, res) => {
  try {
    const secretKey = process.env.VTU_SECRET_KEY;

    if (!secretKey) {
      return res.status(500).json({
        success: false,
        message: "VTU API key is not configured"
      });
    }

    const response = await fetch(`${VTU_BASE_URL}/bills/catalog`, {
      method: "GET",
      headers: {
        "Authorization": `Bearer ${secretKey}`,
        "Accept": "application/json"
      }
    });

    const data = await response.json();

    return res.status(response.status).json(data);
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: "Unable to connect to VTU provider"
    });
  }
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, "0.0.0.0", () => {
  console.log(`AB Data API running on port ${PORT}`);
});
