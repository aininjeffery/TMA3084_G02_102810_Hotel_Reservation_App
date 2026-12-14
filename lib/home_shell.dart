import 'package:material_ui/material_ui.dart';

import 'ai_screen.dart';
import 'ai_service.dart';
import 'booking_form_page.dart';
import 'reservation_repository.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.email,
    required this.onLogout,
    required this.reservations,
    required this.ai,
  });

  final String email;
  final Future<void> Function() onLogout;
  final ReservationRepository reservations;
  final AiService ai;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          BookingFormPage(repository: widget.reservations),
          AiScreen(service: widget.ai),
          _AccountPage(email: widget.email, onLogout: widget.onLogout),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bed), label: 'Book'),
          NavigationDestination(icon: Icon(Icons.smart_toy), label: 'Ask AI'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}

class _AccountPage extends StatelessWidget {
  const _AccountPage({required this.email, required this.onLogout});

  final String email;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My account')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.email),
              title: Text(email),
              subtitle: const Text('Signed in'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
