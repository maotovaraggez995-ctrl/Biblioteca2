class Loan {
  final String id;
  final String bookId;
  final String bookTitle;
  final String bookCoverUrl;
  final DateTime loanDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final String status; // 'active', 'returned', 'overdue', 'requested'
  final int? renewalCount;

  Loan({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookCoverUrl,
    required this.loanDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.renewalCount,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'] ?? '',
      bookId: json['bookId'] ?? '',
      bookTitle: json['bookTitle'] ?? '',
      bookCoverUrl: json['bookCoverUrl'] ?? '',
      loanDate: DateTime.parse(json['loanDate'] ?? DateTime.now().toIso8601String()),
      dueDate: DateTime.parse(json['dueDate'] ?? DateTime.now().toIso8601String()),
      returnDate: json['returnDate'] != null 
          ? DateTime.parse(json['returnDate']) 
          : null,
      status: json['status'] ?? 'active',
      renewalCount: json['renewalCount'],
    );
  }

  // Calcular días restantes
  int get daysRemaining {
    final now = DateTime.now();
    return dueDate.difference(now).inDays;
  }

  // Verificar si está próximo a vencer (menos de 3 días)
  bool get isNearDueDate {
    return daysRemaining <= 3 && daysRemaining >= 0;
  }

  // Verificar si está vencido
  bool get isOverdue {
    return status == 'overdue' || (status == 'active' && daysRemaining < 0);
  }
}