import 'package:darzi_nearby/app/utility/hover_tap.dart';
import 'package:darzi_nearby/commons/commons.dart';

class ServiceTile extends StatelessWidget {
  const ServiceTile(this.info, {super.key});
  final ServiceInfo info;
  static const serviceImgSize = 50.0;

  @override
  Widget build(BuildContext context) {
    return HoverTap(
      borderRadius: 14,
      hoverColor: ColorConfig.primary.withValues(alpha: 0.05),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: ColorConfig.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ColorConfig.divider),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: SizedBox(
            height: serviceImgSize,
            width: serviceImgSize,
            child: ServicePic(
              url: info.serviceImgUrl,
              size: serviceImgSize,
            ),
          ),
          title: Text(
            info.serviceName.value,
            style: const TextStyle(
              color: ColorConfig.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            info.description.value,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ColorConfig.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class ServicePic extends StatelessWidget {
  const ServicePic({
    super.key,
    required this.url,
    this.size,
  });

  final ImageUrl url;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return HoverTap(
      onTap: () => MyView.showDialog(ServicePic(url: url)),
      borderRadius: 50,
      child: Container(
        clipBehavior: Clip.antiAliasWithSaveLayer,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ColorConfig.primary.withValues(alpha: 0.3)),
          color: ColorConfig.bgCard,
        ),
        child: CachedNetworkImage(
          fit: size != null ? BoxFit.cover : BoxFit.contain,
          height: size,
          width: size,
          imageUrl: url.value,
          errorWidget: (context, url, error) => const Icon(
            Icons.dry_cleaning_rounded,
            color: ColorConfig.primary,
          ),
        ),
      ),
    );
  }
}
