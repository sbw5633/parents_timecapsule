import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/usecases/login_usecases.dart';
import '../../domain/entities/models.dart';
import '../providers/auth_providers.dart';
import '../providers/test_auth_providers.dart';
import '../screens/chat_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/gallery_screen.dart';
import '../screens/record_screen.dart';
import '../screens/timeline_screen.dart';
import '../widgets/center_toast.dart';

/// 확장형 하이브리드 레이아웃: [4탭 바 + 중앙 FAB + 사이드 드로어]
///
/// - 하단: [홈], [추억 타임라인], [가족 채팅], [우리 아이 사진첩] + 중앙 매직 버튼(기록하기)
/// - 상단 좌측: 햄버거 메뉴 → 사이드 드로어 (건강수첩, 가계부, 지식백과, 가족설정, 로그아웃)
class AppShell extends ConsumerStatefulWidget {
  final FamilyEntity family;

  const AppShell({super.key, required this.family});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// 0=홈, 1=추억 타임라인, 2=가족 채팅, 3=우리 아이 사진첩, 4=기록하기(FAB 전용)
  static const int _tabHome = 0;
  static const int _tabTimeline = 1;
  static const int _tabChat = 2;
  static const int _tabGallery = 3;
  static const int _tabRecord = 4;

  int _currentIndex = 0;

  /// Drawer를 열기 위한 Scaffold 키입니다.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int get _babyDday {
    final babyBirth = DateTime.now().subtract(const Duration(days: 265));
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final birth = DateTime(babyBirth.year, babyBirth.month, babyBirth.day);
    return today.difference(birth).inDays;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD1DC), Color(0xFFE0F2F1)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildGlobalHeader(context),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _buildCenterFAB(context),
      bottomNavigationBar: _buildBottomNav(context),
      drawer: _buildDrawer(context),
    );
  }

  /// 상단: 햄버거(☰) + 가족 이름 + D-day
  Widget _buildGlobalHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            tooltip: '메뉴',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.family.familyName,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                    color: Colors.brown.shade800,
                  ),
                ),
                Text(
                  '우리 아이 D-$_babyDday',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: Colors.brown.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 중앙 매직 버튼: 클릭 시 [기록하기] 화면으로 이동
  Widget _buildCenterFAB(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => setState(() => _currentIndex = _tabRecord),
      backgroundColor: const Color(0xFFFFB6C1),
      elevation: 8,
      child: const Icon(Icons.add, size: 32),
    );
  }

  /// 하단 4탭: 홈, 추억 타임라인, (FAB), 가족 채팅, 우리 아이 사진첩
  Widget _buildBottomNav(BuildContext context) {
    const items = [
      (_tabHome, Icons.home_rounded, '홈'),
      (_tabTimeline, Icons.timeline_rounded, '추억 타임라인'),
      (_tabChat, Icons.chat_bubble_rounded, '가족 채팅'),
      (_tabGallery, Icons.photo_library_rounded, '우리 아이 사진첩'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i == 2) const SizedBox(width: 56),
              _NavItem(
                index: items[i].$1,
                icon: items[i].$2,
                label: items[i].$3,
                isSelected: _currentIndex == items[i].$1,
                onTap: () => setState(() => _currentIndex = items[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case _tabHome:
        return const DashboardScreen();
      case _tabTimeline:
        return const TimelineScreen();
      case _tabChat:
        return const ChatScreen();
      case _tabGallery:
        return const GalleryScreen();
      case _tabRecord:
        return const RecordScreen();
      default:
        return const DashboardScreen();
    }
  }

  /// 사이드 드로어: 헤더(프로필, 닉네임, 축복이네 가족) + 메뉴 리스트 + 푸터 로그아웃
  Widget _buildDrawer(BuildContext context) {
    final user = ref.watch(effectiveAuthStateProvider).value;
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD1DC), Color(0xFFE0F2F1)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 헤더: 프로필 사진, 닉네임, '축복이네 가족'
              Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                      child: user?.profileImageUrl != null
                          ? null
                          : Text(
                              (user?.displayName ?? '유저').isNotEmpty
                                  ? (user!.displayName![0])
                                  : '?',
                              style: textTheme.headlineSmall?.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w600,
                                color: Colors.brown.shade800,
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.displayName ?? '테스트유저',
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.brown.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.family.familyName} 가족',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: Colors.brown.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // 메뉴 리스트 (아이콘 포함)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    _DrawerTile(
                      icon: Icons.medical_services_outlined,
                      label: '우리아이 건강수첩',
                      subtitle: '예방접종 기록',
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push('/vaccination');
                      },
                    ),
                    _DrawerTile(
                      icon: Icons.savings_outlined,
                      label: '쑥쑥 행복 가계부',
                      subtitle: '가족 가계부',
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push('/ledger');
                      },
                    ),
                    _DrawerTile(
                      icon: Icons.menu_book_outlined,
                      label: '엄빠 지식 백과',
                      subtitle: '초보 부모 가이드',
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push('/guide');
                      },
                    ),
                    _DrawerTile(
                      icon: Icons.settings,
                      label: '가족 설정',
                      subtitle: '멤버 초대 및 관리',
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push('/family-settings');
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // 푸터: 로그아웃
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _logout(context),
                    icon: const Icon(Icons.logout, size: 20),
                    label: const Text('로그아웃'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.brown.shade700,
                      side: BorderSide(color: Colors.brown.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    Navigator.of(context).pop();
    ref.read(testUserOverrideProvider.notifier).state = null;
    ref.read(testFamilyOverrideProvider.notifier).state = null;
    final authRepo = ref.read(authRepositoryProvider);
    await LogoutUseCase(authRepo)();
    if (!context.mounted) return;
    context.go('/login');
    await showCenterToast(
      context,
      '따뜻한 타임캡슐을 잠시 닫았어요. 언제든 다시 찾아오세요.',
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26,
              color: isSelected ? Colors.brown.shade800 : Colors.brown.shade400,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.brown.shade800 : Colors.brown.shade400,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      leading: Icon(icon, color: Colors.brown.shade700),
      title: Text(
        label,
        style: textTheme.bodyMedium?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.brown.shade800,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: textTheme.bodySmall?.copyWith(
          fontSize: 12,
          color: Colors.brown.shade500,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }
}
