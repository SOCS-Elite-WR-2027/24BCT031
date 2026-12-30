// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/database.dart';
import 'models/place.dart';
import 'services/location_service.dart';
import 'theme/app_theme.dart';

const categories = ['Police Booth', 'Help Desk', 'Well-Lit Public Place'];
final navigatorKey = GlobalKey<NavigatorState>();

class SafeMateApp extends StatelessWidget {
  const SafeMateApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        navigatorKey: navigatorKey,
        title: 'SafeMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const SplashScreen(),
      );
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    Timer(const Duration(milliseconds: 1800), next);
  }

  Future<void> next() async {
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool('onboarding_done') ?? false;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => done ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.navy,
        body: Center(
          child: ScaleTransition(
            scale: Tween(begin: .92, end: 1.08).animate(
              CurvedAnimation(parent: controller, curve: Curves.easeInOut),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.purple, AppTheme.pink],
                    ),
                    borderRadius: BorderRadius.circular(34),
                  ),
                  child: const Icon(Icons.shield_rounded,
                      color: Colors.white, size: 72),
                ),
                const SizedBox(height: 22),
                const Text('SafeMate',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 26),
                const CircularProgressIndicator(
                    color: AppTheme.pink, strokeWidth: 3),
              ],
            ),
          ),
        ),
      );
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;
  final pages = const [
    (Icons.explore_rounded, 'Find trusted public places',
        'Search manually entered police booths, help desks and well-lit public places.'),
    (Icons.location_on_rounded, 'Location is optional',
        'Use GPS only when you choose to sort places by distance. SafeMate also works without it.'),
    (Icons.emergency_share_rounded, 'Reach emergency help fast',
        'One-tap 112 calling always asks for confirmation before placing the call.'),
  ];

  Future<void> done() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.navy,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child:
                    TextButton(onPressed: done, child: const Text('Skip', style: TextStyle(color: Colors.white70))),
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: pages.length,
                  onPageChanged: (v) => setState(() => page = v),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(30),
                          decoration: const BoxDecoration(
                              color: AppTheme.purple, shape: BoxShape.circle),
                          child: Icon(pages[i].$1,
                              size: 78, color: Colors.white),
                        ),
                        const SizedBox(height: 34),
                        Text(pages[i].$2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 14),
                        Text(pages[i].$3,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                height: 1.45)),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    pages.length,
                    (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.all(4),
                          width: page == i ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: page == i
                                  ? AppTheme.pink
                                  : Colors.white24,
                              borderRadius: BorderRadius.circular(8)),
                        )),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: page == pages.length - 1
                        ? done
                        : () => controller.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOut),
                    child: Text(
                        page == pages.length - 1 ? 'Get Started' : 'Next'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final refresh = ValueNotifier<int>(0);
  late final screens = [
    HomeScreen(refresh: refresh),
    ExploreScreen(refresh: refresh),
    SavedScreen(refresh: refresh),
    const ProfileScreen(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: index, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          indicatorColor: AppTheme.pink,
          onDestinationSelected: (v) => setState(() => index = v),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Explore'),
            NavigationDestination(
                icon: Icon(Icons.bookmark_outline),
                selectedIcon: Icon(Icons.bookmark_rounded),
                label: 'Saved'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile'),
          ],
        ),
      );
}

class HomeScreen extends StatefulWidget {
  final ValueNotifier<int> refresh;
  const HomeScreen({super.key, required this.refresh});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<SafePlace> places = [];
  bool loading = true;
  String error = '';
  Position? position;
  final search = TextEditingController();
  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(load);
    load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(load);
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    if (mounted) setState(() => loading = true);
    try {
      places = await PlaceDatabase.instance.allPlaces();
      error = '';
    } catch (_) {
      error = 'Could not load places. Please try again.';
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> useLocation() async {
    final ok = await explainLocation(context);
    if (!ok) return;
    final granted = await LocationService().requestPermission();
    if (!granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission was not granted.')));
      }
      return;
    }
    position = await LocationService().currentPosition();
    if (mounted) setState(() {});
  }

  List<SafePlace> get filtered {
    final q = search.text.trim().toLowerCase();
    final result = places
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.address.toLowerCase().contains(q))
        .toList();
    if (position != null) {
      result.sort((a, b) {
        if (a.latitude == null) return 1;
        if (b.latitude == null) return -1;
        return distance(position!, a).compareTo(distance(position!, b));
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: load,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('SafeMate',
                    style: TextStyle(
                        color: AppTheme.purple,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                const SizedBox(height: 6),
                const Text('Stay aware. Stay safe.',
                    style: TextStyle(
                        color: AppTheme.navy,
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 18),
                TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                      hintText: 'Search area or place name',
                      prefixIcon: Icon(Icons.search_rounded)),
                ),
                const SizedBox(height: 14),
                emergencyBanner(),
                const SizedBox(height: 22),
                Row(children: [
                  const Expanded(
                      child: Text('Nearby categories',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold))),
                  TextButton(
                      onPressed: useLocation,
                      child: Text(position == null
                          ? 'Use location'
                          : 'Location on')),
                ]),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories
                      .map((c) => ActionChip(
                            avatar: Icon(categoryIcon(c),
                                color: AppTheme.purple),
                            label: Text(c),
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ExploreScreen(
                                        refresh: widget.refresh,
                                        initialCategory: c))),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 22),
                Row(children: [
                  const Expanded(
                      child: Text('Public places',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold))),
                  TextButton(
                      onPressed: () => addPlace(context, widget.refresh),
                      child: const Text('+ Add place')),
                ]),
                if (loading)
                  const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator())),
                if (error.isNotEmpty)
                  Text(error, style: const TextStyle(color: Colors.red)),
                if (!loading && error.isEmpty && filtered.isEmpty)
                  const EmptyState(
                      icon: Icons.add_location_alt_rounded,
                      title: 'No places yet',
                      message:
                          'Add a public place manually to begin.'),
                ...filtered
                    .take(6)
                    .map((p) => PlaceCard(
                        place: p,
                        position: position,
                        refresh: widget.refresh)),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => addPlace(context, widget.refresh),
          backgroundColor: AppTheme.purple,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('Add place'),
        ),
      );
}

class ExploreScreen extends StatefulWidget {
  final ValueNotifier<int> refresh;
  final String? initialCategory;
  const ExploreScreen({super.key, required this.refresh, this.initialCategory});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<SafePlace> places = [];
  bool loading = true;
  String query = '';
  late String category;
  Position? position;
  @override
  void initState() {
    super.initState();
    category = widget.initialCategory ?? 'All';
    widget.refresh.addListener(load);
    load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(load);
    super.dispose();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      places = await PlaceDatabase.instance.allPlaces();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load places.')));
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> location() async {
    if (!await explainLocation(context)) return;
    if (!await LocationService().requestPermission()) return;
    position = await LocationService().currentPosition();
    if (mounted) setState(() {});
  }

  List<SafePlace> get filtered {
    final result = places.where((p) {
      final q = query.toLowerCase();
      return (q.isEmpty ||
              p.name.toLowerCase().contains(q) ||
              p.address.toLowerCase().contains(q)) &&
          (category == 'All' || p.category == category);
    }).toList();
    if (position != null) {
      result.sort((a, b) {
        if (a.latitude == null) return 1;
        if (b.latitude == null) return -1;
        return distance(position!, a).compareTo(distance(position!, b));
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Explore places')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: TextField(
                onChanged: (v) => setState(() => query = v.trim()),
                decoration: const InputDecoration(
                    hintText: 'Search area or location name',
                    prefixIcon: Icon(Icons.search_rounded)),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: ['All', ...categories]
                    .map((c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: category == c,
                            onSelected: (_) => setState(() => category = c),
                          ),
                        ))
                    .toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(children: [
                Expanded(
                    child: Text(
                        position == null
                            ? 'Distance sorting is off'
                            : 'Sorted by distance',
                        style: const TextStyle(color: Colors.black54))),
                TextButton.icon(
                    onPressed: location,
                    icon: const Icon(Icons.my_location_rounded),
                    label: const Text('Use location')),
              ]),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No matching places',
                          message:
                              'Try another area or add a place manually.')
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => PlaceCard(
                              place: filtered[i],
                              position: position,
                              refresh: widget.refresh),
                        ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => addPlace(context, widget.refresh),
          backgroundColor: AppTheme.purple,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('Add place'),
        ),
      );
}

class SavedScreen extends StatefulWidget {
  final ValueNotifier<int> refresh;
  const SavedScreen({super.key, required this.refresh});
  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<SafePlace> places = [];
  bool loading = true;
  String query = '';
  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(load);
    load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(load);
    super.dispose();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      places = await PlaceDatabase.instance.savedPlaces();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load saved places.')));
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = places
        .where((p) =>
            query.isEmpty ||
            p.name.toLowerCase().contains(query) ||
            p.address.toLowerCase().contains(query))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: TextField(
            onChanged: (v) =>
                setState(() => query = v.trim().toLowerCase()),
            decoration: const InputDecoration(
                hintText: 'Search saved places',
                prefixIcon: Icon(Icons.search_rounded)),
          ),
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.bookmark_border_rounded,
                      title: 'No saved places',
                      message:
                          'Bookmark places from details to find them here.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => PlaceCard(
                          place: filtered[i], refresh: widget.refresh),
                    ),
        ),
      ]),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile & safety')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: AppTheme.navy,
                  borderRadius: BorderRadius.circular(24)),
              child: const Row(children: [
                CircleAvatar(
                    radius: 34,
                    backgroundColor: AppTheme.purple,
                    child:
                        Icon(Icons.shield_rounded, color: Colors.white, size: 38)),
                SizedBox(width: 16),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('SafeMate user',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                      Text('Your safety companion',
                          style: TextStyle(color: Colors.white70)),
                    ])),
              ]),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.emergency_rounded, color: Colors.red),
              title: const Text('Emergency information'),
              subtitle: const Text('Contacts and safety guidance'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EmergencyScreen())),
            ),
            ListTile(
              leading:
                  const Icon(Icons.phone_in_talk_rounded, color: AppTheme.purple),
              title: const Text('Call emergency 112'),
              subtitle: const Text('Confirmation required'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: emergencyCall,
            ),
            ListTile(
              leading:
                  const Icon(Icons.location_on_outlined, color: AppTheme.purple),
              title: const Text('Location permission'),
              subtitle:
                  const Text('Optional, used only for distance sorting'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final granted =
                    await LocationService().requestPermission();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(granted
                        ? 'Location permission granted.'
                        : 'Permission not granted.')));
              },
            ),
            const SizedBox(height: 18),
            const Text('Privacy',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text(
                'SafeMate stores places, notes and saved locations only on this device. Location is optional and is never stored or sent.',
                style: TextStyle(color: Colors.black54, height: 1.5)),
          ],
        ),
      );
}

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Emergency information')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFECEC),
                  borderRadius: BorderRadius.circular(20)),
              child: const Row(children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.red, size: 38),
                SizedBox(width: 14),
                Expanded(
                    child: Text(
                        'If you are in immediate danger, call 112 and move to a safe, well-lit public place.',
                        style: TextStyle(fontWeight: FontWeight.w600))),
              ]),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: emergencyCall,
              icon: const Icon(Icons.phone_in_talk_rounded),
              label: const Text('Call emergency 112'),
            ),
            const SizedBox(height: 24),
            const Text('Useful safety contacts',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ...[
              ('Emergency services', '112', Icons.emergency_rounded),
              ('Police', '100', Icons.local_police_rounded),
              ('Fire', '101', Icons.local_fire_department_rounded),
              ('Ambulance', '108', Icons.medical_services_rounded),
            ].map((x) => Card(
                  child: ListTile(
                    leading: Icon(x.$3, color: AppTheme.purple),
                    title: Text(x.$1),
                    trailing: Text(x.$2,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    onTap: () => launchCall(x.$2),
                  ),
                )),
            const SizedBox(height: 20),
            const Text('Quick guidance',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ...[
              'Move away from danger and toward a staffed or well-lit public place.',
              'Keep your phone charged and share location with a trusted person when safe.',
              'Do not confront a threat. Observe details and report them.',
              'If injured, avoid unnecessary movement and follow dispatcher instructions.',
            ].map((t) => Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppTheme.purple, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(t)),
                      ]),
                )),
          ],
        ),
      );
}

Future<void> emergencyCall() async {
  final context = navigatorKey.currentContext;
  if (context == null) return;
  final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
            title: const Text('Call emergency 112?'),
            content: const Text(
                'This will open your phone dialer for emergency services.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Call 112')),
            ],
          ));
  if (ok == true) await launchCall('112');
}

Future<void> launchCall(String number) async =>
    launchUrl(Uri(scheme: 'tel', path: number));

Future<bool> explainLocation(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Use your location?'),
        content: const Text(
            'SafeMate uses location only to sort nearby places by distance. Your location is not stored or sent anywhere. You can continue without it.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Not now')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Allow')),
        ],
      ),
    ) ??
    false;

double distance(Position p, SafePlace place) =>
    Geolocator.distanceBetween(p.latitude, p.longitude, place.latitude!,
        place.longitude!);

IconData categoryIcon(String category) => category == 'Police Booth'
    ? Icons.local_police_rounded
    : category == 'Help Desk'
        ? Icons.support_agent_rounded
        : Icons.lightbulb_rounded;

Widget emergencyBanner() => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          gradient:
              const LinearGradient(colors: [AppTheme.navy, AppTheme.purple]),
          borderRadius: BorderRadius.circular(24)),
      child: Row(children: [
        const Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text('Emergency',
                  style: TextStyle(color: Colors.white70)),
              Text('Need help now?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ])),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.pink,
              foregroundColor: AppTheme.navy),
          onPressed: emergencyCall,
          icon: const Icon(Icons.phone_in_talk_rounded),
          label: const Text('Call 112'),
        ),
      ]),
    );

void addPlace(BuildContext context, ValueNotifier<int> refresh) =>
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => PlaceForm(refresh: refresh)));

class PlaceCard extends StatelessWidget {
  final SafePlace place;
  final Position? position;
  final ValueNotifier<int> refresh;
  const PlaceCard(
      {super.key,
      required this.place,
      required this.refresh,
      this.position});
  @override
  Widget build(BuildContext context) {
    String? d;
    if (position != null &&
        place.latitude != null &&
        place.longitude != null) {
      final m = distance(position!, place);
      d = m < 1000
          ? '${m.round()} m away'
          : '${(m / 1000).toStringAsFixed(1)} km away';
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: AppTheme.softPink,
          child: Icon(categoryIcon(place.category), color: AppTheme.purple),
        ),
        title:
            Text(place.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(place.address,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              Text('${place.category}${d == null ? '' : ' • $d'}',
                  style: const TextStyle(color: AppTheme.purple)),
            ]),
        trailing: Icon(
            place.isSaved
                ? Icons.bookmark_rounded
                : Icons.chevron_right_rounded,
            color: AppTheme.purple),
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    PlaceDetail(place: place, refresh: refresh))),
      ),
    );
  }
}

class PlaceDetail extends StatefulWidget {
  final SafePlace place;
  final ValueNotifier<int> refresh;
  const PlaceDetail({super.key, required this.place, required this.refresh});
  @override
  State<PlaceDetail> createState() => _PlaceDetailState();
}

class _PlaceDetailState extends State<PlaceDetail> {
  late SafePlace place;
  final note = TextEditingController();
  bool saving = false;
  @override
  void initState() {
    super.initState();
    place = widget.place;
    note.text = place.note;
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> saveNote() async {
    setState(() => saving = true);
    try {
      final updated = place.copyWith(note: note.text.trim());
      await PlaceDatabase.instance.update(updated);
      place = updated;
      widget.refresh.value++;
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Note saved.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save note.')));
      }
    }
    if (mounted) setState(() => saving = false);
  }

  Future<void> toggleSaved() async {
    try {
      final updated = place.copyWith(isSaved: !place.isSaved);
      await PlaceDatabase.instance.update(updated);
      setState(() => place = updated);
      widget.refresh.value++;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not update saved place.')));
      }
    }
  }

  Future<void> navigate() async {
    if (place.latitude == null || place.longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No coordinates were entered.')));
      return;
    }
    final uri = Uri.parse(
        'geo:${place.latitude},${place.longitude}?q=${place.latitude},${place.longitude}(${Uri.encodeComponent(place.name)})');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No map application is available.')));
    }
  }

  Future<void> delete() async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Delete place?'),
              content:
                  const Text('This removes the place and note permanently.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete')),
              ],
            ));
    if (ok != true) return;
    try {
      await PlaceDatabase.instance.delete(place.id!);
      widget.refresh.value++;
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not delete place.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Place details'),
          actions: [
            IconButton(
                onPressed: toggleSaved,
                icon: Icon(place.isSaved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded)),
            IconButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            PlaceForm(refresh: widget.refresh, place: place))),
                icon: const Icon(Icons.edit_rounded)),
            IconButton(
                onPressed: delete,
                icon: const Icon(Icons.delete_outline_rounded)),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppTheme.navy, AppTheme.purple]),
                  borderRadius: BorderRadius.circular(24)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.category.toUpperCase(),
                        style: const TextStyle(color: AppTheme.pink)),
                    const SizedBox(height: 8),
                    Text(place.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold)),
                  ]),
            ),
            const SizedBox(height: 18),
            detail(Icons.location_on_rounded, 'Address', place.address),
            detail(Icons.schedule_rounded, 'Opening hours', place.openingHours),
            detail(Icons.category_rounded, 'Category', place.category),
            if (place.latitude != null)
              detail(Icons.gps_fixed_rounded, 'Coordinates',
                  '${place.latitude!.toStringAsFixed(5)}, ${place.longitude!.toStringAsFixed(5)}'),
            const SizedBox(height: 10),
            ElevatedButton.icon(
                onPressed: navigate,
                icon: const Icon(Icons.navigation_rounded),
                label: const Text('Navigate with map app')),
            const SizedBox(height: 22),
            const Text('Personal note',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
                controller: note,
                maxLines: 4,
                decoration: const InputDecoration(
                    hintText: 'Add a private note about this place')),
            const SizedBox(height: 10),
            ElevatedButton(
                onPressed: saving ? null : saveNote,
                child: saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Save note')),
          ],
        ),
      );

  Widget detail(IconData icon, String label, String value) => Card(
        child: ListTile(
          leading: Icon(icon, color: AppTheme.purple),
          title: Text(label,
              style: const TextStyle(color: Colors.black54, fontSize: 13)),
          subtitle: Text(value,
              style: const TextStyle(color: AppTheme.navy, fontSize: 16)),
        ),
      );
}

class PlaceForm extends StatefulWidget {
  final ValueNotifier<int> refresh;
  final SafePlace? place;
  const PlaceForm({super.key, required this.refresh, this.place});
  @override
  State<PlaceForm> createState() => _PlaceFormState();
}

class _PlaceFormState extends State<PlaceForm> {
  final key = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.place?.name ?? '');
  late final address =
      TextEditingController(text: widget.place?.address ?? '');
  late final hours =
      TextEditingController(text: widget.place?.openingHours ?? '');
  late final lat =
      TextEditingController(text: widget.place?.latitude?.toString() ?? '');
  late final lon =
      TextEditingController(text: widget.place?.longitude?.toString() ?? '');
  late String category = widget.place?.category ?? categories.first;
  bool saving = false;
  @override
  void dispose() {
    name.dispose();
    address.dispose();
    hours.dispose();
    lat.dispose();
    lon.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!key.currentState!.validate()) return;
    setState(() => saving = true);
    final latitude =
        lat.text.trim().isEmpty ? null : double.tryParse(lat.text.trim());
    final longitude =
        lon.text.trim().isEmpty ? null : double.tryParse(lon.text.trim());
    if ((lat.text.trim().isNotEmpty && latitude == null) ||
        (lon.text.trim().isNotEmpty && longitude == null)) {
      error('Coordinates must be valid numbers.');
      setState(() => saving = false);
      return;
    }
    if ((latitude == null) != (longitude == null)) {
      error('Enter both latitude and longitude, or leave both empty.');
      setState(() => saving = false);
      return;
    }
    final place = SafePlace(
      id: widget.place?.id,
      name: name.text.trim(),
      address: address.text.trim(),
      category: category,
      openingHours: hours.text.trim(),
      latitude: latitude,
      longitude: longitude,
      note: widget.place?.note ?? '',
      isSaved: widget.place?.isSaved ?? false,
      createdAt: widget.place?.createdAt ?? DateTime.now(),
    );
    try {
      widget.place == null
          ? await PlaceDatabase.instance.insert(place)
          : await PlaceDatabase.instance.update(place);
      widget.refresh.value++;
      if (mounted) Navigator.pop(context);
    } catch (_) {
      error('Could not save place. Check storage and try again.');
      if (mounted) setState(() => saving = false);
    }
  }

  void error(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.place == null
                ? 'Add public place'
                : 'Edit public place')),
        body: Form(
          key: key,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Enter details manually',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              input(name, 'Place name', Icons.place_rounded, true),
              const SizedBox(height: 14),
              input(address, 'Full address / area', Icons.location_on_rounded,
                  true,
                  maxLines: 3),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration:
                    const InputDecoration(prefixIcon: Icon(Icons.category_rounded)),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v!),
              ),
              const SizedBox(height: 14),
              input(hours, 'Opening hours', Icons.schedule_rounded, true),
              const SizedBox(height: 14),
              const Text('Optional coordinates for map navigation',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                    child: input(lat, 'Latitude', Icons.gps_fixed_rounded,
                        false)),
                const SizedBox(width: 10),
                Expanded(
                    child: input(lon, 'Longitude', Icons.gps_fixed_rounded,
                        false)),
              ]),
              const SizedBox(height: 24),
              ElevatedButton(
                  onPressed: saving ? null : save,
                  child: saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(widget.place == null
                          ? 'Save place'
                          : 'Update place')),
            ],
          ),
        ),
      );

  Widget input(TextEditingController c, String label, IconData icon,
          bool required,
          {int maxLines = 1}) =>
      TextFormField(
        controller: c,
        maxLines: maxLines,
        validator: required && c.text.trim().isEmpty
            ? (_) => '$label is required'
            : null,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.message});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 58, color: AppTheme.purple),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
          ],
        ),
      );
}
