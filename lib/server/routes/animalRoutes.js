import express from "express";
import multer from "multer";
import Animal from "../models/Animal.js";

const router = express.Router();

const storage = multer.memoryStorage();
const upload = multer({ 
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 } // 10MB
});

router.get("/", async (req, res) => {
  try {
    const animals = await Animal.find().sort({ createdAt: -1 });
    res.json(animals);
  } catch (err) {
    console.error(" Малдарды алу қатесі:", err);
    res.status(500).json({ message: "Малдарды алу кезінде қате орын алды", error: err.message });
  }
});

router.get("/user/:userId", async (req, res) => {
  try {
    const animals = await Animal.find({ userId: req.params.userId }).sort({ createdAt: -1 });
    res.json(animals);
  } catch (err) {
    console.error("Пайдаланушы малдарын алу қатесі:", err);
    res.status(500).json({ message: "Пайдаланушы малдарын алу кезінде қате орын алды", error: err.message });
  }
});

router.post("/", upload.single("image"), async (req, res) => {
  try {
    const { name, price, age, weight, city, village, description, phone, userId, userEmail } = req.body;
    
    if (!name || !price || !userId || !userEmail) {
      return res.status(400).json({ message: "Міндетті өрістер: name, price, userId, userEmail" });
    }

    const newAnimal = new Animal({
      name,
      price: Number(price),
      age: age ? Number(age) : undefined,
      weight: weight ? Number(weight) : undefined,
      image: req.file ? req.file.buffer.toString('base64') : null,
      city, village, description, phone, userId, userEmail
    });

    await newAnimal.save();
    res.status(200).json({ message: " Жануар қосылды", animal: newAnimal });
  } catch (err) {
    console.error(" Жануар қосу қатесі:", err);
    res.status(500).json({ message: "Мал қосу кезінде қате орын алды", error: err.message });
  }
});

// 🔹 Бір малды алу
router.get("/:id", async (req, res) => {
  try {
    const animal = await Animal.findById(req.params.id);
    if (!animal) return res.status(404).json({ message: "Жануар табылмады" });
    res.json(animal);
  } catch (err) {
    console.error(" Жануарды алу қатесі:", err);
    res.status(500).json({ message: "Жануарды алу кезінде қате орын алды", error: err.message });
  }
});

router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const { userId } = req.body;

    if (!userId) return res.status(400).json({ message: "userId қажет" });

    const animal = await Animal.findById(id);
    if (!animal) return res.status(404).json({ message: "Жануар табылмады" });
    if (animal.userId.toString() !== userId) return res.status(403).json({ message: "Сізге бұл әрекетке рұқсат жоқ" });

    await Animal.findByIdAndDelete(id);
    res.json({ message: "Жануар өшірілді" });
  } catch (err) {
    console.error(" Жануарды өшіру қатесі:", err);
    res.status(500).json({ message: "Жануарды өшіру кезінде қате орын алды", error: err.message });
  }
});

router.put("/:id", upload.single("image"), async (req, res) => {
  try {
    const { id } = req.params;
    const { userId, ...updateData } = req.body;

    if (!userId) return res.status(400).json({ message: "userId қажет" });

    const animal = await Animal.findById(id);
    if (!animal) return res.status(404).json({ message: "Мал табылмады" });
    if (animal.userId.toString() !== userId) return res.status(403).json({ message: "Сізге бұл әрекетке рұқсат жоқ" });

    if (updateData.price) updateData.price = Number(updateData.price);
    if (updateData.age) updateData.age = Number(updateData.age);
    if (updateData.weight) updateData.weight = Number(updateData.weight);
    if (req.file) updateData.image = req.file.buffer.toString('base64');

    const updatedAnimal = await Animal.findByIdAndUpdate(id, updateData, { new: true, runValidators: true });
    res.json({ message: "Мал жаңартылды", animal: updatedAnimal });
  } catch (err) {
    console.error(" Малды жаңарту қатесі:", err);
    res.status(500).json({ message: "Малды жаңарту кезінде қате орын алды", error: err.message });
  }
});

export default router;