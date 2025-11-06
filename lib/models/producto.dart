class Producto {
  String? id;
  String nombre;
  String? descripcion;
  double precio;
  int stock;
  String estado;
  DateTime? fechaCreacion;
  DateTime? fechaActualizacion;

  Producto({
    this.id,
    required this.nombre,
    this.descripcion,
    required this.precio,
    required this.stock,
    this.estado = 'ACTIVO',
    this.fechaCreacion,
    this.fechaActualizacion,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id']?.toString(), // Convertir Long/int a String
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'],
      precio: _parseDouble(json['precio']),
      stock: _parseInt(json['stock']),
      estado: json['estado'] ?? 'ACTIVO',
      fechaCreacion: json['fechaCreacion'] != null 
          ? DateTime.parse(json['fechaCreacion']) 
          : null,
      fechaActualizacion: json['fechaActualizacion'] != null 
          ? DateTime.parse(json['fechaActualizacion']) 
          : null,
    );
  }

  // Helper para parsear double de manera segura
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Helper para parsear int de manera segura  
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      // Solo incluir el ID si no es null y es para update (no para create)
      if (id != null && id!.isNotEmpty) 'id': int.tryParse(id!) ?? id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'estado': estado,
      if (fechaCreacion != null) 'fechaCreacion': fechaCreacion!.toIso8601String(),
      if (fechaActualizacion != null) 'fechaActualizacion': fechaActualizacion!.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Producto{id: $id, nombre: $nombre, precio: $precio, stock: $stock, estado: $estado}';
  }
}