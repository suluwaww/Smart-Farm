import 'dart:io';
import 'dart:convert'; // ✅ JSON және base64 функциялары үшін
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddAnimalScreen extends StatefulWidget {
  final String userId;
  final String userEmail;

  const AddAnimalScreen({
    super.key,
    required this.userId,
    required this.userEmail,
  });

  @override
  State<AddAnimalScreen> createState() => _AddAnimalScreenState();
}

class _AddAnimalScreenState extends State<AddAnimalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _priceController = TextEditingController();
  final _weightController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();

  File? _image;
  Uint8List? _webImage;
  final picker = ImagePicker();
  bool _isLoading = false;

  String? selectedCity;
  String? selectedVillage;

  final Map<String, List<String>> locations = {
    'Алматы': ['Қаскелең', 'Ұзынағаш', 'Бесағаш'],
    'Астана': ['Қоянды', 'Талапкер', 'Ильинка'],
    'Шымкент': ['Сайрам', 'Қарабұлақ', 'Бадам'],
    'Қарағанды': ['Теміртау', 'Сарань', 'Абай'],
    'Орал': ['Желаево', 'Федоровка', 'Переметное'],
    'Ақтөбе': ['Қандыағаш', 'Алға', 'Хромтау'],
    'Тараз': ['Меркі', 'Байзақ', 'Сарыкемер'],
    'Павлодар': ['Екібастұз', 'Ақсу', 'Майқайың'],
    'Қызылорда': ['Шиелі', 'Арал', 'Жалағаш'],
    'Атырау': ['Құлсары', 'Индер', 'Мақат'],
    'Көкшетау': ['Щучинск', 'Бурабай', 'Зеренді'],
    'Семей': ['Аягөз', 'Бесқарағай', 'Шүлбі'],
    'Қостанай': ['Рудный', 'Затобол', 'Тобыл'],
    'Өскемен': ['Риддер', 'Самар', 'Глубокое'],
    'Ақтау': ['Бейнеу', 'Жаңаөзен', 'Қарақия'],
    'Балқаш': ['Приозерск', 'Саяқ', 'Шашубай'],
    'Жезқазған': [
      'Сәтбаев',
      'Ұлытау',
      'Қаракеңгір',
      'Бұқар Жырау',
      'Жаңаарқа',
      'Қарқаралы',
      'Аманкелді',
      'Жезді'
    ],
    'Петропавл': ['Мамлютка', 'Қызылжар', 'Тайынша'],
    'Талдықорған': ['Сарыөзек', 'Қарабұлақ', 'Қапал'],
    'Екібастұз': ['Майқайың', 'Бозшакөл', 'Ақтоғай'],
  };

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
          _image = null;
        });
      } else {
        setState(() {
          _image = File(pickedFile.path);
          _webImage = null;
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Мал түрі мен бағасын енгізу міндетті")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Деректерді дайындау
      final Map<String, dynamic> requestData = {
        'name': _nameController.text.trim(),
        'price': _priceController.text.trim(),
        'age': _ageController.text.trim().isNotEmpty
            ? _ageController.text.trim()
            : null,
        'weight': _weightController.text.trim().isNotEmpty
            ? _weightController.text.trim()
            : null,
        'city': selectedCity ?? '',
        'village': selectedVillage ?? '',
        'description': _descriptionController.text.trim(),
        'phone': _phoneController.text.trim(),
        'userId': widget.userId,
        'userEmail': widget.userEmail,
      };

      // Суретті Base64 түріне түрлендіру
      if (_image != null || _webImage != null) {
        if (kIsWeb && _webImage != null) {
          requestData['image'] = base64Encode(_webImage!);
        } else if (!kIsWeb && _image != null) {
          final bytes = await _image!.readAsBytes();
          requestData['image'] = base64Encode(bytes);
        }
      }

      print("📤 Жіберілетін деректер: $requestData");

      final response = await http
          .post(
            Uri.parse("http://localhost:3000/api/animals"),
            headers: {
              "Content-Type": "application/json",
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      print("📡 Сервер жауабы: ${response.statusCode}");
      print("📦 Жауап денесі: ${response.body}");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Мал сәтті қосылды!")),
        );
        Navigator.pop(context);
      } else {
        final errorData = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Қате: ${errorData['message']}")),
        );
      }
    } catch (e) {
      print("Қате орын алды: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(" Қате: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Тест деректерін енгізу
  void _fillTestData() {
    _nameController.text = "Сиыр";
    _ageController.text = "2";
    _weightController.text = "150";
    _priceController.text = "250000";
    _phoneController.text = "+77771234567";
    _descriptionController.text = "Сүтті сиыр, саулығы жақсы";
    setState(() {
      selectedCity = "Алматы";
      selectedVillage = "Қаскелең";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🐄 жануарларды қосу"),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Сурет таңдау
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: _image == null && _webImage == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo,
                                      size: 50, color: Colors.grey.shade400),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Суретті таңдау үшін басыңыз",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: kIsWeb
                                    ? Image.memory(_webImage!,
                                        fit: BoxFit.cover)
                                    : Image.file(_image!, fit: BoxFit.cover),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Тест түймесі
                    OutlinedButton(
                      onPressed: _fillTestData,
                      child: const Text("Тест деректерін енгізу"),
                    ),

                    const SizedBox(height: 16),

                    // Форма өрістері
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: "Жануар түрі*",
                        hintText: "Мысалы: Сиыр, Қой, Ешкі...",
                        prefixIcon: const Icon(Icons.pets),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) =>
                          v!.isEmpty ? "Жануар түрін енгізіңіз" : null,
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            decoration: InputDecoration(
                              labelText: "Жасы",
                              hintText: "2",
                              prefixIcon: const Icon(Icons.cake),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            decoration: InputDecoration(
                              labelText: "Салмағы (кг)",
                              hintText: "150",
                              prefixIcon: const Icon(Icons.monitor_weight),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: "Бағасы (₸)*",
                        hintText: "250000",
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Бағаны енгізіңіз" : null,
                    ),

                    const SizedBox(height: 16),

                    // Қала таңдау
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "Қала",
                        prefixIcon: const Icon(Icons.location_city),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      value: selectedCity,
                      items: locations.keys
                          .map((city) => DropdownMenuItem(
                                value: city,
                                child: Text(city),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCity = value;
                          selectedVillage = null;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Ауыл таңдау
                    if (selectedCity != null)
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: "Ауыл",
                          prefixIcon: const Icon(Icons.location_on),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        value: selectedVillage,
                        items: locations[selectedCity]!
                            .map((village) => DropdownMenuItem(
                                  value: village,
                                  child: Text(village),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() => selectedVillage = value);
                        },
                      ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: "Телефон нөмірі",
                        hintText: "+7 777 123 4567",
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: "Сипаттама",
                        hintText: "Жануар туралы қосымша ақпарат...",
                        prefixIcon: const Icon(Icons.description),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      maxLines: 3,
                    ),

                    const SizedBox(height: 32),

                    // Жіберу түймесі
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _submitForm,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(
                          _isLoading ? "Сақталуда..." : "Жануар қосу",
                          style: const TextStyle(fontSize: 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }
}
