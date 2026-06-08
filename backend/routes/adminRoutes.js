const router = require("express").Router();
const { protect, authorize } = require("../middleware/authMiddleware");
const User = require("../models/User");

const { getStats, getAllUsers, toggleUserActivation, getPendingUsers, getDemoData } = require("../controllers/adminController");

router.get("/stats", protect, authorize("admin"), getStats);
router.get("/users", protect, authorize("admin"), getAllUsers);
router.get("/pending", protect, authorize("admin"), getPendingUsers);
router.put("/user/:userId/status", protect, authorize("admin"), toggleUserActivation);

// Public demo route for FYP presentation
router.get("/demo", getDemoData);

module.exports = router;
