import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/peminjaman.dart';

/// Data peminjaman disimpan di Cloud Firestore: users/{uid}/loans/{id}
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static const tabel = 'loans';

  CollectionReference<Map<String, dynamic>> get _koleksi {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Pengguna belum login.');
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection(tabel);
  }

  Future<int> tambah(Peminjaman p) async {
    // ID angka tetap dipakai karena notifikasi membutuhkannya.
    final id = Random().nextInt(2000000000) + 1;
    final data = p.toMap()..['id'] = id;
    await _koleksi.doc('$id').set(data);
    return id;
  }

  Future<List<Peminjaman>> semua() async {
    if (FirebaseAuth.instance.currentUser == null) return [];
    final hasil =
    await _koleksi.orderBy('tgl_pinjam', descending: true).get();
    return hasil.docs.map((d) => Peminjaman.fromMap(d.data())).toList();
  }

  Future<int> ubah(int id, Map<String, Object?> nilai) async {
    await _koleksi.doc('$id').update(nilai);
    return 1;
  }

  Future<int> hapus(int id) async {
    await _koleksi.doc('$id').delete();
    return 1;
  }
}