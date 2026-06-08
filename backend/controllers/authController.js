const User = require("../models/user");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const nodemailer = require("nodemailer");

// Email Transporter Setup - Using Real Gmail SMTP
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS, // This MUST be an App Password
  },
});

const sendEmail = async (to, subject, text, otp) => {
  try {
    const isPlaceholder = !process.env.EMAIL_USER || process.env.EMAIL_USER === "your_email@gmail.com";

    if (isPlaceholder) {
      console.warn("[WARNING] Email credentials not configured in .env");
      console.log(`[DEV FALLBACK] OTP for ${to}: ${otp}`);
      return;
    }

    await transporter.sendMail({
      from: `"ARTIZO" <${process.env.EMAIL_USER}>`,
      to,
      subject,
      text,
    });
    console.log(`Email sent successfully to ${to}`);
  } catch (err) {
    console.error("Email sending failed. Ensure you are using a GMAIL APP PASSWORD.");
    console.error("Error Detail:", err.message);
    // [DEV FALLBACK] Still log OTP so developer isn't blocked by email errors
    console.log(`\n-----------------------------------------`);
    console.log(`[CRITICAL FALLBACK] Email failed to send.`);
    console.log(`FOR TESTING, USE THIS OTP: ${otp}`);
    console.log(`-----------------------------------------\n`);
  }
};

exports.signup = async (req, res) => {
  try {
    const { name, email, password, role, nic, phone } = req.body;

    const exist = await User.findOne({ email });
    if (exist) {
      return res.status(400).json({ message: "User already exists" });
    }

    const hash = await bcrypt.hash(password, 10);
    const userRole = role && ["user", "provider", "admin"].includes(role) ? role : "user";

    // Generate 6-digit OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const otpExpires = Date.now() + 5 * 60 * 1000; // 5 minutes

    const user = await User.create({
      name,
      email,
      password: hash,
      role: userRole,
      availableRoles: [userRole],
      nic,
      phone,
      otp,
      otpExpires
    });

    console.log(`✨ [MONGODB] New User Saved: ${user.name} (${user.email})`);

    // Send OTP via Email
    const message = `Welcome to ARTIZO!\n\nYour verification code is: ${otp}. It expires in 5 minutes.\n\nPlease do not share this code with anyone.`;
    await sendEmail(email, "ARTIZO - Email Verification", message, otp);

    res.json({ message: "Signup successful. Please verify your email.", email });
  } catch (err) {
    console.error("Signup Exception:", err);
    if (err.code === 11000) {
      const field = Object.keys(err.keyPattern)[0];
      return res.status(400).json({
        message: `${field === 'nic' ? 'CNIC' : field.charAt(0).toUpperCase() + field.slice(1)} already in use.`
      });
    }
    res.status(500).json({ message: "Signup failed", error: err.message });
  }
};

exports.verifyOtp = async (req, res) => {
  try {
    const { email, otp } = req.body;
    const user = await User.findOne({ email });

    if (!user) return res.status(400).json({ message: "User not found" });
    if (user.isVerified) return res.status(400).json({ message: "User already verified" });

    if (user.otp !== otp || user.otpExpires < Date.now()) {
      return res.status(400).json({ message: "Invalid or expired OTP" });
    }

    user.isVerified = true;
    user.otp = undefined;
    user.otpExpires = undefined;
    await user.save();

    const token = jwt.sign(
      { id: user._id, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: "7d" }
    );

    res.json({ token, message: "Account verified successfully" });
  } catch (err) {
    res.status(500).json({ message: "Verification failed", error: err.message });
  }
};

exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ email });
    if (!user) return res.status(400).json({ message: "User not found" });

    if (!user.isVerified) {
      return res.status(400).json({ message: "Email not verified. Please verify using OTP." });
    }

    const match = await bcrypt.compare(password, user.password);
    if (!match) return res.status(400).json({ message: "Invalid credentials" });

    const token = jwt.sign(
      { id: user._id, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: "7d" }
    );

    res.json({
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        isProfileComplete: user.isProfileComplete
      }
    });
  } catch (err) {
    res.status(500).json({ message: "Login failed" });
  }
};

exports.forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;
    const user = await User.findOne({ email });

    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    user.otp = otp;
    user.otpExpires = Date.now() + 5 * 60 * 1000; // 5 mins
    await user.save();

    const message = `ARTIZO - Password Reset\n\nYour Password Reset Code is: ${otp}\n\nThis code expires in 5 minutes.`;
    await sendEmail(email, "ARTIZO - Password Reset", message, otp);

    res.json({ message: "Reset code sent to email" });
  } catch (err) {
    res.status(500).json({ message: "Error sending email", error: err.message });
  }
};

exports.resetPassword = async (req, res) => {
  try {
    const { email, otp, newPassword } = req.body;
    const user = await User.findOne({ email });

    if (!user || user.otp !== otp || user.otpExpires < Date.now()) {
      return res.status(400).json({ message: "Invalid or expired OTP" });
    }

    const hash = await bcrypt.hash(newPassword, 10);
    user.password = hash;
    user.otp = undefined;
    user.otpExpires = undefined;
    await user.save();

    res.json({ message: "Password reset successful. Please login." });
  } catch (err) {
    res.status(500).json({ message: "Reset failed", error: err.message });
  }
};
