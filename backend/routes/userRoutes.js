const express = require('express');
const { protect, authorize } = require('../middleware/auth');
const { getProfile, toggleWatchlist, listUsers, updateRole } = require('../controllers/userController');

const router = express.Router();

router.get('/me', protect, getProfile);
router.post('/watchlist/:movieId', protect, toggleWatchlist);
router.get('/', protect, authorize('admin'), listUsers);
router.patch('/:id/role', protect, authorize('admin'), updateRole);

module.exports = router;
