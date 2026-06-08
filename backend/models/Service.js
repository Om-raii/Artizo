const mongoose = require("mongoose");

const serviceSchema = new mongoose.Schema({
    provider: {
        type: mongoose.Schema.Types.ObjectId,
        ref: "User",
        required: true
    },
    title: { type: String, required: true },
    category: {
        type: String,
        required: true,
        enum: ["Photography", "Video Editing", "Audio Editing", "Graphic Design", "Other"]
    },
    description: { type: String, required: true },
    price: { type: Number, required: true },
    imageUrl: { type: String }, // For future image upload feature
    location: { type: String },
    rating: { type: Number, default: 0 }
}, { timestamps: true });

module.exports = mongoose.models.Service || mongoose.model("Service", serviceSchema);
