import 'package:dartstronomy_gear/src/mounts/mount.dart';
import 'package:universal_io/io.dart';

typedef NamedMount = ({Mount mount, String name});

abstract interface class NetworkMountSearchArea {
  String get interfaceName;
  InternetAddress get address;
  Stream<NamedMount> startSearch(Duration timeLimit);
}
