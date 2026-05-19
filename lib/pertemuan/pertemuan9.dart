import 'package:flutter/material.dart';

class Pertemuan9Page extends StatelessWidget {
  const Pertemuan9Page({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Date & Time Picker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const DateTimePickerForm(),
    );
  }
}

class DateTimePickerForm extends StatefulWidget {
  const DateTimePickerForm({super.key});

  @override
  State<DateTimePickerForm> createState() => _DateTimePickerFormState();
}

class _DateTimePickerFormState extends State<DateTimePickerForm> {
  final _formKey = GlobalKey<FormState>();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  DateTime? _selectedDateTime;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _dateTimeController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _dateTimeController.dispose();
    super.dispose();
  }

  // --- Format helpers (tanpa package intl / locale) ---
  static const _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String _fmtDate(DateTime d) =>
      '${d.day} ${_namaBulan[d.month - 1]} ${d.year}';
  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // --- Picker: Date ---
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: _pickerTheme,
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _dateController.text = _fmtDate(date);
      });
    }
  }

  // --- Picker: Time ---
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: _pickerTheme,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = _fmtTime(picked);
      });
    }
  }

  // --- Picker: Date Range ---
  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: (_selectedStartDate != null && _selectedEndDate != null)
          ? DateTimeRange(start: _selectedStartDate!, end: _selectedEndDate!)
          : null,
      builder: _pickerTheme,
    );
    if (range != null) {
      setState(() {
        _selectedStartDate = range.start;
        _selectedEndDate = range.end;
        _startDateController.text = _fmtDate(range.start);
        _endDateController.text = _fmtDate(range.end);
      });
    }
  }

  // --- Picker: Date & Time Sekaligus ---
  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: _pickerTheme,
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? DateTime.now()),
      builder: _pickerTheme,
    );
    if (time == null) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      _selectedDateTime = combined;
      _dateTimeController.text = '${_fmtDate(combined)}, ${_fmtTime(time)}';
    });
  }

  // --- Tema Picker ---
  Widget _pickerTheme(BuildContext context, Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6C63FF),
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Color(0xFF1A1A2E),
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      child: child!,
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text(
                'Jadwal Acara Berhasil Disimpan!',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF6C63FF),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text(
          'Jadwalkan Acara',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Judul Acara
              TextFormField(
                controller: _titleController,
                decoration: _deco(
                  label: 'Judul Acara',
                  hint: 'Contoh: Meeting Tim',
                  icon: Icons.title_rounded,
                ),
                validator: (v) =>
                    v!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              // Pilih Tanggal
              _SectionCard(
                icon: Icons.calendar_today_rounded,
                title: 'Pilih Tanggal',
                child: _buildPickerField(
                  controller: _dateController,
                  label: 'Tanggal',
                  hint: 'Ketuk untuk memilih tanggal',
                  icon: Icons.calendar_today_rounded,
                  onTap: _pickDate,
                  validator: (v) => v!.isEmpty ? 'Tanggal wajib dipilih' : null,
                ),
              ),
              const SizedBox(height: 16),

              // Pilih Waktu
              _SectionCard(
                icon: Icons.access_time_rounded,
                title: 'Pilih Waktu',
                child: _buildPickerField(
                  controller: _timeController,
                  label: 'Waktu',
                  hint: 'Ketuk untuk memilih waktu',
                  icon: Icons.access_time_rounded,
                  onTap: _pickTime,
                  validator: (v) => v!.isEmpty ? 'Waktu wajib dipilih' : null,
                ),
              ),
              const SizedBox(height: 16),

              // Rentang Tanggal
              _SectionCard(
                icon: Icons.date_range_rounded,
                title: 'Rentang Tanggal',
                child: Column(
                  children: [
                    _buildPickerField(
                      controller: _startDateController,
                      label: 'Tanggal Mulai',
                      hint: 'Ketuk untuk memilih rentang',
                      icon: Icons.play_circle_outline_rounded,
                      onTap: _pickDateRange,
                      validator: (v) =>
                          v!.isEmpty ? 'Tanggal mulai wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildPickerField(
                      controller: _endDateController,
                      label: 'Tanggal Selesai',
                      hint: 'Otomatis terisi saat pilih rentang',
                      icon: Icons.stop_circle_outlined,
                      onTap: _pickDateRange,
                      validator: (v) =>
                          v!.isEmpty ? 'Tanggal selesai wajib diisi' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tanggal & Waktu Sekaligus
              _SectionCard(
                icon: Icons.schedule_rounded,
                title: 'Tanggal & Waktu Sekaligus',
                child: _buildPickerField(
                  controller: _dateTimeController,
                  label: 'Tanggal & Waktu',
                  hint: 'Ketuk untuk memilih tanggal & waktu',
                  icon: Icons.calendar_month_rounded,
                  onTap: _pickDateTime,
                  validator: (v) =>
                      v!.isEmpty ? 'Tanggal & waktu wajib diisi' : null,
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Simpan
              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: const Icon(Icons.save_rounded),
                label: const Text('Simpan Jadwal'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- Komponen Bantuan Pembentuk UI ---

  InputDecoration _deco({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Widget _buildPickerField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      validator: validator,
      decoration: _deco(label: label, hint: hint, icon: icon).copyWith(
        suffixIcon: const Icon(
          Icons.chevron_right_rounded,
          color: Color(0xFF6C63FF),
          size: 20,
        ),
      ),
    );
  }
}

// Widget Pembungkus Card untuk setiap section
class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF6C63FF), size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
