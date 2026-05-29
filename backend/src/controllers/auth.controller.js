const jwt  = require('jsonwebtoken');
const User = require('../models/User');

const signToken   = (id) => jwt.sign({ id }, process.env.JWT_SECRET,         { expiresIn: process.env.JWT_EXPIRES_IN         || '7d'  });
const signRefresh = (id) => jwt.sign({ id }, process.env.JWT_REFRESH_SECRET,  { expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '30d' });

exports.register = async (req, res) => {
  try {
    const { firstName, lastName, email, password, username } = req.body;
    if (await User.findOne({ email })) {
      return res.status(409).json({ message: 'Email already registered' });
    }
    const user = await User.create({ firstName, lastName, email, password, username });
    const token        = signToken(user._id);
    const refreshToken = signRefresh(user._id);
    res.status(201).json({ ...user.toJSON(), token, refreshToken });
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

exports.login = async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) {
      return res.status(400).json({ message: 'username and password are required' });
    }
    const user = await User.findOne({ $or: [{ email: username }, { username }] });
    if (!user || !(await user.comparePassword(password))) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }
    const token        = signToken(user._id);
    const refreshToken = signRefresh(user._id);
    res.json({ ...user.toJSON(), token, refreshToken });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.refresh = async (req, res) => {
  try {
    const { refreshToken } = req.body;
    if (!refreshToken) return res.status(401).json({ message: 'refreshToken required' });
    const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET);
    res.json({ token: signToken(decoded.id) });
  } catch {
    res.status(401).json({ message: 'Invalid or expired refresh token' });
  }
};

exports.me = (req, res) => res.json(req.user);

exports.logout = (req, res) => res.json({ message: 'Logged out successfully' });
