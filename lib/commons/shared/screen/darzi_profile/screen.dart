import 'package:url_launcher/url_launcher.dart';
import 'package:darzi_nearby/app/utility/hover_tap.dart';
import 'package:darzi_nearby/commons/commons.dart';

class DarziProfileScreen extends StatefulWidget {
  const DarziProfileScreen({super.key, required this.data});
  final DarziInfo data;
  @override
  State<DarziProfileScreen> createState() => _DarziProfileScreenState();
}

class _DarziProfileScreenState extends State<DarziProfileScreen> {
  final controller = Get.find<DarziProfileController>();

  @override
  void initState() {
    super.initState();
  }

  void openWhatsApp() async {
    final url = 'https://wa.me/${widget.data.phoneNo.toWhatsAppFormat}';
    launchUrl(Uri.parse(url));
  }

  void openMap() async {
    final url = widget.data.locationUrl.value;
    launchUrl(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConfig.bgDark,
      appBar: AppBar(
        backgroundColor: ColorConfig.bgDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: ColorConfig.textPrimary,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: ColorConfig.divider),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConfig.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ColorConfig.divider),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DarziProfilePic(url: widget.data.userImgUrl),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.data.fullname.value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ColorConfig.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.data.phoneNo.toWhatsAppFormatWithSpaces,
                              style: const TextStyle(
                                color: ColorConfig.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          HoverTap(
                            onTap: openWhatsApp,
                            borderRadius: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color:
                                    ColorConfig.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.asset(
                                IconConfig.whatsapp,
                                width: 20,
                                height: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.data.address.value,
                              style: const TextStyle(
                                color: ColorConfig.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          HoverTap(
                            onTap: openMap,
                            borderRadius: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color:
                                    ColorConfig.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: ColorConfig.primary,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: ColorConfig.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Services',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.data.services.length,
              itemBuilder: (context, index) =>
                  ServiceTile(widget.data.services[index]),
            ),
          ),
        ],
      ),
    );
  }
}
