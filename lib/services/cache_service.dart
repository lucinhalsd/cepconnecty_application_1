import 'dart:convert';
import 'package:cepconnecty_application_1/Models/endereco.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const String _chavesCeps = 'ceps_cache';

  Future<void> salvarEndereco(String cep, Endereco endereco) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chavesCeps);
    Map<String, dynamic> cache = jsonString != null
        ? jsonDecode(jsonString) : {};

    ceps[cep] = endereco.toJson();
    await prefs.setString(_chavesCeps, jsonEncode(ceps));

    print('Endereço do CEP $cep salvo no cache.'); 
    // Implementation to cache the list of CEPs
  }
  Future<Endereco?> buscarEndereco(String cep) async {    //Busca um endereço salvo pelo cep
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chavesCeps);
    if (jsonString == null) {
      print('Nenhum CEP no cache.');
      return null;
    }

    final Map<String, dynamic> ceps = jsonDecode(jsonString);
    if (ceps.containsKey(cep)) {
      print('Endereço encontrado no cache para o CEP: $cep');
      return Endereco.fromJson(ceps[cep]);
    }
    print('Endereço não encontrado no cache para o CEP: $cep');
    return null;
  }

  Future<List<String>> listarCepsConsultados() async {  //Lista os ceps salvos
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chavesCeps);
    if (jsonString == null) return [];

    final ceps = jsonDecode(jsonString) as Map<String, dynamic>;
    return ceps.keys.toList();
  }

  Future<void> limparCache() async {  //Limpa todos os dados  do cache
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chavesCeps);
    print('Cache de endereços limpo.');
  }
}