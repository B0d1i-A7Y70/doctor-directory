import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../services/directory_repository.dart';

class DoctorRegisterScreen extends StatefulWidget {
  const DoctorRegisterScreen({super.key});

  @override
  State<DoctorRegisterScreen> createState() => _DoctorRegisterScreenState();
}

class _DoctorRegisterScreenState extends State<DoctorRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _clinicController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _picker = ImagePicker();
  String _selectedSpecialty = 'أطفال';
  bool _obscurePassword = true;
  Uint8List? _syndicateCardBytes;
  String? _syndicateCardFileName;

  @override
  void dispose() {
    _nameController.dispose();
    _clinicController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickSyndicateCard() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1400,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _syndicateCardBytes = bytes;
      _syndicateCardFileName = picked.name;
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = context.read<DirectoryRepository>();
    final ok = await repo.submitDoctorRegistration(
      name: _nameController.text.trim(),
      specialty: _selectedSpecialty,
      clinicName: _clinicController.text.trim(),
      phone: _phoneController.text.trim(),
      whatsapp: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      syndicateCardBytes: _syndicateCardBytes,
      syndicateCardFileName: _syndicateCardFileName,
    );

    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(repo.errorMessage ?? 'تعذر إرسال الطلب'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: Row(
              children: const [
                Icon(Icons.check_circle_rounded, color: AppColors.successGreen, size: 28),
                SizedBox(width: 8),
                Text('تم إرسال الطلب بنجاح', style: TextStyle(fontSize: 16)),
              ],
            ),
            content: const Text(
              'تم استلام طلب انضمام عيادتك إلى دليل أطباء أسوان. سيتم تدقيق البيانات وتراخيص النقابة من قِبل الإدارة والتفعيل خلال 24 ساعة.',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // back to login
                },
                child: const Text('العودة لتسجيل الدخول'),
              ),
            ],
          );
        },
      );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DirectoryRepository>();
    final specialties = repo.specialties.where((s) => s.id != 'all').toList();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('تسجيل حساب طبيب'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'انضمام طبيب إلى دليل أسوان',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'منصة الرعاية الصحية الرقمية المباشرة لأهالي أسوان',
                                style: TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.verified_user_outlined, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'يخضع الطلب لمراجعة واعتماد إدارة الدليل ونقابة أطباء أسوان قبل النشر للمواطنين.',
                              style: TextStyle(color: Colors.white, fontSize: 11.5, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Fields Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('الاسم الرباعي واللقب المهني *'),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: 'مثال: د. محمود عبد العزيز عبد الوهاب',
                          prefixIcon: Icon(Icons.person_outline_rounded, size: 20, color: AppColors.primaryTeal),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال الاسم الرباعي' : null,
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('التخصص الطبي *'),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedSpecialty,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.medical_services_outlined, size: 20, color: AppColors.primaryTeal),
                        ),
                        items: specialties.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
                        onChanged: (v) => setState(() => _selectedSpecialty = v!),
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('اسم العيادة أو المركز الطبي *'),
                      TextFormField(
                        controller: _clinicController,
                        decoration: const InputDecoration(
                          hintText: 'مثال: عيادة الشفاء التخصصية',
                          prefixIcon: Icon(Icons.apartment_rounded, size: 20, color: AppColors.primaryTeal),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال اسم العيادة' : null,
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('رقم الموبايل للحجز والتواصل (واتساب) *'),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: '01012345678',
                          prefixIcon: Icon(Icons.phone_android_rounded, size: 20, color: AppColors.primaryTeal),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال رقم الهاتف' : null,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'رقم المحمول الذي سيظهر لمواطني أسوان للتواصل الفوري',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('العنوان بالتفصيل داخل أسوان *'),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'مثال: أسوان، شارع أطلس، عمارة الأطباء، الدور الثالث، بجوار بنك مصر',
                          prefixIcon: Icon(Icons.place_outlined, size: 20, color: AppColors.primaryTeal),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال العنوان بالتفصيل' : null,
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('البريد الإلكتروني المهني *'),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'doctor@aswanmed.com',
                          prefixIcon: Icon(Icons.alternate_email_rounded, size: 20, color: AppColors.primaryTeal),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال البريد الإلكتروني' : null,
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('كلمة المرور *'),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'أدخل كلمة مرور قوية',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.primaryTeal),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) => v!.length < 8 ? 'كلمة المرور يجب أن لا تقل عن 8 خانات' : null,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: const [
                          Icon(Icons.radio_button_unchecked, size: 14, color: AppColors.textMuted),
                          SizedBox(width: 4),
                          Text('8 أحرف على الأقل', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          SizedBox(width: 14),
                          Icon(Icons.radio_button_unchecked, size: 14, color: AppColors.textMuted),
                          SizedBox(width: 4),
                          Text('يحتوي على أرقام', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel('صورة كارنيه النقابة (اختياري)'),
                      OutlinedButton.icon(
                        onPressed: _pickSyndicateCard,
                        icon: Icon(
                          _syndicateCardFileName != null
                              ? Icons.check_circle_outline_rounded
                              : Icons.badge_outlined,
                          size: 18,
                          color: _syndicateCardFileName != null
                              ? AppColors.successGreen
                              : AppColors.primaryTeal,
                        ),
                        label: Text(
                          _syndicateCardFileName != null
                              ? 'تم اختيار: $_syndicateCardFileName'
                              : 'اختيار صورة كارنيه النقابة',
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 46),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Syndicate Trust Note
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.verified_outlined, size: 20, color: AppColors.secondaryBlue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'تأكد من دقة البيانات، حيث يتم التحقق من ترخيص مزاولة المهنة من نقابة أطباء أسوان والسجل التجاري للمنشأة قبل إتاحة الحساب على التطبيق.',
                        style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              ElevatedButton.icon(
                onPressed: repo.isSubmitting ? null : _handleSubmit,
                icon: repo.isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(repo.isSubmitting ? 'جاري إرسال الطلب...' : 'إرسال طلب التسجيل'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
              const SizedBox(height: 16),

              // Return to login
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'لديك حساب طبيب بالفعل؟ تسجيل الدخول',
                    style: TextStyle(color: AppColors.primaryTeal, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
      ),
    );
  }
}
