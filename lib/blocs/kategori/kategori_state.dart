import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/kategori_model.dart';

sealed class KategoriState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class KategoriInitial extends KategoriState {
  @override
  List<Object?> get props => [];
}

final class KategoriLoading extends KategoriState {
  @override
  List<Object?> get props => [];
}

final class KategoriLoaded extends KategoriState {
  final List<KategoriModel> list;
  KategoriLoaded(this.list);

  @override
  List<Object?> get props => [list];
}

final class KategoriError extends KategoriState {
  final String error;
  KategoriError(this.error);

  @override
  List<Object?> get props => [error];
}
