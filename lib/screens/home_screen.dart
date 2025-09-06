import 'package:flutter/material.dart';
import 'package:hedera_token_explorer/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter/rendering.dart';
import '../providers/theme_provider.dart';
import '../providers/token_provider.dart';
import '../widgets/token_card.dart';
import 'alerts_screen.dart';
import 'explore_screen.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';
import 'ai_chat_screen.dart';
import 'search_screen.dart';
import 'token_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();
  bool _fabVisible = true;

  final List<Widget> _pages = [
    const _HomePage(),
    const ExploreScreen(),
    const WalletScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int idx) => setState(() => _selectedIndex = idx);

  @override
  void initState() {
    super.initState();
    final prov = Provider.of<TokenProvider>(context, listen: false);
    if (prov.tokens.isEmpty) prov.loadInitial();
    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_fabVisible) setState(() => _fabVisible = false);
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_fabVisible) setState(() => _fabVisible = true);
      }
      // trigger load more when near bottom for home list
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        prov.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  AppBar _buildAppBar(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(children: [
        Expanded(
          child: InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SearchScreen())),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20)),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Search...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AlertsScreen()))),
        IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        DropdownButtonHideUnderline(
          child: DropdownButton<AppThemeMode>(
            value: themeProvider.themeMode,
            icon: const Icon(Icons.brightness_6, color: Colors.white),
            onChanged: (mode) {
              if (mode != null) themeProvider.setTheme(mode);
            },
            items: const [
              DropdownMenuItem(
                  value: AppThemeMode.system, child: Text('System')),
              DropdownMenuItem(value: AppThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: AppThemeMode.dark, child: Text('Dark')),
            ],
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _pages[_selectedIndex] is _HomePage
          ? _HomePage(scrollController: _scrollController)
          : _pages[_selectedIndex],
      floatingActionButton: AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        offset: _fabVisible ? Offset.zero : const Offset(0, 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: _fabVisible ? 1 : 0,
          child: FloatingActionButton.extended(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AiChatScreen())),
            icon: const Icon(Icons.smart_toy_outlined),
            label: const Text('Ask AI'),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  final ScrollController? scrollController;
  const _HomePage({this.scrollController});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TokenProvider>(context);
    if (prov.loading && prov.tokens.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (prov.error != null && prov.tokens.isEmpty) {
      return Center(child: Text('Error: ${prov.error}'));
    }
    final tokens = prov.tokens;
    if (tokens.isEmpty) return const Center(child: Text('No tokens found'));

    // trending by holders (top 6)
    final trending = [...tokens]
      ..sort((a, b) => b.holders.compareTo(a.holders));
    final preview = trending.take(6).toList();

    return RefreshIndicator(
      onRefresh: () async => prov.loadInitialTokens(),
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            '🔥 Trending Tokens',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...preview.map((t) => TokenCard(token: t)),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'All tokens',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...tokens.map(
            (t) => ListTile(
              leading: CircleAvatar(
                child: Text(t.symbol.isEmpty ? '?' : t.symbol[0]),
              ),
              title: Text(t.symbol.isEmpty ? t.name : t.symbol),
              subtitle: Text(t.name),
              trailing: Text(
                t.priceUsd != null
                    ? '\$${t.priceUsd!.toStringAsFixed(4)}'
                    : '—',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TokenDetailScreen(initialToken: t),
                ),
              ),
            ),
          ),
          if (prov.hasMore)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
