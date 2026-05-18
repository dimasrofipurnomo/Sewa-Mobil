import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:modul6_api/models/booking_model.dart';
import 'package:modul6_api/services/booking_service.dart';
import 'package:modul6_api/widgets/loading_indicator.dart';
import 'package:modul6_api/screens/payment/payment_form_screen.dart';
import 'package:modul6_api/models/review_model.dart';
import 'package:modul6_api/services/review_service.dart';

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String _errorMessage = '';
  Set<String> _reviewedBookingIds = {};

  @override
  void initState() {
    super.initState();
    _loadReviewedBookingIds();
    _fetchBookings();
  }

  Future<void> _loadReviewedBookingIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('reviewed_booking_ids') ?? [];
      if (mounted) {
        setState(() {
          _reviewedBookingIds = list.toSet();
        });
      }
    } catch (e) {
      print('Error loading reviewed bookings: $e');
    }
  }

  Future<void> _markBookingAsReviewed(String bookingId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _reviewedBookingIds.add(bookingId);
      await prefs.setStringList('reviewed_booking_ids', _reviewedBookingIds.toList());
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error marking booking as reviewed: $e');
    }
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
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showReviewDialog(BookingModel booking) async {
    int selectedRating = 5;
    final commentController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Beri Ulasan',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.6),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF3F3F4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 16, color: Colors.black54),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Bagikan pengalaman Anda berkendara dengan ${booking.carDetails?.name ?? "unit kami"}. Ulasan Anda sangat berharga.',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.5, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 24),

                        // Interactive Star Rating Selector
                        const Text(
                          'RATING ANDA',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.8),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final starPos = index + 1;
                            final isSelected = starPos <= selectedRating;
                            return GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  selectedRating = starPos;
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(
                                  isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                                  color: isSelected ? Colors.amber : Colors.grey.shade300,
                                  size: 32,
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),

                        // Comment Field
                        const Text(
                          'KOMENTAR & MASUKAN',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.8),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: commentController,
                          maxLines: 4,
                          maxLength: 250,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF3F3F4),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(color: Colors.black, width: 1),
                            ),
                            contentPadding: const EdgeInsets.all(16),
                            counterText: "",
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                final review = ReviewModel(
                                  userId: '', carId: '',
                                  bookingId: booking.id!,
                                  rating: selectedRating,
                                  comment: commentController.text,
                                );
                                await ReviewService.createReview(review);
                                await _markBookingAsReviewed(booking.id!);
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  _fetchBookings();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Terima kasih atas ulasan Anda!'),
                                      backgroundColor: Colors.green,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.toString()),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              'Kirim Ulasan',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Perjalanan Saya', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1)),
                  const SizedBox(height: 4),
                  Text('Riwayat petualangan mewah Anda.', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const LoadingIndicator(message: 'Mengambil riwayat Anda...')
                  : _errorMessage.isNotEmpty
                      ? _buildErrorState()
                      : _bookings.isEmpty
                          ? _buildEmptyState()
                          : RefreshIndicator(
                              onRefresh: _fetchBookings,
                              color: Colors.black,
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                                itemCount: _bookings.length,
                                itemBuilder: (context, index) => _buildBookingCard(_bookings[index]),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          const Text('Belum ada perjalanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Pengalaman mewah Anda dimulai di sini.', style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            TextButton(onPressed: _fetchBookings, child: const Text('Coba Lagi', style: TextStyle(fontWeight: FontWeight.w800))),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking) {
    final car = booking.carDetails;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ID #${booking.id?.substring(booking.id!.length - 6).toUpperCase() ?? ''}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildPaymentStatusBadge(booking.paymentStatus),
                        const SizedBox(width: 8),
                        _buildStatusBadge(booking.status),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 90,
                      height: 60,
                      decoration: BoxDecoration(color: const Color(0xFFF3F3F4), borderRadius: BorderRadius.circular(16)),
                      child: car?.images.isNotEmpty == true
                          ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(car!.images[0], fit: BoxFit.cover))
                          : const Icon(Icons.directions_car, color: Colors.grey),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(car?.name ?? 'Mobil Premium', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.calendar_month_outlined, size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                '${DateFormat('dd MMM').format(booking.startDate)} - ${DateFormat('dd MMM').format(booking.endDate)}',
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('TOTAL HARGA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
                        Text('RP ${NumberFormat('#,###').format(booking.totalPrice ?? 0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                      ],
                    ),
                    _buildActionButton(booking),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BookingModel booking) {
    if (booking.status == 'confirmed' && (booking.paymentStatus == 'unpaid' || booking.paymentStatus == 'pending')) {
      return ElevatedButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentFormScreen(booking: booking)));
          if (result == true) _fetchBookings();
        },
        style: ElevatedButton.styleFrom(backgroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
        child: const Text('Bayar Sekarang', style: TextStyle(fontSize: 12)),
      );
    }
    if (booking.status == 'completed') {
      final isReviewed = _reviewedBookingIds.contains(booking.id);
      if (isReviewed) {
        return OutlinedButton(
          onPressed: null,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.grey.shade300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: Text(
            'Sudah Diulas',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        );
      }
      return OutlinedButton(
        onPressed: () => _showReviewDialog(booking),
        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.black), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
        child: const Text('Ulas', style: TextStyle(color: Colors.black, fontSize: 12)),
      );
    }
    if (booking.status == 'pending') {
      return TextButton(
        onPressed: () => _cancelBooking(booking.id!),
        child: const Text('Batal', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800, fontSize: 12)),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _cancelBooking(String id) async {
    try {
      await BookingService.cancelBooking(id);
      _fetchBookings();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'pending': color = Colors.amber.shade700; label = 'Menunggu'; break;
      case 'confirmed': color = Colors.blue.shade700; label = 'Dikonfirmasi'; break;
      case 'completed': color = Colors.green.shade700; label = 'Selesai'; break;
      case 'cancelled': color = Colors.red.shade700; label = 'Dibatalkan'; break;
      default: color = Colors.grey; label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(100)),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildPaymentStatusBadge(String status) {
    Color color;
    String label;
    if (status == 'unpaid' || status == 'pending') {
      color = Colors.red.shade700;
      label = 'Belum Bayar';
    } else if (status == 'paid') {
      color = Colors.green.shade700;
      label = 'Lunas';
    } else {
      color = Colors.grey.shade700;
      label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(100)),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5),
      ),
    );
  }
}
