import '../services/connectivity_service.dart';
import '../services/via_cep_service.dart';
import '../models/endereco.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class TelaConsultaCep  extends StatefulWidget{
  const TelaConsultaCep ({Key? key}) : super (key: key);

  @override
  State<TelaConsultaCep> createState() => _TelaConsultaCepState();
}

class _TelaConsultaCepState extends State<TelaConsultaCep>{
  final _viaCepService = ViaCepService();
  final _connectivityService = ConnectivityService();
  final _controllerCep = TextEditingController();
  
  bool _temInternet = true;
  bool _buscando = false;
  Endereco? _enderecoEncontrado;
  String? _mensagemErro;
  List<String> _historicoCeps = [];

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    _temInternet = await _connectivityService.temInternet();
    _historico = await _viaCepService.obterHistorico();
    setState(() {
      _temInternet = conectado;
    });
    setState(() {});

  }

  Future<void> _buscarCep() async {
    final cep = _controllerCep.text;
    setState(() {
      _buscando = true;
      _mensagemErro = null;
      _enderecoEncontrado = null;
    });

    try {
      final endereco = await _viaCepService.buscarEndereco(cep);
      setState(() {
        _enderecoEncontrado = endereco;
        });
        _historicoCeps = await _viaCepService.obterHistorico();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_temInternet
         ? 'CEP encontrado online!'
         : 'CEP encontrado no cache!')),
      );
    } catch (e) {
      setState(() {
        _mensagemErro = e.toString();
      });
    } finally {
      setState(() {
        _buscando = false;
      });
    }

    @override
    Widget build (BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Consulta de CEP'),
          actions: [
            Row(
              children: [
            Icon(
              _temInternet ? Icons.wifi : Icons.wifi_off,
              color: _temInternet ? Colors.green: Colors.white),
              const SizedBox(width: 8),
              Text(_temInternet ? 'Online' : 'Offline'),
               SizedBox(width: 16),
              ],
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              if (!_temInternet)
                Container(
                  color: Colors.orange.shade100,
                   padding: const EdgeInsets.all(8),
                   margin: const EdgeInsets.only(bottom: 16),
                
                  child: Row(
                    children:const [
                      Icon(Icons.info, color: Colors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Você está offline. Apenas CEPs já consultados funcionarão.')),
                          
                        ),
                      ),
                    ],
                  ),
                ),
              TextField(
                controller: _controllerCep,
                decoration: InputDecoration(
                  labelText: 'Digite o CEP',
                  suffixIcon: _temInternet
                    ? const Icon(Icons.search)
                    : const Icon(Icons.cloud_off),
                   ),
                keyboardType: TextInputType.number,
                maxLength: 8,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _buscando ? null : _buscarCep,
                icon: _buscando
                 ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2),
                   )
                  : const Icon(Icons.search)
                 label : Text(_buscando ? 'Buscando...' : 'Buscar CEP'),
              ),
              if(_mensagemErro != null)...persistentFooterButtons: [
                const SizedBox(height: 16),
                Container(
                  color: Colors.red.shade100,
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _mensagemErro!,
                      ],
                        ),
                      )
                    ],

                    if (_enderecoEncontrado != null)...[
                      const SizedBox(height: 16),
                      card(
                        child: Padding(
                         padding: const EdgeInsets.all(8),
                        child: Colum(
                          crossAxisAlignment: crossAxisAlignment.start,
                          children:[
                          Row(
                            children: [
                            const Text('Endereco Encontrado:',
                             style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                             ),
                             const SizedBox(width: 8),
                             chip(
                              label: Text(_temInternet ? 'Online' : 'Cache'),
                              backgroundColor: _temInternet
                               ? Colors.green.shade100
                               : Colors.blue.shade100,
                            
                            ),
                          ],
                  ),
                    const Divider()
                    Text('CEP: ${_enderecoEncontrado!.cep}'),
                    Text('Logradouro: ${_enderecoEncontrado!.logradouro}'),
                    Text('Bairro: ${_enderecoEncontrado!.bairro}'),
                    Text('Cidade: ${_enderecoEncontrado!.localidade}'),
                    Text('Estado: ${_enderecoEncontrado!.uf}'),
                          ],
                        ),
                        ),
          ),
          ],

          if (_historicoCeps.isNotEmpty)...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Histórico de CEPs Consultados:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () async {
                      await _viaCepService.limparHistorico();
                      setState(() {
                        _historicoCeps.clear();
                      });
               child: const Text('Limpar')),
                ],
              ),

              wrap(
                spacing: 8,
                children: _historicoCeps.map((cep) {
                  return ActionChip(
                    label: Text(cep),
                    onPressed: () {
                      _controllerCep.text = cep;
                      _buscarCep();
                    },
                  );
                }).toList(),
              ),
          ]
          ],
      ),
      ),
      );
    }
  }
            