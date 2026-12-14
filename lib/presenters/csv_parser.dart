// ignore: unused_import
import '../models/job_data_model.dart';
import 'package:csv/csv.dart';

class CsvParser {

List<List<dynamic>> parseCsv(String csvString) {
  return const CsvDecoder().convert(csvString);
}
}