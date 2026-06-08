import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'search_screen.dart';
import 'my_bookings_screen.dart';
import 'my_services_screen.dart';
import 'provider_bookings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService api = AuthService();
  UserModel? user;
  int _selectedIndex = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final userData = await api.me();
      if (userData != null) {
        if (mounted) {
          setState(() {
            user = UserModel.fromJson(userData);
            _loading = false;
          });
        }
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint("Error loading user: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
      );
    }

    if (user == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 64, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text(
                "Failed to load profile",
                style: GoogleFonts.poppins(fontSize: 18, color: Colors.white70),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text("RETRY LOGIN"),
              ),
            ],
          ),
        ),
      );
    }

    final isProvider = user!.role == 'provider';

    final List<Widget> pages = isProvider
        ? [
            const ProviderBookingsScreen(),
            const MyServicesScreen(),
            _PremiumProfilePage(api: api, user: user!, onRefresh: _loadUser),
          ]
        : [
            SearchScreen(user: user!),
            const MyBookingsScreen(),
            _PremiumProfilePage(api: api, user: user!, onRefresh: _loadUser),
          ];

    final List<Widget> navDestinations = isProvider
        ? const [
            NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Bookings'),
            NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category),
                label: 'Services'),
            NavigationDestination(
                icon: Icon(Icons.person_pin_outlined),
                selectedIcon: Icon(Icons.person_pin),
                label: 'Account'),
          ]
        : const [
            NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Explore'),
            NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'My Trips'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile'),
          ];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.secondaryColor,
              AppTheme.secondaryColor.withBlue(40).withGreen(20),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        elevation: 0,
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: navDestinations,
      ),
    );
  }
}

class _PremiumProfilePage extends StatelessWidget {
  final AuthService api;
  final UserModel user;
  final VoidCallback onRefresh;
  const _PremiumProfilePage(
      {required this.api, required this.user, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          stretch: true,
          backgroundColor: AppTheme.secondaryColor,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                  ),
                ),
                Positioned(
                  right: -30,
                  top: -30,
                  child: Icon(
                    Icons.all_inclusive_rounded,
                    size: 200,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    Hero(
                      tag: "profile_avatar",
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          backgroundImage: user.profilePicture != null
                              ? NetworkImage(
                                  "${AuthService.baseUrl.replaceFirst('/api', '')}/${user.profilePicture}")
                              : null,
                          child: user.profilePicture == null
                              ? Text(
                                  user.name[0].toUpperCase(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      user.role.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("Account Settings"),
                _buildMenuItem(
                  Icons.person_outline_rounded,
                  "Personal Information",
                  onTap: () async {
                    final updated = await context.push('/profile-edit', extra: user);
                    if (updated == true) {
                      onRefresh();
                    }
                  },
                ),
                _buildMenuItem(
                    Icons.notifications_none_rounded, "Notifications"),
                _buildMenuItem(Icons.security_rounded, "Privacy & Security"),
                const SizedBox(height: 32),
                _buildSectionHeader("Role Management"),
                if (user.availableRoles.contains("provider") &&
                    user.availableRoles.contains("user"))
                  _buildSwitchRoleTile(context)
                else if (user.role == 'user' &&
                    !user.availableRoles.contains("provider"))
                  _buildBecomeProviderTile(context),
                const SizedBox(height: 32),
                _buildSectionHeader("Artizo Premium"),
                _buildMenuItem(
                  Icons.auto_awesome_rounded,
                  "AI Recommendations",
                  badge: "COMING SOON",
                ),
                _buildMenuItem(
                  Icons.account_balance_wallet_outlined,
                  "Secure Payments",
                  badge: "PRO",
                ),
                const SizedBox(height: 32),
                _buildSectionHeader("Support"),
                _buildMenuItem(Icons.help_outline_rounded, "Help Center"),
                _buildMenuItem(Icons.info_outline_rounded, "About Artizo"),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () {
                      api.logout();
                      context.go('/login');
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: AppTheme.errorColor.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      foregroundColor: AppTheme.errorColor,
                    ),
                    child: Text(
                      "SIGN OUT",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor.withOpacity(0.7),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title,
      {String? badge, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.03)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primaryColor, size: 20),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badge == "PRO"
                      ? Colors.orange.withOpacity(0.1)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: badge == "PRO" ? Colors.orange : Colors.white38,
                  ),
                ),
              )
            else
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: Colors.white24),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchRoleTile(BuildContext context) {
    final isUserMode = user.role == 'user';
    return _buildActionTile(
      icon: isUserMode ? Icons.work_outline : Icons.person_outline,
      title: isUserMode ? "Switch to Work Mode" : "Switch to Hire Mode",
      subtitle: isUserMode ? "Use app as a provider" : "Use app as a customer",
      onTap: () async {
        final target = isUserMode ? 'provider' : 'user';
        final res = await api.switchRole(target);
        if (res.containsKey("role")) {
          if (context.mounted) {
            context.go('/dashboard');
          }
        }
      },
    );
  }

  Widget _buildBecomeProviderTile(BuildContext context) {
    return _buildActionTile(
      icon: Icons.storefront_outlined,
      title: "Become a Provider",
      subtitle: "Start offering your creative services",
      onTap: () async {
        final res = await api.becomeProvider();
        if (res.containsKey("role")) {
          if (context.mounted) {
            context.go('/dashboard');
          }
        }
      },
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(subtitle,
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: Colors.white60)),
                ],
              ),
            ),
            const Icon(Icons.swap_horiz_rounded, color: AppTheme.primaryColor),
          ],
        ),
      ),
    );
  }
}
