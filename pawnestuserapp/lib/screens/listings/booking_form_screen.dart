import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../models/partner_model.dart';
import '../../core/theme.dart';

class BookingFormScreen extends StatefulWidget {
  final PartnerModel partner;
  const BookingFormScreen({super.key, required this.partner});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  DateTimeRange? _selectedDateRange;
  final List<Map<String, dynamic>> _selectedPetsList = [];
  bool _isLoading = false;

  int get _totalNights {
    if (_selectedDateRange == null) return 1;
    int days = _selectedDateRange!.duration.inDays;
    return days == 0 ? 1 : days;
  }

  double get _calculatedTotal {
    if (_selectedPetsList.isEmpty) return 0;
    return (widget.partner.basePrice * _selectedPetsList.length) * _totalNights;
  }

  // --- PET DETAILS DIALOG (The "Health & Care" Form) ---
  void _showPetDetailsDialog(Map<String, dynamic> pet, {bool isNew = false}) {
    final instrController = TextEditingController(text: pet['instructions'] ?? "");
    final allergyController = TextEditingController(text: pet['allergies'] ?? "");
    final medController = TextEditingController(text: pet['medications'] ?? "");
    bool isVaccinated = pet['isVaccinated'] ?? false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Care Details for ${pet['name']}",
              style: GoogleFonts.fredoka(fontWeight: FontWeight.bold, fontSize: 20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCareField(instrController, "Special Instructions", PhosphorIcons.note(PhosphorIconsStyle.regular), "e.g. Scared of thunder"),
                const SizedBox(height: 12),
                _buildCareField(allergyController, "Allergies", PhosphorIcons.warningCircle(PhosphorIconsStyle.regular), "e.g. Chicken, Peanuts"),
                const SizedBox(height: 12),
                _buildCareField(medController, "Medications", PhosphorIcons.pill(PhosphorIconsStyle.regular), "e.g. 1 tab after dinner"),
                const SizedBox(height: 15),
                CheckboxListTile(
                  title: const Text("Fully Vaccinated", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  value: isVaccinated,
                  activeColor: AppTheme.primaryBlue,
                  onChanged: (val) => setDialogState(() => isVaccinated = val!),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  if (!isNew) {
                    setState(() => _selectedPetsList.removeWhere((p) => p['name'] == pet['name']));
                  }
                  Navigator.pop(context);
                },
                child: Text(isNew ? "Cancel" : "Remove Pet", style: const TextStyle(color: Colors.red))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
              onPressed: () {
                setState(() {
                  pet['instructions'] = instrController.text.trim();
                  pet['allergies'] = allergyController.text.trim();
                  pet['medications'] = medController.text.trim();
                  pet['isVaccinated'] = isVaccinated;

                  if (isNew) _selectedPetsList.add(pet);
                });
                Navigator.pop(context);
              },
              child: const Text("Save Details", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  // --- MANUAL ENTRY DIALOG ---
  void _showManualPetDialog() {
    final nameController = TextEditingController();
    final breedController = TextEditingController();
    String gender = "Male";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Add Pet Manually", style: GoogleFonts.fredoka(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField(nameController, "Pet Name", PhosphorIcons.dog(PhosphorIconsStyle.regular)),
              const SizedBox(height: 15),
              _buildDialogField(breedController, "Breed", PhosphorIcons.fingerprint(PhosphorIconsStyle.regular)),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ["Male", "Female"].map((g) => ChoiceChip(
                  label: Text(g),
                  selected: gender == g,
                  onSelected: (val) => setDialogState(() => gender = g),
                  selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
                )).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Navigator.pop(context);
                  _showPetDetailsDialog({
                    'name': nameController.text.trim(),
                    'breed': breedController.text.trim(),
                    'gender': gender,
                    'isManual': true,
                  }, isNew: true);
                }
              },
              child: const Text("Next: Care Details", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  // --- UI BUILDING HELPERS ---

  Widget _buildCareField(TextEditingController controller, String label, IconData icon, String hint) {
    return TextField(
      controller: controller,
      maxLines: 2,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12),
        prefixIcon: Icon(icon, color: AppTheme.primaryBlue),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildDialogField(TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _processBooking() async {
    if (_selectedPetsList.isEmpty) {
      _showError("Please select or add at least one pet");
      return;
    }
    if (_selectedDateRange == null) {
      _showError("Please select stay dates");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final config = await FirebaseFirestore.instance.collection('app_config').doc('settings').get();
      double rate = (config.data()?['platformCommission'] ?? 10).toDouble();

      double total = _calculatedTotal;
      double comm = (total * rate) / 100;

      await FirebaseFirestore.instance.collection('bookings').add({
        'userId': FirebaseAuth.instance.currentUser!.uid,
        'partnerId': widget.partner.uid,
        'businessName': widget.partner.businessName,
        'pets': _selectedPetsList,
        'petCount': _selectedPetsList.length,
        'startDate': _selectedDateRange!.start,
        'endDate': _selectedDateRange!.end,
        'totalNights': _totalNights,
        'totalPrice': total,
        'commissionAmount': comm,
        'partnerEarnings': total - comm,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) _showSuccessDialog();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      _showError("Booking failed: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Book a Stay", style: GoogleFonts.fredoka(fontWeight: FontWeight.bold)),
        centerTitle: true, elevation: 0, backgroundColor: Colors.white, foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle("1. Select Pets"),
                TextButton.icon(
                  onPressed: _showManualPetDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Type Manually"),
                )
              ],
            ),
            _buildSavedPetsSelector(),
            const SizedBox(height: 20),

            if (_selectedPetsList.isNotEmpty) ...[
              _sectionTitle("Pet Care Details (Required)"),
              _buildSelectedPetsUI(),
            ],

            const SizedBox(height: 30),
            _sectionTitle("2. Stay Duration"),
            _buildDatePicker(),

            const SizedBox(height: 30),
            _sectionTitle("3. Price Summary"),
            _buildPriceSummary(),
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomSheet: _buildBottomButton(),
    );
  }

  Widget _buildSavedPetsSelector() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('pets').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyPetState();
        }
        return Wrap(
          spacing: 10,
          children: snapshot.data!.docs.map((doc) {
            final petData = doc.data() as Map<String, dynamic>;
            bool isSelected = _selectedPetsList.any((p) => p['name'] == petData['name']);
            return FilterChip(
              label: Text(petData['name']),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  _showPetDetailsDialog(Map<String, dynamic>.from(petData), isNew: true);
                } else {
                  setState(() => _selectedPetsList.removeWhere((p) => p['name'] == petData['name']));
                }
              },
              selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
              checkmarkColor: AppTheme.primaryBlue,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildSelectedPetsUI() {
    return Column(
      children: _selectedPetsList.map((pet) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
        ),
        child: ListTile(
          onTap: () => _showPetDetailsDialog(pet, isNew: false),
          leading: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                child: Icon(PhosphorIcons.pawPrint(PhosphorIconsStyle.fill), color: AppTheme.primaryBlue),
              ),
              if (pet['isVaccinated'] == true)
                const Icon(Icons.verified, color: Colors.green, size: 16),
            ],
          ),
          title: Text(pet['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${pet['breed'] ?? 'Unknown Breed'} • ${pet['gender']}"),
              if ((pet['allergies'] ?? "").isNotEmpty)
                Text("⚠️ Allergy: ${pet['allergies']}", style: const TextStyle(color: Colors.red, fontSize: 11)),
            ],
          ),
          trailing: const Icon(Icons.edit_note, color: AppTheme.primaryBlue),
        ),
      )).toList(),
    );
  }

  // --- REUSED DATE/PRICE BUILDERS FROM YOUR ORIGINAL CODE ---
  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 90)),
        );
        if (picked != null) setState(() => _selectedDateRange = picked);
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade300)),
        child: Row(
          children: [
            Icon(PhosphorIcons.calendar(PhosphorIconsStyle.regular), color: AppTheme.primaryBlue),
            const SizedBox(width: 12),
            Text(_selectedDateRange == null
                ? "Select Dates"
                : "${_selectedDateRange!.start.day}/${_selectedDateRange!.start.month} to ${_selectedDateRange!.end.day}/${_selectedDateRange!.end.month}"),
            const Spacer(),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.05), borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          _rowItem("Price per pet / night", "₹${widget.partner.basePrice}"),
          _rowItem("Number of Pets", "x ${_selectedPetsList.length}"),
          _rowItem(
              "Number of Nights",
              "x $_totalNights ${_selectedDateRange?.duration.inDays == 0 ? '(Min. 1 Day)' : ''}"
          ),
          const Divider(height: 30),
          _rowItem("Total Amount", "₹${_calculatedTotal.toStringAsFixed(0)}", isBold: true),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Text(title, style: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.bold)),
  );

  Widget _rowItem(String label, String value, {bool isBold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: isBold ? AppTheme.primaryBlue : Colors.black)),
    ]),
  );

  Widget _buildBottomButton() => Container(
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
    color: Colors.white,
    child: ElevatedButton(
      onPressed: _isLoading ? null : _processBooking,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryBlue,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: _isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text("SEND BOOKING REQUEST", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
  );

  Widget _buildEmptyPetState() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(15)),
    child: const Text("No saved pets found. Tap 'Type Manually' or add them in profile.", style: TextStyle(color: Colors.brown, fontSize: 13)),
  );

  void _showSuccessDialog() {
    showDialog(context: context, barrierDismissible: false, builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 80),
        const SizedBox(height: 20),
        const Text("Request Sent!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text("The hostel will notify you once they approve the stay.", textAlign: TextAlign.center),
      ]),
      actions: [Center(child: TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text("Great!")))],
    ));
  }
}