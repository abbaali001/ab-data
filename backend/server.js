
const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
  res.json({
    app: "AB Data",
    status: "Backend is running successfully"
  });
});

app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    message: "AB Data API is working"
  });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`AB Data server running on port ${PORT}`);
});
