import 'dart:convert';
import 'dart:io';
import 'package:flutter_drud/models/producto.dart';
import 'package:http/http.dart' as http;

class ProductoApiService {
  // URL base - vamos a usar 10.0.2.2 para Android emulator por defecto
  static String get baseUrl {
    // Para Android emulator, usar 10.0.2.2 (que mapea a localhost del host)
    return 'http://10.0.2.2:8080/api/productos';
    
    // Si no funciona, puedes cambiar manualmente a:
    // return 'http://localhost:8080/api/productos';  // Para web/desktop
    // return 'http://127.0.0.1:8080/api/productos';  // Alternativa
    // return 'http://192.168.1.XXX:8080/api/productos';  // IP de tu PC en la red
  }
  
  // Test de conexión
  Future<bool> testConnection() async {
    print('🧪 Probando conexión a: $baseUrl');
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      print('✅ Conexión exitosa: ${response.statusCode}');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('❌ Error de conexión: $e');
      return false;
    }
  }
  
  // Obtener todos los productos
  Future<List<Producto>> fetchProductos() async {
    print('🔗 Intentando conectar a: $baseUrl'); // Debug
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10)); // Timeout de 10 segundos
      
      print('📡 Respuesta: ${response.statusCode}'); // Debug
      
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Producto.fromJson(e)).toList();
      } else if (response.statusCode == 204) {
        // Sin contenido - lista vacía
        return [];
      } else {
        throw Exception('Error ${response.statusCode}: No se pudo obtener los productos');
      }
    } catch (e) {
      print('❌ Error de conexión: $e'); // Debug
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener producto por ID
  Future<Producto> fetchProductoById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id'));
      if (response.statusCode == 200) {
        return Producto.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Producto no encontrado');
      } else {
        throw Exception('Error al obtener el producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Crear nuevo producto
  Future<Producto> createProducto(Producto producto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(producto.toJson()),
      );
      if (response.statusCode == 201) {
        return Producto.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error al crear el producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Actualizar producto existente
  Future<Producto> updateProducto(String id, Producto producto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(producto.toJson()),
      );
      if (response.statusCode == 200) {
        return Producto.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Producto no encontrado');
      } else {
        throw Exception('Error al actualizar el producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Eliminar producto
  Future<void> deleteProducto(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));
      if (response.statusCode != 204 && response.statusCode != 200) {
        if (response.statusCode == 404) {
          throw Exception('Producto no encontrado');
        }
        throw Exception('Error al eliminar el producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Buscar productos por nombre
  Future<List<Producto>> searchProductos(String nombre) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/search?nombre=$nombre'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Producto.fromJson(e)).toList();
      } else {
        throw Exception('Error en la búsqueda');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener productos disponibles
  Future<List<Producto>> fetchProductosDisponibles() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/disponibles'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Producto.fromJson(e)).toList();
      } else {
        throw Exception('Error al obtener productos disponibles');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener productos por estado
  Future<List<Producto>> fetchProductosByEstado(String estado) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/estado/$estado'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Producto.fromJson(e)).toList();
      } else {
        throw Exception('Error al obtener productos por estado');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Actualizar stock
  Future<Producto> updateStock(String id, int nuevoStock) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$id/stock?stock=$nuevoStock'),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        return Producto.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Producto no encontrado');
      } else {
        throw Exception('Error al actualizar el stock');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener productos con stock bajo
  Future<List<Producto>> fetchProductosStockBajo({int minimo = 5}) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/stock-bajo?minimo=$minimo'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Producto.fromJson(e)).toList();
      } else {
        throw Exception('Error al obtener productos con stock bajo');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}