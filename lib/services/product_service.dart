import 'package:supabase_flutter/supabase_flutter.dart';

class ProductService {
  final supabase = Supabase.instance.client;

  Future<List<dynamic>> getProducts() async {
    return await supabase
        .from('productos')
        .select()
        .order('id', ascending: true); // Ordenado para que no salten al editar
  }

  Future<void> addProduct(
      String nombre,
      String descripcion,
      double precio,
      int stock) async {
    await supabase.from('productos').insert({
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock
    });
  }

  Future<void> updateProduct(
      int id,
      String nombre,
      String descripcion,
      double precio,
      int stock) async {
    await supabase.from('productos').update({
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock
    }).eq('id', id);
  }

  Future<void> deleteProduct(int id) async {
    await supabase.from('productos').delete().eq('id', id);
  }
}