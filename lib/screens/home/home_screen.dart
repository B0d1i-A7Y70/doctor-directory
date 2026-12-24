import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../services/directory_repository.dart';
import '../../services/auth_service.dart';
import '../common/widgets/doctor_card.dart';
import '../common/widgets/emergency_banner.dart';
import '../search/search_results_screen.dart';
import '../doctor/doctor_login_screen.dart';
import '../doctor/doctor_dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  String _selectedSpecialty = 'الكل';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToSearch({String? initialQuery, String? initialSpecialty}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchResultsScreen(
          initialQuery: initialQuery ?? _searchController.text,
          initialSpecialty: initialSpecialty ?? _selectedSpecialty,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DirectoryRepository>();
    final auth = context.watch<AuthService>();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        titleSpacing: 16,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryTealLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_outline_rounded, color: AppColors.primaryTeal, size: 20),
          ),
          onPressed: () {
            if (auth.isAdmin) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
              );
            } else if (auth.isDoctor) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DoctorDashboardScreen()),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DoctorLoginScreen()),
              );
            }
          },
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 24,
                height: 24,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'دليل أطباء أسوان',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  Text(
                    'أسوان • دليل مجتمعي مباشر ومجاني',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsetsDirectional.only(end: 10, top: 12, bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successGreenLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, color: AppColors.successGreen, size: 8),
                const SizedBox(width: 4),
                Text(
                  '${repo.approvedDoctorsCount} طبيب',
                  style: const TextStyle(color: AppColors.successGreen, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _buildCurrentTab(repo),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        selectedItemColor: AppColors.primaryTeal,
        unselectedItemColor: AppColors.textMuted,
        backgroundColor: Colors.white,
        elevation: 8,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_information_outlined),
            label: 'التخصصات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline_rounded),
            label: 'عن التطبيق',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab(DirectoryRepository repo) {
    switch (_currentNavIndex) {
      case 1:
        return _buildSpecialtiesTab(repo);
      case 2:
        return _buildAboutTab();
      case 0:
      default:
        return _buildHomeTab(repo);
    }
  }

  Widget _buildHomeTab(DirectoryRepository repo) {
    final doctors = repo.searchDoctors(specialty: _selectedSpecialty);

    return RefreshIndicator(
      color: AppColors.primaryTeal,
      onRefresh: repo.loadDirectory,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search & Filter Bar
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (value) => _navigateToSearch(initialQuery: value),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن طبيب، عيادة، أو تخصص...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: IconButton(
                  icon: const Icon(Icons.tune_rounded, color: AppColors.primaryTeal),
                  onPressed: () => _navigateToSearch(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Horizontal Specialties Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'التخصصات الطبية',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              Text(
                'اسحب للمزيد ←',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: repo.specialties.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final spec = repo.specialties[index];
                final isSelected = _selectedSpecialty == spec.name;
                return ChoiceChip(
                  label: Text('${spec.iconEmoji} ${spec.name}'),
                  selected: isSelected,
                  selectedColor: AppColors.primaryTeal,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.primaryTeal : AppColors.borderLight,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onSelected: (selected) {
                    setState(() {
                      _selectedSpecialty = spec.name;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Section Title: Doctors in Aswan
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'أطباء أسوان المتاحون',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${doctors.length} طبيب متاح',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryTealDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Notice Pill
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: const [
                Icon(Icons.phone_callback_rounded, size: 20, color: AppColors.primaryTeal),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تواصل فوري دون وسطاء أو حجز مسبق عبر التطبيق. اتصل بالعيادة أو راسل واتساب مباشرة للاستفسار وتأكيد المواعيد.',
                    style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Available Doctors List
          if (repo.isLoading && repo.approvedDoctors.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: CircularProgressIndicator(color: AppColors.primaryTeal),
              ),
            )
          else if (repo.errorMessage != null && repo.approvedDoctors.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    Text(repo.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: repo.loadDirectory,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            )
          else if (doctors.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: const [
                    Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
                    SizedBox(height: 12),
                    Text('لا يوجد أطباء متاحون في هذا التخصص حالياً'),
                  ],
                ),
              ),
            )
          else
            ...doctors.map((doctor) => DoctorCard(doctor: doctor)),

          // Emergency Banner at bottom
          const EmergencyBanner(),
        ],
      ),
    ),
    );
  }

  Widget _buildSpecialtiesTab(DirectoryRepository repo) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: repo.specialties.where((s) => s.id != 'all').length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final spec = repo.specialties.where((s) => s.id != 'all').toList()[index];
        final count = repo.approvedDoctors.where((d) => d.specialty == spec.name).length;
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryTealLight,
              child: Text(spec.iconEmoji, style: const TextStyle(fontSize: 18)),
            ),
            title: Text(
              spec.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('يتوفر $count أطباء مسجلين'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchResultsScreen(initialSpecialty: spec.name),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.health_and_safety_rounded, size: 64, color: AppColors.primaryTeal),
          const SizedBox(height: 12),
          const Text(
            'دليل أطباء أسوان',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'منظومة دليل الرعاية الصحية الرقمية بمحافظة أسوان',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'عن المبادرة',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryTeal),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'مبادرة مجتمعية غير هادفة للربح تهدف إلى تيسير وصول أهالي محافظة أسوان وضواحيها إلى أرقام وعناوين وتخصصات الأطباء والعيادات المعتمدة من نقابة الأطباء فوراً وبدون أي وسيط أو نظام حجز أو رسوم.',
                    style: TextStyle(fontSize: 13.5, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'إشراف وتطوير',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryTeal),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'الأكاديمية العربية للعلوم والتكنولوجيا والنقل البحري (AASTMT) - فريق طلاب قسم علوم وهندسة الحاسب.',
                    style: TextStyle(fontSize: 13, height: 1.4),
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
