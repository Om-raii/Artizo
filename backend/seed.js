const mongoose = require("mongoose");
const bcrypt = require("bcryptjs");
require("dotenv").config();

const User = require("./models/User");
const Service = require("./models/Service");
const Booking = require("./models/Booking");

const seedDatabase = async () => {
    try {
        console.log("🚀 Starting Database Seeding...");
        
        // 1. Connect to MongoDB
        await mongoose.connect(process.env.MONGO_URI);
        console.log("✅ Connected to MongoDB");

        // 2. Clear existing data
        console.log("🧹 Cleaning up old data...");
        await User.deleteMany({});
        await Service.deleteMany({});
        await Booking.deleteMany({});

        // 3. Create Sample Users
        console.log("👤 Creating Sample Users...");
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash("password123", salt);

        const users = await User.insertMany([
            {
                name: "Customer User",
                email: "user@example.com",
                password: hashedPassword,
                role: "user",
                nic: "1234567890123",
                phone: "03001234567",
                isVerified: true,
                isProfileComplete: true,
                isActive: true
            },
            {
                name: "Artizo Provider",
                email: "provider@example.com",
                password: hashedPassword,
                role: "provider",
                nic: "9876543210987",
                phone: "03117654321",
                isVerified: true,
                isProfileComplete: true,
                isActive: true
            },
            {
                name: "Admin Panel",
                email: "admin@example.com",
                password: hashedPassword,
                role: "admin",
                nic: "1112223334445",
                phone: "03221112223",
                isVerified: true,
                isProfileComplete: true,
                isActive: true
            }
        ]);

        const customer = users[0];
        const provider = users[1];

        // 4. Create Sample Services
        console.log("🛠️  Creating Sample Services...");
        const services = await Service.insertMany([
            {
                provider: provider._id,
                title: "Professional Photography",
                category: "Photography",
                description: "High quality professional photography for weddings and events.",
                price: 5000,
                location: "Karachi",
                rating: 4.8
            },
            {
                provider: provider._id,
                title: "Cinematic Video Editing",
                category: "Video Editing",
                description: "4K cinematic video editing for your youtube or commercial needs.",
                price: 3000,
                location: "Lahore",
                rating: 4.5
            }
        ]);

        // 5. Create Sample Booking
        console.log("📅 Creating Sample Booking...");
        await Booking.create({
            user: customer._id,
            service: services[0]._id,
            provider: provider._id,
            date: new Date(),
            status: "pending",
            notes: "Please be on time for the photo shoot."
        });

        console.log("-----------------------------------------");
        console.log("✅ SEEDING COMPLETED SUCCESSFULLY!");
        console.log(`👤 Created ${users.length} Users`);
        console.log(`🛠️  Created ${services.length} Services`);
        console.log(`📅 Created 1 Booking`);
        console.log("-----------------------------------------");

        process.exit();
    } catch (err) {
        console.error("❌ ERROR SEEDING DATABASE:", err.message);
        process.exit(1);
    }
};

seedDatabase();
