import 'package:dartstronomy_gear/src/logging/logging.dart' as logging;
import 'package:dartstronomy_gear/src/mounts/mount.dart';
import 'package:dartstronomy_gear/src/mounts/simulators.dart' as simulators;
import 'package:dartstronomy_gear/src/search/areas/network_mount_search_area.dart';
import 'package:dartstronomy_gear/src/search/search.dart' as search;
import 'package:meta/meta.dart';

export 'package:dartstronomy_gear/src/math/math.dart';
export 'package:dartstronomy_gear/src/mounts/mount.dart';
export 'package:dartstronomy_gear/src/mounts/movement.dart';
export 'package:dartstronomy_gear/src/search/areas/network_mount_search_area.dart';

@immutable
final class DartstronomyGear {
  const DartstronomyGear._();

  static set logger(void Function(Object?) fn) => logging.logger = fn;

  static Future<Set<NetworkMountSearchArea>> getNetworkMountSearchAreas() =>
      search.getNetworkMountSearchAreas();

  static Future<Mount> getMountSimulator(double reliability) =>
      simulators.getMountSimulator(reliability);
}
