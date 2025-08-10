import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Verifica se os serviços de localização estão habilitados
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Serviços de localização estão desativados');
    }

    // Verifica permissões
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permissões de localização foram negadas');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return Future.error('Permissões de localização foram permanentemente negadas');
    }

    // Com as permissões garantidas, podemos obter a localização
    try {
      // Primeiro, tenta obter a última localização conhecida
      Position? lastKnownPosition = await Geolocator.getLastKnownPosition();
      
      // Se não houver última localização conhecida ou se for muito antiga, obtém uma nova
      if (lastKnownPosition == null) {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.bestForNavigation,
          timeLimit: Duration(seconds: 15), // Aumentado para 15 segundos
          forceAndroidLocationManager: false, // Usa o GPS nativo do Android
        );
      }
      
      return lastKnownPosition;
    } catch (e) {
      print('Erro ao obter localização: $e');
      return null;
    }
  }

  // Adicione este novo método para monitoramento contínuo
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 1, // Reduzido para 1 metro para mais precisão
        timeLimit: null,
      ),
    );
  }
} 