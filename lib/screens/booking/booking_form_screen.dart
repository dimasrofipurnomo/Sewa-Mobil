import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:modul6_api/models/car_model.dart';
import 'package:modul6_api/models/booking_model.dart';
import 'package:modul6_api/services/booking_service.dart';
import 'package:modul6_api/widgets/loading_indicator.dart';
import 'package:modul6_api/screens/booking/booking_list_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;
  const BookingFormScreen({super.key, required this.car});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final _pickupController = TextEditingController();
  final _returnController = TextEditingController();
  bool _isLoading = false;
  final double _serviceFee = 100000;

  @override
  void dispose() {
    _pickupController.dispose();
    _returnController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    DateTime? tempStart = _startDate;
    DateTime? tempEnd = _endDate;
    DateTime currentMonth = tempStart ?? DateTime.now();
    currentMonth = DateTime(currentMonth.year, currentMonth.month, 1);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final year = currentMonth.year;
            final month = currentMonth.month;
            
            final daysCount = DateTime(year, month + 1, 0).day;
            final firstDayWeekday = DateTime(year, month, 1).weekday;
            final paddingCount = firstDayWeekday - 1; // Align Monday to index 0

            final monthName = DateFormat('MMMM yyyy').format(currentMonth);

            // Generate list of days
            final List<DateTime?> gridDays = [];
            for (int i = 0; i < paddingCount; i++) {
              gridDays.add(null);
            }
            for (int i = 1; i <= daysCount; i++) {
              gridDays.add(DateTime(year, month, i));
            }

            final today = DateTime.now();
            final todayDate = DateTime(today.year, today.month, today.day);

            return Container(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    // Drag indicator
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Header Month & Navigation Arrows
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            monthName,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left),
                                onPressed: currentMonth.isBefore(DateTime(today.year, today.month + 1, 1))
                                    ? null
                                    : () {
                                        setModalState(() {
                                          currentMonth = DateTime(currentMonth.year, currentMonth.month - 1, 1);
                                        });
                                      },
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right),
                                onPressed: () {
                                  setModalState(() {
                                    currentMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Weekday headers
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: ['S', 'S', 'R', 'K', 'J', 'S', 'M'].map((day) {
                          return SizedBox(
                            width: 40,
                            child: Text(
                              day,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey.shade400),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Grid of Days
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 0,
                          childAspectRatio: 1,
                        ),
                        itemCount: gridDays.length,
                        itemBuilder: (context, index) {
                          final dayDate = gridDays[index];
                          if (dayDate == null) {
                            return const SizedBox.shrink();
                          }

                          final isBeforeToday = dayDate.isBefore(todayDate);
                          
                          // Determine selection state
                          bool isStart = false;
                          bool isEnd = false;
                          bool isInRange = false;

                          final start = tempStart;
                          final end = tempEnd;

                          if (start != null) {
                            final startVal = DateTime(start.year, start.month, start.day);
                            if (dayDate.isAtSameMomentAs(startVal)) {
                              isStart = true;
                            }
                          }
                          if (end != null) {
                            final endVal = DateTime(end.year, end.month, end.day);
                            if (dayDate.isAtSameMomentAs(endVal)) {
                              isEnd = true;
                            }
                          }
                          if (start != null && end != null && !isStart && !isEnd) {
                            final startVal = DateTime(start.year, start.month, start.day);
                            final endVal = DateTime(end.year, end.month, end.day);
                            if (dayDate.isAfter(startVal) && dayDate.isBefore(endVal)) {
                              isInRange = true;
                            }
                          }

                          // Styling based on state
                          BoxDecoration? decoration;
                          TextStyle textStyle = const TextStyle(fontWeight: FontWeight.bold, fontSize: 14);

                          if (isBeforeToday) {
                            textStyle = TextStyle(color: Colors.grey.shade300, fontWeight: FontWeight.normal);
                          } else if (isStart || isEnd) {
                            decoration = const BoxDecoration(color: Colors.black, shape: BoxShape.circle);
                            textStyle = const TextStyle(color: Colors.white, fontWeight: FontWeight.w900);
                          } else if (isInRange) {
                            decoration = BoxDecoration(
                              color: const Color(0xFFF3F3F4),
                              borderRadius: BorderRadius.circular(20),
                            );
                            textStyle = const TextStyle(color: Colors.black, fontWeight: FontWeight.bold);
                          }

                          return GestureDetector(
                            onTap: isBeforeToday
                                ? null
                                : () {
                                    setModalState(() {
                                      if (tempStart == null || (tempStart != null && tempEnd != null)) {
                                        tempStart = dayDate;
                                        tempEnd = null;
                                      } else if (dayDate.isBefore(tempStart!)) {
                                        tempStart = dayDate;
                                        tempEnd = null;
                                      } else {
                                        tempEnd = dayDate;
                                      }
                                    });
                                  },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: decoration,
                              child: Text(
                                '${dayDate.day}',
                                style: textStyle,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Bottom Sheet Actions & Summary
                    Container(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Colors.grey.shade100)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('DURASI SEWA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
                                Text(
                                  tempStart == null || tempEnd == null 
                                    ? '-' 
                                    : '${tempEnd!.difference(tempStart!).inDays + 1} Hari',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: tempStart != null && tempEnd != null
                                  ? () {
                                      setState(() {
                                        _startDate = tempStart;
                                        _endDate = tempEnd;
                                      });
                                      Navigator.pop(context);
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                              ),
                              child: const Text('Terapkan Tanggal', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  int get _duration => _startDate != null && _endDate != null
      ? _endDate!.difference(_startDate!).inDays + 1
      : 0;

  double get _totalPrice => (_duration * widget.car.pricePerDay) + (_duration > 0 ? _serviceFee : 0);

  Future<void> _submitBooking() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih rentang tanggal terlebih dahulu')),
      );
      return;
    }

    if (_pickupController.text.isEmpty || _returnController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi jemput dan kembali harus diisi')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final isAvailable = await BookingService.checkAvailability(
        widget.car.id!,
        _startDate!,
        _endDate!,
      );

      if (!isAvailable) {
        throw Exception('Mobil tidak tersedia pada tanggal tersebut');
      }

      final booking = BookingModel(
        user: '', 
        car: widget.car.id!,
        startDate: _startDate!,
        endDate: _endDate!,
        pickupLocation: _pickupController.text.trim(),
        returnLocation: _returnController.text.trim(),
      );

      await BookingService.createBooking(booking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan berhasil!'), backgroundColor: Colors.green),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const BookingListScreen()),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memproses perjalanan Anda...')
          : SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pilih perjalanan Anda',
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pilih tanggal dan lokasi untuk perjalanan Anda. Layanan pramutamu kami akan menangani sisanya.',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.grey.shade100),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20)],
                        ),
                        child: Column(
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 10,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                child: widget.car.images.isNotEmpty
                                    ? Image.network(widget.car.images[0], fit: BoxFit.cover)
                                    : Container(color: Colors.grey.shade200),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(widget.car.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              _buildMiniTag(widget.car.brand.toUpperCase()),
                                              const SizedBox(width: 8),
                                              _buildMiniTag(widget.car.transmission.toUpperCase()),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          const Text('ESTIMASI TOTAL', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
                                          Text('RP ${NumberFormat('#,###').format(_totalPrice)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  _buildPriceRow('Durasi', '$_duration Hari'),
                                  _buildPriceRow('Harga Harian', 'RP ${NumberFormat('#,###').format(widget.car.pricePerDay)} / hari'),
                                  _buildPriceRow('Biaya Layanan', 'RP ${NumberFormat('#,###').format(_duration > 0 ? _serviceFee : 0)}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Detail Pilihan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildInputLabel('Tanggal Sewa'),
                              if (_startDate != null)
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _startDate = null;
                                      _endDate = null;
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.only(bottom: 8),
                                    child: Text(
                                      'Atur Ulang',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          GestureDetector(
                            onTap: _selectDateRange,
                            child: _buildFakeInput(
                              _startDate == null
                                  ? 'Pilih rentang tanggal'
                                  : '${DateFormat('dd MMM').format(_startDate!)} - ${DateFormat('dd MMM').format(_endDate!)}',
                              Icons.calendar_today_outlined,
                            ),
                          ),
                          if (_startDate != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.grey.shade100),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildDateDetail('JEMPUT', _startDate!),
                                  Container(height: 1, width: 30, color: Colors.grey.shade300),
                                  _buildDateDetail('KEMBALI', _endDate!),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          _buildInputLabel('Lokasi Penjemputan'),
                          TextField(
                            controller: _pickupController,
                            enableSuggestions: false,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Bandara Soekarno-Hatta T3',
                              hintStyle: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w400),
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildInputLabel('Lokasi Pengembalian'),
                          TextField(
                            controller: _returnController,
                            enableSuggestions: false,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Hotel Ritz-Carlton Mega Kuningan',
                              hintStyle: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w400),
                              prefixIcon: Icon(Icons.keyboard_return_outlined),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _startDate != null ? _submitBooking : null,
                          child: const Text('Konfirmasi Tanggal'),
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

  Widget _buildDateDetail(String label, DateTime date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
        const SizedBox(height: 8),
        Text(DateFormat('dd').format(date), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        Text(DateFormat('MMMM').format(date).toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildMiniTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF3F3F4), borderRadius: BorderRadius.circular(100)),
      child: Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey)),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
    );
  }

  Widget _buildFakeInput(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.black, size: 20),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }}
