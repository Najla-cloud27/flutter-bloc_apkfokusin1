import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/kategori_model.dart';

sealed class KategoriEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class LoadKategori extends KategoriEvent {
  @override
  List<Object?> get props => [];
}

final class CreateKategori extends KategoriEvent {
  final KategoriModel kategori;
  CreateKategori(this.kategori);

  @override
  List<Object?> get props => [kategori];
}

final class UpdateKategori extends KategoriEvent {
  final int id;
  final KategoriModel kategori;
  UpdateKategori(this.id, this.kategori);

  @override
  List<Object?> get props => [id, kategori];
}

final class DeleteKategori extends KategoriEvent {
  final int id;
  DeleteKategori(this.id);

  @override
  List<Object?> get props => [id];
}
