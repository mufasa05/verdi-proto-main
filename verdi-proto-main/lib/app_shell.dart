import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider;
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'features/admin/presentation/admin_dashboard_page.dart';
import 'features/admin/presentation/admin_user_activity_page.dart';
import 'features/admin/presentation/admin_system_health_page.dart';
import 'features/chat/presentation/chats_page.dart';
import 'features/assistant/presentation/ai_copilot_page.dart';
import 'features/analytics/presentation/analytics_page.dart';
import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/drone_inspection/presentation/drone_inspection_view.dart';
import 'features/farm_operations/presentation/farm_operations_page.dart';
import 'features/finance/presentation/finance_page.dart';
import 'features/geospatial/presentation/geospatial_page.dart';
import 'features/government/presentation/government_page.dart';
import 'features/home/presentation/home_page.dart';
import 'features/irrigation/presentation/farmer_irrigation_view.dart';
import 'features/irrigation/presentation/government_irrigation_view.dart';
import 'features/logistics/presentation/transporter_console_views.dart';
import 'features/logistics/presentation/verdi_logistics_master_page.dart';
import 'features/logistics/state/agri_logistics_state.dart';
import 'features/marketplace/presentation/marketplace_page.dart';
import 'features/notifications/presentation/notification_center_page.dart';
import 'features/orders/presentation/orders_page.dart';
import 'features/payments/presentation/payments_page.dart';
import 'features/satellite/presentation/satellites_page.dart';
import 'features/settings/presentation/settings_page.dart';
import 'features/export/presentation/export_page.dart';
import 'features/trade/presentation/buyer_console_views.dart';
import 'features/trade/presentation/trade_page.dart';
import 'features/traceability/presentation/traceability_page.dart';
import 'features/weather/data/open_meteo_weather_repository.dart';
import 'features/weather/presentation/weather_page.dart';
import 'features/weather/presentation/weather_provider.dart';
import 'features/news/presentation/news_page.dart';
import 'features/processing/presentation/value_adder_processing_page.dart';
import 'features/assistant/presentation/widgets/global_voice_agent_overlay.dart';
import 'features/agri_expert/data/agri_expert_models.dart';
import 'features/agri_expert/presentation/agri_expert_master_page.dart';
import 'features/agri_expert/state/agri_expert_state.dart';
import 'features/community/presentation/agri_community_page.dart';
import 'core/enums/verdi_screen.dart';
import 'state/app_state.dart';
import 'features/auth/state/auth_state.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final List<int> _navHistory = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _navigateTo(int index) {
    final current = ref.read(appStateProvider).navIndex;
    if (current != index) {
      if (_navHistory.isEmpty || _navHistory.last != current) {
        _navHistory.add(current);
      }
      ref.read(appStateProvider.notifier).setNavIndex(index);
    }
  }

  void _goBack() {
    if (_navHistory.isNotEmpty) {
      final prev = _navHistory.removeLast();
      ref.read(appStateProvider.notifier).setNavIndex(prev);
    } else {
      final appState = ref.read(appStateProvider);
      final homeIndex = appState.role == UserRole.government ? 18 : 0;
      if (appState.navIndex != homeIndex) {
        ref.read(appStateProvider.notifier).setNavIndex(homeIndex);
      }
    }
  }

  int _getBottomBarIndex(int navIndex, int roleHubIndex) {
    if (navIndex == 0) return 0;
    if (navIndex == roleHubIndex) return 1;
    if (navIndex == 1) return 2;
    if (navIndex == 2) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    // Track state navigation changes from external components (e.g. FAB, notifications)
    ref.listen<int>(appStateProvider.select((s) => s.navIndex), (prev, next) {
      if (prev != null && prev != next) {
        if (_navHistory.isEmpty || _navHistory.last != prev) {
          _navHistory.add(prev);
        }
      }
    });
    final state = ref.watch(appStateProvider);

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;
    final isGovernment = state.role == UserRole.government;
    final isBuyerRole = state.role == UserRole.buyer;
    final isExpertRole = state.role == UserRole.expert;
    final homeIndex = isGovernment ? 18 : 0;

    final pages = [
      isGovernment ? const GovernmentPage() : const HomePage(), // index 0: Home (Ministry uses Ministry Command)
      const MarketplacePage(), // index 1: Marketplace
      isExpertRole ? const AgriExpertConsultationsPage() : const ChatsPage(), // index 2: My Chats / Expert Consultations
      const AnalyticsPage(), // index 3: Analytics
      isBuyerRole ? const BuyerOrdersEscrowHub() : const OrdersPage(), // index 4: Orders (& Escrow for Buyer)
      const VerdiLogisticsMasterPage(), // index 5: Verdi Logistics Carrier OS
      const PaymentsPage(), // index 6: Payments
      const NotificationCenterPage(), // index 7: Notifications
      const GovernmentIrrigationView(), // index 8: Irrigation
      const FarmerIrrigationView(), // index 9: Farmer Irrigation
      const DroneInspectionView(), // index 10: Drone Inspection
      const FarmOperationsPage(), // index 11: Farm Operations & Agronomy Hub
      const DashboardPage(), // index 12: Dashboard
      const GeospatialPage(), // index 13: Geospatial
      const FarmOperationsPage(), // index 14: Crop Health (Merged into Farm Operations & Agronomy Hub)
      const TraceabilityPage(), // index 15: Traceability
      const FinancePage(), // index 16: Finance
      const WeatherPage(), // index 17: Weather
      const GovernmentPage(), // index 18: Government
      isBuyerRole ? const BuyerTradeSourcingHub() : const TradePage(), // index 19: Trade (& Sourcing for Buyer)
      const SatellitesPage(), // index 20: Satellite
      const SettingsPage(), // index 21: Settings
      const ExportPage(), // index 22: Export & Trade Layer
      const AdminDashboardPage(), // index 23: Admin Command Center
      const NewsPage(), // index 24: Southern African Agri-News
      const ValueAdderProcessingPage(), // index 25: Value Addition Hub
      const AdminUserActivityPage(), // index 26: User Activities & System Audit Logs
      const AdminSystemHealthPage(), // index 27: System Health & Infrastructure Telemetry
      const AiCopilotPage(), // index 28: Sovereign AI Agronomist Copilot
      const AgriExpertMasterPage(), // index 29: Agri-Expert Master Console
      const AgriCommunityPage(), // index 30: Agri-Community Hub
    ];

    // Dedicated single master screen per stakeholder role:
    final int defaultRoleScreenIndex = switch (state.role) {
      UserRole.farmer => 11,      // Farm Operations & Agronomy Hub
      UserRole.buyer => 19,       // B2B Trade & Outgrower Desk
      UserRole.transporter => 5,  // Carrier Console & Fleet OS
      UserRole.expert => 29,      // Agri-Expert Master Console
      UserRole.government => 18,  // Ministry Command Portal
      UserRole.consumer => 1,     // Marketplace
      UserRole.admin => 0,        // Home / All Modules
    };

    final (roleHubLabel, roleHubIcon, roleHubSelectedIcon) = switch (state.role) {
      UserRole.farmer => ('Farm Hub', Icons.agriculture_outlined, Icons.agriculture_rounded),
      UserRole.buyer => ('Trade Hub', Icons.business_center_outlined, Icons.business_center_rounded),
      UserRole.transporter => ('Carrier OS', Icons.local_shipping_outlined, Icons.local_shipping_rounded),
      UserRole.expert => ('Expert Desk', Icons.psychology_outlined, Icons.psychology_rounded),
      UserRole.government => ('Ministry', Icons.account_balance_outlined, Icons.account_balance_rounded),
      UserRole.consumer => ('My Orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
      UserRole.admin => ('Command', Icons.admin_panel_settings_outlined, Icons.admin_panel_settings_rounded),
    };

    final safeNavIndex = state.navIndex.clamp(0, pages.length - 1);

    return ChangeNotifierProvider<WeatherProvider>(
      create: (_) {
        final provider = WeatherProvider(repository: OpenMeteoWeatherRepository());
        provider.loadWeather();
        return provider;
      },
      child: Builder(
        builder: (context) {
          final alertCount =
              context.watch<WeatherProvider>().weather?.alerts.length ?? 0;
          final sidebar = Sidebar(
            selectedIndex: isGovernment && state.navIndex == 0 ? 18 : state.navIndex,
            notificationBadge: alertCount > 0 ? '$alertCount' : null,
            onSelect: (index) {
              _navigateTo(index);
              if (!isDesktop) {
                Navigator.of(context).pop(); // Close drawer on mobile
              }
            },
          );

          final isDark = Theme.of(context).brightness == Brightness.dark;
          final isFarmer = state.role == UserRole.farmer;
          final isTransporter = state.role == UserRole.transporter;
          final isConsumer = state.role == UserRole.consumer;
          final isBuyer = state.role == UserRole.buyer;
          final isExpert = state.role == UserRole.expert;
          final hasCleanShell =
              isFarmer || isTransporter || isConsumer || isBuyer || isExpert;

          if (isDesktop) {
            if (hasCleanShell) {
              return GlobalVoiceAgentOverlay(
                child: PopScope(
                  canPop: _navHistory.isEmpty && state.navIndex == 0,
                  onPopInvokedWithResult: (didPop, result) {
                    if (didPop) return;
                    _goBack();
                  },
                  child: Scaffold(
                    backgroundColor: isDark ? const Color(0xFF070B12) : const Color(0xFFF8FAFC),
                    body: Column(
                      children: [
                        if (isFarmer)
                          _buildFarmerTopBar(context, safeNavIndex, alertCount, isDark)
                        else if (isTransporter)
                          _buildTransporterTopBar(context, safeNavIndex, alertCount, isDark)
                        else if (isBuyer)
                          _buildBuyerTopBar(context, safeNavIndex, alertCount, isDark)
                        else if (isExpert)
                          _buildExpertTopBar(context, safeNavIndex, alertCount, isDark)
                        else
                          _buildConsumerTopBar(context, safeNavIndex, alertCount, isDark),
                        Expanded(
                          child: IndexedStack(index: safeNavIndex, children: pages),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return GlobalVoiceAgentOverlay(
              child: Scaffold(
                backgroundColor: isDark ? const Color(0xFF070B12) : const Color(0xFFF8FAFC),
                body: Row(
                  children: [
                    sidebar,
                    VerticalDivider(width: 1, color: isDark ? const Color(0xFF1E293B) : Colors.black12),
                    Expanded(
                      child: IndexedStack(index: safeNavIndex, children: pages),
                    ),
                  ],
                ),
              ),
            );
          }

          final currentScreenTitle = VerdiScreen.fromIndex(state.navIndex).title;
          final transporterTab = ref.watch(transporterHubTabProvider);

          return GlobalVoiceAgentOverlay(
            child: PopScope(
              canPop: _navHistory.isEmpty &&
                  (state.navIndex == homeIndex || (isGovernment && state.navIndex == 0)),
              onPopInvokedWithResult: (didPop, result) {
                if (didPop) return;
                _goBack();
              },
              child: Scaffold(
                key: _scaffoldKey,
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  leading: ((state.navIndex != homeIndex || _navHistory.isNotEmpty) &&
                          !(isGovernment && state.navIndex == 0 && _navHistory.isEmpty))
                      ? IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: _goBack,
                          tooltip: 'Go Back',
                        )
                      : (hasCleanShell
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.menu),
                              tooltip: 'All Modules',
                              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                            )),
                  title: Text(
                    currentScreenTitle,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  actions: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          onPressed: () {
                            _navigateTo(7); // Notifications/Alerts
                          },
                          icon: const Icon(Icons.notifications_none_outlined),
                          tooltip: 'Notifications',
                        ),
                        if (alertCount > 0)
                          Positioned(
                            right: 6,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: Text(
                                '$alertCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (isFarmer)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildFarmerProfileMenu(context, isDark),
                      )
                    else if (isTransporter)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildTransporterProfileMenu(context, isDark),
                      )
                    else if (isConsumer)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildConsumerProfileMenu(context, isDark),
                      )
                    else if (isBuyer)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildBuyerProfileMenu(context, isDark),
                      )
                    else if (isExpert)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildExpertProfileMenu(context, isDark),
                      )
                    else ...[
                      if (state.navIndex != homeIndex && !(isGovernment && state.navIndex == 0))
                        IconButton(
                          icon: const Icon(Icons.home_outlined),
                          tooltip: isGovernment ? 'Ministry Command' : 'Return to Home',
                          onPressed: () => _navigateTo(homeIndex),
                        ),
                      IconButton(
                        icon: const Icon(Icons.grid_view_outlined),
                        tooltip: 'All Modules',
                        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      ),
                    ],
                  ],
                ),
                drawer: hasCleanShell ? null : Drawer(child: sidebar),
                body: IndexedStack(index: safeNavIndex, children: pages),
                bottomNavigationBar: isFarmer
                    ? NavigationBar(
                        selectedIndex: safeNavIndex == 11
                            ? 1
                            : (safeNavIndex == 1
                                ? 2
                                : (safeNavIndex == 30 ? 3 : 0)),
                        onDestinationSelected: (destIdx) {
                          if (destIdx == 0) {
                            _navigateTo(0); // Home
                          } else if (destIdx == 1) {
                            _navigateTo(11); // Farm Operations Hub
                          } else if (destIdx == 2) {
                            _navigateTo(1); // Marketplace
                          } else {
                            _navigateTo(30); // Community Hub
                          }
                        },
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: 'Home',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.agriculture_outlined),
                            selectedIcon: Icon(Icons.agriculture_rounded),
                            label: 'Farm Ops Hub',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.storefront_outlined),
                            selectedIcon: Icon(Icons.storefront_rounded),
                            label: 'Marketplace',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.groups_2_outlined),
                            selectedIcon: Icon(Icons.groups_2_rounded),
                            label: 'Community',
                          ),
                        ],
                      )
                    : (isTransporter
                        ? NavigationBar(
                            selectedIndex: safeNavIndex == 5
                                ? (transporterTab == 1 ? 2 : 1)
                                : 0,
                            onDestinationSelected: (destIdx) {
                              if (destIdx == 0) {
                                _navigateTo(0);
                              } else if (destIdx == 1) {
                                ref.read(transporterHubTabProvider.notifier).state = 0;
                                _navigateTo(5);
                              } else {
                                ref.read(transporterHubTabProvider.notifier).state = 1;
                                _navigateTo(5);
                              }
                            },
                            destinations: const [
                              NavigationDestination(
                                icon: Icon(Icons.home_outlined),
                                selectedIcon: Icon(Icons.home_rounded),
                                label: 'Home',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.local_shipping_outlined),
                                selectedIcon: Icon(Icons.local_shipping_rounded),
                                label: 'Find Loads',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.route_outlined),
                                selectedIcon: Icon(Icons.route_rounded),
                                label: 'Trips & Fleet',
                              ),
                            ],
                          )
                        : (isConsumer
                            ? NavigationBar(
                                selectedIndex: safeNavIndex == 1
                                    ? 1
                                    : (safeNavIndex == 4
                                        ? 2
                                        : (safeNavIndex == 2 ? 3 : 0)),
                                onDestinationSelected: (destIdx) {
                                  if (destIdx == 0) {
                                    _navigateTo(0);
                                  } else if (destIdx == 1) {
                                    _navigateTo(1);
                                  } else if (destIdx == 2) {
                                    _navigateTo(4);
                                  } else {
                                    _navigateTo(2);
                                  }
                                },
                                destinations: const [
                                  NavigationDestination(
                                    icon: Icon(Icons.home_outlined),
                                    selectedIcon: Icon(Icons.home_rounded),
                                    label: 'Home',
                                  ),
                                  NavigationDestination(
                                    icon: Icon(Icons.storefront_outlined),
                                    selectedIcon: Icon(Icons.storefront_rounded),
                                    label: 'Marketplace',
                                  ),
                                  NavigationDestination(
                                    icon: Icon(Icons.shopping_bag_outlined),
                                    selectedIcon: Icon(Icons.shopping_bag_rounded),
                                    label: 'My Orders',
                                  ),
                                  NavigationDestination(
                                    icon: Icon(Icons.chat_bubble_outline),
                                    selectedIcon: Icon(Icons.chat_bubble_rounded),
                                    label: 'My Chats',
                                  ),
                                ],
                              )
                            : (isGovernment
                                ? NavigationBar(
                                    selectedIndex: (safeNavIndex == 18 || safeNavIndex == 0)
                                        ? 0
                                        : (safeNavIndex == 8
                                            ? 1
                                            : (safeNavIndex == 13 ? 2 : 3)),
                                    onDestinationSelected: (destIdx) {
                                      if (destIdx == 0) {
                                        _navigateTo(18);
                                      } else if (destIdx == 1) {
                                        _navigateTo(8);
                                      } else if (destIdx == 2) {
                                        _navigateTo(13);
                                      } else {
                                        _scaffoldKey.currentState?.openDrawer();
                                      }
                                    },
                                    destinations: const [
                                      NavigationDestination(
                                        icon: Icon(Icons.account_balance_outlined),
                                        selectedIcon: Icon(Icons.account_balance_rounded),
                                        label: 'Ministry',
                                      ),
                                      NavigationDestination(
                                        icon: Icon(Icons.water_drop_outlined),
                                        selectedIcon: Icon(Icons.water_drop_rounded),
                                        label: 'Irrigation',
                                      ),
                                      NavigationDestination(
                                        icon: Icon(Icons.map_outlined),
                                        selectedIcon: Icon(Icons.map_rounded),
                                        label: 'Geospatial',
                                      ),
                                      NavigationDestination(
                                        icon: Icon(Icons.grid_view_outlined),
                                        selectedIcon: Icon(Icons.grid_view_rounded),
                                        label: 'Modules',
                                      ),
                                    ],
                                  )
                                : (isBuyer
                                    ? NavigationBar(
                                        selectedIndex: (safeNavIndex == 19 || safeNavIndex == 1)
                                            ? 1
                                            : ((safeNavIndex == 4 || safeNavIndex == 6 || safeNavIndex == 15)
                                                ? 2
                                                : (safeNavIndex == 2 ? 3 : 0)),
                                        onDestinationSelected: (destIdx) {
                                          if (destIdx == 0) {
                                            _navigateTo(0);
                                          } else if (destIdx == 1) {
                                            _navigateTo(19);
                                          } else if (destIdx == 2) {
                                            _navigateTo(4);
                                          } else {
                                            _navigateTo(2);
                                          }
                                        },
                                        destinations: [
                                          const NavigationDestination(
                                            icon: Icon(Icons.home_outlined),
                                            selectedIcon: Icon(Icons.home_rounded),
                                            label: 'Home',
                                          ),
                                          const NavigationDestination(
                                            icon: Icon(Icons.business_center_outlined),
                                            selectedIcon: Icon(Icons.business_center_rounded),
                                            label: 'Sourcing',
                                          ),
                                          const NavigationDestination(
                                            icon: Icon(Icons.receipt_long_outlined),
                                            selectedIcon: Icon(Icons.receipt_long_rounded),
                                            label: 'Orders',
                                          ),
                                          const NavigationDestination(
                                            icon: Icon(Icons.chat_bubble_outline),
                                            selectedIcon: Icon(Icons.chat_bubble_rounded),
                                            label: 'Chats',
                                          ),
                                        ],
                                      )
                                    : (isExpert
                                        ? NavigationBar(
                                            selectedIndex: safeNavIndex == 29
                                                ? 1
                                                : (safeNavIndex == 2 ? 2 : 0),
                                            onDestinationSelected: (destIdx) {
                                              if (destIdx == 0) {
                                                _navigateTo(0);
                                              } else if (destIdx == 1) {
                                                _navigateTo(29);
                                              } else {
                                                _navigateTo(2);
                                              }
                                            },
                                            destinations: [
                                              const NavigationDestination(
                                                icon: Icon(Icons.home_outlined),
                                                selectedIcon: Icon(Icons.home_rounded),
                                                label: 'Home',
                                              ),
                                              const NavigationDestination(
                                                icon: Icon(Icons.hub_outlined),
                                                selectedIcon: Icon(Icons.hub_rounded),
                                                label: 'Extension Hub',
                                              ),
                                              NavigationDestination(
                                                icon: Badge(
                                                  isLabelVisible: ref
                                                      .watch(agriExpertProvider)
                                                      .consultations
                                                      .where((c) => c.status == ConsultationStatus.scheduled)
                                                      .isNotEmpty,
                                                  label: Text(
                                                    '${ref.watch(agriExpertProvider).consultations.where((c) => c.status == ConsultationStatus.scheduled).length}',
                                                  ),
                                                  child: const Icon(Icons.assignment_ind_outlined),
                                                ),
                                                selectedIcon: const Icon(Icons.assignment_ind_rounded),
                                                label: 'Consultations',
                                              ),
                                            ],
                                          )
                                        : NavigationBar(
                        selectedIndex: _getBottomBarIndex(state.navIndex, defaultRoleScreenIndex),
                        onDestinationSelected: (destIdx) {
                          if (destIdx == 0) {
                            _navigateTo(0); // Home
                          } else if (destIdx == 1) {
                            _navigateTo(defaultRoleScreenIndex); // Role Hub
                          } else if (destIdx == 2) {
                            _navigateTo(1); // Marketplace
                          } else if (destIdx == 3) {
                            _navigateTo(2); // Chats
                          } else if (destIdx == 4) {
                            _scaffoldKey.currentState?.openDrawer();
                          }
                        },
                        destinations: [
                          const NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: 'Home',
                          ),
                          NavigationDestination(
                            icon: Icon(roleHubIcon),
                            selectedIcon: Icon(roleHubSelectedIcon),
                            label: roleHubLabel,
                          ),
                          const NavigationDestination(
                            icon: Icon(Icons.storefront_outlined),
                            selectedIcon: Icon(Icons.storefront_rounded),
                            label: 'Market',
                          ),
                          const NavigationDestination(
                            icon: Icon(Icons.chat_bubble_outline),
                            selectedIcon: Icon(Icons.chat_bubble_rounded),
                            label: 'Chats',
                          ),
                          const NavigationDestination(
                            icon: Icon(Icons.grid_view_outlined),
                            selectedIcon: Icon(Icons.grid_view_rounded),
                            label: 'Modules',
                          ),
                        ],
                      )))))),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFarmerTopBar(BuildContext context, int safeNavIndex, int alertCount, bool isDark) {
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final isHome = safeNavIndex == 0;
    final isFarmHub = safeNavIndex == 11;
    final isMarketplace = safeNavIndex == 1;
    final isCommunity = safeNavIndex == 30;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          // Brand
          InkWell(
            onTap: () => _navigateTo(0),
            borderRadius: BorderRadius.circular(10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.eco_rounded, color: Colors.white, size: 17),
                ),
                const SizedBox(width: 9),
                Text(
                  'VERDI',
                  style: GoogleFonts.inter(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Farmer Console',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),

          // Primary Navigation: Home, Farm Operations Hub & Marketplace
          _farmerNavTab(
            label: 'Home',
            icon: Icons.home_rounded,
            isSelected: isHome,
            isDark: isDark,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Farm Operations Hub',
            icon: Icons.agriculture_rounded,
            isSelected: isFarmHub,
            isDark: isDark,
            onTap: () => _navigateTo(11),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Marketplace',
            icon: Icons.storefront_rounded,
            isSelected: isMarketplace,
            isDark: isDark,
            onTap: () => _navigateTo(1),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Community',
            icon: Icons.groups_2_rounded,
            isSelected: isCommunity,
            isDark: isDark,
            onTap: () => _navigateTo(30),
          ),
          if (!isHome && !isFarmHub && !isMarketplace && !isCommunity) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: _goBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF16A34A),
              ),
            ),
          ],

          const Spacer(),

          // Notifications Bell
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () => _navigateTo(7),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                ),
                tooltip: 'Notifications',
              ),
              if (alertCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Text(
                      '$alertCount',
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),

          // Top-Right Profile & Settings Dropdown Menu
          _buildFarmerProfileMenu(context, isDark),
        ],
      ),
    );
  }

  Widget _farmerNavTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF16A34A).withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? const Color(0xFF16A34A).withValues(alpha: 0.4) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected
                  ? const Color(0xFF16A34A)
                  : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF16A34A)
                    : (isDark ? Colors.white70 : const Color(0xFF334155)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmerProfileMenu(BuildContext context, bool isDark) {
    final authState = ref.watch(authStateProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final user = authState.user;
    final userName = user?.fullName ?? 'Farmer Operator';
    final userEmail = user?.email ?? 'farmer@verdi.co';
    final initials = userName
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return PopupMenuButton<String>(
      tooltip: 'Account & Settings',
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'settings') {
          _navigateTo(21);
        } else if (value == 'support') {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.support_agent_rounded, color: Color(0xFF16A34A)),
                  const SizedBox(width: 10),
                  Text('Verdi Farmer Support', style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need assistance with your farm operations, irrigation telemetry, or market orders?',
                    style: GoogleFonts.inter(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Icon(Icons.email_outlined, size: 16, color: Color(0xFF16A34A)),
                      SizedBox(width: 8),
                      Text('support@verdi.co', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 16, color: Color(0xFF16A34A)),
                      SizedBox(width: 8),
                      Text('+263 78 323 7918', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        } else if (value == 'signout') {
          ref.read(authStateProvider.notifier).signOut();
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF16A34A).withValues(alpha: 0.14),
                    child: Text(
                      initials.isEmpty ? 'F' : initials,
                      style: GoogleFonts.inter(
                        color: const Color(0xFF16A34A),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Farmer • $userEmail',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDemo
                      ? const Color(0xFF16A34A).withValues(alpha: 0.10)
                      : Colors.blue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDemo ? Icons.science_outlined : Icons.cloud_done_outlined,
                      size: 13,
                      color: isDemo ? const Color(0xFF16A34A) : Colors.blue.shade700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isDemo ? 'Offline Demo Mode' : 'Live Network Connected',
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isDemo ? const Color(0xFF16A34A) : Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Settings', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'support',
          child: Row(
            children: [
              Icon(Icons.help_outline_rounded, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Support', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'signout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: Colors.red.shade600),
              const SizedBox(width: 10),
              Text(
                'Sign Out',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.red.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: const Color(0xFF16A34A),
              child: Text(
                initials.isEmpty ? 'F' : initials,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: isDark ? Colors.white70 : const Color(0xFF475569),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransporterTopBar(
    BuildContext context,
    int safeNavIndex,
    int alertCount,
    bool isDark,
  ) {
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final transporterTab = ref.watch(transporterHubTabProvider);
    final isHome = safeNavIndex == 0;
    final isFindLoads = safeNavIndex == 5 && transporterTab == 0;
    final isTripsFleet = safeNavIndex == 5 && transporterTab == 1;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          _buildConsoleBrandBadge(
            badgeLabel: 'Transporter',
            textColor: textColor,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 24),
          _farmerNavTab(
            label: 'Home',
            icon: Icons.home_rounded,
            isSelected: isHome,
            isDark: isDark,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Find Loads',
            icon: Icons.local_shipping_rounded,
            isSelected: isFindLoads,
            isDark: isDark,
            onTap: () {
              ref.read(transporterHubTabProvider.notifier).state = 0;
              _navigateTo(5);
            },
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'My Trips & Fleet',
            icon: Icons.route_rounded,
            isSelected: isTripsFleet,
            isDark: isDark,
            onTap: () {
              ref.read(transporterHubTabProvider.notifier).state = 1;
              _navigateTo(5);
            },
          ),
          if (!isHome && safeNavIndex != 5) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: _goBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF16A34A),
              ),
            ),
          ],
          const Spacer(),
          _buildAlertsBell(alertCount, isDark),
          const SizedBox(width: 10),
          _buildTransporterProfileMenu(context, isDark),
        ],
      ),
    );
  }

  Widget _buildConsumerTopBar(
    BuildContext context,
    int safeNavIndex,
    int alertCount,
    bool isDark,
  ) {
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final isHome = safeNavIndex == 0;
    final isMarketplace = safeNavIndex == 1;
    final isOrders = safeNavIndex == 4;
    final isChats = safeNavIndex == 2;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          _buildConsoleBrandBadge(
            badgeLabel: 'Fresh Market',
            textColor: textColor,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 24),
          _farmerNavTab(
            label: 'Home',
            icon: Icons.home_rounded,
            isSelected: isHome,
            isDark: isDark,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Marketplace',
            icon: Icons.storefront_rounded,
            isSelected: isMarketplace,
            isDark: isDark,
            onTap: () => _navigateTo(1),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'My Orders',
            icon: Icons.shopping_bag_rounded,
            isSelected: isOrders,
            isDark: isDark,
            onTap: () => _navigateTo(4),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'My Chats',
            icon: Icons.chat_bubble_rounded,
            isSelected: isChats,
            isDark: isDark,
            onTap: () => _navigateTo(2),
          ),
          if (!isHome && !isMarketplace && !isOrders && !isChats) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: _goBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF16A34A),
              ),
            ),
          ],
          const Spacer(),
          _buildAlertsBell(alertCount, isDark),
          const SizedBox(width: 10),
          _buildConsumerProfileMenu(context, isDark),
        ],
      ),
    );
  }

  Widget _buildConsoleBrandBadge({
    required String badgeLabel,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 9),
          Text(
            'VERDI',
            style: GoogleFonts.inter(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeLabel,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF16A34A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsBell(int alertCount, bool isDark) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: () => _navigateTo(7),
          icon: Icon(
            Icons.notifications_none_rounded,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
          ),
          tooltip: 'Notifications',
        ),
        if (alertCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.2),
              ),
              child: Text(
                '$alertCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTransporterProfileMenu(BuildContext context, bool isDark) {
    final authState = ref.watch(authStateProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final user = authState.user;
    final userName = user?.fullName ?? 'Carrier Operator';
    final userEmail = user?.email ?? 'carrier@verdi.co';
    final initials = _profileInitials(userName, fallback: 'T');

    return PopupMenuButton<String>(
      tooltip: 'Carrier Account & Menu',
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'kyc') {
          showTransporterKycDialog(
            context,
            ref.read(agriLogisticsProvider).carrierProfile,
          );
        } else if (value == 'wallet') {
          ref.read(transporterHubTabProvider.notifier).state = 1;
          _navigateTo(16);
        } else if (value == 'support') {
          _showRoleSupportDialog(
            context,
            title: 'Verdi Carrier Support',
            subtitle:
                'Need help with loads, weighbridge clearances, e-Waybills, or trip payouts?',
          );
        } else if (value == 'demo') {
          ref.read(appStateProvider.notifier).toggleDemoMode();
        } else if (value == 'signout') {
          ref.read(authStateProvider.notifier).signOut();
        }
      },
      itemBuilder: (ctx) => [
        _buildProfileHeaderItem(
          initials: initials,
          userName: userName,
          roleSubtitle: 'Transporter • $userEmail',
          isDemo: isDemo,
          isDark: isDark,
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'kyc',
          child: Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Truck KYC & Permits', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'wallet',
          child: Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Driver Wallet & Settlements', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'support',
          child: Row(
            children: [
              Icon(Icons.support_agent_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Carrier Support', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'demo',
          child: Row(
            children: [
              Icon(
                isDemo ? Icons.toggle_on_rounded : Icons.toggle_off_outlined,
                size: 20,
                color: isDemo ? const Color(0xFF16A34A) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 10),
              Text(
                'Offline Demo: ${isDemo ? "ON" : "OFF"}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        _signOutMenuItem(),
      ],
      child: _buildProfileAvatarChip(initials, isDark),
    );
  }

  Widget _buildConsumerProfileMenu(BuildContext context, bool isDark) {
    final authState = ref.watch(authStateProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final deliveryAddress = ref.watch(consumerDeliveryAddressProvider);
    final user = authState.user;
    final userName = user?.fullName ?? 'Household Shopper';
    final userEmail = user?.email ?? 'shopper@verdi.co';
    final initials = _profileInitials(userName, fallback: 'C');

    return PopupMenuButton<String>(
      tooltip: 'Account & Delivery Settings',
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'address') {
          _showConsumerAddressDialog(context, userName, userEmail, deliveryAddress);
        } else if (value == 'settings') {
          _navigateTo(21);
        } else if (value == 'demo') {
          ref.read(appStateProvider.notifier).toggleDemoMode();
        } else if (value == 'support') {
          _showRoleSupportDialog(
            context,
            title: 'Verdi Shopper Support',
            subtitle:
                'Need help with fresh produce orders, delivery times, or doorstep drop-offs?',
          );
        } else if (value == 'signout') {
          ref.read(authStateProvider.notifier).signOut();
        }
      },
      itemBuilder: (ctx) => [
        _buildProfileHeaderItem(
          initials: initials,
          userName: userName,
          roleSubtitle: deliveryAddress,
          isDemo: isDemo,
          isDark: isDark,
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'address',
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Account & Delivery Address', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Settings', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'demo',
          child: Row(
            children: [
              Icon(
                isDemo ? Icons.science_outlined : Icons.cloud_done_outlined,
                size: 18,
                color: isDemo ? const Color(0xFF16A34A) : Colors.blue.shade700,
              ),
              const SizedBox(width: 10),
              Text(
                isDemo ? 'Offline Demo: Active' : 'Live Network Status',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'support',
          child: Row(
            children: [
              Icon(Icons.help_outline_rounded, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Support', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        _signOutMenuItem(),
      ],
      child: _buildProfileAvatarChip(initials, isDark),
    );
  }

  String _profileInitials(String name, {String fallback = 'U'}) {
    final chars = name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return chars.isEmpty ? fallback : chars;
  }

  PopupMenuItem<String> _buildProfileHeaderItem({
    required String initials,
    required String userName,
    required String roleSubtitle,
    required bool isDemo,
    required bool isDark,
  }) {
    return PopupMenuItem<String>(
      enabled: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF16A34A).withValues(alpha: 0.14),
                child: Text(
                  initials,
                  style: GoogleFonts.inter(
                    color: const Color(0xFF16A34A),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      roleSubtitle,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isDemo
                  ? const Color(0xFF16A34A).withValues(alpha: 0.10)
                  : Colors.blue.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDemo ? Icons.science_outlined : Icons.cloud_done_outlined,
                  size: 13,
                  color: isDemo ? const Color(0xFF16A34A) : Colors.blue.shade700,
                ),
                const SizedBox(width: 6),
                Text(
                  isDemo ? 'Offline Demo Mode' : 'Live Network Connected',
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isDemo ? const Color(0xFF16A34A) : Colors.blue.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _signOutMenuItem() {
    return PopupMenuItem<String>(
      value: 'signout',
      child: Row(
        children: [
          Icon(Icons.logout_rounded, size: 18, color: Colors.red.shade600),
          const SizedBox(width: 10),
          Text(
            'Sign Out',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.red.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatarChip(String initials, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: const Color(0xFF16A34A),
            child: Text(
              initials,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: isDark ? Colors.white70 : const Color(0xFF475569),
          ),
        ],
      ),
    );
  }

  void _showRoleSupportDialog(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.support_agent_rounded, color: Color(0xFF16A34A)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: GoogleFonts.inter(fontSize: 13, height: 1.4)),
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(Icons.email_outlined, size: 16, color: Color(0xFF16A34A)),
                SizedBox(width: 8),
                Text('support@verdi.co', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.phone_outlined, size: 16, color: Color(0xFF16A34A)),
                SizedBox(width: 8),
                Text('+263 78 323 7918', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showConsumerAddressDialog(
    BuildContext context,
    String userName,
    String userEmail,
    String currentAddress,
  ) {
    final addressCtrl = TextEditingController(text: currentAddress);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.home_outlined, color: Color(0xFF16A34A)),
            const SizedBox(width: 8),
            Text(
              'Account & Delivery Address',
              style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$userName ($userEmail)',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Doorstep Delivery Address',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final next = addressCtrl.text.trim();
              if (next.isNotEmpty) {
                ref.read(consumerDeliveryAddressProvider.notifier).state = next;
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Color(0xFF16A34A),
                  content: Text('Delivery address updated.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Address'),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyerTopBar(
    BuildContext context,
    int safeNavIndex,
    int alertCount,
    bool isDark,
  ) {
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final isHome = safeNavIndex == 0;
    final isTradeSourcing = safeNavIndex == 19 || safeNavIndex == 1;
    final isOrdersEscrow = safeNavIndex == 4 || safeNavIndex == 6 || safeNavIndex == 15;
    final isChats = safeNavIndex == 2;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          _buildConsoleBrandBadge(
            badgeLabel: 'Commercial Buyer',
            textColor: textColor,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 24),
          _farmerNavTab(
            label: 'Home',
            icon: Icons.home_rounded,
            isSelected: isHome,
            isDark: isDark,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Trade & Sourcing',
            icon: Icons.business_center_rounded,
            isSelected: isTradeSourcing,
            isDark: isDark,
            onTap: () {
              ref.read(buyerTradeSourcingTabProvider.notifier).state = 0;
              _navigateTo(19);
            },
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Orders & Escrow',
            icon: Icons.receipt_long_rounded,
            isSelected: isOrdersEscrow,
            isDark: isDark,
            onTap: () {
              ref.read(buyerOrdersEscrowTabProvider.notifier).state = 0;
              _navigateTo(4);
            },
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'My Chats',
            icon: Icons.chat_bubble_rounded,
            isSelected: isChats,
            isDark: isDark,
            onTap: () => _navigateTo(2),
          ),
          if (!isHome && !isTradeSourcing && !isOrdersEscrow && !isChats) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: _goBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF16A34A),
              ),
            ),
          ],
          const Spacer(),
          _buildAlertsBell(alertCount, isDark),
          const SizedBox(width: 10),
          _buildBuyerProfileMenu(context, isDark),
        ],
      ),
    );
  }

  Widget _buildBuyerProfileMenu(BuildContext context, bool isDark) {
    final authState = ref.watch(authStateProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final user = authState.user;
    final userName = user?.fullName ?? 'Commercial Buyer';
    final userEmail = user?.email ?? 'buyer@verdi.co';
    final initials = _profileInitials(userName, fallback: 'B');

    return PopupMenuButton<String>(
      tooltip: 'Organization & Procurement Menu',
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'settings') {
          _navigateTo(21);
        } else if (value == 'escrow') {
          ref.read(buyerOrdersEscrowTabProvider.notifier).state = 1;
          _navigateTo(4);
        } else if (value == 'alerts') {
          _navigateTo(7);
        } else if (value == 'pro') {
          showVerdiProDialog(context);
        } else if (value == 'demo') {
          ref.read(appStateProvider.notifier).toggleDemoMode();
        } else if (value == 'support') {
          _showRoleSupportDialog(
            context,
            title: 'Commercial Procurement Support',
            subtitle:
                'Need assistance with bulk crop contracts, EUDR compliance, or commercial escrow custody?',
          );
        } else if (value == 'signout') {
          ref.read(authStateProvider.notifier).signOut();
        }
      },
      itemBuilder: (ctx) => [
        _buildProfileHeaderItem(
          initials: initials,
          userName: userName,
          roleSubtitle: 'Commercial Buyer (B2B) • $userEmail',
          isDemo: isDemo,
          isDark: isDark,
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Organization & EUDR Compliance Settings',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'escrow',
          child: Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Escrow & Billing', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'alerts',
          child: Row(
            children: [
              Icon(Icons.notifications_active_outlined, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Trade Alerts', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'pro',
          child: Row(
            children: [
              Icon(Icons.stars_rounded, size: 18, color: Color(0xFFF59E0B)),
              SizedBox(width: 10),
              Text('Verdi Pro', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'demo',
          child: Row(
            children: [
              Icon(
                isDemo ? Icons.toggle_on_rounded : Icons.toggle_off_outlined,
                size: 20,
                color: isDemo ? const Color(0xFF16A34A) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 10),
              Text(
                'Offline Demo Mode: ${isDemo ? "ON" : "OFF"}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'support',
          child: Row(
            children: [
              Icon(Icons.help_outline_rounded, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Support', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        _signOutMenuItem(),
      ],
      child: _buildProfileAvatarChip(initials, isDark),
    );
  }

  Widget _buildExpertTopBar(
    BuildContext context,
    int safeNavIndex,
    int alertCount,
    bool isDark,
  ) {
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final pendingConsults = ref
        .watch(agriExpertProvider)
        .consultations
        .where((c) => c.status == ConsultationStatus.scheduled)
        .length;
    final isHome = safeNavIndex == 0;
    final isExtensionHub = safeNavIndex == 29;
    final isConsultations = safeNavIndex == 2;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          _buildConsoleBrandBadge(
            badgeLabel: 'Agritex Console',
            textColor: textColor,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 24),
          _farmerNavTab(
            label: 'Home',
            icon: Icons.home_rounded,
            isSelected: isHome,
            isDark: isDark,
            onTap: () => _navigateTo(0),
          ),
          const SizedBox(width: 8),
          _farmerNavTab(
            label: 'Extension Hub',
            icon: Icons.hub_rounded,
            isSelected: isExtensionHub,
            isDark: isDark,
            onTap: () {
              ref.read(expertExtensionTabProvider.notifier).state = 0;
              _navigateTo(29);
            },
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _navigateTo(2),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isConsultations
                    ? const Color(0xFF16A34A).withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isConsultations
                    ? Border.all(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.35),
                      )
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.assignment_ind_rounded,
                    size: 16,
                    color: isConsultations
                        ? const Color(0xFF16A34A)
                        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Consultations',
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: isConsultations ? FontWeight.w700 : FontWeight.w600,
                      color: isConsultations
                          ? (isDark ? Colors.white : const Color(0xFF15803D))
                          : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
                    ),
                  ),
                  if (pendingConsults > 0) ...[
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$pendingConsults',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (!isHome && !isExtensionHub && !isConsultations) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: _goBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF16A34A),
              ),
            ),
          ],
          const Spacer(),
          _buildAlertsBell(alertCount, isDark),
          const SizedBox(width: 10),
          _buildExpertProfileMenu(context, isDark),
        ],
      ),
    );
  }

  Widget _buildExpertProfileMenu(BuildContext context, bool isDark) {
    final authState = ref.watch(authStateProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final expertProfile = ref.watch(agriExpertProvider).profile;
    final user = authState.user;
    final officerName = expertProfile.fullName.isNotEmpty
        ? expertProfile.fullName.split('(').first.trim()
        : (user?.fullName ?? 'Dr. Nyasha Sibanda');
    final userEmail = user?.email ?? 'agritex@verdi.co';
    final initials = _profileInitials(officerName, fallback: 'NS');

    return PopupMenuButton<String>(
      tooltip: 'Officer Profile & Settings',
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'credentials') {
          showExpertCredentialsDialog(context, ref);
        } else if (value == 'advisory_wallet') {
          showExpertPrivateAdvisoryWalletDialog(context, ref);
        } else if (value == 'demo') {
          ref.read(appStateProvider.notifier).toggleDemoMode();
        } else if (value == 'support') {
          _showRoleSupportDialog(
            context,
            title: 'Agritex Field Extension Support',
            subtitle:
                'Need assistance with offline ward surveys, GIS prescription approvals, or emergency broadcasts?',
          );
        } else if (value == 'signout') {
          ref.read(authStateProvider.notifier).signOut();
        }
      },
      itemBuilder: (ctx) => [
        _buildProfileHeaderItem(
          initials: initials,
          userName: officerName,
          roleSubtitle: 'Chief Agronomist • $userEmail',
          isDemo: isDemo,
          isDark: isDark,
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'credentials',
          child: Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 18, color: Color(0xFFD97706)),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Officer Credentials',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Verified by State • Request Role Change',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'advisory_wallet',
          child: Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 18, color: Color(0xFF0F766E)),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Private Advisory & Wallet Settings',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'demo',
          child: Row(
            children: [
              Icon(
                isDemo ? Icons.toggle_on_rounded : Icons.toggle_off_outlined,
                size: 20,
                color: isDemo ? const Color(0xFF16A34A) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 10),
              Text(
                'Offline Demo Toggle: ${isDemo ? "ON" : "OFF"}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'support',
          child: Row(
            children: [
              Icon(Icons.help_outline_rounded, size: 18, color: Color(0xFF475569)),
              SizedBox(width: 10),
              Text('Support', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        _signOutMenuItem(),
      ],
      child: _buildProfileAvatarChip(initials, isDark),
    );
  }
}

class Sidebar extends ConsumerWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String? notificationBadge;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.notificationBadge,
  });

  static const _sidebarItems = [
    _SidebarMenuItem(index: 0, label: 'Home', icon: LucideIcons.home),
    _SidebarMenuItem(index: 1, label: 'Marketplace', icon: LucideIcons.store),
    _SidebarMenuItem(
      index: 2,
      label: 'My Chats',
      icon: LucideIcons.messageCircle,
      badge: '3',
    ),
    _SidebarMenuItem(index: 3, label: 'Analytics', icon: LucideIcons.barChart3),
    _SidebarMenuItem(index: 4, label: 'Orders', icon: LucideIcons.shoppingCart),
    _SidebarMenuItem(index: 5, label: 'Verdi Logistics OS', icon: LucideIcons.truck),
    _SidebarMenuItem(index: 6, label: 'Payments', icon: LucideIcons.creditCard),
    _SidebarMenuItem(index: 7, label: 'Notifications', icon: LucideIcons.bell),
    _SidebarMenuItem(index: 8, label: 'National Irrigation & Dams', icon: LucideIcons.droplets),
    _SidebarMenuItem(index: 9, label: 'Smart Irrigation', icon: LucideIcons.droplets),
    _SidebarMenuItem(index: 10, label: 'Drone Inspection', icon: LucideIcons.plane),
    _SidebarMenuItem(
      index: 11,
      label: 'Farm Operations',
      icon: LucideIcons.hammer,
    ),
    _SidebarMenuItem(index: 13, label: 'Geospatial', icon: LucideIcons.map),
    _SidebarMenuItem(index: 15, label: 'Traceability', icon: LucideIcons.link),
    _SidebarMenuItem(index: 16, label: 'Finance', icon: LucideIcons.dollarSign),
    _SidebarMenuItem(index: 17, label: 'Weather', icon: LucideIcons.cloud),
    _SidebarMenuItem(
      index: 18,
      label: 'Government',
      icon: LucideIcons.building2,
    ),
    _SidebarMenuItem(index: 19, label: 'Trade', icon: LucideIcons.briefcase),
    _SidebarMenuItem(
      index: 20,
      label: 'Satellite',
      icon: LucideIcons.satellite,
    ),
    _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
    _SidebarMenuItem(index: 22, label: 'Export', icon: LucideIcons.packageOpen),
    _SidebarMenuItem(index: 23, label: 'Admin Command Center', icon: LucideIcons.shieldAlert),
    _SidebarMenuItem(index: 24, label: 'News', icon: LucideIcons.newspaper),
    _SidebarMenuItem(index: 26, label: 'User Activities & Logs', icon: LucideIcons.history),
    _SidebarMenuItem(index: 27, label: 'System Health & Services', icon: LucideIcons.activity),
    _SidebarMenuItem(index: 28, label: 'Verdi AI Assistant', icon: LucideIcons.sparkles),
    _SidebarMenuItem(index: 29, label: 'Agri-Expert Console', icon: LucideIcons.stethoscope),
    _SidebarMenuItem(index: 30, label: 'Community Hub', icon: LucideIcons.users),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final role = appState.role;
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final userName = user?.fullName ?? 'Operator';
    final userEmail = user?.email ?? 'operator@verdi.co';

    final isCreatorAdmin = user?.id == 'admin_creator' || user?.email == 'creator@verdi.ag';

    // Filter items based on stakeholder role visibility rules:
    // Super Admin retains all 31 modules completely untouched.
    // Non-admin roles each have their primary master screen + essential operational modules.
    final List<_SidebarMenuItem> filteredItems;
    if (role == UserRole.admin || isCreatorAdmin) {
      filteredItems = _sidebarItems;
    } else {
      switch (role) {
        case UserRole.farmer:
          filteredItems = const [
            _SidebarMenuItem(index: 0, label: 'Home', icon: LucideIcons.home),
            _SidebarMenuItem(index: 11, label: 'Farm Operations Hub', icon: LucideIcons.hammer),
            _SidebarMenuItem(index: 17, label: 'Weather Forecast', icon: LucideIcons.cloud),
            _SidebarMenuItem(index: 9, label: 'Smart Irrigation', icon: LucideIcons.droplets),
            _SidebarMenuItem(index: 10, label: 'Drone Inspection', icon: LucideIcons.plane),
            _SidebarMenuItem(index: 20, label: 'Satellite Imagery', icon: LucideIcons.satellite),
            _SidebarMenuItem(index: 15, label: 'Crop Traceability', icon: LucideIcons.link),
            _SidebarMenuItem(index: 1, label: 'Marketplace', icon: LucideIcons.store),
            _SidebarMenuItem(index: 2, label: 'My Chats', icon: LucideIcons.messageCircle, badge: '3'),
            _SidebarMenuItem(index: 4, label: 'Orders & Sales', icon: LucideIcons.shoppingCart),
            _SidebarMenuItem(index: 16, label: 'Finance & Payments', icon: LucideIcons.dollarSign),
            _SidebarMenuItem(index: 7, label: 'Alerts & Weather', icon: LucideIcons.bell),
            _SidebarMenuItem(index: 28, label: 'Verdi AI Assistant', icon: LucideIcons.sparkles),
            _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
          ];
        case UserRole.buyer:
          filteredItems = const [
            _SidebarMenuItem(index: 0, label: 'Home', icon: LucideIcons.home),
            _SidebarMenuItem(index: 19, label: 'Trade & Procurement', icon: LucideIcons.briefcase),
            _SidebarMenuItem(index: 1, label: 'Marketplace', icon: LucideIcons.store),
            _SidebarMenuItem(index: 4, label: 'Orders & Escrow', icon: LucideIcons.shoppingCart),
            _SidebarMenuItem(index: 15, label: 'Batch Traceability', icon: LucideIcons.link),
            _SidebarMenuItem(index: 16, label: 'Finance & Escrow', icon: LucideIcons.dollarSign),
            _SidebarMenuItem(index: 2, label: 'My Chats', icon: LucideIcons.messageCircle),
            _SidebarMenuItem(index: 7, label: 'Trade Alerts', icon: LucideIcons.bell),
            _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
          ];
        case UserRole.transporter:
          filteredItems = const [
            _SidebarMenuItem(index: 0, label: 'Home', icon: LucideIcons.home),
            _SidebarMenuItem(index: 5, label: 'Carrier Console', icon: LucideIcons.truck),
            _SidebarMenuItem(index: 4, label: 'Waybills & Dispatches', icon: LucideIcons.fileText),
            _SidebarMenuItem(index: 6, label: 'Fuel & Settlements', icon: LucideIcons.creditCard),
            _SidebarMenuItem(index: 1, label: 'Market Cargo', icon: LucideIcons.store),
            _SidebarMenuItem(index: 15, label: 'Chain of Custody', icon: LucideIcons.link),
            _SidebarMenuItem(index: 2, label: 'Dispatch Comms', icon: LucideIcons.messageCircle),
            _SidebarMenuItem(index: 7, label: 'Fleet Alerts', icon: LucideIcons.bell),
            _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
          ];
        case UserRole.expert:
          filteredItems = const [
            _SidebarMenuItem(index: 0, label: 'Home', icon: LucideIcons.home),
            _SidebarMenuItem(index: 29, label: 'Agri-Expert Console', icon: LucideIcons.stethoscope),
            _SidebarMenuItem(index: 11, label: 'Field Operations', icon: LucideIcons.hammer),
            _SidebarMenuItem(index: 2, label: 'Farmer Consultations', icon: LucideIcons.messageCircle, badge: '3'),
            _SidebarMenuItem(index: 17, label: 'Weather Forecast', icon: LucideIcons.cloud),
            _SidebarMenuItem(index: 10, label: 'Drone Scouting', icon: LucideIcons.plane),
            _SidebarMenuItem(index: 20, label: 'Satellite Analysis', icon: LucideIcons.satellite),
            _SidebarMenuItem(index: 7, label: 'Outbreak Alerts', icon: LucideIcons.bell),
            _SidebarMenuItem(index: 28, label: 'Verdi AI Assistant', icon: LucideIcons.sparkles),
            _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
          ];
        case UserRole.government:
          filteredItems = const [
            _SidebarMenuItem(index: 18, label: 'Ministry Command', icon: LucideIcons.building2),
            _SidebarMenuItem(index: 8, label: 'Irrigation & Dams', icon: LucideIcons.droplets),
            _SidebarMenuItem(index: 13, label: 'Geospatial Intelligence', icon: LucideIcons.map),
            _SidebarMenuItem(index: 15, label: 'National Traceability', icon: LucideIcons.link),
            _SidebarMenuItem(index: 7, label: 'Emergency Alerts', icon: LucideIcons.bell),
            _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
          ];
        case UserRole.consumer:
          filteredItems = const [
            _SidebarMenuItem(index: 0, label: 'Home', icon: LucideIcons.home),
            _SidebarMenuItem(index: 1, label: 'Marketplace', icon: LucideIcons.store),
            _SidebarMenuItem(index: 4, label: 'My Orders', icon: LucideIcons.shoppingBag),
            _SidebarMenuItem(index: 15, label: 'Food Traceability', icon: LucideIcons.link),
            _SidebarMenuItem(index: 2, label: 'My Chats', icon: LucideIcons.messageCircle),
            _SidebarMenuItem(index: 21, label: 'Settings', icon: LucideIcons.settings),
          ];
        default:
          filteredItems = _sidebarItems;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sidebarBg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final sidebarDivider = isDark ? const Color(0xFF1E293B) : Colors.black12;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      width: 260,
      color: sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      role.icon,
                      color: const Color(0xFF16A34A),
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        userName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: primaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${role.label} • $userEmail',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: secondaryTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                // Active Mode Status Badge (Configured on Auth Screen)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: ref.watch(isDemoModeProvider)
                        ? (isDark ? const Color(0xFF16A34A).withOpacity(0.18) : const Color(0xFF16A34A).withOpacity(0.08))
                        : (isDark ? const Color(0xFF1E293B) : Colors.blue.shade50),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: ref.watch(isDemoModeProvider)
                          ? (isDark ? const Color(0xFF16A34A).withOpacity(0.4) : const Color(0xFF16A34A).withOpacity(0.3))
                          : (isDark ? const Color(0xFF334155) : Colors.blue.shade200),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        ref.watch(isDemoModeProvider) ? Icons.science_outlined : Icons.cloud_done_outlined,
                        size: 18,
                        color: ref.watch(isDemoModeProvider)
                            ? const Color(0xFF16A34A)
                            : (isDark ? const Color(0xFF60A5FA) : Colors.blue.shade700),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ref.watch(isDemoModeProvider) ? 'Mode: Offline Demo' : 'Mode: Live Real Network',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: ref.watch(isDemoModeProvider)
                                    ? const Color(0xFF16A34A)
                                    : (isDark ? Colors.white : Colors.blue.shade900),
                              ),
                            ),
                            Text(
                              ref.watch(isDemoModeProvider) ? 'Configured at Login' : 'Connected to live database',
                              style: GoogleFonts.inter(fontSize: 9.5, color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600),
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
          Divider(height: 1, color: sidebarDivider),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              children: filteredItems
                  .map(
                    (item) => _buildMenuItem(
                      context,
                      index: item.index,
                      label: item.label,
                      icon: item.icon,
                      badge: item.index == 7 ? notificationBadge : item.badge,
                    ),
                  )
                  .toList(),
            ),
          ),
          Divider(height: 1, color: sidebarDivider),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => showVerdiProDialog(context),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF16A34A), Color(0xFF6366F1)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars, color: Colors.amber, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Unlock Verdi Pro',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Get unlimited deep insights',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_right,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
                      child: Icon(
                        Icons.help_outline,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Need help? Contact support',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: primaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'support@verdi.co • +263 78 323 7918',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ref.read(authStateProvider.notifier).signOut();
                    },
                    icon: const Icon(Icons.logout, size: 16),
                    label: const Text('Sign Out', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.red.shade400 : Colors.red.shade600,
                      side: BorderSide(color: isDark ? Colors.red.shade900 : Colors.red.shade200),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
    String? badge,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = selectedIndex == index;
    final activeBgColor = isDark
        ? const Color(0xFF16A34A).withOpacity(0.2)
        : const Color(0xFF16A34A).withValues(alpha: 0.15);

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? activeBgColor : Colors.transparent,
        border: isSelected
            ? const Border(left: BorderSide(color: Color(0xFF16A34A), width: 3))
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
          onTap: () => onSelect(index),
        leading: Icon(
          icon,
          color: isSelected
              ? const Color(0xFF16A34A)
              : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
          size: 20,
        ),
        title: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? const Color(0xFF16A34A)
                : (isDark ? Colors.white : const Color(0xFF0F172A)),
          ),
        ),
        trailing: badge != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        ),
      ),
    );
  }
}

class _SidebarMenuItem {
  final int index;
  final String label;
  final IconData icon;
  final String? badge;

  const _SidebarMenuItem({
    required this.index,
    required this.label,
    required this.icon,
    this.badge,
  });
}

void showVerdiProDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Upgrade to Verdi Pro'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Scale your agricultural operations with enterprise features:',
            style: TextStyle(fontSize: 14),
          ),
          SizedBox(height: 16),
          _ProFeature(
            icon: Icons.satellite_alt,
            text: 'Daily High-Res Satellite Imagery',
          ),
          _ProFeature(
            icon: Icons.smart_toy,
            text: 'Autonomous Drone Flight Automation',
          ),
          _ProFeature(
            icon: Icons.hub,
            text: 'Full Outgrower Network ERP',
          ),
          _ProFeature(
            icon: Icons.qr_code_2,
            text: 'End-to-End Cryptographic QR Passports',
          ),
          _ProFeature(
            icon: Icons.support_agent,
            text: '24/7 Dedicated Agronomist Support',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Maybe Later'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Contacting enterprise sales...'),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Upgrade to Pro'),
        ),
      ],
    ),
  );
}

class _ProFeature extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ProFeature({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF16A34A)),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
