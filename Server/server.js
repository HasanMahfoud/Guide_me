const express = require("express");
const cors = require("cors");
require("./db"); // تشغيل الاتصال بقاعدة البيانات

const usersRoutes = require("./routes");

const app = express();
app.use(express.json());
app.use(cors());

// ربط مسارات المستخدمين تحت /api/users
app.use("/api/users", usersRoutes);

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});
