const mysql = require('mysql2');
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const path = require('path');

const data = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'Jahid@222',
  database: 'temporary',
});

data.connect((err) => {
  if (err) {
    console.log('There is any error', err);
  } else {
    console.log('Connected successfully');
  }
});

const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, './assets/images');
  },
  filename: function (req, file, cb) {
    let filename = Date.now() + '-' + file.originalname;
    filename = filename.replace('.jfif', '.jpg');
    cb(null, filename);
  },
});

const upload = multer({ storage });

const app = express();
app.use(express.json());
app.use(cors());

// Serve images statically
app.use('/images', express.static(path.join(__dirname, 'assets/images')));

app.post('/upload', upload.single('image'), (req, res) => {
  const file = req.file;
  const { description, price, brand } = req.body;
  if (!file) {
    return res.send({ message: 'No image uploaded' });
  }

  const sql = 'INSERT INTO e_com (description, image, price, brand) VALUES (?, ?, ?, ?)';

  data.query(sql, [description, file.filename, price, brand], (err, result) => {
    if (err) {
      console.log('Error in inserting', err);
      return res.send({ message: 'Error while inserting' });
    }
    console.log('Image inserted');
    return res.send({
      message: 'Image uploaded successfully',
      id: result.insertId,
    });
  });
});

app.get('/upload', (req, res) => {
  const sql = 'SELECT id, description, image, price, brand FROM e_com';
  data.query(sql, (err, result) => {
    if (err) {
      console.log('Error', err);
      return res.send({ message: 'Error while fetching' });
    }
    return res.send(result);
  });
});

app.listen(8000, () => {
  console.log('Server running on port 8000');
});
