import 'dart:async';

import 'package:dartstronomy_gear/src/network/network.dart';
import 'package:dartstronomy_gear/src/search/areas/network_mount_search_area.dart';
import 'package:dartstronomy_gear/src/search/areas/network_search_area.dart';

Future<Set<NetworkMountSearchArea>> getNetworkMountSearchAreas() async {
  final areas = <NetworkSearchArea>{};
  final interfaces = await Network.supportedNetworkInterfaces;
  for (final intf in interfaces) {
    for (final address in intf.addresses) {
      areas.add(NetworkSearchArea(interfaceName: intf.name, address: address));
    }
  }
  return areas;
}
