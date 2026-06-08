const express = require("express");
const router = express.Router();
const { protect } = require("../middleware/authMiddleware");
const { getMe, updateProfile, uploadDocs, switchRole, becomeProvider } = require("../controllers/userController");
const multer = require("multer");
const path = require("path");

// Multer Storage Configuration
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, "/app/uploads");
  },
  filename: function (req, file, cb) {
    cb(null, `${req.user.id}-${Date.now()}${path.extname(file.originalname)}`);
  }
});

const upload = multer({ storage });

router.get("/me", protect, getMe);
router.put("/update", protect, updateProfile);
router.post("/upload-docs", protect, upload.fields([
  { name: 'profilePicture', maxCount: 1 },
  { name: 'cnicFront', maxCount: 1 },
  { name: 'cnicBack', maxCount: 1 },
  { name: 'portfolio', maxCount: 5 }
]), uploadDocs);
router.put("/switch-role", protect, switchRole);
router.post("/become-provider", protect, becomeProvider);

module.exports = router;
