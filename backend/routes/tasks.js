const express = require('express');
const router = express.Router();
const Task = require('../models/Task');
const verify = require('../middleware/authMiddleware');

// Get all tasks for user
router.get('/', verify, async (req, res) => {
    try {
        const tasks = await Task.find({ user_id: req.user._id });
        res.json(tasks);
    } catch (err) {
        res.status(400).json({ message: err });
    }
});

// Create task
router.post('/', verify, async (req, res) => {
    console.log('POST /tasks body:', req.body); // Debug log
    const task = new Task({
        user_id: req.user._id,
        title: req.body.title,
        isCompleted: req.body.isCompleted
    });

    try {
        const savedTask = await task.save();
        res.json(savedTask);
    } catch (err) {
        console.error('Error saving task:', err); // Log the full error object
        res.status(400).json({ message: err.message || err }); // Try to send the message string if available
    }
});

// Update task
router.put('/:id', verify, async (req, res) => {
    console.log(`PUT /tasks/${req.params.id} body:`, req.body); // Debug log
    try {
        const updatedTask = await Task.updateOne(
            { _id: req.params.id },
            { $set: { title: req.body.title, isCompleted: req.body.isCompleted } }
        );
        res.json(updatedTask);
    } catch (err) {
        res.status(400).json({ message: err });
    }
});

// Delete task
router.delete('/:id', verify, async (req, res) => {
    try {
        const removedTask = await Task.deleteOne({ _id: req.params.id });
        res.json(removedTask);
    } catch (err) {
        res.status(400).json({ message: err });
    }
});

module.exports = router;
