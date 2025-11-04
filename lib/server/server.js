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
    if (retries > 0)
      setTimeout(() => connectWithRetry(retries - 1, delayMs), delayMs);
  }
}

connectWithRetry();

const userSchema = new mongoose.Schema(
  { email: { type: String, required: true, unique: true }, password: { type: String, required: true } },
  { timestamps: true }
);
const User = mongoose.model("User", userSchema);

const animalSchema = new mongoose.Schema(
  {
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
    userEmail: { type: String, required: true },
  },
  { timestamps: true }
);
const Animal = mongoose.model("Animal", animalSchema);

app.post("/register", async (req, res) => {
  try {
    let { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ message: "Email және пароль керек" });
    email = email.trim().toLowerCase();
    if (await User.findOne({ email }))
      return res.status(400).json({ message: "Бұл email бұрын тіркелген" });
    const hashed = await bcrypt.hash(password, 12);
    const newUser = new User({ email, password: hashed });
    await newUser.save();
    res.status(200).json({ message: "✅ Тіркелу сәтті өтті!", user: { id: newUser._id, email: newUser.email } });
  } catch (err) {
    res.status(500).json({ message: "Сервер қатесі", error: err.message });
  }
});

app.post("/login", async (req, res) => {
  try {
    let { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ message: "Email және пароль керек" });
    email = email.trim().toLowerCase();
    const user = await User.findOne({ email });
    if (!user || !(await bcrypt.compare(password, user.password)))
      return res.status(400).json({ message: "Қате email немесе пароль" });
    res.status(200).json({ message: "✅ Кіру сәтті өтті", user: { email: user.email, id: user._id } });
  } catch (err) {
    res.status(500).json({ message: "Сервер қатесі", error: err.message });
  }
});

app.get("/api/animals", async (req, res) => {
  try {
    const animals = await Animal.find().sort({ createdAt: -1 });
    res.json(animals);
  } catch (err) {
    res.status(500).json({ message: "Жануарларды алу кезінде қате", error: err.message });
  }
});

app.get("/api/animals/user/:userId", async (req, res) => {
  try {
    const animals = await Animal.find({ userId: req.params.userId }).sort({ createdAt: -1 });
    res.json(animals);
  } catch (err) {
    res.status(500).json({ message: "Пайдаланушы жануарларын алу кезінде қате", error: err.message });
  }
});

app.post("/api/animals", async (req, res) => {
  try {
    const { name, price, age, weight, city, village, description, phone, userId, userEmail, image } = req.body;
    if (!name || !price || !userId || !userEmail)
      return res.status(400).json({ message: "Міндетті өрістер: name, price, userId, userEmail" });
    const animal = new Animal({
      name,
      price: Number(price),
      age: age ? Number(age) : null,
      weight: weight ? Number(weight) : null,
      image: image || null,
      city: city || "",
      village: village || "",
      description: description || "",
      phone: phone || "",
      userId,
      userEmail,
    });
    await animal.save();
    res.status(200).json({ message: "✅ Жануар қосылды", animal });
  } catch (err) {
    res.status(500).json({ message: "Жануар қосу қатесі", error: err.message });
  }
});

app.get("/api/animals/:id", async (req, res) => {
  try {
    const animal = await Animal.findById(req.params.id);
    if (!animal) return res.status(404).json({ message: "Жануар табылмады" });
    res.json(animal);
  } catch (err) {
    res.status(500).json({ message: "Жануарды алу қатесі", error: err.message });
  }
});

app.delete("/api/animals/:id", async (req, res) => {
  try {
    const { userId } = req.body;
    const animal = await Animal.findById(req.params.id);
    if (!animal) return res.status(404).json({ message: "Жануар табылмады" });
    if (animal.userId.toString() !== userId)
      return res.status(403).json({ message: "Рұқсат жоқ" });
    await Animal.findByIdAndDelete(req.params.id);
    res.json({ message: "✅ Жануар өшірілді" });
  } catch (err) {
    res.status(500).json({ message: "Жануарды өшіру қатесі", error: err.message });
  }
});

app.get("/", (req, res) =>
  res.json({
    message: "AgroApp Server is Running! 🚀",
    endpoints: {
      auth: ["POST /register", "POST /login"],
      animals: ["GET /api/animals", "POST /api/animals", "GET /api/animals/user/:userId"],
    },
  })
);

app.listen(3000, "localhost", () => console.log("🚀 Сервер http://localhost:3000 жұмыс істеп тұр"));
