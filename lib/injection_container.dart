import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

/// Global DI placeholder. [Model3DPage] builds its own [ItemsBloc] + repository
/// from [dataAsset] so each scene can use different JSON/GLB without changing core logic.
Future<void> init() async {}
