import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/ads/ad_placement_policy.dart';
import '../features/events/presentation/event_detail_view.dart';
import '../features/events/presentation/event_editor_view.dart';
import '../features/events/presentation/event_list_view.dart';
import '../features/feedback/domain/feedback_ticket.dart';
import '../features/feedback/presentation/doctor_view.dart';
import '../features/feedback/presentation/feedback_form_view.dart';
import '../features/paywall/presentation/paywall_view.dart';
import '../features/settings/presentation/settings_view.dart';
import '../features/sharing/presentation/join_share_view.dart';

/// Declarative routing, so the universal links of §12.2 land in the right place
/// without a bespoke deep-link handler.
///
/// `https://sooner.app/c/ABC123` opens the join screen with the code prefilled.
/// If the app is not installed the same URL serves the public countdown page
/// instead, which is what makes every share a landing page.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const EventListView(),
        routes: [
          GoRoute(
            path: 'event/new',
            builder: (context, state) => const EventEditorView(),
          ),
          GoRoute(
            path: 'event/:id',
            builder: (context, state) =>
                EventDetailView(eventId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    EventEditorView(eventId: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsView(),
          ),
          GoRoute(
            path: 'paywall',
            builder: (context, state) => const PaywallView(),
          ),
          GoRoute(
            path: 'doctor',
            builder: (context, state) => const DoctorView(),
          ),
          GoRoute(
            path: 'feedback',
            builder: (context, state) => FeedbackFormView(
              category: _parseCategory(state.uri.queryParameters['category']),
            ),
          ),
          GoRoute(
            path: 'join',
            builder: (context, state) =>
                JoinShareView(prefilledCode: state.uri.queryParameters['code']),
          ),
          // The universal-link shape. Kept separate from '/join' so the hosted
          // web path and the in-app path stay identical.
          GoRoute(
            path: 'c/:code',
            builder: (context, state) =>
                JoinShareView(prefilledCode: state.pathParameters['code']),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(child: Text('Nothing here: ${state.uri}')),
    ),
  );
});

/// Which surface the user is on, for the ad placement policy (§13.2).
///
/// Deriving this from the route rather than tracking it by hand is what makes
/// "no ad in, interrupting, or following the editor" hold structurally: a new
/// editor route cannot forget to opt out.
AppSurface surfaceForLocation(String location) {
  if (location.contains('/event/new') || location.endsWith('/edit')) {
    return AppSurface.eventEditor;
  }
  if (location.contains('/paywall')) return AppSurface.paywall;
  if (location.contains('/settings')) return AppSurface.settings;
  if (RegExp(r'/event/[^/]+$').hasMatch(location)) {
    return AppSurface.eventDetail;
  }
  return AppSurface.eventList;
}

FeedbackCategory? _parseCategory(String? raw) => switch (raw) {
  'bug' => FeedbackCategory.bug,
  'widget_not_updating' => FeedbackCategory.widgetNotUpdating,
  'notification_missed' => FeedbackCategory.notificationMissed,
  'billing' => FeedbackCategory.billing,
  'feature_request' => FeedbackCategory.featureRequest,
  'other' => FeedbackCategory.other,
  _ => null,
};
