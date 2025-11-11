import 'package:cepconnecty_application_1/Models/endereco.dart';
import 'package:cepconnecty_application_1/services/connectivity_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cepconnecty_application_1/services/cache_service.dart';

class ViaCepService {
  final ConnectivityService _connectivityService = ConnectivityService();
  final CacheService _cacheService = CacheService();

  Future<Endereco?> buscarEndereco(String cep) async {   // Primeiro, tenta buscar no cache
   cep = cep.replaceAll (RegExp(r'[^0-9]'), '');
    if (cep.length != 8)
     throw Exception('CEP inválido');
  
    final conectadao = await _connectivityService.checkconnectivity();
    print('Status: ${Conectado? "Online" : "Offline"}');

    if (conectado) {
      try {
        print('Buscando CEP na API...');
        final response = await http.get(Uri.parse('https://viacep.com.br/ws/$cep/json/'));

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          if (data.containsKey('erro')) throw Exception('CEP não encontrado na API');
          
          final endereco = Endereco.fromJson(data);
          await _cacheService.salvarEndereco(cep, endereco);
          print('CEP encontrado na API e salvo no cache.');
          return endereco;
          } else{
            throw Exception('Erro ao buscar CEP na API: ${response.statusCode}');
          }
        } catch (e) {
            print('Falha na API. Tentando buscar no cache...');
          final enderecoCache = await _cacheService.buscarEndereco(cep);
          if (enderecoCache != null) return enderecoCache;
          rethrow;
        }
        
       } else {
        print('Sem internet. Tentando buscar no cache...');
      final enderecoCache = await _cacheService.buscarEndereco(cep);
      if (enderecoCache != null) return enderecoCache;
      throw Exception('Sem internet e CEP não encontrado no cache.');
          }
    }

     Future<List<String>>obterHistorico() => _cacheService.listarCepsConsultados();
     Future<void> limparHistorico() => _cacheService.limparCache();
}

class Conectado {
  
}
    
      
   