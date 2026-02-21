import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/loan.dart';
import 'auth_service.dart';

class LoanService {
  static final LoanService _instance = LoanService._internal();
  factory LoanService() => _instance;
  LoanService._internal();

  final String baseUrl = 'http://localhost:3000/api/loans';
  final _authService = AuthService();

  // Solicitar préstamo
  Future<Map<String, dynamic>> requestLoan(String bookId) async {
    try {
      final token = await _authService.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'No autenticado',
        };
      }

      final response = await http.post(
        Uri.parse('$baseUrl/request'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'bookId': bookId}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': data['message'] ?? 'Préstamo solicitado con éxito',
          'loan': Loan.fromJson(data['loan']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al solicitar préstamo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Obtener préstamos del usuario
  Future<List<Loan>> getUserLoans() async {
    try {
      final token = await _authService.getToken();
      
      if (token == null) return [];

      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Loan.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching user loans: $e');
    }
    
    return [];
  }

  // Verificar si el usuario ya tiene préstamo activo de un libro
  Future<bool> hasActiveLoan(String bookId) async {
    final loans = await getUserLoans();
    return loans.any((loan) => 
      loan.bookId == bookId && 
      (loan.status == 'active' || loan.status == 'requested')
    );
  }

  // Renovar préstamo
  Future<Map<String, dynamic>> renewLoan(String loanId) async {
    try {
      final token = await _authService.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'No autenticado',
        };
      }

      final response = await http.post(
        Uri.parse('$baseUrl/$loanId/renew'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Préstamo renovado con éxito',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al renovar préstamo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }
}