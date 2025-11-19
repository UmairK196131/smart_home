import 'package:flutter/material.dart';

void main() => runApp(SmartHomeApp());

class SmartHomeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home Dashboard',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Color(0xFFF6F7FB),
        cardTheme: CardThemeData(
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textTheme: TextTheme(
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 14),
        ),
      ),
      home: DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

enum DeviceType { Light, Fan, AC, Camera }

class Device {
  String name;
  DeviceType type;
  String room;
  bool isOn;
  double level; // brightness or speed (0-100)

  Device({
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.level = 50.0,
  });

  String get statusText => isOn ? 'ON' : 'OFF';
}

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Device> devices = [
    Device(name: 'Living Room Light', type: DeviceType.Light, room: 'Living Room', isOn: true, level: 80),
    Device(name: 'Bedroom Fan', type: DeviceType.Fan, room: 'Bedroom', isOn: false, level: 30),
    Device(name: 'AC - Guest Room', type: DeviceType.AC, room: 'Guest Room', isOn: false, level: 22),
    Device(name: 'Front Door Cam', type: DeviceType.Camera, room: 'Entrance', isOn: true),
  ];

  void _addDevice(Device d) {
    setState(() => devices.add(d));
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final crossAxisCount = mq.size.width > 600 ? 3 : (mq.size.width > 400 ? 2 : 1);

    return Scaffold(
      appBar: AppBar(
        title: Text('Smart Home Dashboard'),
        leading: IconButton(icon: Icon(Icons.menu), onPressed: () {}),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Devices', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemCount: devices.length,
                itemBuilder: (context, idx) {
                  return DeviceCard(
                    device: devices[idx],
                    onToggle: (val) => setState(() => devices[idx].isOn = val),
                    onUpdateLevel: (val) => setState(() => devices[idx].level = val),
                    onOpenDetails: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeviceDetailsScreen(
                          device: devices[idx],
                          onChanged: (d) => setState(() {}),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => showDialog(
          context: context,
          builder: (_) => AddDeviceDialog(onAdd: _addDevice),
        ),
      ),
    );
  }
}

class DeviceCard extends StatefulWidget {
  final Device device;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onUpdateLevel;
  final VoidCallback onOpenDetails;

  DeviceCard({required this.device, required this.onToggle, required this.onUpdateLevel, required this.onOpenDetails});

  @override
  _DeviceCardState createState() => _DeviceCardState();
}

class _DeviceCardState extends State<DeviceCard> with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: Duration(milliseconds: 120));
    _anim.addListener(() => setState(() => _scale = 1.0 - (_anim.value * 0.04)));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  IconData _iconFor(DeviceType t) {
    switch (t) {
      case DeviceType.Light:
        return Icons.lightbulb_outline;
      case DeviceType.Fan:
        return Icons.toys; // fan-like icon
      case DeviceType.AC:
        return Icons.ac_unit;
      case DeviceType.Camera:
        return Icons.videocam;
    }
  }

  Color _accentFor(DeviceType t) {
    switch (t) {
      case DeviceType.Light:
        return Colors.amber.shade700;
      case DeviceType.Fan:
        return Colors.teal;
      case DeviceType.AC:
        return Colors.blueGrey;
      case DeviceType.Camera:
        return Colors.deepPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;
    return Transform.scale(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _anim.forward(),
        onTapUp: (_) => _anim.reverse(),
        onTapCancel: () => _anim.reverse(),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: widget.onOpenDetails,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: _accentFor(d.type).withOpacity(0.15),
                            child: Icon(_iconFor(d.type), color: _accentFor(d.type)),
                          ),
                          SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.name, style: Theme.of(context).textTheme.titleLarge),
                              SizedBox(height: 4),
                              Text(d.room, style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ],
                      ),
                      Switch(value: d.isOn, onChanged: (v) => widget.onToggle(v)),
                    ],
                  ),
                  Spacer(),
                  if (d.type == DeviceType.Light || d.type == DeviceType.Fan)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${d.type == DeviceType.Light ? 'Brightness' : 'Speed'}: ${d.level.round()}'),
                        Slider(value: d.level, min: 0, max: 100, onChanged: (v) => widget.onUpdateLevel(v)),
                      ],
                    ),
                  SizedBox(height: 6),
                  Text('Status: ${d.statusText}'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DeviceDetailsScreen extends StatefulWidget {
  final Device device;
  final ValueChanged<Device> onChanged;
  DeviceDetailsScreen({required this.device, required this.onChanged});

  @override
  _DeviceDetailsScreenState createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  late Device d;

  @override
  void initState() {
    super.initState();
    d = widget.device;
  }

  Widget _largeIcon() {
    switch (d.type) {
      case DeviceType.Light:
        return Icon(Icons.lightbulb_outline, size: 120);
      case DeviceType.Fan:
        return Icon(Icons.toys, size: 120);
      case DeviceType.AC:
        return Icon(Icons.ac_unit, size: 120);
      case DeviceType.Camera:
        return Icon(Icons.videocam, size: 120);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
        leading: BackButton(onPressed: () {
          widget.onChanged(d);
          Navigator.pop(context);
        }),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(child: _largeIcon()),
            SizedBox(height: 18),
            Text('Room: ${d.room}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('Status: ${d.statusText}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            if (d.type == DeviceType.Light || d.type == DeviceType.Fan)
              Column(
                children: [
                  Text('${d.type == DeviceType.Light ? 'Brightness' : 'Speed'}: ${d.level.round()}'),
                  Slider(value: d.level, min: 0, max: 100, onChanged: (v) => setState(() => d.level = v)),
                ],
              ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(d.isOn ? Icons.power_settings_new : Icons.power_off),
              label: Text(d.isOn ? 'Turn OFF' : 'Turn ON'),
              onPressed: () => setState(() => d.isOn = !d.isOn),
            ),
          ],
        ),
      ),
    );
  }
}

class AddDeviceDialog extends StatefulWidget {
  final ValueChanged<Device> onAdd;
  AddDeviceDialog({required this.onAdd});

  @override
  _AddDeviceDialogState createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<AddDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _room = '';
  DeviceType _type = DeviceType.Light;
  bool _isOn = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add New Device'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Device name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                onSaved: (v) => _name = v!.trim(),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Room name'),
                onSaved: (v) => _room = v?.trim() ?? '',
              ),
              DropdownButtonFormField<DeviceType>(
                value: _type,
                items: DeviceType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.toString().split('.').last)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v ?? DeviceType.Light),
                decoration: InputDecoration(labelText: 'Device type'),
              ),
              SwitchListTile(title: Text('Start as ON'), value: _isOn, onChanged: (v) => setState(() => _isOn = v)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
        ElevatedButton(
          child: Text('Add'),
          onPressed: () {
            if (_formKey.currentState != null && _formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              final device = Device(name: _name, type: _type, room: _room.isEmpty ? 'Unknown' : _room, isOn: _isOn);
              widget.onAdd(device);
              Navigator.pop(context);
            }
          },
        )
      ],
    );
  }
}
