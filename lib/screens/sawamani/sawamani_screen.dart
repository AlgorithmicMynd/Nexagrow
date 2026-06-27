import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

// Static product list matching the web Sawamani collection page
const _products = [
  _Sweet(
      label: 'Mawa Barfi',
      description: 'Rich and creamy barfi made with pure mawa and cardamom',
      pricePerKg: 380,
      totalPrice: 19000,
      rating: 4.8,
      emoji: '🟤'),
  _Sweet(
      label: 'Mawa Peda',
      description: 'Traditional rich and creamy peda with roasted nuts',
      pricePerKg: 380,
      totalPrice: 19000,
      rating: 4.4,
      emoji: '🟠'),
  _Sweet(
      label: 'Moong Ladoo',
      description: 'Traditional ladoo prepared with roasted moong dal and ghee',
      pricePerKg: 350,
      totalPrice: 17500,
      rating: 4.6,
      emoji: '💛'),
  _Sweet(
      label: 'Moong Barfi',
      description: 'Nutritious and delicious barfi made from yellow moong dal',
      pricePerKg: 350,
      totalPrice: 17500,
      rating: 4.7,
      emoji: '💛'),
  _Sweet(
      label: 'Dilkhushal Barfi',
      description: 'Special festive barfi with mixed nuts and aromatic spices',
      pricePerKg: 320,
      totalPrice: 16000,
      rating: 4.9,
      emoji: '🌺'),
  _Sweet(
      label: 'Motichoor Ladoo',
      description: 'Fine textured ladoo made with tiny boondi pearls',
      pricePerKg: 320,
      totalPrice: 16000,
      rating: 4.8,
      emoji: '🟡'),
  _Sweet(
      label: 'Churma',
      description:
          'Traditional Rajasthani sweet made with wheat flour and jaggery',
      pricePerKg: 240,
      totalPrice: 12000,
      rating: 4.5,
      emoji: '🌾'),
  _Sweet(
      label: 'Moti Boondi Ladoo',
      description: 'Classic ladoo made with large boondi pearls and dry fruits',
      pricePerKg: 300,
      totalPrice: 15000,
      rating: 4.7,
      emoji: '🟡'),
  _Sweet(
      label: 'Barik Boondi Ladoo',
      description: 'Soft and melt-in-mouth ladoo with fine boondi texture',
      pricePerKg: 300,
      totalPrice: 15000,
      rating: 4.6,
      emoji: '🟡'),
  _Sweet(
      label: 'Besan Barfi',
      description: 'Aromatic gram flour barfi with pure ghee and cardamom',
      pricePerKg: 300,
      totalPrice: 15000,
      rating: 4.5,
      emoji: '🟤'),
  _Sweet(
      label: 'Besan Ladoo',
      description: 'Traditional gram flour ladoo with roasted nuts',
      pricePerKg: 300,
      totalPrice: 15000,
      rating: 4.4,
      emoji: '🟤'),
];

class _Sweet {
  final String label;
  final String description;
  final int pricePerKg;
  final int totalPrice;
  final double rating;
  final String emoji;
  const _Sweet({
    required this.label,
    required this.description,
    required this.pricePerKg,
    required this.totalPrice,
    required this.rating,
    required this.emoji,
  });
}

class SawamaniScreen extends StatelessWidget {
  const SawamaniScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED), // warm orange-tinted background
      body: CustomScrollView(
        slivers: [
          // App bar with orange gradient — matching web page's amber/orange scheme
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: const Color(0xFFEA580C),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFC2410C),
                      Color(0xFFEA580C),
                      Color(0xFFFB923C)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Sawamani Collection',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Traditional sweets, made fresh to order',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Product count
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Showing ${_products.length} products',
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ),
          ),

          // Products grid — 2-column, matches web 4-column grid scaled to mobile
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _SweetCard(
                  sweet: _products[i],
                  onOrderTap: () => _showOrderSheet(context, _products[i]),
                ),
                childCount: _products.length,
              ),
            ),
          ),

          // "Fresh Sweets, Made to Order" CTA — matching web's bottom CTA banner
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFEDD5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text('🎁', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 12),
                  const Text(
                    'Fresh Sweets, Made to Order',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C1917)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'All our sweets are prepared fresh with premium ingredients and traditional recipes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.black54, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: const [
                      _CtaBadge(
                          dot: Color(0xFF16A34A),
                          text: '100% Pure Ingredients'),
                      _CtaBadge(
                          dot: Color(0xFFEA580C), text: 'Made Fresh Daily'),
                      _CtaBadge(dot: Color(0xFF2563EB), text: 'Home Delivery'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderSheet(BuildContext context, _Sweet sweet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderSheet(sweet: sweet),
    );
  }
}

// Sweet card — mirrors the web ProductCard in the sawamani page
class _SweetCard extends StatelessWidget {
  final _Sweet sweet;
  final VoidCallback onOrderTap;
  const _SweetCard({required this.sweet, required this.onOrderTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFEDD5)),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image placeholder with gradient + emoji
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFEDD5), Color(0xFFFFF7ED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(sweet.emoji, style: const TextStyle(fontSize: 48)),
                  if (sweet.pricePerKg >= 350)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEA580C),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Premium',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Details
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          sweet.label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1C1917),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star,
                              size: 10, color: Color(0xFFFACC15)),
                          const SizedBox(width: 2),
                          Text(
                            sweet.rating.toString(),
                            style: const TextStyle(
                                fontSize: 10, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sweet.description,
                    style: const TextStyle(
                        fontSize: 10, color: Colors.black54, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Text(
                    '₹${sweet.totalPrice ~/ 100}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEA580C),
                    ),
                  ),
                  Text(
                    '₹${sweet.pricePerKg}/kg',
                    style: const TextStyle(fontSize: 10, color: Colors.black45),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.zero,
                        textStyle: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      onPressed: onOrderTap,
                      child: const Text('Order Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Order bottom sheet — mirrors web SawamaniForm modal
class _OrderSheet extends StatefulWidget {
  final _Sweet sweet;
  const _OrderSheet({required this.sweet});

  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  DateTime? _selectedDate;
  bool _loading = false;
  String? _error;
  bool _success = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFFEA580C)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      setState(() => _error = 'Please select a delivery date');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.post('/api/sawamani', body: {
        'name': _nameCtrl.text.trim(),
        'phoneNumber': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'item': widget.sweet.label,
        'date': _selectedDate!.toIso8601String(),
        'message':
            _messageCtrl.text.trim().isEmpty ? null : _messageCtrl.text.trim(),
      });
      setState(() {
        _success = true;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: _success
            ? _SuccessView(onClose: () => Navigator.pop(context))
            : _FormView(
                sweet: widget.sweet,
                formKey: _formKey,
                nameCtrl: _nameCtrl,
                phoneCtrl: _phoneCtrl,
                addressCtrl: _addressCtrl,
                messageCtrl: _messageCtrl,
                selectedDate: _selectedDate,
                onPickDate: _pickDate,
                onSubmit: _submit,
                loading: _loading,
                error: _error,
              ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final VoidCallback onClose;
  const _SuccessView({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🎉', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 16),
        const Text(
          'Order Placed!',
          style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C1917)),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your Sawamani order has been received. We\'ll contact you shortly to confirm.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, height: 1.5),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEA580C),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: onClose,
            child: const Text('Done',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _FormView extends StatelessWidget {
  final _Sweet sweet;
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl, phoneCtrl, addressCtrl, messageCtrl;
  final DateTime? selectedDate;
  final VoidCallback onPickDate;
  final VoidCallback onSubmit;
  final bool loading;
  final String? error;

  const _FormView({
    required this.sweet,
    required this.formKey,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.messageCtrl,
    required this.selectedDate,
    required this.onPickDate,
    required this.onSubmit,
    required this.loading,
    required this.error,
  });

  InputDecoration _inputDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFEA580C), size: 20),
        filled: true,
        fillColor: const Color(0xFFFFF7ED),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFFEDD5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFFEDD5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEA580C), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Product summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              children: [
                Text(sweet.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sweet.label,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(sweet.description,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        '₹${sweet.totalPrice ~/ 100}',
                        style: const TextStyle(
                          color: Color(0xFFEA580C),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Order ${sweet.label}',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1C1917)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Complete your order details below',
            style: TextStyle(color: Colors.black45, fontSize: 13),
          ),
          const SizedBox(height: 20),

          TextFormField(
            controller: nameCtrl,
            decoration: _inputDecoration('Full Name', Icons.person_outline),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Name is required' : null,
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: _inputDecoration('Phone Number', Icons.phone_outlined),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Phone number is required'
                : null,
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: addressCtrl,
            maxLines: 2,
            decoration: _inputDecoration(
                'Delivery Address', Icons.location_on_outlined),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Address is required' : null,
          ),
          const SizedBox(height: 14),

          // Date picker
          GestureDetector(
            onTap: onPickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selectedDate != null
                      ? const Color(0xFFEA580C)
                      : const Color(0xFFFFEDD5),
                  width: selectedDate != null ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      color: Color(0xFFEA580C), size: 20),
                  const SizedBox(width: 12),
                  Text(
                    selectedDate == null
                        ? 'Select Delivery Date *'
                        : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                    style: TextStyle(
                      color: selectedDate == null
                          ? Colors.black38
                          : const Color(0xFF1C1917),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: messageCtrl,
            maxLines: 2,
            decoration: _inputDecoration(
                'Special Instructions (optional)', Icons.note_outlined),
          ),
          const SizedBox(height: 20),

          if (error != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(error!,
                  style:
                      const TextStyle(color: Color(0xFFB91C1C), fontSize: 13)),
            ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: loading ? null : onSubmit,
              child: loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Place Order'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CtaBadge extends StatelessWidget {
  final Color dot;
  final String text;
  const _CtaBadge({required this.dot, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ],
    );
  }
}
