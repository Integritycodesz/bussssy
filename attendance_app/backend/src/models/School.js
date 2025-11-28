const mongoose = require('mongoose');

const SchoolSchema = new mongoose.Schema({
    name: { type: String, required: true },
    udiseCode: { type: String, required: true, unique: true }, // Unique ID for Indian schools
    address: {
        village: String,
        district: String,
        state: String,
        pincode: String
    },
    location: {
        lat: Number,
        lng: Number
    },
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('School', SchoolSchema);
