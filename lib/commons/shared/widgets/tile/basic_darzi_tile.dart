import 'package:darzi_nearby/commons/commons.dart';

class BasicDarziTile extends StatelessWidget {
  const BasicDarziTile(
    this.data, {
    super.key,
    required this.onTap,
    required this.trailing,
  });

  final DarziInfo data;
  final Widget? trailing;
  DarziInfo get darziInfo => data;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: ColorConfig.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: ColorConfig.primary, width: 3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Profile photo
              SmallDarziPic(url: darziInfo.userImgUrl),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      darziInfo.fullname.value,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ColorConfig.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: ColorConfig.textHint),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            darziInfo.address.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: ColorConfig.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (darziInfo.services.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildServiceTags(darziInfo.services),
                    ],
                  ],
                ),
              ),

              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceTags(List<ServiceInfo> services) {
    final showServices = services.take(2).toList();
    final extraCount = services.length - 2;

    return Row(
      children: [
        ...showServices.map(
          (s) => Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: ColorConfig.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ColorConfig.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              s.serviceName.value,
              style: const TextStyle(
                fontSize: 11,
                color: ColorConfig.accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        if (extraCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: ColorConfig.bgSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '+$extraCount',
              style: const TextStyle(
                fontSize: 11,
                color: ColorConfig.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
