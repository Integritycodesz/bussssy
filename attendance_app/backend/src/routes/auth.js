const express = require('express');
const router = express.Router();
const Teacher = require('../models/Teacher');
const jwt = require('jsonwebtoken');

// POST /api/auth/login
router.post('/login', async (req, res) => {
    try {
        const { employeeId, password } = req.body;

        // 1. Find Teacher
        const teacher = await Teacher.findOne({ employeeId }).populate('schoolId');
        if (!teacher) {
            return res.status(404).json({ message: 'Teacher not found' });
        }

        // 2. Check Password (In production, use bcrypt.compare)
        if (teacher.password !== password) {
            return res.status(401).json({ message: 'Invalid credentials' });
        }

        // 3. Generate Token
        const token = jwt.sign(
            { id: teacher._id, schoolId: teacher.schoolId._id },
            process.env.JWT_SECRET || 'secret_key_123',
            { expiresIn: '30d' }
        );

        // 4. Return Data (including School details for local storage)
        res.json({
            token,
            teacher: {
                id: teacher._id,
                name: teacher.name,
                school: teacher.schoolId
            }
        });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server Error' });
    }
});

module.exports = router;
