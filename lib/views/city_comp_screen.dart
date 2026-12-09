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


  Widget _buildJobCard(JobData job) {
    
    return SizedBox(
      width: 200,
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12, 
                vertical: 6
                ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(
                  job.job, 
                  style: const TextStyle(
                    fontWeight: FontWeight.bold
                      ),
                    ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location: ${job.location}'),
                      Text('Salary: ${job.salary}'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 200,
            child: Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12, 
                vertical: 6
                ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(
                  job.job, 
                  style: const TextStyle(
                    fontWeight: FontWeight.bold
                      ),
                    ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location: ${job.location}'),
                      Text('Salary: ${job.salary}'),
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
                              itemCount: matchedJobs.length,
                              itemBuilder: (context, index) {
                                return _buildJobCard(matchedJobs[index]);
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
