import '../models/campus_event.dart';

final List<CampusEvent> sampleEvents = <CampusEvent>[
  CampusEvent(
    id: 'tech-summit',
    title: 'Tech Summit 2026',
    club: 'Coding Club',
    category: 'Technology',
    location: 'Innovation Hall',
    description:
        'A full-day showcase of student projects, startup talks, and AI demos from campus builders.',
    dateTime: DateTime(2026, 3, 24, 10, 0),
    capacity: 240,
    registeredCount: 182,
    accentColorValue: 0xFF0F766E,
  ),
  CampusEvent(
    id: 'spring-fest',
    title: 'Spring Cultural Night',
    club: 'Arts Council',
    category: 'Culture',
    location: 'Open Air Theatre',
    description:
        'Music, dance, food stalls, and club performances in a campus-wide celebration under the lights.',
    dateTime: DateTime(2026, 3, 26, 18, 30),
    capacity: 500,
    registeredCount: 417,
    accentColorValue: 0xFFF59E0B,
  ),
  CampusEvent(
    id: 'career-lab',
    title: 'Career Lab: Resume and Mock Interviews',
    club: 'Placement Cell',
    category: 'Career',
    location: 'Library Seminar Room',
    description:
        'Bring your resume, meet alumni reviewers, and practice interview rounds with hiring mentors.',
    dateTime: DateTime(2026, 3, 28, 14, 0),
    capacity: 120,
    registeredCount: 76,
    accentColorValue: 0xFF2563EB,
  ),
  CampusEvent(
    id: 'green-drive',
    title: 'Campus Green Drive',
    club: 'Eco Society',
    category: 'Community',
    location: 'North Lawn',
    description:
        'Volunteer for a morning of tree planting, campus cleanup, and sustainability workshops.',
    dateTime: DateTime(2026, 3, 30, 8, 30),
    capacity: 90,
    registeredCount: 48,
    accentColorValue: 0xFF16A34A,
  ),
];
