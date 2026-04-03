import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_endpoints.dart';
import 'redmine_client.dart';

final redmineApiServiceProvider = Provider<RedmineApiService>((ref) {
  return RedmineApiService(ref.watch(dioProvider));
});

class RedmineApiService {
  final Dio _dio;

  RedmineApiService(this._dio);

  // Issues
  Future<Map<String, dynamic>> getIssues({Map<String, dynamic>? params}) async {
    final response =
        await _dio.get(ApiEndpoints.issues, queryParameters: params);
    return response.data;
  }

  Future<Map<String, dynamic>> getIssue(int id,
      {Map<String, dynamic>? params}) async {
    final response =
        await _dio.get(ApiEndpoints.issue(id), queryParameters: params);
    return response.data;
  }

  Future<Map<String, dynamic>> createIssue(
      Map<String, dynamic> issueData) async {
    final response =
        await _dio.post(ApiEndpoints.issues, data: {'issue': issueData});
    return response.data;
  }

  Future<void> updateIssue(int id, Map<String, dynamic> issueData) async {
    await _dio.put(ApiEndpoints.issue(id), data: {'issue': issueData});
  }

  Future<void> deleteIssue(int id) async {
    await _dio.delete(ApiEndpoints.issue(id));
  }

  // Projects
  Future<Map<String, dynamic>> getProjects(
      {Map<String, dynamic>? params}) async {
    final response =
        await _dio.get(ApiEndpoints.projects, queryParameters: params);
    return response.data;
  }

  Future<Map<String, dynamic>> getProject(String idOrIdentifier,
      {Map<String, dynamic>? params}) async {
    final response = await _dio.get(ApiEndpoints.project(idOrIdentifier),
        queryParameters: params);
    return response.data;
  }

  // Time Entries
  Future<Map<String, dynamic>> getTimeEntries(
      {Map<String, dynamic>? params}) async {
    final response =
        await _dio.get(ApiEndpoints.timeEntries, queryParameters: params);
    return response.data;
  }

  Future<Map<String, dynamic>> createTimeEntry(
      Map<String, dynamic> data) async {
    final response = await _dio.post(ApiEndpoints.timeEntries,
        data: {'time_entry': data});
    return response.data;
  }

  Future<void> updateTimeEntry(int id, Map<String, dynamic> data) async {
    await _dio.put(ApiEndpoints.timeEntry(id), data: {'time_entry': data});
  }

  Future<void> deleteTimeEntry(int id) async {
    await _dio.delete(ApiEndpoints.timeEntry(id));
  }

  // Users
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _dio.get(ApiEndpoints.currentUser);
    return response.data;
  }

  Future<Map<String, dynamic>> getUsers(
      {Map<String, dynamic>? params}) async {
    final response =
        await _dio.get(ApiEndpoints.users, queryParameters: params);
    return response.data;
  }

  // Memberships
  Future<Map<String, dynamic>> getMemberships(String projectId,
      {Map<String, dynamic>? params}) async {
    final response = await _dio.get(ApiEndpoints.memberships(projectId),
        queryParameters: params);
    return response.data;
  }

  Future<Map<String, dynamic>> createMembership(
      String projectId, Map<String, dynamic> data) async {
    final response = await _dio.post(ApiEndpoints.memberships(projectId),
        data: {'membership': data});
    return response.data;
  }

  Future<void> updateMembership(int id, Map<String, dynamic> data) async {
    await _dio.put(ApiEndpoints.membership(id), data: {'membership': data});
  }

  Future<void> deleteMembership(int id) async {
    await _dio.delete(ApiEndpoints.membership(id));
  }

  // Enumerations
  Future<Map<String, dynamic>> getIssueStatuses() async {
    final response = await _dio.get(ApiEndpoints.issueStatuses);
    return response.data;
  }

  Future<Map<String, dynamic>> getTrackers() async {
    final response = await _dio.get(ApiEndpoints.trackers);
    return response.data;
  }

  Future<Map<String, dynamic>> getIssuePriorities() async {
    final response = await _dio.get(ApiEndpoints.issuePriorities);
    return response.data;
  }

  Future<Map<String, dynamic>> getTimeEntryActivities() async {
    final response = await _dio.get(ApiEndpoints.timeEntryActivities);
    return response.data;
  }

  Future<Map<String, dynamic>> getRoles() async {
    final response = await _dio.get(ApiEndpoints.roles);
    return response.data;
  }
}
