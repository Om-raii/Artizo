const mongoose = require("mongoose");
require("dotenv").config();

mongoose.connect(process.env.MONGO_URI)
    .then(async () => {
        console.log("Connected to MongoDB");

        // Use the existing models if possible, otherwise define skeletons
        const User = mongoose.models.User || mongoose.model("User", new mongoose.Schema({}, { strict: false }));
        const Service = mongoose.models.Service || mongoose.model("Service", new mongoose.Schema({}, { strict: false }));
        const Booking = mongoose.models.Booking || mongoose.model("Booking", new mongoose.Schema({}, { strict: false }));

        console.log("Cleaning collections...");

        const userCount = await User.deleteMany({});
        const serviceCount = await Service.deleteMany({});
        const bookingCount = await Booking.deleteMany({});

        console.log(`✅ Deleted ${userCount.deletedCount} users`);
        console.log(`✅ Deleted ${serviceCount.deletedCount} services`);
        console.log(`✅ Deleted ${bookingCount.deletedCount} bookings`);

        console.log("\nDatabase cleared successfully! You can now start with a fresh state.");

        process.exit(0);
    })
    .catch(err => {
        console.error("Error:", err);
        process.exit(1);
    });
