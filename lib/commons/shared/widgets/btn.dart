import 'package:darzi_nearby/commons/commons.dart';

class Btn extends StatelessWidget {
  Btn({
    super.key,
    this.height,
    this.width,
    this.onTap,
    this.titleText = 'Add',
    this.title,
    this.padding,
    this.color,
  });

  Btn.floating({
    super.key,
    this.onTap,
    EdgeInsets? padding,
    this.titleText = 'Add',
    this.title,
    this.color,
  })  : height = 54,
        padding = padding ?? const EdgeInsets.symmetric(horizontal: 24),
        width = null;

  final double? height;
  final double? width;
  final EdgeInsets? padding;
  final FutureOr<void> Function()? onTap;
  final String titleText;
  final Widget Function(Color)? title;
  final Color? color;

  final RxBool isLoading = false.obs;

  FutureOr<void> Function()? get _onTap => onTap == null
      ? null
      : () async {
          try {
            isLoading.value = true;
            await onTap!();
          } catch (e) {
            Utility.showError(e);
          }
          isLoading.value = false;
        };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canTap = !isLoading.value;
      return Padding(
        padding: padding ?? EdgeInsets.zero,
        child: SizedBox(
          width: width,
          height: height ?? 54,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: canTap ? _onTap : null,
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: canTap
                      ? ColorConfig.gradient
                      : ColorConfig.disableGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: canTap
                      ? [
                          BoxShadow(
                            color: ColorConfig.primary.withValues(alpha: 0.4),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: canTap
                      ? title != null
                          ? title!(Colors.white)
                          : Text(
                              titleText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            )
                      : const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
