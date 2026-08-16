import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/share_intent_service.dart';
import '../../theme/app_colors.dart';

class _HubModule {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color colorDark;
  final String route;

  const _HubModule({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.colorDark,
    required this.route,
  });
}

const _modules = [
  _HubModule(
    title: 'Hisab',
    subtitle: 'Expenses & budgets',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF3D5AFE),
    colorDark: Color(0xFF2438C4),
    route: '/dashboard',
  ),
  _HubModule(
    title: 'Locations',
    subtitle: 'Home, office & more',
    icon: Icons.place_rounded,
    color: Color(0xFF26C6A2),
    colorDark: Color(0xFF149174),
    route: '/locations',
  ),
  _HubModule(
    title: 'Tasks',
    subtitle: 'Get things done',
    icon: Icons.checklist_rounded,
    color: Color(0xFFFF7A45),
    colorDark: Color(0xFFE8560F),
    route: '/tasks',
  ),
  _HubModule(
    title: 'Timetable',
    subtitle: 'Your day, laid out',
    icon: Icons.view_timeline_rounded,
    color: Color(0xFF9066E8),
    colorDark: Color(0xFF6A3FC2),
    route: '/timetable',
  ),
];

class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ShareIntentService.instance.tryConsumePending());
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 20, 24, 36),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF5C74FF), AppColors.primary, Color(0xFF2438C4)],
              ),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(36), bottomRight: Radius.circular(36)),
              boxShadow: [
                BoxShadow(color: Color(0x333D5AFE), blurRadius: 24, offset: Offset(0, 12)),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Text(
                                '₹',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Hisab',
                            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _greeting,
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Everything you manage, in one place',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: GridView.builder(
                  itemCount: _modules.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, i) {
                    final module = _modules[i];
                    return Material(
                      borderRadius: BorderRadius.circular(24),
                      elevation: 6,
                      shadowColor: module.color.withValues(alpha: 0.4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => context.push(module.route),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [module.color, module.colorDark],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(module.icon, color: Colors.white, size: 26),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    module.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    module.subtitle,
                                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
