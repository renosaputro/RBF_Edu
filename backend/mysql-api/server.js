require("dotenv").config();
const express = require("express");
const cors = require("cors");
const mysql = require("mysql2/promise");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const { v4: uuidv4 } = require("uuid");

const app = express();
app.use(cors());
app.use(express.json({ limit: "15mb" }));

const DB_NAME = process.env.DB_NAME || "belajarku";
const USER_PROFILE_COLUMNS =
  "uid, name, email, jenjang, kelas, photo_path, photo_base64, bio, school_name, city, phone, learning_goal, email_verified, streak_days, last_study_date, total_study_minutes, xp_points, created_at";

const pool = mysql.createPool({
  host: process.env.DB_HOST || "127.0.0.1",
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "",
  database: DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
});

const JWT_SECRET = process.env.JWT_SECRET || "belajarku_secret_key";

let schemaPromise = null;

async function ensureColumn(tableName, columnName, definitionSql) {
  const [cols] = await pool.query(
    `SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND COLUMN_NAME = ?`,
    [DB_NAME, tableName, columnName]
  );
  if (cols.length === 0) {
    await pool.query(
      `ALTER TABLE \`${tableName}\` ADD COLUMN \`${columnName}\` ${definitionSql}`
    );
    console.log(`[Schema] Menambahkan kolom ${tableName}.${columnName}`);
  }
}

async function ensureSchema() {
  if (schemaPromise) return schemaPromise;
  schemaPromise = (async () => {
    try {
      await pool.query(`
        CREATE TABLE IF NOT EXISTS users (
          uid VARCHAR(64) PRIMARY KEY,
          name VARCHAR(120) NOT NULL,
          email VARCHAR(160) NOT NULL UNIQUE,
          password_hash VARCHAR(255) NULL,
          jenjang ENUM('SD', 'SMP', 'SMA') NOT NULL DEFAULT 'SMP',
          kelas INT NOT NULL DEFAULT 7,
          photo_path TEXT NULL,
          photo_base64 MEDIUMTEXT NULL,
          bio VARCHAR(500) NULL,
          school_name VARCHAR(160) NULL,
          city VARCHAR(120) NULL,
          phone VARCHAR(30) NULL,
          learning_goal VARCHAR(255) NULL,
          email_verified TINYINT(1) NOT NULL DEFAULT 1,
          streak_days INT NOT NULL DEFAULT 1,
          last_study_date VARCHAR(20) NULL,
          total_study_minutes INT NOT NULL DEFAULT 0,
          xp_points INT NOT NULL DEFAULT 0,
          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      `);

      const userColumns = [
        ["password_hash", "VARCHAR(255) NULL"],
        ["jenjang", "ENUM('SD', 'SMP', 'SMA') NOT NULL DEFAULT 'SMP'"],
        ["kelas", "INT NOT NULL DEFAULT 7"],
        ["photo_path", "TEXT NULL"],
        ["photo_base64", "MEDIUMTEXT NULL"],
        ["bio", "VARCHAR(500) NULL"],
        ["school_name", "VARCHAR(160) NULL"],
        ["city", "VARCHAR(120) NULL"],
        ["phone", "VARCHAR(30) NULL"],
        ["learning_goal", "VARCHAR(255) NULL"],
        ["email_verified", "TINYINT(1) NOT NULL DEFAULT 1"],
        ["streak_days", "INT NOT NULL DEFAULT 1"],
        ["last_study_date", "VARCHAR(20) NULL"],
        ["total_study_minutes", "INT NOT NULL DEFAULT 0"],
        ["xp_points", "INT NOT NULL DEFAULT 0"],
        ["created_at", "DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP"],
      ];

      for (const [col, def] of userColumns) {
        await ensureColumn("users", col, def);
      }

      await pool
        .query("ALTER TABLE users MODIFY COLUMN password_hash VARCHAR(255) NULL")
        .catch(() => {});

      await pool.query(`
        CREATE TABLE IF NOT EXISTS subjects (
          id VARCHAR(80) PRIMARY KEY,
          name VARCHAR(120) NOT NULL,
          jenjang ENUM('SD', 'SMP', 'SMA') NOT NULL,
          kelas INT NOT NULL,
          description VARCHAR(255) NOT NULL,
          icon_key VARCHAR(40) NOT NULL,
          color_hex BIGINT NOT NULL
        )
      `);

      await pool.query(`
        CREATE TABLE IF NOT EXISTS lessons (
          id VARCHAR(80) PRIMARY KEY,
          subject_id VARCHAR(80) NOT NULL,
          title VARCHAR(180) NOT NULL,
          jenjang ENUM('SD', 'SMP', 'SMA') NOT NULL,
          kelas INT NOT NULL,
          order_index INT NOT NULL DEFAULT 1,
          duration_minutes INT NOT NULL DEFAULT 10,
          summary VARCHAR(255) NOT NULL,
          content_markdown MEDIUMTEXT NOT NULL,
          is_ai_saved TINYINT(1) NOT NULL DEFAULT 0,
          created_by_uid VARCHAR(64) NULL
        )
      `);
      await ensureColumn("lessons", "is_ai_saved", "TINYINT(1) NOT NULL DEFAULT 0");
      await ensureColumn("lessons", "created_by_uid", "VARCHAR(64) NULL");

      await pool.query(`
        CREATE TABLE IF NOT EXISTS user_lesson_progress (
          user_id VARCHAR(64) NOT NULL,
          lesson_id VARCHAR(80) NOT NULL,
          is_completed TINYINT(1) NOT NULL DEFAULT 0,
          is_bookmarked TINYINT(1) NOT NULL DEFAULT 0,
          updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          PRIMARY KEY (user_id, lesson_id)
        )
      `);

      const [fks] = await pool.query(
        `SELECT CONSTRAINT_NAME FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
         WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'user_lesson_progress'
           AND COLUMN_NAME = 'lesson_id' AND REFERENCED_TABLE_NAME = 'lessons'`,
        [DB_NAME]
      );
      for (const fk of fks) {
        await pool
          .query(
            `ALTER TABLE user_lesson_progress DROP FOREIGN KEY \`${fk.CONSTRAINT_NAME}\``
          )
          .catch(() => {});
      }

      await pool.query(`
        CREATE TABLE IF NOT EXISTS quiz_attempts (
          id VARCHAR(64) PRIMARY KEY,
          user_id VARCHAR(64) NOT NULL,
          lesson_id VARCHAR(80) NOT NULL,
          lesson_title VARCHAR(180) NOT NULL,
          subject_id VARCHAR(80) NOT NULL,
          score INT NOT NULL,
          correct_count INT NOT NULL,
          total_questions INT NOT NULL,
          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      `);

      await pool.query(`
        CREATE TABLE IF NOT EXISTS study_logs (
          date_key VARCHAR(20) NOT NULL,
          user_id VARCHAR(64) NOT NULL,
          minutes INT NOT NULL DEFAULT 0,
          PRIMARY KEY (date_key, user_id)
        )
      `);
    } catch (err) {
      schemaPromise = null;
      throw err;
    }
  })();
  return schemaPromise;
}

function authMiddleware(req, res, next) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: "Token tidak ditemukan" });
  try {
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch {
    res.status(401).json({ error: "Token tidak valid" });
  }
}

function normalizeUserPayload(body = {}) {
  return {
    uid: body.uid ? String(body.uid).trim() : null,
    name: body.name ? String(body.name).trim() : null,
    email: body.email ? String(body.email).trim().toLowerCase() : null,
    jenjang: body.jenjang || "SMP",
    kelas: Number(body.kelas || 7),
    photo_path: body.photo_path ?? body.photoPath ?? null,
    photo_base64: body.photo_base64 ?? body.photoBase64 ?? null,
    bio: body.bio ?? null,
    school_name: body.school_name ?? body.schoolName ?? null,
    city: body.city ?? null,
    phone: body.phone ?? null,
    learning_goal: body.learning_goal ?? body.learningGoal ?? null,
    email_verified:
      body.email_verified !== undefined
        ? body.email_verified ? 1 : 0
        : body.emailVerified !== undefined
          ? body.emailVerified ? 1 : 0
          : 1,
    streak_days: Number(body.streak_days ?? body.streakDays ?? 1),
    last_study_date: body.last_study_date ?? body.lastStudyDate ?? null,
    total_study_minutes: Number(
      body.total_study_minutes ?? body.totalStudyMinutes ?? 0
    ),
    xp_points: Number(body.xp_points ?? body.xpPoints ?? 0),
  };
}

app.get("/api/health", async (_req, res) => {
  try {
    await pool.query("SELECT 1");
    await ensureSchema();
    res.json({ ok: true, database: "mysql" });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

app.post("/api/auth/register", async (req, res) => {
  try {
    await ensureSchema();
    const data = normalizeUserPayload(req.body);
    const { password } = req.body;
    if (!data.name || !data.email || !password) {
      return res.status(400).json({ error: "Data pendaftaran tidak lengkap" });
    }

    const [existing] = await pool.query(
      `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE email = ?`,
      [data.email]
    );
    if (existing.length > 0) {
      return res.status(409).json({ error: "Email sudah terdaftar" });
    }

    const uid = data.uid || uuidv4();
    const hash = await bcrypt.hash(String(password), 10);
    const today = data.last_study_date || new Date().toISOString().slice(0, 10);

    await pool.query(
      `INSERT INTO users (uid, name, email, password_hash, jenjang, kelas, email_verified, streak_days, last_study_date, total_study_minutes, xp_points)
       VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?, 0, 0)`,
      [
        uid,
        data.name,
        data.email,
        hash,
        data.jenjang,
        data.kelas,
        data.email_verified,
        today,
      ]
    );

    const [rows] = await pool.query(
      `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE uid = ?`,
      [uid]
    );
    const token = jwt.sign({ uid, email: data.email }, JWT_SECRET, {
      expiresIn: "30d",
    });
    res.status(201).json({ token, user: rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/auth/login", async (req, res) => {
  try {
    await ensureSchema();
    const { email, password } = req.body;
    const cleanEmail = String(email || "").trim().toLowerCase();
    const [rows] = await pool.query("SELECT * FROM users WHERE email = ?", [
      cleanEmail,
    ]);
    if (rows.length === 0) {
      return res.status(401).json({ error: "Email atau kata sandi salah" });
    }
    const user = rows[0];
    if (!user.password_hash) {
      return res.status(401).json({
        error: "Akun belum memiliki kata sandi lokal, sinkronkan lewat Firebase.",
      });
    }
    const valid = await bcrypt.compare(password || "", user.password_hash);
    if (!valid) {
      return res.status(401).json({ error: "Email atau kata sandi salah" });
    }

    const token = jwt.sign({ uid: user.uid, email: user.email }, JWT_SECRET, {
      expiresIn: "30d",
    });
    delete user.password_hash;
    res.json({ token, user });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/users/sync-firebase", async (req, res) => {
  try {
    await ensureSchema();
    const data = normalizeUserPayload(req.body);
    if (!data.email) {
      return res.status(400).json({ error: "Email wajib diisi untuk sinkronisasi" });
    }

    const uid = data.uid || uuidv4();
    const today = data.last_study_date || new Date().toISOString().slice(0, 10);
    const rawPassword = req.body?.password ? String(req.body.password) : null;
    const passwordHash = rawPassword ? await bcrypt.hash(rawPassword, 10) : null;

    const [byUid] = await pool.query(
      `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE uid = ?`,
      [uid]
    );
    const [byEmail] =
      byUid.length === 0
        ? await pool.query(
            `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE email = ?`,
            [data.email]
          )
        : [byUid];

    let activeUid = uid;
    if (byEmail.length === 0) {
      await pool.query(
        `INSERT INTO users (uid, name, email, password_hash, jenjang, kelas, photo_path, photo_base64, bio, school_name, city, phone, learning_goal, email_verified, streak_days, last_study_date, total_study_minutes, xp_points)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          activeUid,
          data.name || data.email.split("@")[0],
          data.email,
          passwordHash,
          data.jenjang,
          data.kelas,
          data.photo_path,
          data.photo_base64,
          data.bio,
          data.school_name,
          data.city,
          data.phone,
          data.learning_goal,
          data.email_verified,
          data.streak_days,
          today,
          data.total_study_minutes,
          data.xp_points,
        ]
      );
    } else {
      const existing = byEmail[0];
      activeUid = existing.uid;
      await pool.query(
        `UPDATE users SET
           name = COALESCE(?, name),
           jenjang = ?,
           kelas = ?,
           photo_path = COALESCE(?, photo_path),
           photo_base64 = COALESCE(?, photo_base64),
           bio = COALESCE(?, bio),
           school_name = COALESCE(?, school_name),
           city = COALESCE(?, city),
           phone = COALESCE(?, phone),
           learning_goal = COALESCE(?, learning_goal),
           email_verified = ?,
           streak_days = GREATEST(streak_days, ?),
           last_study_date = COALESCE(?, last_study_date),
           total_study_minutes = GREATEST(total_study_minutes, ?),
           xp_points = GREATEST(xp_points, ?)
         WHERE uid = ?`,
        [
          data.name,
          data.jenjang || existing.jenjang,
          data.kelas || existing.kelas,
          data.photo_path,
          data.photo_base64,
          data.bio,
          data.school_name,
          data.city,
          data.phone,
          data.learning_goal,
          data.email_verified,
          data.streak_days,
          data.last_study_date,
          data.total_study_minutes,
          data.xp_points,
          activeUid,
        ]
      );
      if (passwordHash) {
        await pool.query(
          "UPDATE users SET password_hash = COALESCE(password_hash, ?) WHERE uid = ?",
          [passwordHash, activeUid]
        );
      }
    }

    const [rows] = await pool.query(
      `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE uid = ?`,
      [activeUid]
    );
    const token = jwt.sign({ uid: activeUid, email: data.email }, JWT_SECRET, {
      expiresIn: "30d",
    });
    res.json({ token, user: rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/auth/change-password", authMiddleware, async (req, res) => {
  try {
    await ensureSchema();
    const { currentPassword, newPassword } = req.body;
    if (!newPassword || String(newPassword).length < 6) {
      return res.status(400).json({ error: "Kata sandi baru minimal 6 karakter" });
    }
    const [rows] = await pool.query("SELECT password_hash FROM users WHERE uid = ?", [
      req.user.uid,
    ]);
    if (rows.length === 0) {
      return res.status(404).json({ error: "Pengguna tidak ditemukan" });
    }
    if (rows[0].password_hash) {
      const valid = await bcrypt.compare(
        currentPassword || "",
        rows[0].password_hash
      );
      if (!valid) {
        return res.status(401).json({ error: "Kata sandi saat ini salah" });
      }
    }

    const nextHash = await bcrypt.hash(newPassword, 10);
    await pool.query("UPDATE users SET password_hash = ? WHERE uid = ?", [
      nextHash,
      req.user.uid,
    ]);
    res.json({ ok: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/auth/forgot-password", async (req, res) => {
  const email = String(req.body?.email || "").trim().toLowerCase();
  if (!email) return res.status(400).json({ error: "Email wajib diisi" });
  res.json({ ok: true, message: "Instruksi reset dikirim jika email terdaftar." });
});

app.get("/api/users/me", authMiddleware, async (req, res) => {
  try {
    await ensureSchema();
    const [rows] = await pool.query(
      `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE uid = ?`,
      [req.user.uid]
    );
    if (rows.length === 0) {
      return res.status(404).json({ error: "Pengguna tidak ditemukan" });
    }
    res.json({ user: rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.put("/api/users/me", authMiddleware, async (req, res) => {
  try {
    await ensureSchema();
    const data = normalizeUserPayload(req.body);
    await pool.query(
      `UPDATE users
       SET name = COALESCE(?, name), jenjang = ?, kelas = ?, photo_path = ?, photo_base64 = ?, bio = ?, school_name = ?, city = ?, phone = ?, learning_goal = ?, streak_days = ?, last_study_date = ?, total_study_minutes = ?, xp_points = ?
       WHERE uid = ?`,
      [
        data.name,
        data.jenjang,
        data.kelas,
        data.photo_path,
        data.photo_base64,
        data.bio,
        data.school_name,
        data.city,
        data.phone,
        data.learning_goal,
        data.streak_days,
        data.last_study_date,
        data.total_study_minutes,
        data.xp_points,
        req.user.uid,
      ]
    );
    const [rows] = await pool.query(
      `SELECT ${USER_PROFILE_COLUMNS} FROM users WHERE uid = ?`,
      [req.user.uid]
    );
    if (rows.length === 0) {
      return res.status(404).json({ error: "Pengguna tidak ditemukan" });
    }
    res.json({ user: rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/progress/lesson", authMiddleware, async (req, res) => {
  try {
    await ensureSchema();
    const { lessonId, isCompleted, isBookmarked } = req.body;
    await pool.query(
      `INSERT INTO user_lesson_progress (user_id, lesson_id, is_completed, is_bookmarked)
       VALUES (?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE is_completed = VALUES(is_completed), is_bookmarked = VALUES(is_bookmarked)`,
      [req.user.uid, lessonId, isCompleted ? 1 : 0, isBookmarked ? 1 : 0]
    );
    res.json({ ok: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/quizzes/attempt", authMiddleware, async (req, res) => {
  try {
    await ensureSchema();
    const {
      id,
      lessonId,
      lessonTitle,
      subjectId,
      score,
      correctCount,
      totalQuestions,
    } = req.body;
    await pool.query(
      `INSERT INTO quiz_attempts (id, user_id, lesson_id, lesson_title, subject_id, score, correct_count, total_questions)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        id || uuidv4(),
        req.user.uid,
        lessonId,
        lessonTitle,
        subjectId,
        score,
        correctCount,
        totalQuestions,
      ]
    );
    res.status(201).json({ ok: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/ai/ask", async (req, res) => {
  try {
    const {
      prompt,
      jenjang,
      kelas,
      subjectName,
      history,
      imageBase64,
      imageMimeType,
    } = req.body;
    if (!prompt && !imageBase64) {
      return res.status(400).json({ error: "Pertanyaan kosong" });
    }
    if (!process.env.GEMINI_API_KEY) {
      return res.status(503).json({ error: "GEMINI_API_KEY belum dikonfigurasi" });
    }

    const systemInstruction = [
      `Kamu adalah "AI Tutor RBF Edu", asisten belajar untuk siswa SD, SMP, dan SMA di aplikasi RBF Edu.`,
      `Siswa berada di jenjang ${jenjang || "SMP"} kelas ${kelas || 7}, topik: ${subjectName || "Umum"}.`,
      `Jawab langsung ke inti materi atau langkah penyelesaian soal secara ringkas, jelas, dan padat tanpa basa-basi pembuka maupun penutup (hindari kalimat sapaan seperti "Halo Adik", "Kakak siap membantu", "Semoga bermanfaat", atau mengulang soal).`,
      `Untuk soal hitungan atau gambar soal, langsung tuliskan konsep/rumus, langkah perhitungan singkat, dan hasil akhirnya.`,
      `Jika siswa melampirkan gambar soal atau catatan, langsung baca dan bahas isi gambar tersebut tanpa bertele-tele.`,
      `Jika pertanyaan di luar lingkup pendidikan atau aplikasi RBF Edu, tolak singkat dalam satu kalimat lalu arahkan kembali ke topik belajar.`,
      `Gunakan LaTeX ($...$ untuk inline, $$...$$ untuk blok rumus) jika menulis rumus, dan gunakan \\times atau × untuk perkalian.`,
      `PENTING: Jangan pernah menggunakan tanda bintang (* atau **) ataupun tanda pagar (#, ##, ###) pada jawaban. Tulis paragraf biasa, penomoran 1. 2. 3., atau tanda hubung (-).`,
    ].join(" ");

    const contents = [];
    if (Array.isArray(history)) {
      for (const item of history.slice(-8)) {
        if (item?.content) {
          contents.push({
            role: item.isUser ? "user" : "model",
            parts: [{ text: String(item.content) }],
          });
        }
      }
    }
    const userParts = [
      { text: String(prompt || "Tolong jelaskan isi gambar ini.") },
    ];
    if (imageBase64) {
      userParts.push({
        inlineData: {
          mimeType: String(imageMimeType || "image/jpeg"),
          data: String(imageBase64),
        },
      });
    }
    contents.push({ role: "user", parts: userParts });

    const models = [
      "gemini-3.5-flash-lite",
      "gemini-3.6-flash",
      "gemini-3.8-flash",
    ];
    let lastError = "";

    for (const model of models) {
      const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), imageBase64 ? 35000 : 20000);
      try {
        const r = await fetch(url, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "x-goog-api-key": process.env.GEMINI_API_KEY,
          },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: systemInstruction }] },
            contents,
            generationConfig: { temperature: 0.35, maxOutputTokens: 2048 },
          }),
          signal: controller.signal,
        });
        if (r.ok) {
          const json = await r.json();
          const parts = json?.candidates?.[0]?.content?.parts || [];
          const textParts = parts
            .filter((p) => p?.text && p?.thought !== true)
            .map((p) => p.text.trim())
            .filter(Boolean);
          const reply =
            textParts.join("\n\n") ||
            parts.find((p) => p?.text)?.text?.trim();
          if (reply) {
            return res.json({ reply, model });
          }
        } else {
          lastError = await r.text();
        }
      } catch (err) {
        lastError = err.message;
      } finally {
        clearTimeout(timer);
      }
    }

    return res.status(502).json({ error: "Layanan Gemini sedang bermasalah", detail: lastError });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/lessons/save-ai", authMiddleware, async (req, res) => {
  try {
    await ensureSchema();
    const {
      id,
      subjectId,
      subjectName,
      subjectDescription,
      subjectIconKey,
      subjectColorHex,
      title,
      jenjang,
      kelas,
      summary,
      contentMarkdown,
    } = req.body;
    await pool.query(
      `INSERT INTO subjects (id, name, jenjang, kelas, description, icon_key, color_hex)
       VALUES (?, ?, ?, ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE name = VALUES(name)`,
      [
        subjectId,
        subjectName || subjectId,
        jenjang || "SMP",
        Number(kelas || 7),
        subjectDescription || "",
        subjectIconKey || "school",
        Number(subjectColorHex || 4280391411),
      ]
    );
    await pool.query(
      `INSERT INTO lessons (id, subject_id, title, jenjang, kelas, order_index, duration_minutes, summary, content_markdown, is_ai_saved, created_by_uid)
       VALUES (?, ?, ?, ?, ?, 99, 5, ?, ?, 1, ?)
       ON DUPLICATE KEY UPDATE title = VALUES(title), summary = VALUES(summary), content_markdown = VALUES(content_markdown)`,
      [
        id || uuidv4(),
        subjectId,
        title,
        jenjang,
        kelas,
        summary,
        contentMarkdown,
        req.user.uid,
      ]
    );
    res.status(201).json({ ok: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

const PORT = Number(process.env.PORT || 3000);
ensureSchema()
  .catch((err) => {
    console.warn(`[Schema] Menunggu koneksi MySQL untuk migrasi awal: ${err.message}`);
  })
  .finally(() => {
    app.listen(PORT, () =>
      console.log(`RBF Edu MySQL API running on port ${PORT}`)
    );
  });
