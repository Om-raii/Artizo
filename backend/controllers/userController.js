const User = require("../models/User");

exports.updateProfile = async (req, res) => {
    try {
        const { location, phone, nic, experience, isGraduate, degreeProgram } = req.body;
        const user = await User.findById(req.user.id);

        if (!user) return res.status(404).json({ message: "User not found" });

        if (location) user.location = location;
        if (phone) user.phone = phone;
        if (nic) user.nic = nic;
        if (experience) user.experience = experience;
        if (isGraduate !== undefined) user.isGraduate = isGraduate;
        if (degreeProgram) user.degreeProgram = degreeProgram;

        // Check profile completion
        if (user.name && user.email && user.phone && user.nic && user.profilePicture && user.cnicFront && user.cnicBack) {
            // For providers, we might want to check for more fields eventually
            user.isProfileComplete = true;
        }

        await user.save();
        res.json({ message: "Profile updated", user });
    } catch (err) {
        res.status(500).json({ message: "Update failed", error: err.message });
    }
};

exports.getMe = async (req, res) => {
    try {
        const user = await User.findById(req.user.id).select("-password -otp -otpExpires");
        res.json(user);
    } catch (err) {
        res.status(500).json({ message: "Server error" });
    }
};

exports.uploadDocs = async (req, res) => {
    try {
        const user = await User.findById(req.user.id);
        if (!user) return res.status(404).json({ message: "User not found" });

        if (req.files.profilePicture) {
            user.profilePicture = req.files.profilePicture[0].path.replace(/\\/g, '/');
        }
        if (req.files.cnicFront) {
            user.cnicFront = req.files.cnicFront[0].path.replace(/\\/g, '/');
        }
        if (req.files.cnicBack) {
            user.cnicBack = req.files.cnicBack[0].path.replace(/\\/g, '/');
        }
        if (req.files.portfolio) {
            const portfolioPaths = req.files.portfolio.map(file => file.path.replace(/\\/g, '/'));
            user.portfolio = [...user.portfolio, ...portfolioPaths];
        }

        // Check profile completion
        if (user.name && user.email && user.phone && user.nic && user.profilePicture && user.cnicFront && user.cnicBack) {
            user.isProfileComplete = true;
        }

        await user.save();
        res.json({ message: "Documents uploaded successfully", user });
    } catch (err) {
        res.status(500).json({ message: "Upload failed", error: err.message });
    }
};

exports.switchRole = async (req, res) => {
    try {
        const { targetRole } = req.body;
        const user = await User.findById(req.user.id);

        if (!user) return res.status(404).json({ message: "User not found" });

        if (!user.availableRoles.includes(targetRole)) {
            return res.status(400).json({ message: `Role ${targetRole} not available for this account. Please register for it first.` });
        }

        user.role = targetRole;
        await user.save();
        res.json({ message: `Switched to ${targetRole} mode`, role: user.role });
    } catch (err) {
        res.status(500).json({ message: "Switch failed", error: err.message });
    }
};

exports.becomeProvider = async (req, res) => {
    try {
        const user = await User.findById(req.user.id);
        if (!user) return res.status(404).json({ message: "User not found" });

        if (!user.availableRoles.includes("provider")) {
            user.availableRoles.push("provider");
        }

        // Transition to provider mode immediately
        user.role = "provider";

        await user.save();
        res.json({ message: "Account upgraded to Provider", availableRoles: user.availableRoles, role: user.role });
    } catch (err) {
        res.status(500).json({ message: "Upgrade failed", error: err.message });
    }
};
