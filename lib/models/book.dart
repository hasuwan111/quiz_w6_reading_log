/// One book in the reading log.
class Book {
  Book(this.title, this.pages);

  final String title;
  final int pages;
  bool finished = false;
}
