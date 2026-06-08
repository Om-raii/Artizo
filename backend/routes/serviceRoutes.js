const express = require("express");
const router = express.Router();
const {
    createService,
    getAllServices,
    getServiceById,
    deleteService
} = require("../controllers/serviceController");
const { protect, authorize } = require("../middleware/authMiddleware");

router.route("/")
    .get(getAllServices)
    .post(protect, authorize("provider", "admin"), createService);

router.route("/:id")
    .get(getServiceById)
    .delete(protect, authorize("provider", "admin"), deleteService);

module.exports = router;
