const express = require('express');
const { protect } = require('../middleware/auth');
const {
  getMovieReviews,
  createReview,
  updateReview,
  deleteReview,
  likeReview,
  dislikeReview,
} = require('../controllers/reviewController');

const router = express.Router({ mergeParams: true });

router.get('/movie/:movieId', getMovieReviews);
router.post('/movie/:movieId', protect, createReview);
router.put('/:id', protect, updateReview);
router.delete('/:id', protect, deleteReview);
router.post('/:id/like', protect, likeReview);
router.post('/:id/dislike', protect, dislikeReview);

module.exports = router;
