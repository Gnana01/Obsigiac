const express = require('express');
const mongoose = require('mongoose');
const router = express.Router();
const Task = require('../models/Task');
const verify = require('../middleware/authMiddleware');

router.get('/dashboard', verify, async (req, res) => {
    try {
        const userId = req.user._id;

        const stats = await Task.aggregate([
            { $match: { user_id: new mongoose.Types.ObjectId(userId) } },
            {
                $group: {
                    _id: null,
                    totalTasks: { $sum: 1 },
                    completedTasks: { $sum: { $cond: [{ $eq: ["$isCompleted", true] }, 1, 0] } },
                    pendingTasks: { $sum: { $cond: [{ $eq: ["$isCompleted", false] }, 1, 0] } }
                }
            },
            {
                $project: {
                    _id: 0,
                    totalTasks: 1,
                    completedTasks: 1,
                    pendingTasks: 1,
                    completionRate: {
                        $cond: [
                            { $eq: ["$totalTasks", 0] },
                            0,
                            { $multiply: [{ $divide: ["$completedTasks", "$totalTasks"] }, 100] }
                        ]
                    }
                }
            }
        ]);

        // If no tasks found, return zeroed stats
        const result = stats.length > 0 ? stats[0] : {
            totalTasks: 0,
            completedTasks: 0,
            pendingTasks: 0,
            completionRate: 0
        };

        res.json(result);

    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;
