import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/progres_model.dart';

sealed class ProgresState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ProgresInitial extends ProgresState {
  @override
  List<Object?> get props => [];
}

final class ProgresLoading extends ProgresState {
  @override
  List<Object?> get props => [];
}

final class ProgresLoaded extends ProgresState {
  final List<ProgresModel> list;
  ProgresLoaded(this.list);

  @override
  List<Object?> get props => [list];
}

final class ProgresError extends ProgresState {
  final String error;
  ProgresError(this.error);

  @override
  List<Object?> get props => [error];
}
