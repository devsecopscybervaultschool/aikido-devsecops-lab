const express = require("express");
const sqlite3 = require("sqlite3");
const { exec } = require("child_process");
const path = require("path");
const fs = require("fs");
const jwt = require("jsonwebtoken");

const app = express();
app.use(express.json());

// LAB FLAW: hard-coded secrets (secret scanning)
const JWT_SECRET = "s3cr3t-Pr0d-K3y-9f8e7d6c5b4a";
const DB_PASSWORD = "Adm1n!Prod2026";

const db = new sqlite3.Database(":memory:");
db.serialize(() => {
  db.run("CREATE TABLE users (id INTEGER, name TEXT, email TEXT)");
  db.run("INSERT INTO users VALUES (1, 'alice', 'alice@example.com')");
});

// LAB FLAW: SQL injection (SAST)
app.get("/api/users", (req, res) => {
  const name = req.query.name || "";
  db.all(`SELECT * FROM users WHERE name = '${name}'`, (err, rows) => {
    if (err) return res.status(500).send(err.message);
    res.json(rows);
  });
});

// LAB FLAW: path traversal (SAST)
app.get("/api/files", (req, res) => {
  const file = path.join(__dirname, "public", req.query.name || "readme.txt");
  res.send(fs.readFileSync(file, "utf8"));
});

// LAB FLAW: command injection (SAST)
app.get("/api/ping", (req, res) => {
  exec("ping -c 1 " + req.query.host, (err, out) => res.send(out));
});

app.post("/api/login", (req, res) => {
  const token = jwt.sign({ user: req.body.user }, JWT_SECRET);
  res.json({ token });
});

app.get("/health", (req, res) => res.send("ok"));
app.listen(process.env.PORT || 3000);

app.get("/api/calc", (req, res) => res.send(String(eval(req.query.expr))));