const mongoose = require("mongoose");

const userSchema = new mongoose.Schema({
  name: { type: String, required: true },
  email: { type: String, unique: true, required: true },
  password: { type: String, required: true },
  role: {
    type: String,
    enum: ["user", "provider", "admin"],
    default: "user"
  },
  nic: {
    type: String,
    required: true,
    unique: true,
    validate: {
      validator: function (v) {
        return /^\d{13}$/.test(v);
      },
      message: props => `${props.value} is not a valid 13-digit CNIC!`
    }
  },
  phone: {
    type: String,
    required: true,
    validate: {
      validator: function (v) {
        return /^\d{11}$/.test(v);
      },
      message: props => `${props.value} is not a valid 11-digit Phone number!`
    }
  },
  availableRoles: {
    type: [String],
    enum: ["user", "provider", "admin"],
    default: ["user"]
  },
  profilePicture: { type: String },
  cnicFront: { type: String },
  cnicBack: { type: String },
  isVerified: { type: Boolean, default: false },
  isProfileComplete: { type: Boolean, default: false },
  isActive: { type: Boolean, default: false },
  otp: { type: String },
  otpExpires: { type: Date },
  location: {
    type: { type: String, enum: ['Point'], default: 'Point' },
    coordinates: { type: [Number], default: [0, 0] }
  },
  portfolio: { type: [String], default: [] },
  experience: { type: String },
  isGraduate: { type: Boolean, default: false },
  degreeProgram: { type: String }
}, { timestamps: true });

userSchema.index({ location: '2dsphere' });

module.exports = mongoose.models.User || mongoose.model("User", userSchema);
