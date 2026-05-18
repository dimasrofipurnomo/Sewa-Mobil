import 'package:flutter/material.dart';
import 'package:modul6_api/models/booking_model.dart';
import 'package:modul6_api/models/payment_model.dart';
import 'package:modul6_api/services/payment_service.dart';
import 'package:modul6_api/widgets/loading_indicator.dart';

class PaymentFormScreen extends StatefulWidget {
  final BookingModel booking;
  const PaymentFormScreen({super.key, required this.booking});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _transactionIdController = TextEditingController();
  
  String _paymentMethod = 'Bank Transfer';
  bool _isLoading = false;

  final List<String> _methods = ['Bank Transfer', 'E-Wallet', 'Credit Card'];

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    if (_bankNameController.text.trim().isEmpty) {
      _showSnackBar('Masukkan Nama Bank / E-Wallet Provider');
      return;
    }
    if (_accountNumberController.text.trim().isEmpty) {
      _showSnackBar('Masukkan Nomor Rekening / HP');
      return;
    }
    if (_accountNameController.text.trim().isEmpty) {
      _showSnackBar('Masukkan Nama Pemilik Rekening');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final payment = PaymentModel(
        booking: widget.booking.id!,
        amount: widget.booking.totalPrice!,
        paymentMethod: _paymentMethod,
        bankName: _bankNameController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        accountName: _accountNameController.text.trim(),
        transactionId: _transactionIdController.text.trim().isNotEmpty 
            ? _transactionIdController.text.trim() 
            : null,
      );

      await PaymentService.createPayment(payment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pembayaran berhasil dikirim! Menunggu konfirmasi admin.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(e.toString().replaceAll('Exception: ', ''), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Konfirmasi Pembayaran',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Mengirim data pembayaran...')
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCard(),
                    const SizedBox(height: 32),
                    const Text(
                      'Metode Pembayaran',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _paymentMethod,
                      decoration: InputDecoration(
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
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      items: _methods.map((method) {
                        return DropdownMenuItem(value: method, child: Text(method));
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _paymentMethod = val!;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Informasi Rekening Pengirim',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _bankNameController,
                      label: 'Nama Bank / E-Wallet Provider',
                      hint: 'Contoh: BCA, Mandiri, GoPay',
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _accountNumberController,
                      label: 'Nomor Rekening / Nomor HP',
                      hint: 'Masukkan nomor rekening atau HP Anda',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _accountNameController,
                      label: 'Nama Pemilik Rekening',
                      hint: 'Masukkan nama pemilik rekening pengirim',
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _transactionIdController,
                      label: 'ID Transaksi / Bukti Referensi (Opsional)',
                      hint: 'Masukkan ID transaksi dari bank jika ada',
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: _submitPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Kirim Pembayaran',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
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
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TOTAL BAYAR',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white60, letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${widget.booking.totalPrice?.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: Colors.white24),
            ),
            const Text(
              'Silakan transfer ke rekening resmi:',
              style: TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 8),
            const Text(
              'BCA 1234567890\na.n Luxury Car Rental Silk',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
