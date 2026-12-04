import 'package:flutter/material.dart';

void main() {
  runApp(const EventlyApp());
}

class Event {
  String title;
  String description;
  String date;
  String category;

  Event({
    required this.title,
    required this.description,
    required this.date,
    required this.category,
  });
}

class EventlyApp extends StatefulWidget {
  const EventlyApp({super.key});

  @override
  State<EventlyApp> createState() => _EventlyAppState();
}

class _EventlyAppState extends State<EventlyApp> {
  ThemeMode themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      if (themeMode == ThemeMode.light) {
        themeMode = ThemeMode.dark;
      } else {
        themeMode = ThemeMode.light;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Evently',
      themeMode: themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF2FEFF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5669FF)),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101127),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5669FF),
          brightness: Brightness.dark,
        ),
      ),
      home: SplashScreen(toggleTheme: toggleTheme),
    );
  }
}

class SplashScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const SplashScreen({super.key, required this.toggleTheme});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OnboardingScreen(toggleTheme: widget.toggleTheme),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Evently',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: Color(0xFF5669FF),
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const OnboardingScreen({super.key, required this.toggleTheme});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int page = 0;

  final List<String> titles = [
    'Find Events That Inspire You',
    'Effortless Event Planning',
    'Connect with Friends & Share Moments',
  ];

  final List<String> texts = [
    'Dive into a world of events crafted to fit your unique interests.',
    'Take the hassle out of organizing events with our all-in-one planning tools.',
    'Make every event memorable by sharing the experience with others.',
  ];

  final List<IconData> icons = [Icons.search, Icons.edit_calendar, Icons.group];

  void next() {
    if (page == titles.length - 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => EventsScreen(toggleTheme: widget.toggleTheme),
        ),
      );
    } else {
      controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: const Icon(Icons.brightness_6),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: titles.length,
              onPageChanged: (value) {
                setState(() {
                  page = value;
                });
              },
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icons[index], size: 140, color: const Color(0xFF5669FF)),
                      const SizedBox(height: 32),
                      Text(
                        titles[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5669FF),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(texts[index], textAlign: TextAlign.center),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(titles.length, (index) {
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: page == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: page == index ? const Color(0xFF5669FF) : Colors.grey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                ElevatedButton(
                  onPressed: next,
                  child: Text(page == titles.length - 1 ? 'Start' : 'Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EventsScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const EventsScreen({super.key, required this.toggleTheme});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final List<Event> events = [
    Event(
      title: 'Birthday Party',
      description: 'Cake, music and friends at my place.',
      date: '21 Nov 2026',
      category: 'Birthday',
    ),
    Event(
      title: 'Team Meeting',
      description: 'Weekly meeting to plan the next sprint.',
      date: '25 Nov 2026',
      category: 'Meeting',
    ),
    Event(
      title: 'Art Exhibition',
      description: 'A new exhibition at the city museum.',
      date: '30 Nov 2026',
      category: 'Exhibition',
    ),
    Event(
      title: 'Football Match',
      description: 'Friendly match at the club.',
      date: '2 Dec 2026',
      category: 'Sport',
    ),
  ];

  Future<void> openDetails(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetailsScreen(event: events[index]),
      ),
    );
    if (result == 'deleted') {
      setState(() {
        events.removeAt(index);
      });
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Evently'),
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: const Icon(Icons.brightness_6),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return GestureDetector(
            onTap: () => openDetails(index),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF5669FF)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event, color: Color(0xFF5669FF)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('${event.category} - ${event.date}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class EventDetailsScreen extends StatefulWidget {
  final Event event;

  const EventDetailsScreen({super.key, required this.event});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  Future<void> edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditEventScreen(event: widget.event),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Event Details'),
        actions: [
          IconButton(onPressed: edit, icon: const Icon(Icons.edit)),
          IconButton(
            onPressed: () => Navigator.pop(context, 'deleted'),
            icon: const Icon(Icons.delete, color: Colors.red),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF5669FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.event, size: 80, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              event.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('${event.category} - ${event.date}'),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(event.description),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: edit,
                child: const Text('Edit Event'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditEventScreen extends StatefulWidget {
  final Event event;

  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController dateController;
  late String category;

  final List<String> categories = [
    'Birthday',
    'Meeting',
    'Exhibition',
    'Sport',
    'Book Club',
  ];

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.event.title);
    descriptionController = TextEditingController(text: widget.event.description);
    dateController = TextEditingController(text: widget.event.date);
    category = widget.event.category;
  }

  void save() {
    if (formKey.currentState!.validate()) {
      widget.event.title = titleController.text;
      widget.event.description = descriptionController.text;
      widget.event.date = dateController.text;
      widget.event.category = category;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Edit Event'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              Wrap(
                spacing: 8,
                children: categories.map((item) {
                  return ChoiceChip(
                    label: Text(item),
                    selected: category == item,
                    onSelected: (value) {
                      setState(() {
                        category = item;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: dateController,
                decoration: const InputDecoration(labelText: 'Date'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: save, child: const Text('Update Event')),
            ],
          ),
        ),
      ),
    );
  }
}
