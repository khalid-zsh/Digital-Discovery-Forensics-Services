/*
import 'package:ddfs/services/calendly_service.dart';
import 'package:flutter/material.dart';

class AvailableAppointmentsPage extends StatefulWidget {
  const AvailableAppointmentsPage({super.key});

  @override
  _AvailableAppointmentsPageState createState() => _AvailableAppointmentsPageState();
}

class _AvailableAppointmentsPageState extends State<AvailableAppointmentsPage> {
  final CalendarService _calendarService = CalendarService();
  late Future<List<dynamic>> _appointments;

  @override
  void initState() {
    super.initState();
    _appointments = _calendarService.fetchEventTypes(); // Fetch available appointments on load
  }

  // 📌 Function to schedule an event when the user clicks "Schedule"
  Future<void> _scheduleEvent(String eventTypeUri) async {
    try {
      await _calendarService.scheduleEvent(
        eventTypeUri: eventTypeUri,
        inviteeEmail: "eyeshotkhalid@gmail.com", // Replace with actual email
        inviteeName: "User-04", // Replace with actual name
        startTime: "2025-03-22T10:00:00.000Z", // Replace with user-selected time
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Event scheduled successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to schedule event: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Available Appointments"),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _appointments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator()); // 🔄 Show loading
          } else if (snapshot.hasError) {
            return Center(child: Text("❌ Error: ${snapshot.error}")); // 🛑 Show error
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("⚠️ No appointments available")); // 🚫 Show empty state
          }

          final appointments = snapshot.data!;
          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return Card(
                child: ListTile(
                  title: Text(appointment['name']),
                  subtitle: Text(appointment['scheduling_url']),
                  trailing: ElevatedButton(
                    child: Text("Schedule Now"),
                    onPressed: () => _scheduleEvent(appointment['uri']), // Schedule appointment
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
 */