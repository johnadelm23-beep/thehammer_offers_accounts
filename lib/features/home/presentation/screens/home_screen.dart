import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/platform/browser_notification.dart';
import 'package:thehammer_docs/features/accounts/data/accounts_repository.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_empty_state.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/documents_history/presentation/screens/documents_history_screen.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_state.dart';
import 'package:thehammer_docs/features/home/presentation/widgets/dashboard_stat_card.dart';
import 'package:thehammer_docs/features/home/presentation/widgets/recent_document_tile.dart';
import 'package:thehammer_docs/features/settings/presentation/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkDueInvoices());
  }

  Future<void> _checkDueInvoices() async {
    try {
      final invoices = await sl<AccountsRepository>().loadAll();
      final due = invoices.where((i) => i.needsReminder).toList();
      if (due.isEmpty || !mounted) return;
      final lines = due
          .map(
            (i) =>
                '${i.clientName}: متبقي ${i.formattedRemaining} جنيه${i.isOverdue ? ' (معاد الدفع فات)' : ' (معاد الدفع النهاردة)'}',
          )
          .join('\n');
      showBrowserNotification('تذكير بمعاد دفع فواتير الحسابات', lines);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('🔔 تذكير بمعاد الدفع'),
          content: Text(lines),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('تمام'),
            ),
          ],
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _DashboardTab(
            onNavigateTab: (index) => setState(() => _selectedTab = index),
          ),
          const DocumentsHistoryScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: AppStrings.navHome,
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy),
            label: AppStrings.navHistory,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: AppStrings.navSettings,
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(Icons.description, color: Colors.white, size: 18.sp),
            ),
            SizedBox(width: 10.w),
            const Text(AppStrings.appTitle),
          ],
        ),
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<HomeCubit>().loadDashboard(),
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                // Welcome Card
                AppCard(
                  backgroundColor: AppTheme.primaryColor,
                  borderColor: AppTheme.primaryColor,
                  padding: EdgeInsets.all(18.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.welcomeTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        AppStrings.welcomeDescription,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),

                // Section 1: Price Offers
                AppCard(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.priceOfferForm),
                  borderColor: AppTheme.accentColor.withValues(alpha: 0.35),
                  child: Row(
                    children: [
                      Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.request_quote_outlined,
                          color: AppTheme.accentColor,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'عروض السعر',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              AppStrings.createPriceOfferSubtitle,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textSecondary,
                                    height: 1.4,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppTheme.accentColor,
                        size: 16.sp,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),

                // Section 2: Accounts
                AppCard(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.accounts),
                  borderColor: AppTheme.primaryColor.withValues(alpha: 0.35),
                  child: Row(
                    children: [
                      Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: AppTheme.primaryColor,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الحسابات',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'فواتير العملاء وتسجيل الدفعات وخصمها من المتبقي وإصدار إيصال الاستلام',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textSecondary,
                                    height: 1.4,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppTheme.primaryColor,
                        size: 16.sp,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // Statistics from SQLite
                const AppSectionHeader(title: AppStrings.statsSectionTitle),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: DashboardStatCard(
                        title: AppStrings.totalDocuments,
                        count: state.stats.totalCount,
                        icon: Icons.folder_outlined,
                        accentColor: AppTheme.primaryColor,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: DashboardStatCard(
                        title: AppStrings.thisMonthDocuments,
                        count: state.stats.thisMonthCount,
                        icon: Icons.calendar_month_outlined,
                        accentColor: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),

                // Quick Access
                const AppSectionHeader(title: AppStrings.quickAccessTitle),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onNavigateTab(1),
                        icon: const Icon(Icons.history),
                        label: const Text(AppStrings.navHistory),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onNavigateTab(2),
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text(AppStrings.navSettings),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),

                // Recent Documents
                AppSectionHeader(
                  title: AppStrings.recentDocumentsTitle,
                  trailing: state.recentDocuments.isEmpty
                      ? null
                      : TextButton(
                          onPressed: () => onNavigateTab(1),
                          child: const Text(AppStrings.viewAll),
                        ),
                ),
                SizedBox(height: 10.h),
                if (state.recentDocuments.isEmpty)
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.note_add_outlined,
                      title: AppStrings.noRecentDocuments,
                      subtitle: AppStrings.noRecentDocumentsHint,
                      action: ElevatedButton.icon(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRouter.priceOfferForm),
                        icon: const Icon(Icons.add),
                        label: const Text(AppStrings.createPriceOffer),
                      ),
                    ),
                  )
                else
                  for (final doc in state.recentDocuments)
                    RecentDocumentTile(
                      record: doc,
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRouter.documentDetails, arguments: doc),
                    ),
                SizedBox(height: 16.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
