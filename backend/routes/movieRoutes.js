const express = require('express');
const multer = require('multer');
const { protect, authorize } = require('../middleware/auth');
const {
  getMovies,
  getMovie,
  createMovie,
  updateMovie,
  deleteMovie,
} = require('../controllers/movieController');

const router = express.Router();
const upload = multer({ dest: 'uploads/' });

router.get('/', getMovies);
router.get('/:id', getMovie);
router.post('/', protect, authorize('admin'), upload.single('poster'), createMovie);
router.put('/:id', protect, authorize('admin'), upload.single('poster'), updateMovie);
router.delete('/:id', protect, authorize('admin'), deleteMovie);

module.exports = router;
