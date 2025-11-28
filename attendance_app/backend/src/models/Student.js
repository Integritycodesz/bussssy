const mongoose = require('mongoose');

const StudentSchema = new mongoose.Schema({
    name: { type: String, required: true },
    rollNumber: { type: String, required: true },
    schoolId: { type: mongoose.Schema.Types.ObjectId, ref: 'School', required: true },
    class: { type: String, required: true }, // e.g., "5A"
    gender: { type: String, enum: ['Male', 'Female', 'Other'] },
    parentPhone: String,
    isActive: { type: Boolean, default: true }
});

// Compound index to ensure unique roll number per class in a school
StudentSchema.index({ schoolId: 1, class: 1, rollNumber: 1 }, { unique: true });

module.exports = mongoose.model('Student', StudentSchema);
