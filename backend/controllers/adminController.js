const User = require("../models/User");
const Booking = require("../models/Booking");

exports.getStats = async (req, res) => {
  try {
    const usersCount = await User.countDocuments();
    const activeProviders = await User.countDocuments({ role: "provider", isActive: true });
    const pendingVerifications = await User.countDocuments({ role: "provider", isProfileComplete: true, isActive: false });
    const totalBookings = await Booking.countDocuments();

    // Simple revenue calculation (sum of booking prices)
    const bookings = await Booking.find({ status: "completed" });
    const revenue = bookings.reduce((acc, curr) => acc + (curr.totalPrice || 0), 0);

    res.json({
      users: usersCount,
      activeProviders,
      pendingVerifications,
      bookings: totalBookings,
      revenue,
    });
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

exports.getAllUsers = async (req, res) => {
  try {
    const users = await User.find().select("-password -otp -otpExpires");
    res.json(users);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

exports.toggleUserActivation = async (req, res) => {
  try {
    const { userId } = req.params;
    const { isActive } = req.body;

    const user = await User.findById(req.params.userId);
    if (!user) return res.status(404).json({ message: "User not found" });

    user.isActive = isActive;
    await user.save();

    res.json({ message: `User ${isActive ? 'activated' : 'deactivated'} successfully`, user });
  } catch (err) {
    res.status(500).json({ message: "Action failed", error: err.message });
  }
};

exports.getPendingUsers = async (req, res) => {
  try {
    const users = await User.find({ isProfileComplete: true, isActive: false }).select("-password");
    res.json(users);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

// 🚀 [FYP DEMO] API TO SHOW ALL DATABASE COLLECTIONS
exports.getDemoData = async (req, res) => {
  try {
    console.log("📊 [FYP DEMO] API CALLED: Fetching all database records for presentation...");
    
    // Fetch all users
    const users = await User.find().select("-password");
    
    // Fetch all services and show relationship with User (Provider)
    const services = await require("../models/Service").find().populate("provider", "name email role");
    
    // Fetch all bookings and show deep relationships (User -> Service -> Provider)
    const bookings = await require("../models/Booking").find()
      .populate("user", "name email")
      .populate("service", "title price")
      .populate("provider", "name");

    console.log(`✅ [FYP DEMO] Successfully retrieved ${users.length} Users, ${services.length} Services, and ${bookings.length} Bookings.`);

    res.json({
      project: "ARTIZO",
      demonstration: "Database Collections & Relationships",
      data: {
        users_collection: users,
        services_collection: services,
        bookings_collection: bookings
      }
    });
  } catch (err) {
    console.error("❌ [FYP DEMO] Error fetching records:", err.message);
    res.status(500).json({ message: "Demo API failed", error: err.message });
  }
};
