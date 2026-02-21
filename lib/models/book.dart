class Book {
  final String id;
  final String title;
  final String author;
  final String? publisher;
  final String? isbn;
  final String? description;
  final String? coverUrl;
  final List<String> categories;
  final int publicationYear;
  final int pages;
  final bool available;
  final int availableCopies;
  final String location; // Ej: "Estante A3"
  final double? rating;
  final int? timesBorrowed;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.publisher,
    this.isbn,
    this.description,
    this.coverUrl,
    this.categories = const [],
    required this.publicationYear,
    this.pages = 0,
    required this.available,
    this.availableCopies = 0,
    required this.location,
    this.rating,
    this.timesBorrowed,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      publisher: json['publisher'],
      isbn: json['isbn'],
      description: json['description'],
      coverUrl: json['coverUrl'],
      categories: List<String>.from(json['categories'] ?? []),
      publicationYear: json['publicationYear'] ?? 0,
      pages: json['pages'] ?? 0,
      available: json['available'] ?? false,
      availableCopies: json['availableCopies'] ?? 0,
      location: json['location'] ?? '',
      rating: json['rating']?.toDouble(),
      timesBorrowed: json['timesBorrowed'],
    );
  }

  // Datos de ejemplo para desarrollo
  static List<Book> getSampleBooks() {
    return [
      Book(
        id: '1',
        title: 'Cien años de soledad',
        author: 'Gabriel García Márquez',
        publisher: 'Diana',
        isbn: '978-0307474728',
        description: 'La historia de la familia Buendía en el pueblo ficticio de Macondo.',
        coverUrl: 'https://covers.openlibrary.org/b/id/8231856-L.jpg',
        categories: ['Novela', 'Realismo mágico'],
        publicationYear: 1967,
        pages: 496,
        available: true,
        availableCopies: 3,
        location: 'Estante A1',
        rating: 4.8,
        timesBorrowed: 1245,
      ),
      Book(
        id: '2',
        title: '1984',
        author: 'George Orwell',
        publisher: 'Debolsillo',
        isbn: '978-8497593065',
        description: 'Una novela de ciencia ficción distópica sobre un régimen totalitario.',
        coverUrl: 'https://covers.openlibrary.org/b/id/7222246-L.jpg',
        categories: ['Ciencia ficción', 'Distopía'],
        publicationYear: 1949,
        pages: 368,
        available: true,
        availableCopies: 2,
        location: 'Estante B2',
        rating: 4.7,
        timesBorrowed: 2341,
      ),
      Book(
        id: '3',
        title: 'El Principito',
        author: 'Antoine de Saint-Exupéry',
        publisher: 'Salamandra',
        isbn: '978-8478884956',
        description: 'Un piloto perdido en el desierto se encuentra con un pequeño príncipe.',
        coverUrl: 'https://covers.openlibrary.org/b/id/7894561-L.jpg',
        categories: ['Infantil', 'Fábula'],
        publicationYear: 1943,
        pages: 96,
        available: false,
        availableCopies: 0,
        location: 'Estante C3',
        rating: 4.9,
        timesBorrowed: 3567,
      ),
      Book(
        id: '4',
        title: 'El Hobbit',
        author: 'J.R.R. Tolkien',
        publisher: 'Minotauro',
        isbn: '978-8445071401',
        description: 'Bilbo Bolsón emprende una aventura con un grupo de enanos.',
        coverUrl: 'https://covers.openlibrary.org/b/id/6979861-L.jpg',
        categories: ['Fantasía', 'Aventura'],
        publicationYear: 1937,
        pages: 310,
        available: true,
        availableCopies: 4,
        location: 'Estante D4',
        rating: 4.8,
        timesBorrowed: 1892,
      ),
    ];
  }
}