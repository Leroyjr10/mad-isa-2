import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app/firebase_bootstrap.dart';
import '../data/event_repository.dart';
import '../data/sample_events.dart';
import '../models/campus_event.dart';
import '../models/event_registration.dart';
import '../services/auth_service.dart';

const Color _primaryBlue = Color(0xFF2563EB);
const Color _deepBlue = Color(0xFF1D4ED8);
const Color _softBlueBackground = Color(0xFFF4F8FF);
const Color _softBluePanel = Color(0xFFEAF1FF);
const Color _softBlueChip = Color(0xFFDBEAFE);
const Color _softBlueBorder = Color(0xFFD7E5FF);
const Color _mutedBlueText = Color(0xFF5B6B84);

class CampusEventsApp extends StatelessWidget {
  const CampusEventsApp({
    super.key,
    this.firebaseState = const FirebaseBootstrapState.unconfigured(),
  });

  final FirebaseBootstrapState firebaseState;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Event',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryBlue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: _softBlueBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: _softBlueBackground,
          foregroundColor: Color(0xFF0F172A),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: _softBlueChip,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _primaryBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _softBlueBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _softBlueBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _primaryBlue, width: 1.5),
          ),
        ),
      ),
      home: firebaseState.isReady
          ? const AuthGate()
          : LocalDemoEventsHomePage(firebaseState: firebaseState),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScaffold(
            label: 'Connecting to Firebase...',
          );
        }

        final User? user = snapshot.data;
        if (user == null) {
          return const AuthScreen();
        }

        return FirebaseEventsHomePage(user: user);
      },
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isRegisterMode = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 0,
              color: const Color(0xFFFCFDFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
                side: const BorderSide(color: _softBlueBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Campus Event',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isRegisterMode
                            ? 'Create a student account to register for events and manage reminders from any device.'
                            : 'Sign in with Firebase Auth to access live campus events from Firestore.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      if (_isRegisterMode) ...<Widget>[
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          border: OutlineInputBorder(),
                        ),
                        validator: (String? value) {
                          final String email = value?.trim() ?? '';
                          if (email.isEmpty || !email.contains('@')) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                        ),
                        validator: (String? value) {
                          final String password = value?.trim() ?? '';
                          if (password.length < 6) {
                            return 'Use at least 6 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
                          child: Text(
                            _isSubmitting
                                ? 'Please wait...'
                                : _isRegisterMode
                                    ? 'Create account'
                                    : 'Sign in',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: _isSubmitting
                              ? null
                              : () {
                                  setState(() {
                                    _isRegisterMode = !_isRegisterMode;
                                  });
                                },
                          child: Text(
                            _isRegisterMode
                                ? 'Already have an account? Sign in'
                                : 'Need an account? Register',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isRegisterMode) {
        await _authService.register(
          email: _emailController.text,
          password: _passwordController.text,
          displayName: _nameController.text,
        );
      } else {
        await _authService.signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context, _friendlyError(error));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

class FirebaseEventsHomePage extends StatefulWidget {
  const FirebaseEventsHomePage({required this.user, super.key});

  final User user;

  @override
  State<FirebaseEventsHomePage> createState() => _FirebaseEventsHomePageState();
}

class _FirebaseEventsHomePageState extends State<FirebaseEventsHomePage> {
  final EventRepository _eventRepository = EventRepository();
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CampusEvent>>(
      stream: _eventRepository.watchEvents(),
      builder: (
        BuildContext context,
        AsyncSnapshot<List<CampusEvent>> eventsSnapshot,
      ) {
        return StreamBuilder<Map<String, EventRegistration>>(
          stream: _eventRepository.watchRegistrations(widget.user.uid),
          builder: (
            BuildContext context,
            AsyncSnapshot<Map<String, EventRegistration>> registrationsSnapshot,
          ) {
            final List<CampusEvent> events =
                eventsSnapshot.data ?? <CampusEvent>[];
            final Map<String, EventRegistration> registrations =
                registrationsSnapshot.data ?? <String, EventRegistration>{};
            final Set<String> registeredEventIds = registrations.keys.toSet();
            final Set<String> reminderEventIds = registrations.values
                .where((EventRegistration record) => record.reminderEnabled)
                .map((EventRegistration record) => record.eventId)
                .toSet();
            final Map<String, int> reminderOffsetsByEventId = <String, int>{
              for (final MapEntry<String, EventRegistration> entry
                  in registrations.entries)
                if (entry.value.reminderEnabled)
                  entry.key: entry.value.reminderOffsetMinutes,
            };
            final List<CampusEvent> registeredEvents = events
                .where((CampusEvent event) =>
                    registeredEventIds.contains(event.id))
                .toList();

            return Scaffold(
              appBar: AppBar(
                title: const Text('Campus Event'),
                actions: <Widget>[
                  IconButton(
                    tooltip: 'Firebase setup',
                    onPressed: () => _showSetupSheet(context),
                    icon: const Icon(Icons.settings_suggest_outlined),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
              body: IndexedStack(
                index: _selectedIndex,
                children: <Widget>[
                  _DashboardTab(
                    events: events,
                    registeredEventIds: registeredEventIds,
                    reminderEventIds: reminderEventIds,
                    reminderOffsetsByEventId: reminderOffsetsByEventId,
                    onRegister: _toggleRegistration,
                    onReminder: _configureReminder,
                    onViewDetails: _showEventDetails,
                    notice: events.isEmpty
                        ? _FirestoreSeedCard(
                            onSeed: _seedEvents,
                          )
                        : _SignedInBanner(
                            displayName: widget.user.displayName,
                            email: widget.user.email,
                          ),
                  ),
                  _MyEventsTab(
                    events: registeredEvents,
                    reminderEventIds: reminderEventIds,
                    reminderOffsetsByEventId: reminderOffsetsByEventId,
                    onRegister: _toggleRegistration,
                    onReminder: _configureReminder,
                    onViewDetails: _showEventDetails,
                  ),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (int index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.event_available_outlined),
                    selectedIcon: Icon(Icons.event_available),
                    label: 'Events',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bookmark_outline),
                    selectedIcon: Icon(Icons.bookmark),
                    label: 'My Plan',
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _toggleRegistration(CampusEvent event) async {
    final Map<String, EventRegistration> registrations =
        await _eventRepository.watchRegistrations(widget.user.uid).first;
    final bool isRegistered = registrations.containsKey(event.id);

    try {
      await _eventRepository.toggleRegistration(
        uid: widget.user.uid,
        event: event,
        isRegistered: isRegistered,
      );
      if (!mounted) {
        return;
      }
      _showMessage(
        context,
        isRegistered
            ? 'Registration canceled for ${event.title}.'
            : 'You are registered for ${event.title}.',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context, _friendlyError(error));
    }
  }

  Future<void> _configureReminder(CampusEvent event) async {
    final Map<String, EventRegistration> registrations =
        await _eventRepository.watchRegistrations(widget.user.uid).first;
    if (!mounted) {
      return;
    }
    final EventRegistration? registration = registrations[event.id];
    if (registration == null) {
      _showMessage(
        context,
        'Register for ${event.title} before enabling reminders.',
      );
      return;
    }

    final int? nextReminderOffsetMinutes = await _pickReminderOffset(
      context,
      currentOffsetMinutes: registration.reminderOffsetMinutes,
      reminderEnabled: registration.reminderEnabled,
    );
    if (!mounted || nextReminderOffsetMinutes == null) {
      return;
    }

    final bool nextValue = nextReminderOffsetMinutes != _noReminderValue;
    final int offsetToStore = nextValue
        ? nextReminderOffsetMinutes
        : registration.reminderOffsetMinutes;
    try {
      await _eventRepository.setReminder(
        uid: widget.user.uid,
        eventId: event.id,
        enabled: nextValue,
        reminderOffsetMinutes: offsetToStore,
      );
      if (!mounted) {
        return;
      }
      _showMessage(
        context,
        nextValue
            ? 'Reminder set for ${event.title} ${_formatReminderOffsetLabel(offsetToStore).toLowerCase()}.'
            : 'Reminder removed for ${event.title}.',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context, _friendlyError(error));
    }
  }

  Future<void> _seedEvents() async {
    try {
      await _eventRepository.seedSampleEvents();
      if (!mounted) {
        return;
      }
      _showMessage(context, 'Sample events added to Firestore.');
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context, _friendlyError(error));
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
  }

  void _showEventDetails(CampusEvent event) {
    final Stream<Map<String, EventRegistration>> registrationsStream =
        _eventRepository.watchRegistrations(widget.user.uid);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StreamBuilder<Map<String, EventRegistration>>(
          stream: registrationsStream,
          builder: (
            BuildContext context,
            AsyncSnapshot<Map<String, EventRegistration>> snapshot,
          ) {
            final EventRegistration? registration = snapshot.data?[event.id];
            return EventDetailsSheet(
              event: event,
              isRegistered: registration != null,
              hasReminder: registration?.reminderEnabled ?? false,
              reminderLabel:
                  registration != null && registration.reminderEnabled
                      ? _formatReminderOffsetLabel(
                          registration.reminderOffsetMinutes,
                        )
                      : null,
              onRegister: () {
                Navigator.of(context).pop();
                _toggleRegistration(event);
              },
              onReminder: () {
                Navigator.of(context).pop();
                _configureReminder(event);
              },
            );
          },
        );
      },
    );
  }
}

class LocalDemoEventsHomePage extends StatefulWidget {
  const LocalDemoEventsHomePage({
    required this.firebaseState,
    super.key,
  });

  final FirebaseBootstrapState firebaseState;

  @override
  State<LocalDemoEventsHomePage> createState() =>
      _LocalDemoEventsHomePageState();
}

class _LocalDemoEventsHomePageState extends State<LocalDemoEventsHomePage> {
  int _selectedIndex = 0;
  final List<CampusEvent> _events = List<CampusEvent>.from(sampleEvents);
  final Set<String> _registeredEventIds = <String>{};
  final Map<String, int> _reminderOffsetsByEventId = <String, int>{};

  @override
  Widget build(BuildContext context) {
    final List<CampusEvent> registeredEvents = _events
        .where((CampusEvent event) => _registeredEventIds.contains(event.id))
        .toList();
    final Set<String> reminderEventIds = _reminderOffsetsByEventId.keys.toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Event'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Firebase setup',
            onPressed: () => _showSetupSheet(context),
            icon: const Icon(Icons.settings_suggest_outlined),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          _DashboardTab(
            events: _events,
            registeredEventIds: _registeredEventIds,
            reminderEventIds: reminderEventIds,
            reminderOffsetsByEventId: _reminderOffsetsByEventId,
            onRegister: _toggleRegistration,
            onReminder: _configureReminder,
            onViewDetails: _showEventDetails,
            notice: _DemoModeBanner(firebaseState: widget.firebaseState),
          ),
          _MyEventsTab(
            events: registeredEvents,
            reminderEventIds: reminderEventIds,
            reminderOffsetsByEventId: _reminderOffsetsByEventId,
            onRegister: _toggleRegistration,
            onReminder: _configureReminder,
            onViewDetails: _showEventDetails,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.event_available_outlined),
            selectedIcon: Icon(Icons.event_available),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'My Plan',
          ),
        ],
      ),
    );
  }

  void _toggleRegistration(CampusEvent event) {
    final bool isRegistered = _registeredEventIds.contains(event.id);

    setState(() {
      if (isRegistered) {
        _registeredEventIds.remove(event.id);
        _reminderOffsetsByEventId.remove(event.id);
      } else {
        _registeredEventIds.add(event.id);
      }
    });

    _showMessage(
      context,
      isRegistered
          ? 'Registration canceled for ${event.title}.'
          : 'You are registered for ${event.title}.',
    );
  }

  Future<void> _configureReminder(CampusEvent event) async {
    if (!_registeredEventIds.contains(event.id)) {
      _showMessage(
        context,
        'Register before enabling reminders.',
      );
      return;
    }

    final int currentOffsetMinutes = _reminderOffsetsByEventId[event.id] ?? 60;
    final bool hasReminder = _reminderOffsetsByEventId.containsKey(event.id);
    final int? nextReminderOffsetMinutes = await _pickReminderOffset(
      context,
      currentOffsetMinutes: currentOffsetMinutes,
      reminderEnabled: hasReminder,
    );
    if (!mounted || nextReminderOffsetMinutes == null) {
      return;
    }

    setState(() {
      if (nextReminderOffsetMinutes == _noReminderValue) {
        _reminderOffsetsByEventId.remove(event.id);
      } else {
        _reminderOffsetsByEventId[event.id] = nextReminderOffsetMinutes;
      }
    });

    final int? savedOffset = _reminderOffsetsByEventId[event.id];
    _showMessage(
      context,
      savedOffset == null
          ? 'Reminder removed for ${event.title}.'
          : 'Reminder set for ${event.title} ${_formatReminderOffsetLabel(savedOffset).toLowerCase()}.',
    );
  }

  void _showEventDetails(CampusEvent event) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return EventDetailsSheet(
          event: event,
          isRegistered: _registeredEventIds.contains(event.id),
          hasReminder: _reminderOffsetsByEventId.containsKey(event.id),
          reminderLabel: _reminderOffsetsByEventId.containsKey(event.id)
              ? _formatReminderOffsetLabel(
                  _reminderOffsetsByEventId[event.id]!,
                )
              : null,
          onRegister: () {
            Navigator.of(context).pop();
            _toggleRegistration(event);
          },
          onReminder: () {
            Navigator.of(context).pop();
            _configureReminder(event);
          },
        );
      },
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({
    required this.events,
    required this.registeredEventIds,
    required this.reminderEventIds,
    required this.reminderOffsetsByEventId,
    required this.onRegister,
    required this.onReminder,
    required this.onViewDetails,
    this.notice,
  });

  final List<CampusEvent> events;
  final Set<String> registeredEventIds;
  final Set<String> reminderEventIds;
  final Map<String, int> reminderOffsetsByEventId;
  final ValueChanged<CampusEvent> onRegister;
  final ValueChanged<CampusEvent> onReminder;
  final ValueChanged<CampusEvent> onViewDetails;
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final int registeredCount = registeredEventIds.length;
    final int reminderCount = reminderEventIds.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        if (notice != null) ...<Widget>[
          notice!,
          const SizedBox(height: 18),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: <Color>[
                _deepBlue,
                _primaryBlue,
                Color(0xFF60A5FA),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Upcoming campus events',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Track what is happening across your college, save your spot, and stay ahead of every event deadline.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  _MetricCard(label: 'Live events', value: '${events.length}'),
                  const SizedBox(width: 12),
                  _MetricCard(label: 'Registered', value: '$registeredCount'),
                  const SizedBox(width: 12),
                  _MetricCard(label: 'Reminders', value: '$reminderCount'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'This week',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (events.isEmpty)
          const _EmptyEventsState(
            title: 'No events in Firestore yet',
            body:
                'Add documents to the events collection or seed the sample data to populate the schedule.',
          )
        else
          for (final CampusEvent event in events)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: EventCard(
                event: event,
                isRegistered: registeredEventIds.contains(event.id),
                hasReminder: reminderEventIds.contains(event.id),
                reminderLabel: reminderOffsetsByEventId.containsKey(event.id)
                    ? _formatReminderOffsetLabel(
                        reminderOffsetsByEventId[event.id]!,
                      )
                    : null,
                onRegister: () => onRegister(event),
                onReminder: () => onReminder(event),
                onTap: () => onViewDetails(event),
              ),
            ),
      ],
    );
  }
}

class _MyEventsTab extends StatelessWidget {
  const _MyEventsTab({
    required this.events,
    required this.reminderEventIds,
    required this.reminderOffsetsByEventId,
    required this.onRegister,
    required this.onReminder,
    required this.onViewDetails,
  });

  final List<CampusEvent> events;
  final Set<String> reminderEventIds;
  final Map<String, int> reminderOffsetsByEventId;
  final ValueChanged<CampusEvent> onRegister;
  final ValueChanged<CampusEvent> onReminder;
  final ValueChanged<CampusEvent> onViewDetails;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const _EmptyEventsState(
        title: 'No registrations yet',
        body:
            'Register for an event from the Events tab to build your campus plan.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text(
          'My registered events',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Manage registrations and keep reminders enabled for the events you do not want to miss.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        for (final CampusEvent event in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: EventCard(
              event: event,
              isRegistered: true,
              hasReminder: reminderEventIds.contains(event.id),
              reminderLabel: reminderOffsetsByEventId.containsKey(event.id)
                  ? _formatReminderOffsetLabel(
                      reminderOffsetsByEventId[event.id]!,
                    )
                  : null,
              onRegister: () => onRegister(event),
              onReminder: () => onReminder(event),
              onTap: () => onViewDetails(event),
            ),
          ),
      ],
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.isRegistered,
    required this.hasReminder,
    required this.reminderLabel,
    required this.onRegister,
    required this.onReminder,
    required this.onTap,
    super.key,
  });

  final CampusEvent event;
  final bool isRegistered;
  final bool hasReminder;
  final String? reminderLabel;
  final VoidCallback onRegister;
  final VoidCallback onReminder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFFCFDFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: _softBlueBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _EventImageBanner(event: event),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: event.accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      event.category,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: _mutedBlueText,
                          ),
                    ),
                  ),
                  if (isRegistered)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _softBlueChip,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('Registered'),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                event.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _mutedBlueText,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 10,
                children: <Widget>[
                  _MetaLabel(
                    icon: Icons.schedule_outlined,
                    label: _formatEventDateTime(context, event.dateTime),
                  ),
                  _MetaLabel(
                    icon: Icons.location_on_outlined,
                    label: event.location,
                  ),
                  _MetaLabel(
                    icon: Icons.chair_outlined,
                    label: '${event.seatsLeft} seats left',
                  ),
                  if (hasReminder && reminderLabel != null)
                    _MetaLabel(
                      icon: Icons.notifications_active_outlined,
                      label: reminderLabel!,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton(
                      onPressed: onRegister,
                      child: Text(
                        isRegistered ? 'Cancel' : 'Register',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    onPressed: onReminder,
                    icon: Icon(
                      hasReminder
                          ? Icons.notifications_active
                          : Icons.notifications_outlined,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventImageBanner extends StatelessWidget {
  const _EventImageBanner({required this.event});

  final CampusEvent event;

  @override
  Widget build(BuildContext context) {
    final String? assetPath = _eventImageAsset(event.category);

    return Container(
      height: 170,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _softBlueBorder),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (assetPath != null)
            Image.asset(
              assetPath,
              fit: BoxFit.cover,
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    event.accentColor.withValues(alpha: 0.9),
                    _deepBlue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0.06),
                  Colors.black.withValues(alpha: 0.18),
                  Colors.black.withValues(alpha: 0.68),
                ],
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              child: Text(
                event.category,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  event.club,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EventDetailsSheet extends StatelessWidget {
  const EventDetailsSheet({
    required this.event,
    required this.isRegistered,
    required this.hasReminder,
    required this.reminderLabel,
    required this.onRegister,
    required this.onReminder,
    super.key,
  });

  final CampusEvent event;
  final bool isRegistered;
  final bool hasReminder;
  final String? reminderLabel;
  final VoidCallback onRegister;
  final VoidCallback onReminder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            event.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _DetailChip(icon: Icons.groups_2_outlined, label: event.club),
              _DetailChip(icon: Icons.place_outlined, label: event.location),
              _DetailChip(
                icon: Icons.confirmation_number_outlined,
                label: '${event.seatsLeft} seats left',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _formatEventDateTime(context, event.dateTime),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(
            event.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (hasReminder && reminderLabel != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'Reminder: $reminderLabel',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: onRegister,
                  child: Text(
                    isRegistered ? 'Cancel registration' : 'Register now',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReminder,
                  icon: Icon(
                    hasReminder
                        ? Icons.notifications_active
                        : Icons.notifications_outlined,
                  ),
                  label: Text(
                    hasReminder ? 'Edit reminder' : 'Set reminder',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DemoModeBanner extends StatelessWidget {
  const _DemoModeBanner({required this.firebaseState});

  final FirebaseBootstrapState firebaseState;

  @override
  Widget build(BuildContext context) {
    final bool failed =
        firebaseState.availability == FirebaseAvailability.failed;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: failed ? const Color(0xFFFEE2E2) : _softBluePanel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            failed ? 'Firebase failed to initialize' : 'Firebase demo mode',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            failed
                ? firebaseState.message ??
                    'The app fell back to local sample data so you can keep building the UI.'
                : 'The app is using local sample data because Firebase has not been configured yet.',
          ),
          const SizedBox(height: 12),
          Text(
            'Open the setup panel to configure Auth and Firestore, then replace lib/firebase_options.dart with the output from flutterfire configure.',
          ),
        ],
      ),
    );
  }
}

class _SignedInBanner extends StatelessWidget {
  const _SignedInBanner({
    required this.displayName,
    required this.email,
  });

  final String? displayName;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final String identity = (displayName != null && displayName!.isNotEmpty)
        ? displayName!
        : email ?? 'student';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _softBlueChip,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        'Signed in as $identity. Events and registrations now sync through Firebase Auth and Cloud Firestore.',
      ),
    );
  }
}

class _FirestoreSeedCard extends StatelessWidget {
  const _FirestoreSeedCard({required this.onSeed});

  final Future<void> Function() onSeed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Firestore is connected, but the events collection is empty.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You can add event documents manually in the Firebase Console or seed the sample campus schedule once.',
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onSeed,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Seed sample events'),
          ),
        ],
      ),
    );
  }
}

class _EmptyEventsState extends StatelessWidget {
  const _EmptyEventsState({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.event_busy_outlined,
              size: 56,
              color: _primaryBlue,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 18, color: const Color(0xFF475569)),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

String? _eventImageAsset(String category) {
  switch (category.toLowerCase()) {
    case 'technology':
      return 'assets/images/events/technology.jpg';
    case 'career':
      return 'assets/images/events/career.jpg';
    case 'community':
      return 'assets/images/events/community.jpg';
    case 'culture':
      return 'assets/images/events/culture.jpg';
    default:
      return null;
  }
}

String _formatEventDateTime(BuildContext context, DateTime dateTime) {
  final MaterialLocalizations localizations = MaterialLocalizations.of(context);
  final String date = localizations.formatMediumDate(dateTime);
  final String time = localizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(dateTime),
  );
  return '$date at $time';
}

const int _noReminderValue = -1;

const List<int> _reminderOffsetChoices = <int>[
  10,
  30,
  60,
  180,
  1440,
];

String _formatReminderOffsetLabel(int minutes) {
  if (minutes == 10) {
    return '10 minutes before';
  }
  if (minutes == 30) {
    return '30 minutes before';
  }
  if (minutes == 60) {
    return '1 hour before';
  }
  if (minutes == 180) {
    return '3 hours before';
  }
  if (minutes == 1440) {
    return '1 day before';
  }
  return '$minutes minutes before';
}

Future<int?> _pickReminderOffset(
  BuildContext context, {
  required int currentOffsetMinutes,
  required bool reminderEnabled,
}) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext context) {
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            Text(
              'Choose reminder time',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Pick when you want to be reminded before the event starts.',
            ),
            const SizedBox(height: 18),
            for (final int offset in _reminderOffsetChoices)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                leading: Icon(
                  reminderEnabled && currentOffsetMinutes == offset
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(_formatReminderOffsetLabel(offset)),
                onTap: () => Navigator.of(context).pop(offset),
              ),
            if (reminderEnabled) ...<Widget>[
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                leading: const Icon(Icons.notifications_off_outlined),
                title: const Text('Turn off reminder'),
                onTap: () => Navigator.of(context).pop(_noReminderValue),
              ),
            ],
          ],
        ),
      );
    },
  );
}

void _showSetupSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const <Widget>[
            Text(
              'Firebase setup steps',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 12),
            Text('1. Create a Firebase project in the Firebase Console.'),
            SizedBox(height: 6),
            Text(
                '2. Enable Email/Password under Authentication > Sign-in method.'),
            SizedBox(height: 6),
            Text(
                '3. Create a Cloud Firestore database in test mode for development.'),
            SizedBox(height: 6),
            Text(
                '4. Install the Firebase CLI and sign in with `firebase login`.'),
            SizedBox(height: 6),
            Text(
                '5. Install FlutterFire CLI with `dart pub global activate flutterfire_cli`.'),
            SizedBox(height: 6),
            Text(
              '6. Run `flutterfire configure --project YOUR_PROJECT_ID --platforms=android,ios,macos,web` from this folder.',
            ),
            SizedBox(height: 6),
            Text(
              '7. Replace the placeholder values in lib/firebase_options.dart with the generated file output.',
            ),
            SizedBox(height: 6),
            Text(
              '8. Deploy firestore.rules after reviewing the starter security policy in this repo.',
            ),
          ],
        ),
      );
    },
  );
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _friendlyError(Object error) {
  if (error is FirebaseAuthException) {
    return error.message ?? error.code;
  }
  if (error is FirebaseException) {
    return error.message ?? error.code;
  }
  return error.toString();
}
