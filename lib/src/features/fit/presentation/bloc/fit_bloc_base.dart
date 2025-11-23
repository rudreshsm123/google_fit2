import 'package:equatable/equatable.dart';

// Export the base event and state classes at the top of the file
export 'fit_bloc_base.dart' show FitEvent, FitState;

/// Base event class for all Fit-related events.
/// All events in the Fit feature should extend this class.
abstract class FitEvent extends Equatable {
  const FitEvent();
  
  @override
  List<Object> get props => [];
}

/// Base state class for all Fit-related states.
/// All states in the Fit feature should extend this class.
abstract class FitState extends Equatable {
  final bool isConnected;
  final bool hasPermissions;
  final DateTime? lastSynced;
  
  const FitState({
    this.isConnected = false,
    this.hasPermissions = false,
    this.lastSynced,
  });
  
  @override
  List<Object?> get props => [isConnected, hasPermissions, lastSynced];
  
  /// Creates a copy of this state with the given fields replaced by the non-null values.
  FitState copyWith({
    bool? isConnected,
    bool? hasPermissions,
    DateTime? lastSynced,
  });
}
