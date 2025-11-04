import express from "express";
import mongoose from "mongoose";
import cors from "cors";
import bcrypt from "bcryptjs";
import dotenv from "dotenv";
dotenv.config();

const app = express();

app.use((req, res, next) => {
  res.setHeader("Access-Control-Allow-Private-Network", "true");
  next();
});

app.options("*", (req, res) => {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
  res.setHeader("Access-Control-Allow-Private-Network", "true");
  return res.status(204).end();
});

app.use(
  cors({
    origin: "*",
    methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
  })
);

app.use(express.json({ limit: "10mb" }));
app.use(express.urlencoded({ extended: true, limit: "10mb" }));

const mongoUri =
  process.env.MONGO_URI ||
  "mongodb+srv://myuser:19712612s@cluster0.46d94xf.mongodb.net/agroapp_db?retryWrites=true&w=majority&appName=Cluster0";

async function connectWithRetry(retries = 3, delayMs = 5000) {
  try {
    await mongoose.connect(mongoUri, {
      serverSelectionTimeoutMS: 10000,
      connectTimeoutMS: 10000,
    });
    console.log("✅ MongoDB Atlas қосылды");
  } catch (err) {
    console.error("MongoDB connection error:", err);
    if (retries > 0) {
      console.log(`Retry connecting in ${delayMs / 1000}s... (${retries} left)`);
      setTimeout(() => connectWithRetry(retries - 1, delayMs), delayMs);
    } else {
      console.error(" All retries failed. Check network/URI/Atlas whitelist.");
    }
  }
}

connectWithRetry();

mongoose.connection.on("connected", () => console.log("mongoose connected"));
mongoose.connection.on("error", (err) => console.error("mongoose error", err));
mongoose.connection.on("disconnected", () => console.warn(" mongoose disconnected"));

// User схемасы
const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
}, {
  timestamps: true
});

const User = mongoose.model("User", userSchema);

// Animal схемасы (сервер ішінде анықтау)
const animalSchema = new mongoose.Schema({
  name: { type: String, required: true },
  price: { type: Number, required: true },
  age: { type: Number },
  weight: { type: Number },
  image: { type: String },
  city: { type: String },
  village: { type: String },
  description: { type: String },
  phone: { type: String },
  userId: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
  userEmail: { type: String, required: true }
}, {
  timestamps: true
});

const Animal = mongoose.model("Animal", animalSchema);

// ТІРКЕЛУ
app.post("/register", async (req, res) => {
  try {
    let { email, password } = req.body;
    console.log("📝 Тіркелу әрекеті:", { email, password: password ? '***' : 'undefined' });
    
    if (!email || !password) {
      return res.status(400).json({ message: "Email және пароль керек" });
    }

    email = email.trim().toLowerCase();

    const oldUser = await User.findOne({ email });
    if (oldUser) {
      return res.status(400).json({ message: "Бұл email бұрын тіркелген" });
    }

    const hashedPassword = await bcrypt.hash(password, 12);
    const newUser = new User({ email, password: hashedPassword });
    await newUser.save();

    console.log("✅ Тіркелген пайдаланушы:", email);
    res.status(200).json({ 
      message: "✅ Тіркелу сәтті өтті!",
      user: {
        id: newUser._id,
        email: newUser.email
      }
    });
  } catch (err) {
    console.error("❌ Тіркелу қатесі:", err);
    res.status(500).json({ message: "Сервер қатесі", error: err.message });
  }
});

// КІРУ
app.post("/login", async (req, res) => {
  try {
    let { email, password } = req.body;
    console.log("🔐 Кіру әрекеті:", { email });
    if (!email || !password) {
      return res.status(400).json({ message: "Email және пароль керек" });
    }

    email = email.trim().toLowerCase();

    const user = await User.findOne({ email });
    if (!user) {
      console.log("❌ Пайдаланушы табылмады:", email);
      return res.status(400).json({ message: "Қате email немесе пароль" });
    }

    console.log("🔑 Парольді тексеру...");
    const isMatch = await bcrypt.compare(password, user.password);
    console.log("🔑 Пароль сәйкестігі:", isMatch);

    if (!isMatch) {
      return res.status(400).json({ message: "Қате email немесе пароль" });
    }

    res.status(200).json({ 
      message: "✅ Кіру сәтті өтті", 
      user: { 
        email: user.email, 
        id: user._id 
      } 
    });
  } catch (err) {
    console.error("❌ Кіру қатесі:", err);
    res.status(500).json({ message: "Сервер қатесі", error: err.message });
  }
});

// ANIMAL API ЭНДПОИНТТЕРІ

// 🔹 Барлық малдарды алу
app.get("/api/animals", async (req, res) => {
  try {
    console.log("📋 Барлық малдарды алу сұранысы");
    const animals = await Animal.find().sort({ createdAt: -1 });
    console.log(`✅ ${animals.length} мал табылды`);
    res.json(animals);
  } catch (err) {
    console.error("❌ Малдарды алу қатесі:", err);
    res.status(500).json({ 
      message: "Малдарды алу кезінде қате орын алды", 
      error: err.message 
    });
  }
});

// 🔹 Пайдаланушының малдарын алу
app.get("/api/animals/user/:userId", async (req, res) => {
  try {
    const { userId } = req.params;
    console.log(`📋 Пайдаланушы ${userId} малдарын алу`);
    
    const animals = await Animal.find({ userId: userId }).sort({ createdAt: -1 });
    console.log(`✅ ${animals.length} мал табылды`);
    res.json(animals);
  } catch (err) {
    console.error("❌ Пайдаланушы малдарын алу қатесі:", err);
    res.status(500).json({ 
      message: "Пайдаланушы малдарын алу кезінде қате орын алды", 
      error: err.message 
    });
  }
});

// 🔹 Жаңа мал қосу (multer жоқ қарапайым нұсқа)
app.post("/api/animals", async (req, res) => {
  try {
    console.log("➕ Жаңа мал қосу сұранысы");
    console.log("📦 Деректер:", JSON.stringify(req.body, null, 2));

    const { 
      name, 
      price, 
      age, 
      weight, 
      city, 
      village, 
      description, 
      phone, 
      userId, 
      userEmail,
      image 
    } = req.body;

    // Міндетті өрістерді тексеру
    if (!name || !price || !userId || !userEmail) {
      console.log("❌ Міндетті өрістер жоқ:", { name, price, userId, userEmail });
      return res.status(400).json({ 
        message: "Міндетті өрістер: name, price, userId, userEmail" 
      });
    }

    // Сандық мәндерді түрлендіру
    const priceNumber = Number(price);
    const ageNumber = age ? Number(age) : null;
    const weightNumber = weight ? Number(weight) : null;

    if (isNaN(priceNumber)) {
      return res.status(400).json({ 
        message: "Баға сан болуы керек" 
      });
    }

    // Жаңа малды жасау
    const newAnimal = new Animal({
      name: name.toString(),
      price: priceNumber,
      age: ageNumber,
      weight: weightNumber,
      image: image || null,
      city: city || '',
      village: village || '',
      description: description || '',
      phone: phone || '',
      userId: userId,
      userEmail: userEmail
    });

    await newAnimal.save();
    console.log("✅ Мал сәтті қосылды:", name);
    
    res.status(200).json({ 
      message: "✅ Мал қосылды", 
      animal: newAnimal 
    });
  } catch (err) {
    console.error("❌ Мал қосу қатесі:", err);
    res.status(500).json({ 
      message: "Мал қосу кезінде қате орын алды", 
      error: err.message 
    });
  }
});

// 🔹 Бір малды алу
app.get("/api/animals/:id", async (req, res) => {
  try {
    const { id } = req.params;
    console.log(`📋 Мал ${id} алу`);

    const animal = await Animal.findById(id);
    if (!animal) {
      return res.status(404).json({ message: "Мал табылмады" });
    }

    res.json(animal);
  } catch (err) {
    console.error("❌ Малды алу қатесі:", err);
    res.status(500).json({ 
      message: "Малды алу кезінде қате орын алды", 
      error: err.message 
    });
  }
});

app.delete("/api/animals/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const { userId } = req.body;

    console.log(`🗑️ Мал ${id} өшіру, пайдаланушы: ${userId}`);

    if (!userId) {
      return res.status(400).json({ message: "userId қажет" });
    }

    const animal = await Animal.findById(id);
    if (!animal) {
      return res.status(404).json({ message: "Мал табылмады" });
    }

    // Тек иесі өшіре алады
    if (animal.userId.toString() !== userId) {
      return res.status(403).json({ message: "Сізге бұл әрекетке рұқсат жоқ" });
    }

    await Animal.findByIdAndDelete(id);
    console.log("✅ Мал сәтті өшірілді");

    res.json({ message: "Мал өшірілді" });
  } catch (err) {
    console.error("❌ Малды өшіру қатесі:", err);
    res.status(500).json({ 
      message: "Малды өшіру кезінде қате орын алды", 
      error: err.message 
    });
  }
});

// DEBUG ЭНДПОИНТТЕР
app.get("/debug/users", async (req, res) => {
  try {
    const users = await User.find({});
    res.json(users);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get("/debug/animals", async (req, res) => {
  try {
    const animals = await Animal.find({});
    res.json(animals);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/debug/reset-users", async (req, res) => {
  try {
    await User.deleteMany({});
    await Animal.deleteMany({});
    res.json({ message: "✅ Барлық пайдаланушылар және малдар өшірілді" });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get("/ping", (req, res) => res.send("pong"));

// Негізгі бет
app.get("/", (req, res) => {
  res.json({
    message: "AgroApp Server is Running! 🚀",
    endpoints: {
      auth: ["POST /register", "POST /login"],
      animals: ["GET /api/animals", "POST /api/animals", "GET /api/animals/user/:userId"],
      debug: ["GET /debug/users", "GET /debug/animals", "POST /debug/reset-users"]
    }
  });
});

const PORT = 3000;
app.listen(PORT, "localhost", () => {
  console.log(`🚀 Сервер http://localhost:${PORT} адресінде жұмыс істеп тұр`);
  console.log(`🔧 API эндпоинттері:`);
  console.log(`   POST /register - Тіркелу`);
  console.log(`   POST /login - Кіру`);
  console.log(`   GET  /api/animals - Барлық малдар`);
  console.log(`   POST /api/animals - Жаңа мал қосу`);
  console.log(`   GET  /api/animals/user/:userId - Пайдаланушы малдары`);
});