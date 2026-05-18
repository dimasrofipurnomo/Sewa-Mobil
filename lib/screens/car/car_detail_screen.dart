import 'package:flutter/material.dart';
import 'package:modul6_api/models/car_model.dart';
import 'package:modul6_api/services/auth_service.dart';
import 'package:modul6_api/screens/booking/booking_form_screen.dart';
import 'package:modul6_api/screens/car/car_form_screen.dart';

class CarDetailScreen extends StatefulWidget {
  final CarModel car;
  const CarDetailScreen({super.key, required this.car});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  String _role = 'user';

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await AuthService.getRole();
    if (mounted) {
      setState(() => _role = role ?? 'user');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: Stack(
        children: [
          // Main Content
          SingleChildScrollView(
            child: Column(
              children: [
                // Hero Section
                Stack(
                  children: [
                    Container(
                      height: 574,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2E2E2),
                      ),
                      child: widget.car.images.isNotEmpty
                          ? Image.network(
                              widget.car.images.first,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.directions_car, size: 100, color: Colors.grey),
                    ),
                    // Gradient Overlay
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.8),
                            ],
                            stops: const [0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                    // Hero Text
                    Positioned(
                      bottom: 48,
                      left: 24,
                      right: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PERFORMA IKONIK',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${widget.car.name}${widget.car.model != null && widget.car.model!.isNotEmpty ? ' (${widget.car.model})' : ''}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                          Text(
                            '${widget.car.brand} • ${widget.car.year}${widget.car.color != null && widget.car.color!.isNotEmpty ? ' • ${widget.car.color}' : ''}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Overlapping Content Canvas
                Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF9F9F9),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bento Specs Grid
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.3,
                          children: [
                            _buildBentoSpec('KAPASITAS', '${widget.car.seats} Kursi', Icons.airline_seat_recline_extra_outlined),
                            _buildBentoSpec('TRANSMISI', widget.car.transmission.toUpperCase(), Icons.auto_mode_outlined),
                            _buildBentoSpec('BAHAN BAKAR', widget.car.fuel.toUpperCase(), Icons.local_gas_station_outlined),
                            _buildBentoSpec('JENIS MOBIL', widget.car.type.toUpperCase(), Icons.category_outlined),
                            _buildBentoSpec('PLAT NOMOR', widget.car.licensePlate.toUpperCase(), Icons.badge_outlined),
                            _buildBentoSpec('JARAK TEMPUH', widget.car.mileage != null ? '${widget.car.mileage!.toStringAsFixed(0)} KM' : 'BARU', Icons.speed_outlined),
                          ],
                        ),
                        const SizedBox(height: 48),
                        
                        const Text(
                          'Tentang Mobil Ini',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3F4).withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Text(
                            widget.car.description?.isNotEmpty == true
                                ? widget.car.description!
                                : 'Tidak ada deskripsi tambahan yang diberikan untuk unit mewah ini.',
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 14,
                              height: 1.7,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        if (widget.car.features.isNotEmpty) ...[
                          const Text(
                            'Fitur Unggulan',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: widget.car.features.map((feature) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                                    const SizedBox(width: 8),
                                    Text(
                                      feature,
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 32),
                        ],

                        // Rental Details Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.grey.shade100),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Detail Sewa', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'RP ${widget.car.pricePerDay.toStringAsFixed(0)}',
                                          style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w800),
                                        ),
                                        const TextSpan(
                                          text: ' / hari',
                                          style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w400),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _buildDetailRow(
                                Icons.location_on_outlined,
                                'Penjemputan: ${widget.car.location != null && widget.car.location!.isNotEmpty ? widget.car.location : 'Pusat Layanan Utama'}',
                              ),
                              const SizedBox(height: 12),
                              _buildDetailRow(Icons.verified_user_outlined, 'Termasuk Asuransi Premium'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 140), // Space for button
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Top Navigation Shell
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleIconButton(Icons.arrow_back, () => Navigator.pop(context)),
                ],
              ),
            ),
          ),

          // Glassmorphism Availability Badge
          if (widget.car.isAvailable)
            Positioned(
              bottom: 120,
              right: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'TERSEDIA SEKARANG',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ),

          // Sticky Bottom CTA
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFF9F9F9).withOpacity(0),
                    const Color(0xFFF9F9F9),
                    const Color(0xFFF9F9F9),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: ElevatedButton(
                  onPressed: _role == 'admin'
                      ? () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CarFormScreen(car: widget.car),
                            ),
                          );
                          if (result == true && mounted) {
                            Navigator.pop(context, true);
                          }
                        }
                      : (widget.car.isAvailable
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookingFormScreen(car: widget.car),
                                ),
                              );
                            }
                          : null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _role == 'admin'
                        ? const [
                            Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Edit Data Mobil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ]
                        : [
                            Text(widget.car.isAvailable ? 'Sewa Sekarang' : 'Tidak Tersedia'),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black, size: 20),
      ),
    );
  }

  Widget _buildBentoSpec(String label, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.black, size: 28),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.black, size: 20),
        const SizedBox(width: 12),
        Text(text, style: TextStyle(color: Colors.grey.shade600, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
