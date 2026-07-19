import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/paged_result.dart';
import 'models/visit.dart';
import 'models/visit_action_history.dart';
import 'models/visit_image.dart';
import 'models/visit_timeline.dart';

class VisitsApi {
  const VisitsApi(this._client);

  final ApiClient _client;

  Future<Visit> start({
    required String customerId,
    required double latitude,
    required double longitude,
    required double accuracyInMeters,
    String? notes,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.post(
          '/visits/start',
          data: {
            'customerId': customerId,
            'latitude': latitude,
            'longitude': longitude,
            'accuracyInMeters': accuracyInMeters,
            if (notes != null && notes.isNotEmpty) 'notes': notes,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return Visit.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<Visit> end({
    required String visitId,
    required double latitude,
    required double longitude,
    required double accuracyInMeters,
    required VisitOutcome outcome,
    required String rowVersion,
    String? notes,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.post(
          '/visits/$visitId/end',
          data: {
            'latitude': latitude,
            'longitude': longitude,
            'accuracyInMeters': accuracyInMeters,
            'outcome': outcome.value,
            'rowVersion': rowVersion,
            if (notes != null && notes.isNotEmpty) 'notes': notes,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return Visit.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<Visit> cancel({
    required String visitId,
    required String rowVersion,
    String? notes,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.post(
          '/visits/$visitId/cancel',
          data: {
            'rowVersion': rowVersion,
            if (notes != null && notes.isNotEmpty) 'notes': notes,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return Visit.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<PagedResult<Visit>> getVisits({VisitStatus? status, int pageNumber = 1, int pageSize = 20}) =>
      runApiCall(() async {
        final response = await _client.dio.get(
          '/visits',
          queryParameters: {
            'pageNumber': pageNumber,
            'pageSize': pageSize,
            if (status != null) 'status': status.value,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, Visit.fromJson);
      });

  Future<VisitTimeline> getTimeline(String visitId) => runApiCall(() async {
        final response = await _client.dio.get('/visits/$visitId/timeline');
        final envelope = response.data as Map<String, dynamic>;
        return VisitTimeline.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<VisitImage> uploadImage({required String visitId, required File file}) => runApiCall(() async {
        final formData = FormData.fromMap({
          'File': await MultipartFile.fromFile(file.path, filename: file.uri.pathSegments.last),
        });
        final response = await _client.dio.post('/visits/$visitId/images', data: formData);
        final envelope = response.data as Map<String, dynamic>;
        return VisitImage.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<List<VisitImage>> getImages(String visitId) => runApiCall(() async {
        final response = await _client.dio.get('/visits/$visitId/images');
        final envelope = response.data as Map<String, dynamic>;
        return (envelope['data'] as List).map((e) => VisitImage.fromJson(e as Map<String, dynamic>)).toList();
      });

  Future<void> deleteImage(String imageId) => runApiCall(() async {
        await _client.dio.delete('/visits/images/$imageId');
      });

  Future<Uint8List> getImageBytes(String imageId) => runApiCall(() async {
        final response = await _client.dio.get(
          '/visits/images/$imageId/content',
          options: Options(responseType: ResponseType.bytes),
        );
        return response.data as Uint8List;
      });

  Future<List<VisitActionHistoryEntry>> getHistory(String visitId) => runApiCall(() async {
        final response = await _client.dio.get('/visits/$visitId/history');
        final envelope = response.data as Map<String, dynamic>;
        return (envelope['data'] as List)
            .map((e) => VisitActionHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
