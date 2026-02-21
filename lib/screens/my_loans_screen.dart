import 'package:flutter/material.dart';
import '../../config/colors.dart';
import '../../models/loan.dart';
import '../../services/loan_service.dart';
import './book_detail_screen.dart';

class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  final _loanService = LoanService();
  List<Loan> _loans = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0: Activos, 1: Historial

  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    setState(() => _isLoading = true);
    final loans = await _loanService.getUserLoans();
    setState(() {
      _loans = loans;
      _isLoading = false;
    });
  }

  List<Loan> get _activeLoans {
    return _loans.where((loan) => 
      loan.status == 'active' || loan.status == 'requested'
    ).toList();
  }

  List<Loan> get _loanHistory {
    return _loans.where((loan) => 
      loan.status == 'returned' || loan.status == 'overdue'
    ).toList();
  }

  Future<void> _renewLoan(String loanId) async {
    final result = await _loanService.renewLoan(loanId);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['success'] 
              ? AppColors.success 
              : AppColors.error,
        ),
      );
      
      if (result['success']) {
        _loadLoans(); // Recargar la lista
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Préstamos'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          tabs: const [
            Tab(text: 'Activos'),
            Tab(text: 'Historial'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          onTap: (index) {
            setState(() {
              _selectedTab = index;
            });
          },
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryBlue,
              ),
            )
          : _selectedTab == 0
              ? _buildLoansList(_activeLoans, isActive: true)
              : _buildLoansList(_loanHistory, isActive: false),
    );
  }

  Widget _buildLoansList(List<Loan> loans, {required bool isActive}) {
    if (loans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? Icons.menu_book : Icons.history,
              size: 80,
              color: AppColors.grey.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              isActive
                  ? 'No tienes préstamos activos'
                  : 'No hay historial de préstamos',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isActive
                  ? '¡Explora la biblioteca y solicita tu primer préstamo!'
                  : 'Los libros que devuelvas aparecerán aquí',
              style: TextStyle(
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Explorar libros'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              // TODO: Navegar al detalle del libro
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Portada del libro
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 60,
                      height: 80,
                      color: AppColors.lightBlue.withOpacity(0.2),
                      child: loan.bookCoverUrl.isNotEmpty
                          ? Image.network(
                              loan.bookCoverUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.book,
                                  color: AppColors.primaryBlue.withOpacity(0.3),
                                );
                              },
                            )
                          : Icon(
                              Icons.book,
                              color: AppColors.primaryBlue.withOpacity(0.3),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Información del préstamo
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loan.bookTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkBlue,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        if (isActive) ...[
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: loan.isOverdue
                                    ? AppColors.error
                                    : loan.isNearDueDate
                                        ? AppColors.warning
                                        : AppColors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Vence: ${_formatDate(loan.dueDate)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: loan.isOverdue
                                      ? AppColors.error
                                      : loan.isNearDueDate
                                          ? AppColors.warning
                                          : AppColors.grey,
                                  fontWeight: loan.isOverdue || loan.isNearDueDate
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          if (loan.renewalCount != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'Renovaciones: ${loan.renewalCount}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey,
                                ),
                              ),
                            ),
                        ] else ...[
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: AppColors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Préstamo: ${_formatDate(loan.loanDate)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                          if (loan.returnDate != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Devuelto: ${_formatDate(loan.returnDate!)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  // Estado y acciones
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(loan.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusText(loan.status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isActive && !loan.isOverdue)
                        TextButton(
                          onPressed: () => _renewLoan(loan.id),
                          child: const Text('Renovar'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return AppColors.success;
      case 'requested':
        return AppColors.warning;
      case 'overdue':
        return AppColors.error;
      case 'returned':
        return AppColors.grey;
      default:
        return AppColors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'active':
        return 'ACTIVO';
      case 'requested':
        return 'SOLICITADO';
      case 'overdue':
        return 'VENCIDO';
      case 'returned':
        return 'DEVUELTO';
      default:
        return status.toUpperCase();
    }
  }
}