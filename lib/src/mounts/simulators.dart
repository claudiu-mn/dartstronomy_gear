import 'package:dartstronomy_gear/src/connection/simulated_serial_connection.dart';
import 'package:dartstronomy_gear/src/mounts/simulated_serial_synta_mount.dart';

Future<SimulatedSerialSyntaMount> getMountSimulator(double reliability) async {
  final connection = SimulatedSerialConnection(reliability: reliability);
  await connection.connect(null, const Duration(milliseconds: 100));
  return SimulatedSerialSyntaMount(connection: connection);
}
