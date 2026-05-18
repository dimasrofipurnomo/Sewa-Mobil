import 'package:flutter/material.dart';
import 'package:modul6_api/models/car_model.dart';
import 'package:modul6_api/services/car_service.dart';
import 'package:modul6_api/widgets/loading_indicator.dart';

class CarFormScreen extends StatefulWidget {
  final CarModel? car;

  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _yearController;
  late TextEditingController _licensePlateController;
  late TextEditingController _priceController;
  late TextEditingController _seatsController;
  late TextEditingController _descController;
  
  // Swagger API Optional Fields
  late TextEditingController _modelController;
  late TextEditingController _colorController;
  late TextEditingController _mileageController;
  late TextEditingController _locationController;
  late TextEditingController _featuresController;
  late TextEditingController _imagesController;
  
  String _selectedType = 'sedan';
  String _selectedTransmission = 'manual';
  String _selectedFuel = 'bensin';
  bool _isLoading = false;

  // Enums strictly based on API specs
  final List<String> _types = ['sedan', 'suv', 'mpv', 'hatchback', 'pickup', 'van'];
  final List<String> _transmissions = ['manual', 'automatic'];
  final List<String> _fuels = ['bensin', 'diesel', 'hybrid', 'electric'];

  @override
  void initState() {
    super.initState();
    final car = widget.car;
    
    _nameController = TextEditingController(text: car?.name ?? '');
    _brandController = TextEditingController(text: car?.brand ?? '');
    _yearController = TextEditingController(text: car?.year.toString() ?? '2024');
    _licensePlateController = TextEditingController(text: car?.licensePlate ?? '');
    _priceController = TextEditingController(text: car?.pricePerDay.toStringAsFixed(0) ?? '');
    _seatsController = TextEditingController(text: car?.seats.toString() ?? '4');
    _descController = TextEditingController(text: car?.description ?? '');
    
    // Initialize optional fields
    _modelController = TextEditingController(text: car?.model ?? '');
    _colorController = TextEditingController(text: car?.color ?? '');
    _mileageController = TextEditingController(text: car?.mileage != null ? car!.mileage!.toStringAsFixed(0) : '');
    _locationController = TextEditingController(text: car?.location ?? '');
    _featuresController = TextEditingController(text: car?.features.join(', ') ?? '');
    _imagesController = TextEditingController(text: car?.images.isNotEmpty == true ? car!.images.first : '');
    
    if (car != null) {
      final typeLower = car.type.toLowerCase();
      if (_types.contains(typeLower)) {
        _selectedType = typeLower;
      } else {
        _selectedType = 'sedan'; // Safe fallback
      }
      _selectedTransmission = car.transmission.toLowerCase();
      _selectedFuel = car.fuel.toLowerCase();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _yearController.dispose();
    _licensePlateController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    _descController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _mileageController.dispose();
    _locationController.dispose();
    _featuresController.dispose();
    _imagesController.dispose();
    super.dispose();
  }

  Future<void> _saveCar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Parse comma-separated features
      List<String> features = [];
      if (_featuresController.text.trim().isNotEmpty) {
        features = _featuresController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }

      // Parse single image URL
      List<String> images = [];
      if (_imagesController.text.trim().isNotEmpty) {
        images = [_imagesController.text.trim()];
      } else {
        // Fallback default image
        images = ['https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&q=80&w=800'];
      }

      final carData = CarModel(
        id: widget.car?.id,
        name: _nameController.text.trim(),
        brand: _brandController.text.trim(),
        model: _modelController.text.trim().isEmpty ? null : _modelController.text.trim(),
        type: _selectedType,
        year: int.parse(_yearController.text.trim()),
        licensePlate: _licensePlateController.text.trim(),
        color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
        pricePerDay: double.parse(_priceController.text.trim()),
        seats: int.parse(_seatsController.text.trim()),
        transmission: _selectedTransmission,
        fuel: _selectedFuel,
        mileage: _mileageController.text.trim().isEmpty ? null : double.tryParse(_mileageController.text.trim()),
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        features: features,
        images: images,
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        isAvailable: widget.car?.isAvailable ?? true,
      );

      if (widget.car == null) {
        await CarService.createCar(carData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mobil berhasil ditambahkan'), backgroundColor: Colors.green));
        }
      } else {
        await CarService.updateCar(widget.car!.id!, carData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mobil berhasil diperbarui'), backgroundColor: Colors.green));
        }
      }
      
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: Text(widget.car == null ? 'Tambah Mobil' : 'Edit Mobil'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Menyimpan data...')
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Informasi Dasar
                    const Text('Informasi Dasar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    const SizedBox(height: 24),
                    _buildInputField('Nama Mobil *', _nameController, Icons.directions_car_outlined, 'Contoh: Toyota Avanza'),
                    _buildInputField('Merek *', _brandController, Icons.branding_watermark_outlined, 'Contoh: Toyota'),
                    
                    Row(
                      children: [
                        Expanded(child: _buildInputField('Tahun *', _yearController, Icons.calendar_today_outlined, '2022', isNumber: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildInputField('Kursi *', _seatsController, Icons.airline_seat_recline_normal, '7', isNumber: true)),
                      ],
                    ),
                    _buildInputField('Plat Nomor *', _licensePlateController, Icons.pin_outlined, 'Contoh: B 1234 ABC'),

                    const SizedBox(height: 32),
                    
                    // Section 2: Harga & Spesifikasi
                    const Text('Harga & Spesifikasi Utama', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    const SizedBox(height: 24),
                    _buildInputField('Harga Sewa / Hari *', _priceController, Icons.payments_outlined, 'Contoh: 350000', isNumber: true),
                    
                    _buildDropdownLabel('Jenis Mobil *'),
                    _buildModernDropdown(_types, _selectedType, (v) => setState(() => _selectedType = v!)),
                    
                    _buildDropdownLabel('Transmisi *'),
                    _buildModernDropdown(_transmissions, _selectedTransmission, (v) => setState(() => _selectedTransmission = v!)),
                    
                    _buildDropdownLabel('Bahan Bakar *'),
                    _buildModernDropdown(_fuels, _selectedFuel, (v) => setState(() => _selectedFuel = v!)),

                    const SizedBox(height: 32),

                    // Section 3: Detail Tambahan
                    const Text('Detail Tambahan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    const SizedBox(height: 24),
                    _buildInputField('Model Varian', _modelController, Icons.mode_outlined, 'Contoh: Avanza G', isRequired: false),
                    
                    Row(
                      children: [
                        Expanded(child: _buildInputField('Warna', _colorController, Icons.color_lens_outlined, 'Contoh: Hitam', isRequired: false)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildInputField('Jarak Tempuh (KM)', _mileageController, Icons.speed_outlined, 'Contoh: 15000', isNumber: true, isRequired: false)),
                      ],
                    ),
                    _buildInputField('Lokasi Mobil', _locationController, Icons.location_on_outlined, 'Contoh: Jakarta Selatan', isRequired: false),
                    _buildInputField('Fitur Mobil (Pisahkan dengan koma)', _featuresController, Icons.featured_play_list_outlined, 'Contoh: AC, GPS, Bluetooth', isRequired: false),

                    const SizedBox(height: 32),

                    // Section 4: Deskripsi & Media 
                    const Text('Deskripsi & Foto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    const SizedBox(height: 24),
                    _buildInputField('URL Link Foto', _imagesController, Icons.image_outlined, 'Masukkan tautan URL foto mobil', isRequired: false),
                    
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Text('DESKRIPSI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
                    ),
                    TextFormField(
                      controller: _descController,
                      maxLines: 5,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: 'Tulis detail deskripsi tambahan mobil di sini...',
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey.shade200)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey.shade200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey.shade400, width: 1.5)),
                      ),
                    ),
                    
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _saveCar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                        ),
                        child: Text(
                          widget.car == null ? 'Simpan Mobil Baru' : 'Perbarui Data',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon, String placeholder, {bool isNumber = false, bool isRequired = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            validator: isRequired ? (v) => v!.isEmpty ? 'Wajib diisi' : null : null,
            enableSuggestions: false,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 14),
              prefixIcon: Icon(icon, size: 20, color: Colors.black54),
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(100), borderSide: BorderSide(color: Colors.grey.shade200)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(100), borderSide: BorderSide(color: Colors.grey.shade200)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(100), borderSide: BorderSide(color: Colors.grey.shade400, width: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
    );
  }

  Widget _buildModernDropdown(List<String> items, String value, Function(String?) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
