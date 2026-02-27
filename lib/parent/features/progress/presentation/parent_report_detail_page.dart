import 'package:flutter/material.dart';

import '../../updates/presentation/update_detail_page.dart';

class ParentReportDetailPage extends StatelessWidget {
  const ParentReportDetailPage({super.key, required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context) {
    // Reuse update detail renderer to avoid backend contract changes while
    // keeping report navigation on a dedicated report route.
    return UpdateDetailPage(updateId: reportId);
  }
}

