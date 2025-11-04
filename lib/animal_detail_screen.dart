import 'dart:convert';
import 'package:flutter/material.dart';

class AnimalDetailScreen extends StatelessWidget {
  final Map<String, dynamic> animal;

  const AnimalDetailScreen({super.key, required this.animal});

  @override
  Widget build(BuildContext context) {
    final imageBase64 = animal['image'];
    Widget imageWidget = Container(
      height: 250,
      color: Colors.grey.shade300,
      child: const Icon(Icons.image, size: 80, color: Colors.grey),
    );

    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        final cleanedBase64 = imageBase64.contains(',')
            ? imageBase64.split(',').last
            : imageBase64;
        imageWidget = Image.memory(
          base64Decode(cleanedBase64),
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Жануар туралы"),
        backgroundColor: Colors.green.shade700,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            imageWidget,
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    animal['name'] ?? 'Белгісіз',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow("Бағасы:", "${animal['price']} ₸"),
                  _buildDetailRow("Жасы:", "${animal['age'] ?? '-'} жас"),
                  _buildDetailRow("Салмағы:", "${animal['weight'] ?? '-'} кг"),
                  _buildDetailRow("Қала:", animal['city'] ?? '-'),
                  _buildDetailRow("Ауыл:", animal['village'] ?? '-'),
                  _buildDetailRow("Телефон:", animal['phone'] ?? '-'),
                  if (animal['description'] != null &&
                      animal['description'].isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      "Сипаттама:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(animal['description']),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (animal['phone'] != null) {}
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text("Хабарласу"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
