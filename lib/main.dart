import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Control de Aforo | Ferry Cozumel',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const AforoControlScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AforoControlScreen extends StatefulWidget {
  const AforoControlScreen({super.key});

  @override
  State<AforoControlScreen> createState() => _AforoControlScreenState();
}

class _AforoControlScreenState extends State<AforoControlScreen> {
  final TextEditingController _capacityController = TextEditingController();
  final FocusNode _capacityFocusNode = FocusNode();

  int _capacity = 0;
  int _currentAforo = 0;
  List<String> _eventHistory = [];
  bool _isCapacityLocked = false;

  void _setCapacity() {
    final int? capacity = int.tryParse(_capacityController.text);
    if (capacity != null && capacity > 0) {
      setState(() {
        _capacity = capacity;
        _currentAforo = 0;
        _eventHistory.clear();
        _isCapacityLocked = true;
      });
    }
    _capacityFocusNode.unfocus();
  }

  void _updateAforo(int change) {
    setState(() {
      final newAforo = _currentAforo + change;
      if (newAforo >= 0 && newAforo <= _capacity) {
        _currentAforo = newAforo;
        _eventHistory.add(
            '${change > 0 ? 'Entraron' : 'Salieron'} ${change.abs()} → Aforo: $_currentAforo/$_capacity');
        if (_currentAforo == _capacity) {
          _isCapacityLocked = false;
        }
      }
    });
  }

  void _resetAforo() {
    setState(() {
      _currentAforo = 0;
      _eventHistory.add('Reinicio → Aforo: $_currentAforo/$_capacity');
      _isCapacityLocked = false;
    });
  }

  Color _getSemaforoColor() {
    final double percentage = _capacity > 0 ? _currentAforo / _capacity : 0;
    if (percentage >= 0.9) {
      return Colors.red;
    } else if (percentage >= 0.6) {
      return Colors.yellow;
    } else {
      return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: const Text('Sistema de Control de Aforo | Ferry Cozumel'),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/14/fd/0d/68/disfruta-de-los-colores.jpg?w=900&h=500&s=1',
                      height: screenHeight * 0.2,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _capacityController,
                          focusNode: _capacityFocusNode,
                          keyboardType: TextInputType.number,
                          enabled: !_isCapacityLocked,
                          decoration: InputDecoration(
                            labelText: 'Capacidad máxima',
                            border: const OutlineInputBorder(),
                            filled: _isCapacityLocked,
                            fillColor: _isCapacityLocked
                                ? Colors.grey[200]
                                : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _isCapacityLocked ? null : _setCapacity,
                        child: const Text('Aplicar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aforo: $_currentAforo / $_capacity'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: _capacity > 0 ? _currentAforo / _capacity : 0,
                        backgroundColor: Colors.grey[300],
                        color: _getSemaforoColor(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: screenWidth * 0.05,
                                height: screenWidth * 0.05,
                                decoration: BoxDecoration(
                                  color: _capacity > 0 &&
                                          _currentAforo / _capacity >= 0.9
                                      ? Colors.red
                                      : Colors.grey[300],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: screenWidth * 0.05,
                                height: screenWidth * 0.05,
                                decoration: BoxDecoration(
                                  color: _capacity > 0 &&
                                          _currentAforo / _capacity >= 0.6 &&
                                          _currentAforo / _capacity < 0.9
                                      ? Colors.yellow
                                      : Colors.grey[300],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: screenWidth * 0.05,
                                height: screenWidth * 0.05,
                                decoration: BoxDecoration(
                                  color: _capacity > 0 &&
                                          _currentAforo / _capacity < 0.6
                                      ? Colors.green
                                      : Colors.grey[300],
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Center(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton(
                            onPressed: () => _updateAforo(1),
                            child: const Text('+1')),
                        ElevatedButton(
                            onPressed: () => _updateAforo(2),
                            child: const Text('+2')),
                        ElevatedButton(
                            onPressed: () => _updateAforo(5),
                            child: const Text('+5')),
                        ElevatedButton(
                            onPressed: () => _updateAforo(-1),
                            child: const Text('−1')),
                        ElevatedButton(
                            onPressed: () => _updateAforo(-5),
                            child: const Text('−5')),
                        ElevatedButton.icon(
                          onPressed: _resetAforo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Reiniciar'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: screenHeight * 0.3,
                    child: ListView.builder(
                      itemCount: _eventHistory.length,
                      itemBuilder: (context, index) {
                        final reversedHistory = _eventHistory.reversed.toList();
                        final event = reversedHistory[index];
                        final isEntry = event.startsWith('Entraron');
                        final isExit = event.startsWith('Salieron');
                        final isReset = event.startsWith('Reinicio');
                  
                        return Column(
                          children: [
                            ListTile(
                              leading: Icon(
                                isEntry
                                    ? Icons.arrow_upward
                                    : isExit
                                        ? Icons.arrow_downward
                                        : Icons.restart_alt,
                                color: isEntry
                                    ? Colors.green
                                    : isExit
                                        ? Colors.red
                                        : Colors.blue,
                              ),
                              title: Text(
                                event,
                                style: TextStyle(
                                  color: isEntry
                                      ? Colors.green[800]
                                      : isExit
                                          ? Colors.red[800]
                                          : Colors.blue[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              tileColor: Colors.grey[100],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const Divider(),
                          ],
                        );
                      },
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