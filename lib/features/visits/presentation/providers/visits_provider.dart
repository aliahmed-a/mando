import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:typed_data';

import '../../../../core/providers/core_providers.dart';
import '../../data/models/visit.dart';
import '../../data/models/visit_action_history.dart';
import '../../data/models/visit_image.dart';
import '../../data/models/visit_timeline.dart';
import '../../data/visits_api.dart';

final visitsApiProvider = Provider<VisitsApi>((ref) {
  return VisitsApi(ref.watch(apiClientProvider));
});

/// The sales rep can have at most one visit in progress at a time. This
/// controller tracks it so the rest of the app (dashboard banner, nav shell,
/// customer list) can react to it.
class ActiveVisitController extends AsyncNotifier<Visit?> {
  @override
  Future<Visit?> build() async {
    final result = await ref.read(visitsApiProvider).getVisits(status: VisitStatus.inProgress, pageSize: 1);
    return result.items.isEmpty ? null : result.items.first;
  }

  Future<Visit> start({required String customerId, String? notes}) async {
    final fix = await ref.read(locationServiceProvider).getCurrentFix();
    final visit = await ref.read(visitsApiProvider).start(
          customerId: customerId,
          latitude: fix.latitude,
          longitude: fix.longitude,
          accuracyInMeters: fix.accuracyInMeters,
          notes: notes,
        );
    state = AsyncData(visit);
    return visit;
  }

  Future<void> end({required VisitOutcome outcome, String? notes}) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final fix = await ref.read(locationServiceProvider).getCurrentFix();
    await ref.read(visitsApiProvider).end(
          visitId: current.id,
          latitude: fix.latitude,
          longitude: fix.longitude,
          accuracyInMeters: fix.accuracyInMeters,
          outcome: outcome,
          rowVersion: current.rowVersion,
          notes: notes,
        );
    state = const AsyncData(null);
  }

  Future<void> cancel({String? notes}) async {
    final current = state.valueOrNull;
    if (current == null) return;

    await ref.read(visitsApiProvider).cancel(
          visitId: current.id,
          rowVersion: current.rowVersion,
          notes: notes,
        );
    state = const AsyncData(null);
  }
}

final activeVisitProvider = AsyncNotifierProvider<ActiveVisitController, Visit?>(ActiveVisitController.new);

final visitTimelineProvider = FutureProvider.autoDispose.family<VisitTimeline, String>((ref, visitId) {
  return ref.watch(visitsApiProvider).getTimeline(visitId);
});

final visitHistoryProvider = FutureProvider.autoDispose<List<Visit>>((ref) async {
  final result = await ref.watch(visitsApiProvider).getVisits(pageSize: 50);
  return result.items;
});

final visitImagesProvider = FutureProvider.autoDispose.family<List<VisitImage>, String>((ref, visitId) {
  return ref.watch(visitsApiProvider).getImages(visitId);
});

final visitImageBytesProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, imageId) {
  return ref.watch(visitsApiProvider).getImageBytes(imageId);
});

final visitActionHistoryProvider =
    FutureProvider.autoDispose.family<List<VisitActionHistoryEntry>, String>((ref, visitId) {
  return ref.watch(visitsApiProvider).getHistory(visitId);
});
