import 'package:equatable/equatable.dart';
import '../../domain/entities/alarm_settings.dart';

sealed class AlarmSettingsState extends Equatable {
  const AlarmSettingsState();

  @override
  List<Object?> get props => [];
}

class AlarmSettingsInitial extends AlarmSettingsState {
  const AlarmSettingsInitial();
}

class AlarmSettingsLoading extends AlarmSettingsState {
  const AlarmSettingsLoading();
}

class AlarmSettingsLoaded extends AlarmSettingsState {
  final Map<String, AlarmSettings> settings;

  const AlarmSettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class AlarmSettingsUpdated extends AlarmSettingsState {
  final Map<String, AlarmSettings> settings;
  final String message;

  const AlarmSettingsUpdated(this.settings, this.message);

  @override
  List<Object?> get props => [settings, message];
}

class AlarmSettingsFailure extends AlarmSettingsState {
  final String message;

  const AlarmSettingsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
