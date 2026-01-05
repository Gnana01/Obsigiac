const express = require('express');
const router = express.Router();
const User = require('../models/User');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

// Register
router.post('/register', async (req, res) => {
    const { username, email, password } = req.body;

    // Check if user exists
    const emailExist = await User.findOne({ email });
    if (emailExist) return res.status(400).send('Email already exists');

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Create user
    const user = new User({
        username,
        email,
        password: hashedPassword
    });

    try {
        const savedUser = await user.save();
        res.send({ user: savedUser._id });
    } catch (err) {
        res.status(400).send(err);
    }
});

// Login
router.post('/login', async (req, res) => {
    const { email, password } = req.body;

    // Check if user exists
    const user = await User.findOne({ email });
    if (!user) return res.status(400).send('Email is not found');

    // Check password
    const validPass = await bcrypt.compare(password, user.password);
    if (!validPass) return res.status(400).send('Invalid password');

    // Create and assign token
    const token = jwt.sign({ _id: user._id }, process.env.JWT_SECRET);
    res.header('auth-token', token).send({ token, username: user.username, email: user.email });
});

// Google Login (Simulated/Trusted for Assignment)
router.post('/google', async (req, res) => {
    const { email, name, googleId } = req.body;

    let user = await User.findOne({ email });
    if (!user) {
        // Create new user
        user = new User({
            username: name,
            email: email,
            googleId: googleId,
        });
        await user.save();
    } else {
        // Update existing user with googleId if missing
        if (!user.googleId) {
            user.googleId = googleId;
            await user.save();
        }
    }

    const token = jwt.sign({ _id: user._id }, process.env.JWT_SECRET);
    res.header('auth-token', token).send({ token, username: user.username, email: user.email });
});

// Facebook Login (Simulated/Trusted for Assignment)
router.post('/facebook', async (req, res) => {
    const { email, name, facebookId } = req.body;

    let user = await User.findOne({ email });
    if (!user) {
        // Create new user
        user = new User({
            username: name,
            email: email,
            facebookId: facebookId,
        });
        await user.save();
    } else {
        // Update existing user with facebookId if missing
        if (!user.facebookId) {
            user.facebookId = facebookId;
            await user.save();
        }
    }

    const token = jwt.sign({ _id: user._id }, process.env.JWT_SECRET);
    res.header('auth-token', token).send({ token, username: user.username, email: user.email });
});

module.exports = router;
