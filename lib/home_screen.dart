import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add_animal_screen.dart';
import 'profile_screen.dart';
import 'animal_detail_screen.dart';

class SuluScreen extends StatefulWidget {
  final String userId;
  final String userEmail;

  const SuluScreen({super.key, required this.userId, required this.userEmail});

  @override
  State<SuluScreen> createState() => _SuluScreenState();
}

class _SuluScreenState extends State<SuluScreen> {
  List<dynamic> animals = [];
  bool isLoading = true;
  String searchText = "";
  String errorMessage = "";

  Future<void> fetchAnimals() async {
    try {
      final response = await http
          .get(Uri.parse("http://localhost:3000/api/animals"))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          animals = data;
          isLoading = false;
          errorMessage = "";
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "Сервер қатесі: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Қосылым қатесі: $e";
      });
    }
  }

  void _showAnimalDetail(Map<String, dynamic> animal) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => AnimalDetailScreen(animal: animal)));
  }

  void _refreshData() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });
    await fetchAnimals();
  }

  @override
  void initState() {
    super.initState();
    fetchAnimals();
  }

  @override
  Widget build(BuildContext context) {
    final filteredAnimals = animals.where((animal) {
      final name = (animal['name'] ?? '').toString().toLowerCase();
      final city = (animal['city'] ?? '').toString().toLowerCase();
      final searchLower = searchText.toLowerCase();
      return name.contains(searchLower) || city.contains(searchLower);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: Colors.green.shade700,
                  borderRadius: BorderRadius.circular(10)),
              child:
                  const Icon(Icons.agriculture, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Smart Farm',
                    style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 20)),
                Text('Ауылшаруашылық нарығы',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh, color: Colors.green),
              onPressed: _refreshData,
              tooltip: "Жаңарту"),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.grey),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ProfileScreen(
                        userId: widget.userId, userEmail: widget.userEmail))),
            tooltip: "Профиль",
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  CircularProgressIndicator(
                      color: Colors.green, strokeWidth: 2),
                  SizedBox(height: 16),
                  Text("Деректер жүктелуде..."),
                ]))
          : errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                      Icon(Icons.error_outline,
                          size: 64, color: Colors.red.shade400),
                      const SizedBox(height: 16),
                      Text(errorMessage,
                          style:
                              const TextStyle(fontSize: 16, color: Colors.red),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                          onPressed: _refreshData,
                          icon: const Icon(Icons.refresh),
                          label: const Text("Қайта жүктеу")),
                    ]))
              : Column(children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Жануар түрі, қала бойынша іздеу...',
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                      onChanged: (value) => setState(() => searchText = value),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${filteredAnimals.length} жануар табылды',
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500)),
                        Text('Барлығы: ${animals.length}',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: filteredAnimals.isEmpty
                        ? Center(
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                Icon(Icons.search_off,
                                    size: 64, color: Colors.grey.shade300),
                                const SizedBox(height: 16),
                                const Text("Жануарлар табылмады",
                                    style: TextStyle(
                                        fontSize: 18, color: Colors.grey)),
                                const SizedBox(height: 8),
                                Text(
                                  searchText.isEmpty
                                      ? "Әлі ешқандай жануар қосылмаған"
                                      : "Іздеу сөзін өзгертіп көріңіз",
                                  style: TextStyle(color: Colors.grey.shade500),
                                ),
                              ]))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredAnimals.length,
                            itemBuilder: (context, index) {
                              final animal = filteredAnimals[index];
                              final imageBase64 = animal['image'];

                              Widget imageWidget = Container(
                                height: 180,
                                decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.pets,
                                          size: 50,
                                          color: Colors.grey.shade400),
                                      const SizedBox(height: 8),
                                      Text("Сурет жоқ",
                                          style: TextStyle(
                                              color: Colors.grey.shade500)),
                                    ]),
                              );

                              if (imageBase64 != null &&
                                  imageBase64.isNotEmpty) {
                                try {
                                  imageWidget = Image.memory(
                                      base64Decode(imageBase64),
                                      width: double.infinity,
                                      height: 180,
                                      fit: BoxFit.cover);
                                } catch (e) {}
                              }

                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                child: InkWell(
                                  onTap: () => _showAnimalDetail(animal),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Column(children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(12)),
                                      child: imageWidget,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                                animal['name'] ??
                                                    'Белгісіз мал',
                                                style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            const SizedBox(height: 8),
                                            Text(
                                                "${animal['price']?.toString() ?? '0'} ₸",
                                                style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.green)),
                                            const SizedBox(height: 8),
                                            if (animal['age'] != null ||
                                                animal['weight'] != null)
                                              Row(children: [
                                                if (animal['age'] != null) ...[
                                                  Icon(Icons.cake,
                                                      size: 14,
                                                      color:
                                                          Colors.grey.shade500),
                                                  const SizedBox(width: 4),
                                                  Text("${animal['age']} жас",
                                                      style: TextStyle(
                                                          color: Colors
                                                              .grey.shade600,
                                                          fontSize: 12)),
                                                  const SizedBox(width: 16),
                                                ],
                                                if (animal['weight'] !=
                                                    null) ...[
                                                  Icon(Icons.monitor_weight,
                                                      size: 14,
                                                      color:
                                                          Colors.grey.shade500),
                                                  const SizedBox(width: 4),
                                                  Text("${animal['weight']} кг",
                                                      style: TextStyle(
                                                          color: Colors
                                                              .grey.shade600,
                                                          fontSize: 12)),
                                                ],
                                              ]),
                                            if (animal['city'] != null) ...[
                                              const SizedBox(height: 8),
                                              Row(children: [
                                                Icon(Icons.location_on,
                                                    size: 14,
                                                    color:
                                                        Colors.grey.shade500),
                                                const SizedBox(width: 4),
                                                Text(
                                                    "${animal['city']}${animal['village'] != null ? ', ${animal['village']}' : ''}",
                                                    style: TextStyle(
                                                        color: Colors
                                                            .grey.shade600,
                                                        fontSize: 12)),
                                              ]),
                                            ],
                                          ]),
                                    ),
                                  ]),
                                ),
                              );
                            },
                          ),
                  ),
                ]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green.shade700,
        onPressed: () async {
          await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AddAnimalScreen(
                      userId: widget.userId, userEmail: widget.userEmail)));
          _refreshData();
        },
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: "Жаңа жануар қосу",
      ),
    );
  }
}
