
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() {
  runApp(const ABDataApp());
}

const Color navy = Color(0xFF102B50);
const String apiUrl = 'https://ab-data.onrender.com';

class ABDataApp extends StatelessWidget {
  const ABDataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AB Data',
      theme: ThemeData(
        colorSchemeSeed: navy,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      ['Buy Data', Icons.wifi],
      ['Airtime', Icons.phone_android],
      ['Wallet', Icons.account_balance_wallet],
      ['Cable TV', Icons.tv],
      ['Electricity', Icons.bolt],
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('AB Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Available Balance',
                      style: TextStyle(color: Colors.white)),
                  SizedBox(height: 10),
                  Text('₦0.00',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      )),
                  SizedBox(height: 15),
                  Text('Welcome to AB Data',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text('Our Services',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 15),
            Expanded(
              child: GridView.builder(
                itemCount: services.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                ),
                itemBuilder: (context, index) {
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (index == 0) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DataPage(),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${services[index][0]} coming soon',
                              ),
                            ),
                          );
                        }
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            services[index][1] as IconData,
                            size: 38,
                            color: navy,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            services[index][0] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  String network = 'mtn';
  List<dynamic> plans = [];
  String? selectedPlan;
  bool loading = false;
  String? errorMessage;

  final networks = {
    'mtn': 'MTN',
    'glo': 'Glo',
    'airtel': 'Airtel',
    't2mobile': 'T2mobile',
    'smile': 'Smile',
  };

  @override
  void initState() {
    super.initState();
    loadPlans();
  }

  Future<void> loadPlans() async {
    setState(() {
      loading = true;
      errorMessage = null;
      plans = [];
      selectedPlan = null;
    });

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 30);

    try {
      final uri = Uri.parse(
        '$apiUrl/api/vtu/data-plans?network=$network',
      );

      final request = await client.getUrl(uri);
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/json',
      );

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final result = jsonDecode(body);
      final data = result['data'];

      if (data is! List) {
        throw Exception('Invalid data returned by server');
      }

      if (!mounted) return;

      setState(() {
        plans = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = 'Unable to load data plans. Please try again.';
      });
    } finally {
      client.close(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('Buy Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Network',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: network,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Network Provider',
              ),
              items: networks.entries.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    network = value;
                  });
                  loadPlans();
                }
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'Available Data Plans',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(errorMessage!),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: loadPlans,
                                child: const Text('Try Again'),
                              ),
                            ],
                          ),
                        )
                      : plans.isEmpty
                          ? const Center(
                              child: Text('No data plans available'),
                            )
                          : ListView.builder(
                              itemCount: plans.length,
                              itemBuilder: (context, index) {
                                final plan = plans[index];
                                final code =
                                    plan['variation_code'].toString();
                                final amount = plan['amount'];

                                return Card(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.wifi,
                                      color: navy,
                                    ),
                                    title: Text(plan['name'].toString()),
                                    subtitle: Text('₦$amount'),
                                    trailing: Radio<String>(
                                      value: code,
                                      groupValue: selectedPlan,
                                      onChanged: (value) {
                                        setState(() {
                                          selectedPlan = value;
                                        });
                                      },
                                    ),
                                    onTap: () {
                                      setState(() {
                                        selectedPlan = code;
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: selectedPlan == null
                    ? null
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Data purchase will be enabled after payment setup.',
                            ),
                          ),
                        );
                      },
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
