

import 'package:cepconnecty_application_1/Models/endereco.dart';
import 'package:cepconnecty_application_1/services/connectivity_service.dart';
import 'package:cepconnecty_application_1/services/via_cep_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class ConsultaCepPage extends StatefulWidget {
  const ConsultaCepPage({super. key});

  @override
  State<ConsultaCepPage> createState() => _ConsultaCepPageState();
}

class _ConsultaCepPageState extends State<ConsultaCepPage> {
 final _viaCep = ViaCepService();
final _connectivity = ConnectivityService();
final _controllerCep = TextEditingController();

bool _temInternet = true;
bool _buscando = false;
Endereco? _endereco;
String? _erro;
List<String> _cepsConsultados = [];

  @override
  void initState() {
    super.initState();
    _verificarConexao();
    _carregarCepsConsultados();
 }

  Future<void> _verificarConexao() async {
    final conectado = await _connectivity.checkconnectivity();
    setState(() {
      _temInternet = conectado;
    });

    
  }

  Future<void> _carregarCepsConsultados() async {    // Carrega os ceps consultados
  try {
     final ceps = await _viaCep.ListarCepsConsultados();
    setState(() {
      _cepsConsultados = ceps;
    });
  } catch (e) {
    debugPrint('Erro ao carregar Ceps consultados: $e');
    
  }
    
  }

  Future<void> _buscar() async {
    final cep = _controllerCep.text.trim();

    if(cep.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor, insira um CEP válido.')),
      );
      return;
    }
      
    setState(() {
      _buscando = true;
      _erro = null;
      _endereco = null;
    });

    try {
      final endereco = await _viaCep.buscarEndereco(cep);
      setState(() {
        _endereco = endereco;
        _cepsConsultados.add(cep);
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar
        (content: Text( _temInternet 
        ? 'CEP encontrado online!'
        : 'CEP encontrado no ache.'),
        ),
      );
      
    } catch (e) {
      setState(() {
        _erro = e.toString();
      });
    } finally {
      setState(() {
        _buscando = false;
      });
    }
  }

  @override
  void dispose() {
    _controllerCep.dispose();
    _connectivity.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Consulta de CEP'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controllerCep,
              decoration: InputDecoration(
                labelText: 'Digite o CEP',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _buscando ? null : _buscar,
              child: _buscando ? CircularProgressIndicator() : Text('Buscar'),
            ),
            SizedBox(height: 16),
            if (_erro != null)
              Text(
                _erro!,
                style: TextStyle(color: Colors.red),
              ),
            if (_endereco != null)
              Text(
                'Endereço: ${_endereco!.logradouro}, ${_endereco!.bairro}, ${_endereco!.localidade} - ${_endereco!.uf}',
              ),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _cepsConsultados.length,
                itemBuilder: (context, index) {
                  final cep = _cepsConsultados[index];
                  return ListTile(
                    title: Text(cep),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Criar uma função cep consultados.