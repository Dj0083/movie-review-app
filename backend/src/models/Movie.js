const mongoose = require('mongoose');

const movieSchema = new mongoose.Schema({
  title: { type: String, required: true, trim: true, index: 'text' },
  description: { type: String, required: true, index: 'text' },
  genre: [{ type: String, trim: true, index: true }],
  releaseYear: { type: Number, required: true, index: true },
  director: { type: String, required: true },
  cast: [{ type: String }],
  duration: { type: Number, required: true }, // in minutes
  poster: { type: String, required: true },
  trailer: { type: String },
  averageRating: { type: Number, default: 0 },
  totalReviews: { type: Number, default: 0 },
  createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
}, { timestamps: true });

movieSchema.index({ title: 'text', description: 'text' });

module.exports = mongoose.model('Movie', movieSchema);
