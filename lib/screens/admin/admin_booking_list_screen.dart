import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:modul6_api/models/booking_model.dart';
import 'package:modul6_api/services/booking_service.dart';
import 'package:modul6_api/services/payment_service.dart';
import 'package:modul6_api/widgets/loading_indicator.dart';

class AdminBookingListScreen extends StatefulWidget {
  const AdminBookingListScreen({super.key});

  @override
  State<AdminBookingListScreen> createState() => _AdminBookingListScreenState();
}

class _AdminBookingListScreenState extends State<AdminBookingListScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String _errorMessage = '';

  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatusFilter = 'all'; // 'all', 'pending', 'confirmed', 'completed', 'cancelled'

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final result = await BookingService.getBookings();
      setState(() => _bookings = result);
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmBooking(String id) async {
    try {
      await BookingService.confirmBooking(id);
      _fetchBookings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dikonfirmasi'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _verifyPayment(BookingModel booking) async {
    try {
      // Fetch payments to find the one for this booking
      final payments = await PaymentService.getPayments();
      final payment = payments.firstWhere(
        (p) => (p.booking is String ? p.booking : (p.booking as BookingModel).id) == booking.id,
        orElse: () => throw Exception('Data pembayaran tidak ditemukan'),
      );

      await PaymentService.verifyPayment(payment.id!);
      _fetchBookings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran berhasil diverifikasi'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _completeBooking(String id) async {
    try {
      await BookingService.completeBooking(id);
      _fetchBookings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil diselesaikan'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        enableSuggestions: false,
        autocorrect: false,
        decoration: InputDecoration(
          hintText: 'Cari nama penyewa atau mobil...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.black),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = {
      'all': 'Semua',
      'pending': 'Menunggu',
      'confirmed': 'Dikonfirmasi',
      'completed': 'Selesai',
      'cancelled': 'Dibatalkan',
    };

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.entries.map((entry) {
          final isSelected = _selectedStatusFilter == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                entry.value,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedStatusFilter = entry.key;
                  });
                }
              },
              selectedColor: Colors.black,
              backgroundColor: const Color(0xFFF3F3F4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
                side: BorderSide.none,
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredBookings = _bookings.where((booking) {
      // 1. Filter by status
      if (_selectedStatusFilter != 'all' && booking.status != _selectedStatusFilter) {
        return false;
      }
      
      // 2. Filter by search query
      if (_searchQuery.isNotEmpty) {
        final userName = booking.userDetails?.name?.toLowerCase() ?? '';
        final carName = booking.carDetails?.name?.toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();
        return userName.contains(query) || carName.contains(query);
      }
      
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Kelola Pesanan',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(message: 'Memuat semua pesanan...')
                : RefreshIndicator(
                    onRefresh: _fetchBookings,
                    color: Colors.black,
                    child: filteredBookings.isEmpty
                        ? const Center(
                            child: Text(
                              'Tidak ada data pesanan',
                              style: TextStyle(color: Colors.grey, fontSize: 15),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                            itemCount: filteredBookings.length,
                            itemBuilder: (context, index) {
                              final booking = filteredBookings[index];
                              return _buildAdminBookingCard(booking);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminBookingCard(BookingModel booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 18, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      booking.userDetails?.name ?? 'Penyewa Anonim',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: -0.3),
                    ),
                  ],
                ),
                _buildStatusBadge(booking.status),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.directions_car_outlined, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  booking.carDetails?.name ?? 'Mobil Tidak Dikenal',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${DateFormat('dd MMM').format(booking.startDate)} - ${DateFormat('dd MMM yyyy').format(booking.endDate)}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: Color(0xFFEEEEEE)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPaymentStatusBadge(booking.paymentStatus),
                Text(
                  'Rp ${booking.totalPrice?.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.5),
                ),
              ],
            ),
            if (booking.status == 'pending' || 
                (booking.status == 'confirmed' && (booking.paymentStatus == 'unpaid' || booking.paymentStatus == 'pending')) || 
                (booking.status == 'confirmed' && booking.paymentStatus == 'paid'))
              const SizedBox(height: 16),
            Row(
              children: [
                if (booking.status == 'pending')
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _confirmBooking(booking.id!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black, 
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Konfirmasi Pesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                if (booking.status == 'confirmed' && (booking.paymentStatus == 'unpaid' || booking.paymentStatus == 'pending'))
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _verifyPayment(booking),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700, 
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Verifikasi Bayar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                if (booking.status == 'confirmed' && booking.paymentStatus == 'paid')
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _completeBooking(booking.id!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade800, 
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Selesaikan Sewa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label = status.toUpperCase();
    switch (status) {
      case 'pending':
        color = Colors.orange.shade700;
        label = 'MENUNGGU';
        break;
      case 'confirmed':
        color = Colors.blue.shade700;
        label = 'DIKONFIRMASI';
        break;
      case 'completed':
        color = Colors.green.shade700;
        label = 'SELESAI';
        break;
      case 'cancelled':
        color = Colors.red.shade700;
        label = 'DIBATALKAN';
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08), 
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label, 
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.2),
      ),
    );
  }

  Widget _buildPaymentStatusBadge(String status) {
    Color color;
    String label = status.toUpperCase();
    if (status == 'unpaid' || status == 'pending') {
      color = Colors.red.shade700;
      label = 'BELUM BAYAR';
    } else if (status == 'paid') {
      color = Colors.green.shade700;
      label = 'LUNAS';
    } else {
      color = Colors.grey;
    }
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: -0.2),
        ),
      ],
    );
  }
}
