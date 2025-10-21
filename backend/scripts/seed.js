require('dotenv').config();
const mongoose = require('mongoose');
const User = require('../src/models/User');
const Movie = require('../src/models/Movie');

async function main() {
  try {
    if (!process.env.MONGODB_URI) throw new Error('MONGODB_URI not set');
    await mongoose.connect(process.env.MONGODB_URI);

    let admin = await User.findOne({ email: 'admin@cinescope.local' }).select('+password');
    if (!admin) {
      // IMPORTANT: set plain password; model pre-save hook will hash it once
      admin = await User.create({
        username: 'admin',
        email: 'admin@cinescope.local',
        password: 'Admin@123',
        role: 'admin',
      });
    } else {
      // Ensure known password; assign plain and save to trigger single hash
      admin.password = 'Admin@123';
      await admin.save();
    }

    const samples = [
      {
        title: 'Inception',
        description: 'A thief who steals corporate secrets through dream-sharing tech is given a chance at redemption.',
        genre: ['Sci-Fi', 'Thriller'],
        releaseYear: 2010,
        director: 'Christopher Nolan',
        cast: ['Leonardo DiCaprio', 'Joseph Gordon-Levitt', 'Ellen Page'],
        duration: 148,
        poster: 'https://image.tmdb.org/t/p/w500/qmDpIHrmpJINaRKAfWQfftjCdyi.jpg',
        trailer: 'https://www.youtube.com/watch?v=YoHD9XEInc0',
        createdBy: admin._id,
      },
      {
        title: 'The Dark Knight',
        description: 'Batman faces the Joker, a criminal mastermind unleashing chaos in Gotham.',
        genre: ['Action', 'Crime'],
        releaseYear: 2008,
        director: 'Christopher Nolan',
        cast: ['Christian Bale', 'Heath Ledger', 'Aaron Eckhart'],
        duration: 152,
        poster: 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
        trailer: 'https://www.youtube.com/watch?v=EXeTwQWrcwY',
        createdBy: admin._id,
      },
      {
        title: 'Interstellar',
        description: 'A team travels through a wormhole in search of a new home for humanity.',
        genre: ['Sci-Fi', 'Drama'],
        releaseYear: 2014,
        director: 'Christopher Nolan',
        cast: ['Matthew McConaughey', 'Anne Hathaway', 'Jessica Chastain'],
        duration: 169,
        poster: 'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
        trailer: 'https://www.youtube.com/watch?v=zSWdZVtXT7E',
        createdBy: admin._id,
      },
      {
        title: 'The Matrix',
        description: 'A hacker discovers the truth about his reality and his role in the war against its controllers.',
        genre: ['Sci-Fi', 'Action'],
        releaseYear: 1999,
        director: 'The Wachowskis',
        cast: ['Keanu Reeves', 'Laurence Fishburne', 'Carrie-Anne Moss'],
        duration: 136,
        poster: 'https://image.tmdb.org/t/p/w500/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg',
        trailer: 'https://www.youtube.com/watch?v=vKQi3bBA1y8',
        createdBy: admin._id,
      },
      {
        title: 'Avatar',
        description: 'A marine on an alien planet becomes torn between following orders and protecting his new world.',
        genre: ['Sci-Fi', 'Adventure'],
        releaseYear: 2009,
        director: 'James Cameron',
        cast: ['Sam Worthington', 'Zoe Saldana', 'Sigourney Weaver'],
        duration: 162,
        poster: 'https://image.tmdb.org/t/p/w500/jRXYjXNq0Cs2TcJjLkki24MLp7u.jpg',
        trailer: 'https://www.youtube.com/watch?v=5PSNL1qE6VY',
        createdBy: admin._id,
      },
      {
        title: 'Parasite',
        description: 'Greed and class discrimination threaten the newly formed symbiotic relationship between two families.',
        genre: ['Thriller', 'Drama'],
        releaseYear: 2019,
        director: 'Bong Joon-ho',
        cast: ['Song Kang-ho', 'Lee Sun-kyun', 'Cho Yeo-jeong'],
        duration: 132,
        poster: 'https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg',
        trailer: 'https://www.youtube.com/watch?v=SEUXfv87Wpk',
        createdBy: admin._id,
      },
      {
        title: 'Joker',
        description: 'In Gotham City, a mentally troubled comedian embarks on a downward spiral of social revolution.',
        genre: ['Crime', 'Drama'],
        releaseYear: 2019,
        director: 'Todd Phillips',
        cast: ['Joaquin Phoenix', 'Robert De Niro', 'Zazie Beetz'],
        duration: 122,
        poster: 'https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg',
        trailer: 'https://www.youtube.com/watch?v=zAGVQLHvwOY',
        createdBy: admin._id,
      },
      {
        title: 'Titanic',
        description: 'A seventeen-year-old aristocrat falls in love with a kind but poor artist aboard the luxurious Titanic.',
        genre: ['Drama', 'Romance'],
        releaseYear: 1997,
        director: 'James Cameron',
        cast: ['Leonardo DiCaprio', 'Kate Winslet', 'Billy Zane'],
        duration: 195,
        poster: 'https://image.tmdb.org/t/p/w500/9xjZS2rlVxm8SFx8kPC3aIGCOYQ.jpg',
        trailer: 'https://www.youtube.com/watch?v=kVrqfYjkTdQ',
        createdBy: admin._id,
      },
      {
        title: 'The Godfather',
        description: 'The aging patriarch of an organized crime dynasty transfers control to his reluctant son.',
        genre: ['Crime', 'Drama'],
        releaseYear: 1972,
        director: 'Francis Ford Coppola',
        cast: ['Marlon Brando', 'Al Pacino', 'James Caan'],
        duration: 175,
        poster: 'https://image.tmdb.org/t/p/w500/3bhkrj58Vtu7enYsRolD1fZdja1.jpg',
        trailer: 'https://www.youtube.com/watch?v=sY1S34973zA',
        createdBy: admin._id,
      },
      {
        title: 'Spirited Away',
        description: 'A young girl enters a world of gods and spirits and must find a way to save her parents.',
        genre: ['Animation', 'Fantasy'],
        releaseYear: 2001,
        director: 'Hayao Miyazaki',
        cast: ['Rumi Hiiragi', 'Miyu Irino', 'Mari Natsuki'],
        duration: 125,
        poster: 'https://image.tmdb.org/t/p/w500/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg',
        trailer: 'https://www.youtube.com/watch?v=ByXuk9QqQkk',
        createdBy: admin._id,
      },
    ];

    const existing = await Movie.find({ title: { $in: samples.map(s => s.title) } });
    const existingTitles = new Set(existing.map(m => m.title));
    const toInsert = samples.filter(s => !existingTitles.has(s.title));
    if (toInsert.length) {
      await Movie.insertMany(toInsert);
      console.log(`Inserted ${toInsert.length} movies.`);
    } else {
      console.log('Sample movies already present.');
    }

    console.log('Seed complete.');
    process.exit(0);
  } catch (e) {
    console.error('Seed error:', e);
    process.exit(1);
  }
}

main();
