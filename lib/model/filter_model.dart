class FilterModel {
  final String name;
  final List<double> matrix;
  final String ffmpegFilter;

  const FilterModel(this.name, this.matrix, this.ffmpegFilter);
}