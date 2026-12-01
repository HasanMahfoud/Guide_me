import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart' as intl;
import 'package:team_app/Model/notification_model.dart';

class UserNotificationController extends GetxController {
  var unreadNotificationsCount = 0.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _box = GetStorage();

  StreamSubscription<QuerySnapshot>? _notificationsSubscription;
  StreamSubscription<User?>? _authSubscription;

  @override
  void onInit() {
    super.onInit();
    _authSubscription = _auth.idTokenChanges().listen((user) async {
      if (user != null) {
        _listenToUnreadNotifications(user.uid);
      } else {
        _cancelSubscription();
        unreadNotificationsCount.value = 0;
      }
    });
  }

  // Check local storage states

  bool isReadLocally(String id) => _box.read(id) ?? false;
  bool isDeletedLocally(String id) => _box.read('deleted_$id') ?? false;

  void _listenToUnreadNotifications(String uid) {
    _cancelSubscription();
    unreadNotificationsCount.value = 0;

    final DateTime? userCreationTime = _auth.currentUser?.metadata.creationTime;

    _notificationsSubscription =
        _firestore.collection('notifications').snapshots().listen((snapshot) {
      int unread = snapshot.docs.where((doc) {
        final data = doc.data();
        bool serverIsRead = data['isread'] ?? false;

        Timestamp? createdAtTimestamp = data['createdAt'] as Timestamp?;
        if (userCreationTime != null && createdAtTimestamp != null) {
          DateTime notifTime = createdAtTimestamp.toDate();
          if (notifTime.isBefore(userCreationTime)) {
            return false;
          }
        }

        return !serverIsRead &&
            !isDeletedLocally(doc.id) &&
            !isReadLocally(doc.id);
      }).length;

      unreadNotificationsCount.value = unread;
    }, onError: (error) {
      debugPrint(" Error listening to notifications: $error");
    });
  }

  void markAsReadLocally(String notificationId) {
    try {
      _box.write(notificationId, true);
      fetchUnreadCountOnce();
    } catch (e) {
      debugPrint(" Error marking notification as read: $e");
    }
  }

  Future<void> clearUnreadNotifications(List<String> notificationIds) async {
    try {
      for (var id in notificationIds) {
        if (!isDeletedLocally(id)) {
          _box.write(id, true);
        }
      }
      unreadNotificationsCount.value = 0;
    } catch (e) {
      debugPrint(" Error clearing unread notifications: $e");
    }
  }

  void deleteNotificationLocally(String notificationId) {
    try {
      _box.write('deleted_$notificationId', true);
      fetchUnreadCountOnce();
    } catch (e) {
      debugPrint(" Error deleting notification locally: $e");
    }
  }

  void fetchUnreadCountOnce() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final DateTime? userCreationTime = user.metadata.creationTime;

    try {
      final snapshot = await _firestore.collection('notifications').get();
      int unread = snapshot.docs.where((doc) {
        final data = doc.data();
        bool serverIsRead = data['isread'] ?? false;

        Timestamp? createdAtTimestamp = data['createdAt'] as Timestamp?;
        if (userCreationTime != null && createdAtTimestamp != null) {
          DateTime notifTime = createdAtTimestamp.toDate();
          if (notifTime.isBefore(userCreationTime)) {
            return false;
          }
        }

        return !serverIsRead &&
            !isDeletedLocally(doc.id) &&
            !isReadLocally(doc.id);
      }).length;

      unreadNotificationsCount.value = unread;
    } catch (e) {
      debugPrint(" Error fetching unread count: $e");
    }
  }

  String formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'الآن';
    final DateTime dateTime = timestamp.toDate();
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else {
      return intl.DateFormat('yyyy/MM/dd hh:mm a', 'ar').format(dateTime);
    }
  }

  List<NotificationModel> parseAndFilterNotifications(
      List<QueryDocumentSnapshot> docs, int selectedFilter) {
    final DateTime? userCreationTime =
        FirebaseAuth.instance.currentUser?.metadata.creationTime;

    final activeDocs = docs.where((doc) {
      if (isDeletedLocally(doc.id)) return false;

      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) return false;

      final Timestamp? createdAtTimestamp = data["createdAt"] as Timestamp?;
      if (createdAtTimestamp != null && userCreationTime != null) {
        if (createdAtTimestamp.toDate().isBefore(userCreationTime)) {
          return false;
        }
      }
      return true;
    }).toList();

    final parsed = activeDocs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final id = doc.id;
      bool isRead = (data["isread"] ?? false) || isReadLocally(id);

      return NotificationModel(
        id: id,
        title: data["title"] ?? "",
        body: data["body"] ?? "",
        time: formatTimestamp(data["createdAt"] as Timestamp?),
        isRead: isRead,
        icon: Icons.campaign_rounded,
        color: const Color(0xFF3B82F6),
      );
    }).toList();
    if (selectedFilter == 1) {
      return parsed.where((n) => !n.isRead).toList();
    }
    return parsed;
  }

  void _cancelSubscription() {
    _notificationsSubscription?.cancel();
    _notificationsSubscription = null;
  }

  @override
  void onClose() {
    _cancelSubscription();
    _authSubscription?.cancel();
    super.onClose();
  }
}
