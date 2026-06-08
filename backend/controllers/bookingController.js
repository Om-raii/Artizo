const Booking = require("../models/Booking");
const Service = require("../models/Service");

// @desc    Create a new booking
// @route   POST /api/bookings
// @access  Private
exports.createBooking = async (req, res) => {
    try {
        const { serviceId, date, notes } = req.body;

        const service = await Service.findById(serviceId);
        if (!service) return res.status(404).json({ message: "Service not found" });

        // Prevent booking own service
        if (service.provider.toString() === req.user.id) {
            return res.status(400).json({ message: "Cannot book your own service" });
        }

        const booking = await Booking.create({
            user: req.user.id,
            service: serviceId,
            provider: service.provider,
            date,
            notes
        });

        console.log(`📅 [MONGODB] New Booking Created: User ${req.user.id} booked Service ${serviceId}`);

        res.status(201).json(booking);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};

// @desc    Get my bookings (as a user)
// @route   GET /api/bookings/my-bookings
// @access  Private
exports.getMyBookings = async (req, res) => {
    try {
        const bookings = await Booking.find({ user: req.user.id })
            .populate("service")
            .populate("provider", "name email");
        console.log(`📑 [MONGODB] Fetched ${bookings.length} bookings for User ID: ${req.user.id}`);
        res.json(bookings);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};

// @desc    Get bookings for my services (as a provider)
// @route   GET /api/bookings/provider-bookings
// @access  Private (Provider only)
exports.getProviderBookings = async (req, res) => {
    try {
        const bookings = await Booking.find({ provider: req.user.id })
            .populate("service")
            .populate("user", "name email");
        res.json(bookings);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};

// @desc    Update booking status
// @route   PUT /api/bookings/:id/status
// @access  Private (Provider only)
exports.updateBookingStatus = async (req, res) => {
    try {
        const { status } = req.body;
        const booking = await Booking.findById(req.params.id);

        if (!booking) return res.status(404).json({ message: "Booking not found" });

        if (booking.provider.toString() !== req.user.id) {
            return res.status(401).json({ message: "Not authorized" });
        }

        booking.status = status;
        await booking.save();

        res.json(booking);
    } catch (err) {
        res.status(500).json({ message: "Server Error", error: err.message });
    }
};
