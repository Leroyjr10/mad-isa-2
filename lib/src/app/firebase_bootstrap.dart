import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';

enum FirebaseAvailability {
  ready,
  unconfigured,
  failed,
}

class FirebaseBootstrapState {
  const FirebaseBootstrapState(this.availability, {this.message});

  const FirebaseBootstrapState.ready()
      : availability = FirebaseAvailability.ready,
        message = null;

  const FirebaseBootstrapState.unconfigured([this.message])
      : availability = FirebaseAvailability.unconfigured;

  const FirebaseBootstrapState.failed(this.message)
      : availability = FirebaseAvailability.failed;

  final FirebaseAvailability availability;
  final String? message;

  bool get isReady => availability == FirebaseAvailability.ready;
}

class FirebaseBootstrap {
  static Future<FirebaseBootstrapState> initialize() async {
    final FirebaseOptions? options = DefaultFirebaseOptions.maybeCurrentPlatform;
    if (options == null) {
      return const FirebaseBootstrapState.unconfigured(
        'Firebase is not set up for this platform yet.',
      );
    }

    if (!DefaultFirebaseOptions.isConfigured) {
      return const FirebaseBootstrapState.unconfigured(
        'Firebase options are still placeholders.',
      );
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
      return const FirebaseBootstrapState.ready();
    } catch (error) {
      return FirebaseBootstrapState.failed(error.toString());
    }
  }
}
