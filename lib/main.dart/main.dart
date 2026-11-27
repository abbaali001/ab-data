
import 'package:flutter/material.dart';

void main() {
  runApp(const ABDataApp());
}

class ABDataApp extends StatelessWidget {
  const ABDataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AB Data',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF102B50),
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
        backgroundColor: const Color(0xFF102B50),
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
                color: const Color(0xFF102B50),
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
                    color: Colors.white,
                    child: InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${services[index][0]} coming soon',
                            ),
                          ),
                        );
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            services[index][1] as IconData,
                            size: 38,
                            color: const Color(0xFF102B50),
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
