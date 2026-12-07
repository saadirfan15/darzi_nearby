import 'package:darzi_nearby/darzi_nearby.dart';

/// Asks for location so we can show the closest darzi.
class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _busy = false;

  Future<void> _allow() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final ok = await Location.getPermission;
      if (ok) {
        await Location.getLocation;
        MyApp.routes.home.offAllNamed();
      } else {
        showDNMessage('Location is off. You can still pick your area by hand.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: DN.emSoft, borderRadius: BorderRadius.circular(30)),
            child: Icon(Icons.near_me_outlined, size: 44, color: DN.em),
          ),
        ),
        const SizedBox(height: 22),
        Text('Find darzi closest to you', textAlign: TextAlign.center, style: DNText.serif(size: 28)),
        const SizedBox(height: 10),
        Text(
          'Allow location so we can show tailors near you, sorted by distance. We never share where you are.',
          textAlign: TextAlign.center,
          style: DNText.body,
        ),
        const SizedBox(height: 8),
        Text('قریبی درزی دیکھنے کے لیے لوکیشن کی اجازت دیں۔',
            textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: DNText.sans(size: 15, color: DN.muted)),
        const SizedBox(height: 26),
        DNButton(label: 'Allow location', icon: Icons.my_location, loading: _busy, expand: true, onPressed: _allow),
        const SizedBox(height: 10),
        DNButton(
          label: 'Choose area myself',
          kind: DNButtonKind.ghost,
          expand: true,
          onPressed: () async {
            await MyApp.routes.home.offAllNamed();
            if (Get.isRegistered<HomeController>()) Get.find<HomeController>().tab.value = 1;
          },
        ),
      ],
    );
    return Scaffold(
      body: Column(children: [
        DNHero(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 12, 24, wide ? 40 : 56),
              child: Row(children: [
                const LogoBadge(size: 46),
                const SizedBox(width: 12),
                Text('Darzi Nearby', style: DNText.sans(size: 17, weight: FontWeight.w700, color: Colors.white)),
                const Spacer(),
                TextButton(
                  onPressed: () => MyApp.routes.login.toNamed(),
                  child: Text('Sign in', style: DNText.sans(size: 14, weight: FontWeight.w700, color: Colors.white)),
                ),
                const SizedBox(width: 8),
                const ThemeToggle(onDark: true),
              ]),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: content),
            ),
          ),
        ),
      ]),
    );
  }
}
