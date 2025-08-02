const express = require('express');
const mysql = require('mysql2');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
app.use(bodyParser.json());
app.use(cors());

// MySQL connection
const db = mysql.createConnection({
    host: process.env.MYSQL_HOST || 'mysql', // Uses Docker network DNS
    user: process.env.MYSQL_USER || 'repair_user',
    password: process.env.MYSQL_PASSWORD || 'id2241011186',
    database: process.env.MYSQL_DATABASE || 'repairdb'
});

// Connect to MySQL with retry
function connectWithRetry() {
    db.connect(err => {
        if (err) {
            console.error('Error connecting to MySQL:', err);
            setTimeout(connectWithRetry, 5000);
            return;
        }
        console.log('Connected to MySQL');
        initializeDatabase();
    });
}

function initializeDatabase() {
    db.query(`
        CREATE TABLE IF NOT EXISTS repairs (
            id INT AUTO_INCREMENT PRIMARY KEY,
            ticketNumber VARCHAR(20) NOT NULL UNIQUE,
            deviceName VARCHAR(255) NOT NULL,
            brandName VARCHAR(255) NOT NULL,
            problem TEXT NOT NULL,
            createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    `, (err) => {
        if (err) throw err;
        console.log('Repairs table ready');
    });
}

connectWithRetry();

// Generate ticket number (REP-YYYYMMDD-XXXX)
function generateTicketNumber() {
    const now = new Date();
    const datePart = now.toISOString().slice(0, 10).replace(/-/g, '');
    const randomPart = Math.floor(1000 + Math.random() * 9000);
    return `REP-${datePart}-${randomPart}`;
}

// Routes
app.post('/repairs', (req, res) => {
    const { deviceName, brandName, problem } = req.body;
    const ticketNumber = generateTicketNumber();
    
    const query = `
        INSERT INTO repairs (ticketNumber, deviceName, brandName, problem)
        VALUES (?, ?, ?, ?)
    `;
    
    db.query(query, [ticketNumber, deviceName, brandName, problem], (err, result) => {
        if (err) {
            console.error(err);
            return res.status(500).json({ error: 'Database error' });
        }
        res.json({ 
            message: 'Repair ticket created successfully',
            ticketNumber
        });
    });
});

app.get('/repairs', (req, res) => {
    db.query('SELECT * FROM repairs ORDER BY createdAt DESC', (err, results) => {
        if (err) {
            console.error(err);
            return res.status(500).json({ error: 'Database error' });
        }
        res.json(results);
    });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});

// Handle graceful shutdown
process.on('SIGTERM', () => {
    db.end();
    process.exit(0);
});