import 'package:flutter/material.dart';
import '../../config/colors.dart';
import '../../models/book.dart';
import '../../models/loan.dart';
import '../../services/loan_service.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _loanService = LoanService();
  bool _isLoading = false;
  bool _hasActiveLoan = false;
  String? _loanStatusMessage;

  @override
  void initState() {
    super.initState();
    _checkActiveLoan();
  }

  Future<void> _checkActiveLoan() async {
    final hasLoan = await _loanService.hasActiveLoan(widget.book.id);
    setState(() {
      _hasActiveLoan = hasLoan;
    });
  }

  Future<void> _requestLoan() async {
    setState(() {
      _isLoading = true;
      _loanStatusMessage = null;
    });

    final result = await _loanService.requestLoan(widget.book.id);

    setState(() {
      _isLoading = false;
      if (result['success']) {
        _loanStatusMessage = '✅ ${result['message']}';
        _hasActiveLoan = true;
      } else {
        _loanStatusMessage = '❌ ${result['message']}';
      }
    });

    // Mostrar SnackBar con el resultado
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['success'] 
              ? AppColors.success 
              : AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.almostWhite,
      body: CustomScrollView(
        slivers: [
          // App Bar con imagen de portada
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.primaryBlue,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Imagen de portada
                  if (widget.book.coverUrl != null)
                    Image.network(
                      widget.book.coverUrl!,
                      fit: BoxFit.cover,
                    )
                  else
                    Container(
                      color: AppColors.primaryBlue.withOpacity(0.3),
                      child: Center(
                        child: Icon(
                          Icons.menu_book,
                          size: 100,
                          color: AppColors.primaryBlue.withOpacity(0.5),
                        ),
                      ),
                    ),
                  // Gradiente para mejorar legibilidad
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Información básica superpuesta
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.book.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.book.author,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.white),
                onPressed: () {
                  // TODO: Agregar a favoritos
                },
              ),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  // TODO: Compartir libro
                },
              ),
            ],
          ),

          // Contenido del libro
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Estado de disponibilidad
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: widget.book.available
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.book.available
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: widget.book.available
                              ? AppColors.success
                              : AppColors.error,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.book.available
                                  ? 'Disponible'
                                  : 'No disponible',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: widget.book.available
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                            if (widget.book.available)
                              Text(
                                '${widget.book.availableCopies} copias disponibles',
                                style: TextStyle(
                                  color: AppColors.grey,
                                ),
                              )
                            else
                              const Text(
                                'Este libro está prestado actualmente',
                                style: TextStyle(
                                  color: AppColors.grey,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Información detallada
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Información del libro',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.person,
                        label: 'Autor',
                        value: widget.book.author,
                      ),
                      _buildInfoRow(
                        icon: Icons.business,
                        label: 'Editorial',
                        value: widget.book.publisher ?? 'No especificada',
                      ),
                      _buildInfoRow(
                        icon: Icons.calendar_today,
                        label: 'Año',
                        value: widget.book.publicationYear.toString(),
                      ),
                      _buildInfoRow(
                        icon: Icons.numbers,
                        label: 'ISBN',
                        value: widget.book.isbn ?? 'No disponible',
                      ),
                      _buildInfoRow(
                        icon: Icons.menu_book,
                        label: 'Páginas',
                        value: '${widget.book.pages} páginas',
                      ),
                      _buildInfoRow(
                        icon: Icons.location_on,
                        label: 'Ubicación',
                        value: widget.book.location,
                      ),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      // Categorías
                      const Text(
                        'Categorías',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.book.categories.map((category) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightBlue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Sinopsis
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sinopsis',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.book.description ?? 
                            'No hay descripción disponible para este libro.',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100), // Espacio para el botón flotante
              ]),
            ),
          ),
        ],
      ),
      
      // Botón flotante para solicitar préstamo
      floatingActionButton: _hasActiveLoan
          ? null
          : FloatingActionButton.extended(
              onPressed: widget.book.available && !_isLoading
                  ? _requestLoan
                  : null,
              backgroundColor: widget.book.available
                  ? AppColors.primaryBlue
                  : AppColors.grey,
              icon: _isLoading
                  ? Container(
                      width: 24,
                      height: 24,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.menu_book),
              label: Text(
                _isLoading 
                    ? 'Solicitando...' 
                    : 'Solicitar préstamo',
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.primaryBlue,
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.darkBlue,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}