import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/doctor.dart';
import '../../services/directory_repository.dart';
import '../../services/launcher_helper.dart';
import '../doctor/doctor_profile_screen.dart';
import '../common/widgets/status_badge.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;
  final String initialSpecialty;
  final String initialArea;

  const SearchResultsScreen({
    super.key,
    this.initialQuery = '',
    this.initialSpecialty = 'الكل',
    this.initialArea = 'الكل',
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late TextEditingController _searchController;
  late String _selectedSpecialty;
  late String _selectedArea;
  bool _onlyOpenNow = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _selectedSpecialty = widget.initialSpecialty;
    _selectedArea = widget.initialArea;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal(DirectoryRepository repo) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تصفية النتائج', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text('المنطقة في أسوان', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedArea,
                    items: repo.areas.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => _selectedArea = val);
                        setState(() => _selectedArea = val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('التخصص الطبي', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSpecialty,
                    items: repo.specialties.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => _selectedSpecialty = val);
                        setState(() => _selectedSpecialty = val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('مفتوح الآن فقط'),
                    value: _onlyOpenNow,
                    activeThumbColor: AppColors.primaryTeal,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      setModalState(() => _onlyOpenNow = val);
                      setState(() => _onlyOpenNow = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('تطبيق التصفية'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DirectoryRepository>();
    final results = repo.searchDoctors(
      query: _searchController.text,
      specialty: _selectedSpecialty,
      area: _selectedArea,
      onlyOpenNow: _onlyOpenNow,
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('البحث في أسوان'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ابحث عن طبيب أو تخصص...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Active Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (_selectedArea != 'الكل')
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Chip(
                        backgroundColor: const Color(0xFFCCFBF1),
                        label: Text('أسوان: $_selectedArea'),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => setState(() => _selectedArea = 'الكل'),
                      ),
                    ),
                  if (_onlyOpenNow)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Chip(
                        backgroundColor: AppColors.successGreenLight,
                        avatar: const Icon(Icons.circle, color: AppColors.successGreen, size: 10),
                        label: const Text('مفتوح الآن'),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => setState(() => _onlyOpenNow = false),
                      ),
                    ),
                  if (_selectedSpecialty != 'الكل')
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Chip(
                        backgroundColor: AppColors.secondaryBlueLight,
                        label: Text(_selectedSpecialty),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => setState(() => _selectedSpecialty = 'الكل'),
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.tune_rounded, size: 16, color: AppColors.primaryTeal),
                    label: const Text('تصفية المزيد'),
                    backgroundColor: Colors.white,
                    onPressed: () => _showFilterModal(repo),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Result count indicator
            Row(
              children: [
                const Icon(Icons.circle, size: 8, color: AppColors.primaryTeal),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'تم العثور على ${results.length} أطباء ${_selectedSpecialty != 'الكل' ? 'في تخصص $_selectedSpecialty' : ''} - أسوان وضواحيها',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Doctors List with "View Profile" & "Call" buttons
            if (results.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: const [
                      Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
                      SizedBox(height: 12),
                      Text('لم يتم العثور على نتائج مطابقة لبحثك في أسوان.'),
                    ],
                  ),
                ),
              )
            else
              ...results.map((doctor) => _buildSearchResultCard(context, doctor)),

            // Direct Call Service Notice
            Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDBEAFE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.info_outline_rounded, color: AppColors.secondaryBlue, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'خدمة الاتصال المباشر',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.secondaryBlue),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'جميع الأرقام المعروضة تتيح التواصل الهاتفي المباشر بعيادة الطبيب في محافظة أسوان للاستفسار وتأكيد المواعيد دون وسيط أو رسوم.',
                          style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(BuildContext context, Doctor doctor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    doctor.photoUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 60,
                      color: AppColors.primaryTealLight,
                      child: const Icon(Icons.person, color: AppColors.primaryTeal),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              doctor.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (doctor.isCurrentlyOpen)
                            StatusBadge.openNow()
                          else
                            StatusBadge.closedNow(),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doctor.title,
                        style: const TextStyle(fontSize: 13, color: AppColors.primaryTealDark, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doctor.clinicName,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.primaryTeal),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(doctor.address, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'اليوم: ${doctor.workingHoursEvening}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('مستعد للاستقبال', style: TextStyle(fontSize: 11, color: AppColors.successGreen, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<DirectoryRepository>().trackMetric(doctor.id, 'direct_calls');
                      LauncherHelper.makePhoneCall(context, doctor.phone);
                    },
                    icon: const Icon(Icons.phone_in_talk, size: 18),
                    label: const Text('اتصال'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 42),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoctorProfileScreen(doctor: doctor),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_outline_rounded, size: 18, color: AppColors.secondaryBlue),
                    label: const Text('عرض الملف', style: TextStyle(color: AppColors.secondaryBlue, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFEFF6FF),
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                      minimumSize: const Size(0, 42),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
