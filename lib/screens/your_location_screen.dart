import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/netlify_service.dart';
import 'dart:async';

class LocationScreen extends StatefulWidget {
  @override
  _LocationScreenState createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final LocationService locationService = LocationService();
  Position? currentPosition;
  StreamSubscription<Position>? positionStream;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  Future<void> _startLocationTracking() async {
    try {
      // Primeiro, obtém a permissão inicial e a primeira localização
      final initialPosition = await locationService.getCurrentLocation();
      if (initialPosition != null) {
        setState(() {
          currentPosition = initialPosition;
        });
      }

      // Inicia o monitoramento contínuo
      positionStream = locationService.getLocationStream().listen(
        (Position position) {
          setState(() {
            currentPosition = position;
          });
          
          // Enviar dados para o Netlify
          _debouncedSubmitLocation(position);
          
          print('Nova localização: ${position.latitude}, ${position.longitude}');
        },
        onError: (error) {
          print('Erro no stream de localização: $error');
        },
      );
    } catch (e) {
      print('Erro ao iniciar rastreamento: $e');
    }
  }

  void _debouncedSubmitLocation(Position position) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(Duration(seconds: 30), () {
      NetlifyService.submitLocation(
        position.latitude,
        position.longitude,
        position.altitude,
        position.speed,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Localização em Tempo Real'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (currentPosition != null) ...[
              Text(
                'Latitude: ${currentPosition!.latitude.toStringAsFixed(6)}',
                style: TextStyle(fontSize: 18),
              ),
              Text(
                'Longitude: ${currentPosition!.longitude.toStringAsFixed(6)}',
                style: TextStyle(fontSize: 18),
              ),
              Text(
                'Precisão: ${currentPosition!.accuracy.toStringAsFixed(2)} metros',
                style: TextStyle(
                  fontSize: 18,
                  color: currentPosition!.accuracy <= 10 ? Colors.green : Colors.red,
                ),
              ),
              Text(
                'Altitude: ${currentPosition!.altitude.toStringAsFixed(2)} metros',
                style: TextStyle(fontSize: 18),
              ),
              Text(
                'Velocidade: ${currentPosition!.speed.toStringAsFixed(2)} m/s',
                style: TextStyle(fontSize: 18),
              ),
              Text(
                'Provedor: ${currentPosition!.source.toString()}',
                style: TextStyle(fontSize: 18),
              ),
              FutureBuilder<ServiceStatus>(
                future: Geolocator.getServiceStatusStream().first,
                builder: (context, snapshot) {
                  return Text(
                    'Status do serviço: ${snapshot.data?.toString() ?? "Verificando..."}',
                    style: TextStyle(fontSize: 18),
                  );
                },
              ),
            ] else
              Text('Obtendo localização...'),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Importante: cancelar o stream quando a tela for fechada
    positionStream?.cancel();
    super.dispose();
  }
} 