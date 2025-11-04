import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  final String userEmail;

  const ProfileScreen({
    super.key,
    required this.userId,
    required this.userEmail,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<dynamic> userAnimals = [];
  bool isLoading = true;

  Future<void> fetchUserAnimals() async {
    try {
      final response = await http.get(
        Uri.parse("http://localhost:3000/api/animals/user/${widget.userId}"),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          userAnimals = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint("⚠️ Қате: $e");
    }
  }

  Future<void> _deleteAnimal(String animalId) async {
    try {
      final response = await http.delete(
        Uri.parse("http://localhost:3000/api/animals/$animalId"),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': widget.userId}),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Жануар өшірілді")));
        fetchUserAnimals();
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Қате: ${response.body}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Қате: $e")));
    }
  }

  void _editAnimal(Map<String, dynamic> animal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${animal['name']} өңдеу"),
        content: const Text("Өңдеу функциясы әзірленуде..."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Жабу"),
          ),
        ],
      ),
    );
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    fetchUserAnimals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: const Text("👤 Менің профилім"),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: "Шығу",
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 👤 Пайдаланушы ақпараты
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.green.shade300,
                          radius: 28,
                          child: const Icon(Icons.person,
                              size: 28, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.userEmail,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            // 🌾 Тек бір статус чип
                            const Chip(
                              label: Text("Ауыл кәсіпкері 🌾"),
                              labelStyle: TextStyle(color: Colors.white),
                              backgroundColor: Colors.green,
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🐄 Менің малдарым
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Менің жануарларым",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        radius: 14,
                        child: Text(
                          userAnimals.length.toString(),
                          style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  userAnimals.isEmpty
                      ? const Center(
                          child: Text("Малдар табылмады 😔"),
                        )
                      : Column(
                          children: userAnimals.map((animal) {
                            final base64Image = animal['image'];
                            final imageWidget = base64Image != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(
                                      base64Decode(base64Image),
                                      width: double.infinity,
                                      height: 140,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    height: 140,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.image, size: 50),
                                  );

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 3),
                                  )
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  imageWidget,
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          animal['name'] ?? 'Белгісіз',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                        Text(
                                          animal['type'] ?? '',
                                          style: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          "${animal['price']} ₸",
                                          style: const TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            ElevatedButton.icon(
                                              onPressed: () =>
                                                  _editAnimal(animal),
                                              icon: const Icon(Icons.edit,
                                                  size: 18),
                                              label: const Text("Өңдеу"),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.green.shade100,
                                                foregroundColor:
                                                    Colors.green.shade900,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            ElevatedButton.icon(
                                              onPressed: () =>
                                                  _deleteAnimal(animal['_id']),
                                              icon: const Icon(Icons.delete,
                                                  size: 18),
                                              label: const Text("Өшіру"),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.red.shade100,
                                                foregroundColor:
                                                    Colors.red.shade900,
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ],
              ),
            ),
    );
  }
}
