const mongoose = require("mongoose");
require("dotenv").config();

mongoose.connect(process.env.MONGO_URI)
    .then(async () => {
        console.log("Connected to MongoDB");

        const User = mongoose.model("User", new mongoose.Schema({
            email: String,
            isVerified: Boolean,
            otp: String,
            otpExpires: Date
        }));

        const user = await User.findOne({ email: "omeshmalhi@gmail.com" });

        if (user) {
            console.log("\n✅ User found:");
            console.log("Email:", user.email);
            console.log("Is Verified:", user.isVerified);
            console.log("OTP:", user.otp);
            console.log("OTP Expires:", user.otpExpires);
        } else {
            console.log("\n❌ User not found");
        }

        process.exit(0);
    })
    .catch(err => {
        console.error("Error:", err);
        process.exit(1);
    });
