import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/schedule.dart';
import '../widgets/loading_error_widget.dart';
import '../widgets/user_profile_button.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String? _error;
  ScheduleData? _schedule;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await ApiService().getSchedule();
      if (!mounted) return;
      setState(() {
        _schedule = data;
        _isLoading = false;
        _tabController?.dispose();
        _tabController = TabController(
          length: data.weeklySchedule.length,
          vsync: this,
          initialIndex: _getTodayIndex(data.weeklySchedule),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiService.errorMessage(e, 'Could not load schedule.');
        _isLoading = false;
      });
    }
  }

  int _getTodayIndex(List<DaySchedule> days) {
    final today = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ][DateTime.now().weekday - 1];
    final idx = days.indexWhere((d) => d.day.toLowerCase() == today.toLowerCase());
    return idx == -1 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Schedule — ${_schedule?.student['name'] ?? 'Student'}'),
        actions: const [UserProfileButton()],
        bottom: (_schedule != null && _tabController != null && _error == null && !_isLoading)
            ? TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: _schedule!.weeklySchedule
                    .map((d) => Tab(text: d.day.length >= 3 ? d.day.substring(0, 3) : d.day))
                    .toList(),
              )
            : null,
      ),
      body: LoadingErrorWidget(
        isLoading: _isLoading,
        error: _error,
        onRetry: _loadSchedule,
        child: _schedule == null || _tabController == null
            ? const Center(child: Text('No schedule data.'))
            : Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Colors.blue.shade50,
                    child: Text(
                      '${_schedule!.summary['total_subjects'] ?? 0} subjects · ${_schedule!.summary['total_units'] ?? 0} units · ${_schedule!.summary['school_year'] ?? ''} ${_schedule!.summary['semester'] ?? ''} Sem',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: _schedule!.weeklySchedule.map(_buildDayView).toList(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDayView(DaySchedule day) {
    if (day.classes.isEmpty) {
      return const Center(child: Text('No classes on this day.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: day.classes.length,
      itemBuilder: (ctx, i) {
        final c = day.classes[i];
        final code = (c['subject_code'] ?? '').toString();
        final avatarText = code.length >= 2 ? code.substring(0, 2) : code;
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(avatarText)),
            title: Text('${c['subject_name'] ?? c['subject_code'] ?? ''}'),
            subtitle: Text('${c['room'] ?? ''} · ${c['time_start'] ?? ''}-${c['time_end'] ?? ''}'),
            trailing: Text('${c['instructor'] ?? ''}'),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }
}
