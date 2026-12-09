import '../models/job_data_model.dart';
import 'package:flutter/material.dart';
import '../presenters/city_comp_presenter.dart';

class CityCompScreen extends StatefulWidget {
  const CityCompScreen({super.key});

  @override
  State<CityCompScreen> createState() => _CityCompScreenState();
}

class _CityCompScreenState extends State<CityCompScreen> {
  final CityCompPresenter presenter = CityCompPresenter();

    String _searchJob = '';
    String _searchLocation = '';
    String _searchLocation2 = '';

  @override
  void initState() {
    super.initState();
    presenter.loadCsv();
  }


  Widget _buildJobCard(List<JobData> jobbing, int index1, int index2) {

    return Container(
      color: Colors.blueGrey,
        child: Row(
        children: [
          SizedBox(
            width: 200,
            height: 300,
            child: Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12, 
                vertical: 6
                ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(
                  jobbing[index1].job, 
                  style: const TextStyle(
                    fontWeight: FontWeight.bold
                      ),
                    ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location: ${jobbing[index1].location}'),
                      Text('Salary: ${jobbing[index1].salary}'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 200,
            height: 300,
            child: Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12, 
                vertical: 6
                ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(
                  jobbing[index2].job, 
                  style: const TextStyle(
                    fontWeight: FontWeight.bold
                      ),
                    ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location: ${jobbing[index2].location}'),
                      Text('Salary: ${jobbing[index2].salary}'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


    @override
    Widget build(BuildContext context) {
    final jobs = presenter.searchJobs(_searchLocation, _searchJob);
    final jobs2 = presenter.searchJobs(_searchLocation2, _searchJob);
    final matchedJobs = presenter.matchJobs(jobs,jobs2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Comparison'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 380, 
              child:  
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Add Job Title...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                        _searchJob = value;
                    });
                  },
                ),
            ),
            Row(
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
                          _searchLocation = value;
                        });
                      },
                    ),
                ),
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
                          _searchLocation2 = value;
                        });
                      },
                    ),
                ),  
              ]
            ),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 500,
                            width: 200,
                            child: matchedJobs.isEmpty
                            ? Center(
                              child: Text(_searchLocation.isEmpty
                              ? 'Enter a city.'
                              : 'No jobs found in "$_searchLocation".',
                              textAlign: TextAlign.center,
                              ),
                            )
                            : ListView.builder(
                              itemCount: (matchedJobs.length/2).toInt(),
                              itemBuilder: (context, index) {
                                final int index1 = index * 2;
                                final int index2 = index1 + 1;
                                return _buildJobCard(matchedJobs, index1, index2);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              
            ),
          
        );
      
    
  }
}
