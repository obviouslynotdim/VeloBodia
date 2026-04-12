import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:velobodia/data/repositories/bike/bike_repository.dart';
import 'package:velobodia/data/repositories/bike/bike_repository_firebase.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/data/repositories/station/station_repository_firebase.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository_firebase.dart';
import 'package:velobodia/main_common.dart';
import 'package:velobodia/ui/states/ride_state.dart';
import 'package:velobodia/ui/states/settings_state.dart';
import 'package:velobodia/ui/states/subscription_state.dart';

List<SingleChildWidget> get devProviders {
  return <SingleChildWidget>[
    Provider<BikeRepository>(create: (_) => BikeRepositoryFirebase()),
    Provider<StationRepository>(create: (_) => StationRepositoryFirebase()),
    Provider<SubscriptionRepository>(
      create: (_) => SubscriptionRepositoryFirebase(),
    ),
    ChangeNotifierProvider<AppSettingsState>(create: (_) => AppSettingsState()),
    ChangeNotifierProvider<SubscriptionState>(
      create: (context) => SubscriptionState(
        repository: context.read<SubscriptionRepository>(),
      ),
    ),
    ChangeNotifierProvider<RideState>(create: (_) => RideState()),
  ];
}

void main() {
  mainCommon(devProviders);
}
