const express = require("express");
const router = express.Router();
const db = require("./db");

// GET: جلب جميع المستخدمين
router.get("/", (req, res) => {
  const query = "SELECT * FROM users";
  db.query(query, (err, results) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    res.json(results);
  });
});

// GET: جلب مستخدم واحد حسب id
router.get("/:id", (req, res) => {
  const { id } = req.params;
  const query = "SELECT * FROM users WHERE id = ?";

  db.query(query, [id], (err, results) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    if (results.length === 0) {
      return res.status(404).json({ message: "المستخدم غير موجود" });
    }
    res.json(results[0]);
  });
});

// PUT: تعديل بيانات مستخدم حسب id
// router.put("/:id", (req, res) => {
//   const { id } = req.params;
//   const { name, email } = req.body; // عدّل أسماء الحقول حسب أعمدة جدول users لديك

//   const query = "UPDATE users SET name = ?, email = ? WHERE id = ?";
//   db.query(query, [name, email, id], (err, result) => {
//     if (err) {
//       return res.status(500).json({ error: err.message });
//     }
//     if (result.affectedRows === 0) {
//       return res.status(404).json({ message: "المستخدم غير موجود للتعديل" });
//     }
//     res.json({ message: "تم تحديث البيانات بنجاح", id });
//   });
// });

module.exports = router;
