const express = require('express');
const router = express.Router();
const Attendance = require('../models/Attendance');
const Student = require('../models/Student');

// POST /api/attendance/sync
// Receives a batch of attendance records from the mobile app
router.post('/sync', async (req, res) => {
    try {
        const { records } = req.body; // Array of DailyAttendance objects
        if (!records || !Array.isArray(records)) {
            return res.status(400).json({ message: 'Invalid data format' });
        }

        const results = [];

        for (const record of records) {
            // Check if attendance for this class/date/school already exists
            // We assume the teacher's schoolId is passed or extracted from token (middleware needed)
            // For simplicity, we'll trust the payload for now, but in prod, verify with Token.

            const filter = {
                schoolId: record.schoolId,
                class: record.className,
                date: new Date(record.date) // Ensure date format matches
            };

            const update = {
                $set: {
                    teacherId: record.teacherId,
                    records: record.records, // List of { studentId, status }
                    location: record.location,
                    syncTimestamp: new Date()
                }
            };

            // Upsert: Update if exists, Insert if new
            const result = await Attendance.findOneAndUpdate(filter, update, {
                upsert: true,
                new: true,
                setDefaultsOnInsert: true
            });

            results.push(result._id);
        }

        res.json({ message: 'Sync successful', syncedIds: results });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Sync failed', error: err.message });
    }
});

// GET /api/attendance/students/:classId
// Fetch student list for a specific class (Sync Pull)
router.get('/students', async (req, res) => {
    try {
        const { schoolId, className } = req.query;

        if (!schoolId || !className) {
            return res.status(400).json({ message: 'Missing schoolId or className' });
        }

        const students = await Student.find({ schoolId, class: className });
        res.json(students);

    } catch (err) {
        res.status(500).json({ message: 'Server Error' });
    }
});

module.exports = router;
