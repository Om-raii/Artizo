const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");
require("dotenv").config();

const fs = require("fs");
const path = require("path");

const app = express();

// Ensure uploads directory exists at the Railway volume mount path
const uploadDir = "/app/uploads";
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// 🔥 VERY IMPORTANT
app.use(cors({
  origin: "*",
  methods: ["GET", "POST", "PUT", "DELETE"],
  allowedHeaders: ["Content-Type", "Authorization"]
}));

app.use(express.json());
app.use("/uploads", express.static("/app/uploads"));

app.use("/api/auth", require("./routes/authRoutes"));
app.use("/api/users", require("./routes/userRoutes"));
app.use("/api/admin", require("./routes/adminRoutes"));
app.use("/api/services", require("./routes/serviceRoutes"));
app.use("/api/bookings", require("./routes/bookingRoutes"));


// 🔌 MONGODB CONNECTION SETTINGS
// The connection string is pulled from the .env file for security
mongoose
  .connect(process.env.MONGO_URI)
  .then(() => {
    console.log("-----------------------------------------");
    console.log("✅  DATABASE STATUS: MongoDB Connected!");
    console.log(`📂  DATABASE NAME:   ${mongoose.connection.name}`);
    console.log(`🌐  CONNECTION URI:  ${process.env.MONGO_URI}`);
    console.log("-----------------------------------------");
  })
  .catch((err) => {
    console.log("❌  DATABASE ERROR: Connection Failed!");
    console.log(err);
  });

// Health check endpoint for Railway deployment monitoring
app.get("/health", (req, res) => res.status(200).json({ status: "ok" }));

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
