import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:url_launcher/url_launcher.dart';

/// Public shop page a customer sees.
class DarziProfileScreen extends StatelessWidget {
  const DarziProfileScreen({super.key, required this.data});
  final DarziInfo data;

  void _whatsApp() => launchUrl(Uri.parse('https://wa.me/${data.phoneNo.toWhatsAppFormat.replaceAll('+', '')}'),
      mode: LaunchMode.externalApplication);
  void _call() => launchUrl(Uri.parse('tel:${data.phoneNo.value.replaceAll(' ', '')}'));
  void _directions() {
    final c = data.cordinates;
    final url = c.lat != 0
        ? 'https://www.google.com/maps/dir/?api=1&destination=${c.lat},${c.lon}'
        : data.locationUrl.value;
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  String get _area {
    try {
      return SearchArea().nearestArea(data.cordinates).pakistanArea.name;
    } catch (_) {
      return 'Lahore';
    }
  }

  String get _distance {
    final p = Location.position;
    if (p == null || data.cordinates.lat == 0) return '—';
    return formatDistance(data.cordinates.distance(Cordinates.latLng(p.latitude, p.longitude)));
  }

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    final services = data.services.where((s) => s.serviceName.value.isNotEmpty).toList();

    final summary = DNCard(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          DarziAvatar(data.userImgUrl.value, size: 78),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(data.fullname.value, style: DNText.serif(size: wide ? 30 : 23)),
              // Customers only ever see approved shops; admins and darzi
              // also open this page as a preview of shops still in review.
              if (Session.role.value == null || Session.role.value == AppRole.customer) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: DN.emSoft, borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.verified_user_outlined, size: 15, color: DN.emText),
                  const SizedBox(width: 5),
                  Text('Approved shop', style: DNText.sans(size: 12.5, weight: FontWeight.w700, color: DN.emText)),
                ]),
              ),
              ],
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.place_outlined, size: 17, color: DN.em)),
          const SizedBox(width: 6),
          Expanded(child: Text(data.address.value, style: DNText.sans(size: 14, color: DN.muted, height: 1.4))),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          _Stat(value: _distance, label: 'Away'),
          const SizedBox(width: 10),
          _Stat(value: '${services.length}', label: 'Services'),
          const SizedBox(width: 10),
          _Stat(value: _area, label: 'Area'),
        ]),
      ]),
    );

    final serviceList = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DNSection('Services', action: '${services.length} total'),
      if (services.isEmpty) Text('No services listed yet.', style: DNText.body),
      for (final s in services)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: DNCard(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              IconBox(Icons.content_cut, color: DN.em, background: DN.emSoft, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.serviceName.value, style: DNText.sans(size: 15, weight: FontWeight.w700)),
                  if (s.description.value.isNotEmpty) Text(s.description.value, style: DNText.small),
                ]),
              ),
            ]),
          ),
        ),
    ]);

    final actions = Row(children: [
      Tooltip(message: 'Directions', child: SizedBox(width: 56, child: DNButton(label: '', icon: Icons.near_me_outlined, kind: DNButtonKind.ghost, onPressed: _directions))),
      const SizedBox(width: 10),
      Tooltip(message: 'Call', child: SizedBox(width: 56, child: DNButton(label: '', icon: Icons.call_outlined, kind: DNButtonKind.ghost, onPressed: _call))),
      const SizedBox(width: 10),
      Expanded(
        child: DNButton(label: 'Chat on WhatsApp', icon: Icons.chat_bubble_outline, kind: DNButtonKind.whatsapp, expand: true, onPressed: _whatsApp),
      ),
    ]);

    final topBar = Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(children: [
        DNIconButton(icon: Icons.chevron_left, tooltip: 'Back', onDark: true, onPressed: () {
          if (Navigator.of(context).canPop()) {
            Get.back();
          } else {
            MyApp.routes.home.offAllNamed();
          }
        }),
        const Spacer(),
        DNIconButton(icon: Icons.near_me_outlined, tooltip: 'Directions', onDark: true, onPressed: _directions),
        const SizedBox(width: 10),
        const ThemeToggle(onDark: true),
      ]),
    );

    return Scaffold(
      bottomNavigationBar: wide
          ? null
          : Container(
              decoration: BoxDecoration(color: DN.surface, border: Border(top: BorderSide(color: DN.line))),
              child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 14), child: actions)),
            ),
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DNHero(
            radius: 0,
            glowLeft: true,
            child: SafeArea(bottom: false, child: SizedBox(height: wide ? 200 : 170, child: Align(alignment: Alignment.topCenter, child: DNPage(maxWidth: 1000, child: topBar)))),
          ),
          Transform.translate(
            offset: const Offset(0, -90),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DNPage(
                maxWidth: 1000,
                child: wide
                    ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          flex: 5,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            summary,
                            const SizedBox(height: 16),
                            actions,
                          ]),
                        ),
                        const SizedBox(width: 28),
                        Expanded(flex: 6, child: Padding(padding: const EdgeInsets.only(top: 78), child: serviceList)),
                      ])
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [summary, serviceList]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(color: DN.sandSoft, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 16.5, weight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: DNText.sans(size: 12, weight: FontWeight.w600, color: DN.muted)),
        ]),
      ),
    );
  }
}
