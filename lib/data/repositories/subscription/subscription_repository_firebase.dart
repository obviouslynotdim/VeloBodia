import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:velobodia/data/config/firebase_config.dart';

import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/data/dtos/subscription_dto.dart';
import 'subscription_repository.dart';

class SubscriptionRepositoryFirebase implements SubscriptionRepository {
  final Uri _activeSubscriptionUri = FirebaseConfig.baseUri.replace(path: '/users/demo_user/activeSubscriptionId.json');
  final Uri _subscriptionsUri = FirebaseConfig.baseUri.replace(path: '/subscriptions.json');

  @override
  Future<String?> fetchActiveSubscriptionId() async {
    final response = await http.get(_activeSubscriptionUri);

    if (response.statusCode == 200) {
      return json.decode(response.body) as String?;
    } else {
      throw Exception('Failed to load active subscription');
    }
  }

  @override
  Future<void> saveActiveSubscriptionId(String subscriptionId) async {
    final response = await http.put(
      _activeSubscriptionUri,
      body: json.encode(subscriptionId),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to save active subscription');
    }
  }

  @override
  Future<void> clearActiveSubscriptionId() async {
    final response = await http.delete(_activeSubscriptionUri);

    if (response.statusCode != 200) {
      throw Exception('Failed to clear active subscription');
    }
  }

  @override
  Future<List<Subscription>> fetchSubscriptions() async {
    final response = await http.get(_subscriptionsUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> subscriptionsJson = json.decode(response.body);

      List<Subscription> result = [];
      for (final entry in subscriptionsJson.entries) {
        result.add(SubscriptionDto.fromJson(entry.key, entry.value));
      }
      result.sort((a, b) => a.duration.compareTo(b.duration));
      return result;
    } else {
      throw Exception('Failed to load subscriptions');
    }
  }
}
