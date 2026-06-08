const Service = require("../models/Service");

// @desc    Create a new service
// @route   POST /api/services
// @access  Private (Provider only)
exports.createService = async (req, res) => {
    try {
        const { title, category, description, price, location, imageUrl } = req.body;

        const service = await Service.create({
            provider: req.user.id,
            title,
            category,
            description,
            price,
            location,
            imageUrl
        });

        console.log(`🛠️  [MONGODB] Service Created: "${service.title}" by Provider ID: ${service.provider}`);

        res.status(201).json(service);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};

// @desc    Get all services
// @route   GET /api/services
// @access  Public
exports.getAllServices = async (req, res) => {
    try {
        const { category, search } = req.query;
        let query = {};

        if (category && category !== "All") {
            query.category = category;
        }

        if (search) {
            query.title = { $regex: search, $options: "i" };
        }

        const services = await Service.find(query).populate("provider", "name email");
        console.log(`🔍 [MONGODB] Fetched ${services.length} services from collection "services"`);
        res.json(services);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};

// @desc    Get single service
// @route   GET /api/services/:id
// @access  Public
exports.getServiceById = async (req, res) => {
    try {
        const service = await Service.findById(req.params.id).populate("provider", "name email");
        if (!service) return res.status(404).json({ message: "Service not found" });

        res.json(service);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};

// @desc    Delete service
// @route   DELETE /api/services/:id
// @access  Private (Owner only)
exports.deleteService = async (req, res) => {
    try {
        const service = await Service.findById(req.params.id);

        if (!service) return res.status(404).json({ message: "Service not found" });

        if (service.provider.toString() !== req.user.id) {
            return res.status(401).json({ message: "Not authorized" });
        }

        await service.deleteOne();
        res.json({ message: "Service removed" });
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};
