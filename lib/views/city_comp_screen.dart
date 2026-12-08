import 'package:flutter/material.dart';
import '../presenters/city_comp_presenter.dart';

class CityCompScreen extends StatefulWidget {
  const CityCompScreen({super.key});

  @override
  State<CityCompScreen> createState() => _CityCompScreenState();
}

class _CityCompScreenState extends State<CityCompScreen> {
  final CityCompPresenter presenter = CityCompPresenter();

  
    @override
    Widget build(BuildContext context) {
      final jobData = presenter.loadCsv();

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Comparison'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 200, 
                      child:  
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'Add Cities...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              presenter.filterByCity(value);
                            });
                          },
                        ),
                    ),
                    Text("{jobData[0].company}"),
                    Text("{jobData[0].job}"),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 200, 
                      child:  
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'Add Cities...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              presenter.filterByCity(value);
                            });
                          },
                        ),
                    ),
                    Text("{jobData[1].company}"),
                    Text("{jobData[1].job}"),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
