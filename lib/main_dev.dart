import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:velobodia/main_common.dart';
import 'package:velobodia/ui/states/settings_state.dart';

List<SingleChildWidget> get devProviders {
  return <SingleChildWidget>[
    ChangeNotifierProvider<AppSettingsState>(create: (_) => AppSettingsState()),
  ];
}

void main() {
  mainCommon(devProviders);
}
