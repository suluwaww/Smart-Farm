import mongoose from "mongoose";

const animalSchema = new mongoose.Schema({
  name: { 
    type: String, 
    required: true 
  },
  price: { 
    type: Number, 
    required: true 
  },
  age: { 
    type: Number 
  },
  weight: { 
    type: Number 
  },
  image: { 
    type: String 
  },
  city: { 
    type: String 
  },
  village: { 
    type: String 
  },
  description: { 
    type: String 
  },
  phone: { 
    type: String 
  },
  userId: { 
    type: mongoose.Schema.Types.ObjectId, 
    ref: "User", 
    required: true 
  },
  userEmail: { 
    type: String, 
    required: true 
  }
}, {
  timestamps: true
});

const Animal = mongoose.model("Animal", animalSchema);

export default Animal;