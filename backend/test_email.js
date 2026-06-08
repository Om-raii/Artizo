const nodemailer = require("nodemailer");
require("dotenv").config();

const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS,
    },
});

async function testEmail() {
    try {
        console.log("Testing email with:");
        console.log("Email:", process.env.EMAIL_USER);
        console.log("Password:", process.env.EMAIL_PASS ? "***" + process.env.EMAIL_PASS.slice(-4) : "NOT SET");

        const info = await transporter.sendMail({
            from: process.env.EMAIL_USER,
            to: process.env.EMAIL_USER,
            subject: "Test Email from Artizo",
            text: "This is a test email. Your OTP is: 123456",
        });

        console.log("✅ Email sent successfully!");
        console.log("Message ID:", info.messageId);
    } catch (error) {
        console.error("❌ Email sending failed:");
        console.error(error.message);
        if (error.code) console.error("Error code:", error.code);
    }
}

testEmail();
