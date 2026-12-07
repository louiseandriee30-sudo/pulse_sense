import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    height: size,
    width: size,
    decoration: BoxDecoration(
      color: AppColors.orange,
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(Icons.monitor_heart, color: Colors.white, size: size * .62),
  );
}
