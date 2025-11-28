const mongoose = require('mongoose');

const AttendanceSchema = new mongoose.Schema({
    schoolId: { type: mongoose.Schema.Types.ObjectId, ref: 'School', required: true },
    teacherId: { type: mongoose.Schema.Types.ObjectId, ref: 'Teacher', required: true }, // Who marked it
    date: { type: Date, required: true }, // Normalized to midnight
    class: { type: String, required: true },
    records: [{
        studentId: { type: mongoose.Schema.Types.ObjectId, ref: 'Student', required: true },
        status: { type: String, enum: ['Present', 'Absent', 'Leave'], required: true },
        timestamp: Date // Exact time marked
    }],
    location: {
        lat: Number,
        lng: Number
    },
    isSynced: { type: Boolean, default: true }, // For server tracking
    syncTimestamp: { type: Date, default: Date.now }
});

// Ensure one attendance record per class per day
AttendanceSchema.index({ schoolId: 1, class: 1, date: 1 }, { unique: true });

module.exports = mongoose.model('Attendance', AttendanceSchema);
