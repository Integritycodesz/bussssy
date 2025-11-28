const mongoose = require('mongoose');

const TeacherSchema = new mongoose.Schema({
    name: { type: String, required: true },
    employeeId: { type: String, required: true, unique: true },
    schoolId: { type: mongoose.Schema.Types.ObjectId, ref: 'School', required: true },
    phone: { type: String, required: true },
    password: { type: String, required: true }, // Hashed
    designation: String,
    faceEmbedding: [Number], // For facial recognition (optional storage on server)
    isActive: { type: Boolean, default: true }
});

module.exports = mongoose.model('Teacher', TeacherSchema);
