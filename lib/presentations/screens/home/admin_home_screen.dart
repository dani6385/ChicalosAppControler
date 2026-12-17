import 'package:flutter/material.dart';

import 'widgets/admin_home_body.dart';


class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  bool _isFetching = false;
  String? _errorText;

  MikrotikRouterSummary _currentSummary = const MikrotikRouterSummary(
    routerName: 'MikroTik-Core-01',
    routerIp: '192.168.88.1',
    routerBoard: 'RB4011iGS+',
    routerOsVersion: '7.16.1',
    uptime: '14d 06h 22m',
    cpuLoadPercent: 18,
    memoryUsagePercent: 42,
    hotspotActiveCount: 3,
    pppoeActiveCount: 2,
    isOnline: true,
  );

  List<MikrotikUserSession> _currentUsers = const [
    MikrotikUserSession(
      id: 'hs-1',
      username: 'user_hotspot_01',
      profile: 'paket-10mbps',
      serviceType: 'hotspot',
      ipAddress: '10.10.10.21',
      macAddress: 'AA:BB:CC:11:22:01',
      uptime: '02h 15m',
      rxBytes: 420 * 1024 * 1024,
      txBytes: 85 * 1024 * 1024,
    ),
    MikrotikUserSession(
      id: 'hs-2',
      username: 'user_hotspot_02',
      profile: 'paket-5mbps',
      serviceType: 'hotspot',
      ipAddress: '10.10.10.22',
      macAddress: 'AA:BB:CC:11:22:02',
      uptime: '00h 48m',
      rxBytes: 120 * 1024 * 1024,
      txBytes: 24 * 1024 * 1024,
    ),
    MikrotikUserSession(
      id: 'hs-3',
      username: 'guest_cafe_09',
      profile: 'voucher-harian',
      serviceType: 'hotspot',
      ipAddress: '10.10.10.23',
      macAddress: 'AA:BB:CC:11:22:03',
      uptime: '01h 09m',
      rxBytes: 250 * 1024 * 1024,
      txBytes: 40 * 1024 * 1024,
    ),
    MikrotikUserSession(
      id: 'ppp-1',
      username: 'client_rt04_01',
      profile: 'pppoe-20m',
      serviceType: 'pppoe',
      ipAddress: '172.16.1.10',
      macAddress: 'D4:CA:6D:44:55:01',
      uptime: '1d 04h 12m',
      rxBytes: 3400 * 1024 * 1024,
      txBytes: 610 * 1024 * 1024,
    ),
    MikrotikUserSession(
      id: 'ppp-2',
      username: 'client_rt04_02',
      profile: 'pppoe-10m',
      serviceType: 'pppoe',
      ipAddress: '172.16.1.11',
      macAddress: 'D4:CA:6D:44:55:02',
      uptime: '09h 31m',
      rxBytes: 980 * 1024 * 1024,
      txBytes: 190 * 1024 * 1024,
    ),
  ];

  Future<void> _refreshMikrotikData() async {
    setState(() {
      _isFetching = true;
      _errorText = null;
    });

    try {
      // Ganti bagian ini dengan pemanggilan service/API MikroTik kamu
      await Future<void>.delayed(const Duration(milliseconds: 600));

      if (!mounted) return;
      setState(() {
        _isFetching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isFetching = false;
        _errorText = e.toString();
      });
    }
  }

  void _handleUserTap(MikrotikUserSession user) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.username,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text('Layanan: ${user.serviceType.toUpperCase()}'),
              Text('Profile: ${user.profile}'),
              Text('IP Address: ${user.ipAddress}'),
              Text('MAC Address: ${user.macAddress}'),
              Text('Uptime: ${user.uptime}'),
              Text(
                'Download (Rx): ${user.formatBytes(user.rxBytes)} • Upload (Tx): ${user.formatBytes(user.txBytes)}',
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleDisconnectUser(MikrotikUserSession user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Putuskan Koneksi User?'),
        content: Text(
          'Yakin ingin memutuskan sesi aktif "${user.username}" (${user.ipAddress})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Putuskan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // Kirim perintah remove/disconnect ke MikroTik API di sini
    final updatedUsers =
        _currentUsers.where((item) => item.id != user.id).toList();
    final hotspotCount =
        updatedUsers.where((u) => u.serviceType.toLowerCase() == 'hotspot').length;
    final pppoeCount =
        updatedUsers.where((u) => u.serviceType.toLowerCase() == 'pppoe').length;

    setState(() {
      _currentUsers = updatedUsers;
      _currentSummary = MikrotikRouterSummary(
        routerName: _currentSummary.routerName,
        routerIp: _currentSummary.routerIp,
        routerBoard: _currentSummary.routerBoard,
        routerOsVersion: _currentSummary.routerOsVersion,
        uptime: _currentSummary.uptime,
        cpuLoadPercent: _currentSummary.cpuLoadPercent,
        memoryUsagePercent: _currentSummary.memoryUsagePercent,
        hotspotActiveCount: hotspotCount,
        pppoeActiveCount: pppoeCount,
        isOnline: _currentSummary.isOnline,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sesi "${user.username}" telah diputus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin MikroTik'),
        actions: [
          IconButton(
            tooltip: 'Refresh data',
            onPressed: _isFetching ? null : _refreshMikrotikData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: HomeBody(
        summary: _currentSummary,
        activeUsers: _currentUsers,
        isLoading: _isFetching,
        errorMessage: _errorText,
        onRefresh: _refreshMikrotikData,
        onUserTap: _handleUserTap,
        onDisconnectUser: _handleDisconnectUser,
      ),
    );
  }
}
