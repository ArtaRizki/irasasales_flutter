import 'package:glados/glados.dart';
import 'package:irasasales_flutter/data/models/models.dart';

/// Custom generators for model property tests.
/// We use trimmed strings (no leading/trailing whitespace) because
/// fromJson applies .trim() on string values.
final _trimmedString = any.letterOrDigits;
final _nonNegInt = any.positiveIntOrZero;
final _nonNegDouble = any.positiveDoubleOrZero;

// ─── Model Generators ───────────────────────────────────────────────────────

Generator<DataAbsen> _genDataAbsen() {
  return any.combine5(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    (String a, String b, String c, String d, String e) => [a, b, c, d, e],
  ).bind((first5) {
    return any.combine6(
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      (String a, String b, String c, String d, String e, String f) =>
          DataAbsen(
        tanggal: first5[0] as String,
        waktu: first5[1] as String,
        nokend: first5[2] as String,
        sales: first5[3] as String,
        lokasi: first5[4] as String,
        altitude: a,
        kecepatan: b,
        akurasi: c,
        statMock: d,
        statRoot: e,
        statusSync: f,
      ),
    );
  });
}

Generator<DataBiayaRider> _genDataBiayaRider() {
  return any.combine7(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _trimmedString,
    (String tanggal, String nokend, String sales, String idbiaya,
            String createdAt, int total, String kunciAt) =>
        DataBiayaRider(
      tanggal: tanggal,
      nokend: nokend,
      sales: sales,
      idbiaya: idbiaya,
      createdAt: createdAt,
      total: total,
      kunciAt: kunciAt,
    ),
  );
}

Generator<DataBiayaRiderRinci> _genDataBiayaRiderRinci() {
  return any.combine9(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    (String tanggal, String nokend, String sales, String idbiaya,
            String createdAt, String jenis, String catatan, String cBayar,
            int nominal) =>
        DataBiayaRiderRinci(
      tanggal: tanggal,
      nokend: nokend,
      sales: sales,
      idbiaya: idbiaya,
      createdAt: createdAt,
      jenis: jenis,
      catatan: catatan,
      cBayar: cBayar,
      nominal: nominal,
    ),
  );
}

Generator<DataHadiah> _genDataHadiah() {
  return any.combine7(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _trimmedString,
    (String tanggal, String idcust, String customer, String sales, String item,
            int qty, String statusSync) =>
        DataHadiah(
      tanggal: tanggal,
      idcust: idcust,
      customer: customer,
      sales: sales,
      item: item,
      qty: qty,
      statusSync: statusSync,
    ),
  );
}

Generator<DataKompetitor> _genDataKompetitor() {
  return any.combine8(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _trimmedString,
    _trimmedString,
    (String tanggal, String idcust, String customer, String produk, int harga,
            int qty, String sales, String statusSync) =>
        DataKompetitor(
      tanggal: tanggal,
      idcust: idcust,
      customer: customer,
      produk: produk,
      harga: harga,
      qty: qty,
      sales: sales,
      statusSync: statusSync,
    ),
  );
}

Generator<DataPkb> _genDataPkb() {
  // DataPkb has 22 String fields — we combine in two stages
  return any.combine10(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    (String a, String b, String c, String d, String e, String f, String g,
            String h, String i, String j) =>
        [a, b, c, d, e, f, g, h, i, j],
  ).bind((first10) {
    return any.combine10(
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      _trimmedString,
      (String a, String b, String c, String d, String e, String f, String g,
              String h, String i, String j) =>
          [a, b, c, d, e, f, g, h, i, j],
    ).bind((second10) {
      return any.combine2(
        _trimmedString,
        _trimmedString,
        (String a, String b) => DataPkb(
          nopkb: first10[0] as String,
          tanggal: first10[1] as String,
          idcust: first10[2] as String,
          nama: first10[3] as String,
          ktp: first10[4] as String,
          npwp: first10[5] as String,
          alamatusaha: first10[6] as String,
          alamatrumah: first10[7] as String,
          rtrumah: first10[8] as String,
          rwrumah: first10[9] as String,
          desarumah: second10[0] as String,
          camatrumah: second10[1] as String,
          kabkodyarumah: second10[2] as String,
          daerah: second10[3] as String,
          telp1: second10[4] as String,
          telp2: second10[5] as String,
          carabayar: second10[6] as String,
          statcust: second10[7] as String,
          salespkb: second10[8] as String,
          statsync: second10[9] as String,
          namatoko: a,
          koordinat: b,
        ),
      );
    });
  });
}

Generator<DataSampel> _genDataSampel() {
  return any.combine10(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    (String tgl, String nonota, String kelilingan, String idCust, String daerah,
            String customer, int totalTransaksi, String statusSync,
            String sales, String cabang) =>
        DataSampel(
      tgl: tgl,
      nonota: nonota,
      kelilingan: kelilingan,
      idCust: idCust,
      daerah: daerah,
      customer: customer,
      totalTransaksi: totalTransaksi,
      statusSync: statusSync,
      sales: sales,
      cabang: cabang,
    ),
  );
}

Generator<DataTagihan> _genDataTagihan() {
  return any.combine8(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    _trimmedString,
    (String tglnota, String nonota, String idcust, String customer,
            int jmlTagihan, int jmlBayar, int sisa, String cabang) =>
        DataTagihan(
      tglnota: tglnota,
      nonota: nonota,
      idcust: idcust,
      customer: customer,
      jmlTagihan: jmlTagihan,
      jmlBayar: jmlBayar,
      sisa: sisa,
      cabang: cabang,
    ),
  );
}

Generator<DataTarget2Global> _genDataTarget2Global() {
  return any.combine7(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegDouble,
    (String bulan, String tahun, String sales, String metrik, int target,
            int actual, double percentage) =>
        DataTarget2Global(
      bulan: bulan,
      tahun: tahun,
      sales: sales,
      metrik: metrik,
      target: target,
      actual: actual,
      percentage: percentage,
    ),
  );
}

Generator<DataTarget2Poin> _genDataTarget2Poin() {
  return any.combine6(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegDouble,
    (String bulan, String tahun, String sales, int targetPoin, int actualPoin,
            double percentage) =>
        DataTarget2Poin(
      bulan: bulan,
      tahun: tahun,
      sales: sales,
      targetPoin: targetPoin,
      actualPoin: actualPoin,
      percentage: percentage,
    ),
  );
}

Generator<DataTarget2PoinKategori> _genDataTarget2PoinKategori() {
  return any.combine5(
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegDouble,
    _nonNegInt,
    (String kategori, int targetPoin, int actualPoin, double percentage,
            int insentif) =>
        DataTarget2PoinKategori(
      kategori: kategori,
      targetPoin: targetPoin,
      actualPoin: actualPoin,
      percentage: percentage,
      insentif: insentif,
    ),
  );
}

Generator<DataTarget2PoinProduk> _genDataTarget2PoinProduk() {
  return any.combine5(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    (String idprod, String nama, String sub, int targetPoin, int actualPoin) =>
        DataTarget2PoinProduk(
      idprod: idprod,
      nama: nama,
      sub: sub,
      targetPoin: targetPoin,
      actualPoin: actualPoin,
    ),
  );
}

Generator<DataTarget2Customer> _genDataTarget2Customer() {
  return any.combine4(
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    (String idcust, String nama, int target, int actual) => DataTarget2Customer(
      idcust: idcust,
      nama: nama,
      target: target,
      actual: actual,
    ),
  );
}

Generator<DataTarget2Produk> _genDataTarget2Produk() {
  return any.combine3(
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    (String idprod, String nama, int capaian) => DataTarget2Produk(
      idprod: idprod,
      nama: nama,
      capaian: capaian,
    ),
  );
}

Generator<DataTracking> _genDataTracking() {
  return any.combine10(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    (String a, String b, String c, String d, String e, String f, String g,
            String h, String i, String j) =>
        [a, b, c, d, e, f, g, h, i, j],
  ).bind((fields) {
    return any.always(DataTracking(
      tanggal: fields[0] as String,
      nokend: fields[1] as String,
      sales: fields[2] as String,
      lokasi: fields[3] as String,
      altitude: fields[4] as String,
      kecepatan: fields[5] as String,
      akurasi: fields[6] as String,
      rotasi: fields[7] as String,
      statMock: fields[8] as String,
      statRoot: fields[9] as String,
      idCust: '',
    ));
  }).bind((partial) {
    return _trimmedString.map((idCust) => DataTracking(
          tanggal: partial.tanggal,
          nokend: partial.nokend,
          sales: partial.sales,
          lokasi: partial.lokasi,
          altitude: partial.altitude,
          kecepatan: partial.kecepatan,
          akurasi: partial.akurasi,
          rotasi: partial.rotasi,
          statMock: partial.statMock,
          statRoot: partial.statRoot,
          idCust: idCust,
        ));
  });
}

Generator<DataMintaMuatDetail> _genDataMintaMuatDetail() {
  return any.combine5(
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegDouble,
    (String nonota, String idprod, int dus, int pcs, double tonage) =>
        DataMintaMuatDetail(
      nonota: nonota,
      idprod: idprod,
      dus: dus,
      pcs: pcs,
      tonage: tonage,
    ),
  );
}

Generator<DataMintaMuat> _genDataMintaMuat() {
  return any.combine7(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    (String tanggal, String nonota, String kelilingan, String daerah,
            String sales, String cabang, String statusSync) =>
        DataMintaMuat(
      tanggal: tanggal,
      nonota: nonota,
      kelilingan: kelilingan,
      daerah: daerah,
      sales: sales,
      cabang: cabang,
      statusSync: statusSync,
      details: [], // Test without nested details for round-trip simplicity
    ),
  );
}

Generator<DataRataAmbil> _genDataRataAmbil() {
  return any.combine4(
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegDouble,
    (String idprod, String lastDate, int totalQty, double avgQty) =>
        DataRataAmbil(
      idprod: idprod,
      lastDate: lastDate,
      totalQty: totalQty,
      avgQty: avgQty,
    ),
  );
}

Generator<DataLaporanso> _genDataLaporanso() {
  return any.combine10(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    _trimmedString,
    _trimmedString,
    (String tanggal, String nonota, String daerah, String customer,
            String produk, int qty, int harga, int poin, String tglKirim,
            String nokend) =>
        [tanggal, nonota, daerah, customer, produk, qty, harga, poin,
         tglKirim, nokend],
  ).bind((fields) {
    return any.combine2(
      _trimmedString,
      _trimmedString,
      (String statusKirim, String delnote) => DataLaporanso(
        tanggal: fields[0] as String,
        nonota: fields[1] as String,
        daerah: fields[2] as String,
        customer: fields[3] as String,
        produk: fields[4] as String,
        qty: fields[5] as int,
        harga: fields[6] as int,
        poin: fields[7] as int,
        tglKirim: fields[8] as String,
        nokend: fields[9] as String,
        statusKirim: statusKirim,
        delnote: delnote,
      ),
    );
  });
}

Generator<DataCetakNota> _genDataCetakNota() {
  return any.combine9(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    any.always(<Map<String, dynamic>>[]), // items list - keep simple
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    (String nonota, String tanggal, String customer, String sales,
            List<Map<String, dynamic>> items, int bruto, int diskon, int netto,
            int totalPoin) =>
        DataCetakNota(
      nonota: nonota,
      tanggal: tanggal,
      customer: customer,
      sales: sales,
      items: items,
      bruto: bruto,
      diskon: diskon,
      netto: netto,
      totalPoin: totalPoin,
    ),
  );
}

Generator<DataDenominasi> _genDataDenominasi() {
  return any.combine10(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    (String tanggal, String nokend, String sales, int nota, String createdAt,
            String printedAt, String jenis, int nominal, int jumlah,
            int total) =>
        DataDenominasi(
      tanggal: tanggal,
      nokend: nokend,
      sales: sales,
      nota: nota,
      createdAt: createdAt,
      printedAt: printedAt,
      jenis: jenis,
      nominal: nominal,
      jumlah: jumlah,
      total: total,
    ),
  );
}

Generator<DataUbahkunjung> _genDataUbahkunjung() {
  return any.combine7(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    (String tanggal, String nokend, String nopkh, String keterangan,
            String sales, String cetakjam, String statsync) =>
        DataUbahkunjung(
      tanggal: tanggal,
      nokend: nokend,
      nopkh: nopkh,
      keterangan: keterangan,
      sales: sales,
      cetakjam: cetakjam,
      statsync: statsync,
    ),
  );
}

Generator<DataUbahkunjungDetail> _genDataUbahkunjungDetail() {
  return any.combine10(
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _trimmedString,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    _nonNegInt,
    (String tanggal, String nopkh, String idcust, String nonota, String idprod,
            int isipeti, int isisatu, int turunpeti, int turunsatu,
            int bayarpeti) =>
        [tanggal, nopkh, idcust, nonota, idprod, isipeti, isisatu, turunpeti,
         turunsatu, bayarpeti],
  ).bind((fields) {
    return any.combine7(
      _nonNegInt,
      _nonNegInt,
      _nonNegInt,
      _trimmedString,
      _nonNegInt,
      _trimmedString,
      _trimmedString,
      (int bayarsatu, int nominal, int bayarnominal, String jenis,
              int isjadwal, String statsync, String sales) =>
          DataUbahkunjungDetail(
        tanggal: fields[0] as String,
        nopkh: fields[1] as String,
        idcust: fields[2] as String,
        nonota: fields[3] as String,
        idprod: fields[4] as String,
        isipeti: fields[5] as int,
        isisatu: fields[6] as int,
        turunpeti: fields[7] as int,
        turunsatu: fields[8] as int,
        bayarpeti: fields[9] as int,
        bayarsatu: bayarsatu,
        nominal: nominal,
        bayarnominal: bayarnominal,
        jenis: jenis,
        isjadwal: isjadwal,
        statsync: statsync,
        sales: sales,
      ),
    );
  });
}

// ─── Helper: compare model fields ───────────────────────────────────────────

void _expectDataAbsenEqual(DataAbsen a, DataAbsen b) {
  assert(a.tanggal == b.tanggal && a.waktu == b.waktu &&
      a.nokend == b.nokend && a.sales == b.sales &&
      a.lokasi == b.lokasi && a.altitude == b.altitude &&
      a.kecepatan == b.kecepatan && a.akurasi == b.akurasi &&
      a.statMock == b.statMock && a.statRoot == b.statRoot &&
      a.statusSync == b.statusSync);
}

void _expectDataBiayaRiderEqual(DataBiayaRider a, DataBiayaRider b) {
  assert(a.tanggal == b.tanggal && a.nokend == b.nokend &&
      a.sales == b.sales && a.idbiaya == b.idbiaya &&
      a.createdAt == b.createdAt && a.total == b.total &&
      a.kunciAt == b.kunciAt);
}

void _expectDataBiayaRiderRinciEqual(
    DataBiayaRiderRinci a, DataBiayaRiderRinci b) {
  assert(a.tanggal == b.tanggal && a.nokend == b.nokend &&
      a.sales == b.sales && a.idbiaya == b.idbiaya &&
      a.createdAt == b.createdAt && a.jenis == b.jenis &&
      a.catatan == b.catatan && a.cBayar == b.cBayar &&
      a.nominal == b.nominal);
}

void _expectDataHadiahEqual(DataHadiah a, DataHadiah b) {
  assert(a.tanggal == b.tanggal && a.idcust == b.idcust &&
      a.customer == b.customer && a.sales == b.sales &&
      a.item == b.item && a.qty == b.qty &&
      a.statusSync == b.statusSync);
}

void _expectDataKompetitorEqual(DataKompetitor a, DataKompetitor b) {
  assert(a.tanggal == b.tanggal && a.idcust == b.idcust &&
      a.customer == b.customer && a.produk == b.produk &&
      a.harga == b.harga && a.qty == b.qty &&
      a.sales == b.sales && a.statusSync == b.statusSync);
}

void _expectDataPkbEqual(DataPkb a, DataPkb b) {
  assert(a.nopkb == b.nopkb && a.tanggal == b.tanggal &&
      a.idcust == b.idcust && a.nama == b.nama &&
      a.ktp == b.ktp && a.npwp == b.npwp &&
      a.alamatusaha == b.alamatusaha && a.alamatrumah == b.alamatrumah &&
      a.rtrumah == b.rtrumah && a.rwrumah == b.rwrumah &&
      a.desarumah == b.desarumah && a.camatrumah == b.camatrumah &&
      a.kabkodyarumah == b.kabkodyarumah && a.daerah == b.daerah &&
      a.telp1 == b.telp1 && a.telp2 == b.telp2 &&
      a.carabayar == b.carabayar && a.statcust == b.statcust &&
      a.salespkb == b.salespkb && a.statsync == b.statsync &&
      a.namatoko == b.namatoko && a.koordinat == b.koordinat);
}

void _expectDataSampelEqual(DataSampel a, DataSampel b) {
  assert(a.tgl == b.tgl && a.nonota == b.nonota &&
      a.kelilingan == b.kelilingan && a.idCust == b.idCust &&
      a.daerah == b.daerah && a.customer == b.customer &&
      a.totalTransaksi == b.totalTransaksi && a.statusSync == b.statusSync &&
      a.sales == b.sales && a.cabang == b.cabang);
}

void _expectDataTagihanEqual(DataTagihan a, DataTagihan b) {
  assert(a.tglnota == b.tglnota && a.nonota == b.nonota &&
      a.idcust == b.idcust && a.customer == b.customer &&
      a.jmlTagihan == b.jmlTagihan && a.jmlBayar == b.jmlBayar &&
      a.sisa == b.sisa && a.cabang == b.cabang);
}

void _expectDataTarget2GlobalEqual(DataTarget2Global a, DataTarget2Global b) {
  assert(a.bulan == b.bulan && a.tahun == b.tahun &&
      a.sales == b.sales && a.metrik == b.metrik &&
      a.target == b.target && a.actual == b.actual &&
      a.percentage == b.percentage);
}

void _expectDataTarget2PoinEqual(DataTarget2Poin a, DataTarget2Poin b) {
  assert(a.bulan == b.bulan && a.tahun == b.tahun &&
      a.sales == b.sales && a.targetPoin == b.targetPoin &&
      a.actualPoin == b.actualPoin && a.percentage == b.percentage);
}

void _expectDataTarget2PoinKategoriEqual(
    DataTarget2PoinKategori a, DataTarget2PoinKategori b) {
  assert(a.kategori == b.kategori && a.targetPoin == b.targetPoin &&
      a.actualPoin == b.actualPoin && a.percentage == b.percentage &&
      a.insentif == b.insentif);
}

void _expectDataTarget2PoinProdukEqual(
    DataTarget2PoinProduk a, DataTarget2PoinProduk b) {
  assert(a.idprod == b.idprod && a.nama == b.nama &&
      a.sub == b.sub && a.targetPoin == b.targetPoin &&
      a.actualPoin == b.actualPoin);
}

void _expectDataTarget2CustomerEqual(
    DataTarget2Customer a, DataTarget2Customer b) {
  assert(a.idcust == b.idcust && a.nama == b.nama &&
      a.target == b.target && a.actual == b.actual);
}

void _expectDataTarget2ProdukEqual(DataTarget2Produk a, DataTarget2Produk b) {
  assert(a.idprod == b.idprod && a.nama == b.nama && a.capaian == b.capaian);
}

void _expectDataTrackingEqual(DataTracking a, DataTracking b) {
  assert(a.tanggal == b.tanggal && a.nokend == b.nokend &&
      a.sales == b.sales && a.lokasi == b.lokasi &&
      a.altitude == b.altitude && a.kecepatan == b.kecepatan &&
      a.akurasi == b.akurasi && a.rotasi == b.rotasi &&
      a.statMock == b.statMock && a.statRoot == b.statRoot &&
      a.idCust == b.idCust);
}

void _expectDataMintaMuatEqual(DataMintaMuat a, DataMintaMuat b) {
  assert(a.tanggal == b.tanggal && a.nonota == b.nonota &&
      a.kelilingan == b.kelilingan && a.daerah == b.daerah &&
      a.sales == b.sales && a.cabang == b.cabang &&
      a.statusSync == b.statusSync && a.details.length == b.details.length);
}

void _expectDataMintaMuatDetailEqual(
    DataMintaMuatDetail a, DataMintaMuatDetail b) {
  assert(a.nonota == b.nonota && a.idprod == b.idprod &&
      a.dus == b.dus && a.pcs == b.pcs && a.tonage == b.tonage);
}

void _expectDataRataAmbilEqual(DataRataAmbil a, DataRataAmbil b) {
  assert(a.idprod == b.idprod && a.lastDate == b.lastDate &&
      a.totalQty == b.totalQty && a.avgQty == b.avgQty);
}

void _expectDataLaporansoEqual(DataLaporanso a, DataLaporanso b) {
  assert(a.tanggal == b.tanggal && a.nonota == b.nonota &&
      a.daerah == b.daerah && a.customer == b.customer &&
      a.produk == b.produk && a.qty == b.qty &&
      a.harga == b.harga && a.poin == b.poin &&
      a.tglKirim == b.tglKirim && a.nokend == b.nokend &&
      a.statusKirim == b.statusKirim && a.delnote == b.delnote);
}

void _expectDataCetakNotaEqual(DataCetakNota a, DataCetakNota b) {
  assert(a.nonota == b.nonota && a.tanggal == b.tanggal &&
      a.customer == b.customer && a.sales == b.sales &&
      a.bruto == b.bruto && a.diskon == b.diskon &&
      a.netto == b.netto && a.totalPoin == b.totalPoin &&
      a.items.length == b.items.length);
}

void _expectDataDenominasiEqual(DataDenominasi a, DataDenominasi b) {
  assert(a.tanggal == b.tanggal && a.nokend == b.nokend &&
      a.sales == b.sales && a.nota == b.nota &&
      a.createdAt == b.createdAt && a.printedAt == b.printedAt &&
      a.jenis == b.jenis && a.nominal == b.nominal &&
      a.jumlah == b.jumlah && a.total == b.total);
}

void _expectDataUbahkunjungEqual(DataUbahkunjung a, DataUbahkunjung b) {
  assert(a.tanggal == b.tanggal && a.nokend == b.nokend &&
      a.nopkh == b.nopkh && a.keterangan == b.keterangan &&
      a.sales == b.sales && a.cetakjam == b.cetakjam &&
      a.statsync == b.statsync);
}

void _expectDataUbahkunjungDetailEqual(
    DataUbahkunjungDetail a, DataUbahkunjungDetail b) {
  assert(a.tanggal == b.tanggal && a.nopkh == b.nopkh &&
      a.idcust == b.idcust && a.nonota == b.nonota &&
      a.idprod == b.idprod && a.isipeti == b.isipeti &&
      a.isisatu == b.isisatu && a.turunpeti == b.turunpeti &&
      a.turunsatu == b.turunsatu && a.bayarpeti == b.bayarpeti &&
      a.bayarsatu == b.bayarsatu && a.nominal == b.nominal &&
      a.bayarnominal == b.bayarnominal && a.jenis == b.jenis &&
      a.isjadwal == b.isjadwal && a.statsync == b.statsync &&
      a.sales == b.sales);
}

// ─── Property Tests ─────────────────────────────────────────────────────────

void main() {
  // ==========================================================================
  // Property 1: Model JSON serialization round-trip
  // **Validates: Requirements 28.2, 28.5**
  //
  // For any valid data model instance, calling fromJson(instance.toJson())
  // SHALL produce an object whose fields are all equal to the original.
  // ==========================================================================
  group('Property 1: Model JSON serialization round-trip', () {
    Glados(_genDataAbsen()).test(
      'DataAbsen: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataAbsen.fromJson(original.toJson());
        _expectDataAbsenEqual(original, restored);
      },
    );

    Glados(_genDataBiayaRider()).test(
      'DataBiayaRider: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataBiayaRider.fromJson(original.toJson());
        _expectDataBiayaRiderEqual(original, restored);
      },
    );

    Glados(_genDataBiayaRiderRinci()).test(
      'DataBiayaRiderRinci: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataBiayaRiderRinci.fromJson(original.toJson());
        _expectDataBiayaRiderRinciEqual(original, restored);
      },
    );

    Glados(_genDataHadiah()).test(
      'DataHadiah: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataHadiah.fromJson(original.toJson());
        _expectDataHadiahEqual(original, restored);
      },
    );

    Glados(_genDataKompetitor()).test(
      'DataKompetitor: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataKompetitor.fromJson(original.toJson());
        _expectDataKompetitorEqual(original, restored);
      },
    );

    Glados(_genDataPkb()).test(
      'DataPkb: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataPkb.fromJson(original.toJson());
        _expectDataPkbEqual(original, restored);
      },
    );

    Glados(_genDataSampel()).test(
      'DataSampel: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataSampel.fromJson(original.toJson());
        _expectDataSampelEqual(original, restored);
      },
    );

    Glados(_genDataTagihan()).test(
      'DataTagihan: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTagihan.fromJson(original.toJson());
        _expectDataTagihanEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Global()).test(
      'DataTarget2Global: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTarget2Global.fromJson(original.toJson());
        _expectDataTarget2GlobalEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Poin()).test(
      'DataTarget2Poin: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTarget2Poin.fromJson(original.toJson());
        _expectDataTarget2PoinEqual(original, restored);
      },
    );

    Glados(_genDataTarget2PoinKategori()).test(
      'DataTarget2PoinKategori: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTarget2PoinKategori.fromJson(original.toJson());
        _expectDataTarget2PoinKategoriEqual(original, restored);
      },
    );

    Glados(_genDataTarget2PoinProduk()).test(
      'DataTarget2PoinProduk: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTarget2PoinProduk.fromJson(original.toJson());
        _expectDataTarget2PoinProdukEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Customer()).test(
      'DataTarget2Customer: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTarget2Customer.fromJson(original.toJson());
        _expectDataTarget2CustomerEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Produk()).test(
      'DataTarget2Produk: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTarget2Produk.fromJson(original.toJson());
        _expectDataTarget2ProdukEqual(original, restored);
      },
    );

    Glados(_genDataTracking()).test(
      'DataTracking: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataTracking.fromJson(original.toJson());
        _expectDataTrackingEqual(original, restored);
      },
    );

    Glados(_genDataMintaMuat()).test(
      'DataMintaMuat: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataMintaMuat.fromJson(original.toJson());
        _expectDataMintaMuatEqual(original, restored);
      },
    );

    Glados(_genDataMintaMuatDetail()).test(
      'DataMintaMuatDetail: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataMintaMuatDetail.fromJson(original.toJson());
        _expectDataMintaMuatDetailEqual(original, restored);
      },
    );

    Glados(_genDataRataAmbil()).test(
      'DataRataAmbil: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataRataAmbil.fromJson(original.toJson());
        _expectDataRataAmbilEqual(original, restored);
      },
    );

    Glados(_genDataLaporanso()).test(
      'DataLaporanso: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataLaporanso.fromJson(original.toJson());
        _expectDataLaporansoEqual(original, restored);
      },
    );

    Glados(_genDataCetakNota()).test(
      'DataCetakNota: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataCetakNota.fromJson(original.toJson());
        _expectDataCetakNotaEqual(original, restored);
      },
    );

    Glados(_genDataDenominasi()).test(
      'DataDenominasi: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataDenominasi.fromJson(original.toJson());
        _expectDataDenominasiEqual(original, restored);
      },
    );

    Glados(_genDataUbahkunjung()).test(
      'DataUbahkunjung: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataUbahkunjung.fromJson(original.toJson());
        _expectDataUbahkunjungEqual(original, restored);
      },
    );

    Glados(_genDataUbahkunjungDetail()).test(
      'DataUbahkunjungDetail: fromJson(toJson()) round-trip',
      (original) {
        final restored = DataUbahkunjungDetail.fromJson(original.toJson());
        _expectDataUbahkunjungDetailEqual(original, restored);
      },
    );
  });

  // ==========================================================================
  // Property 2: Model Map serialization round-trip
  // **Validates: Requirements 28.3, 28.5**
  //
  // For any valid data model instance of any transaction type,
  // calling fromMap(instance.toMap()) SHALL produce an object whose fields
  // are all equal to the original instance.
  // ==========================================================================
  group('Property 2: Model Map serialization round-trip', () {
    Glados(_genDataAbsen()).test(
      'DataAbsen: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataAbsen.fromMap(original.toMap());
        _expectDataAbsenEqual(original, restored);
      },
    );

    Glados(_genDataBiayaRider()).test(
      'DataBiayaRider: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataBiayaRider.fromMap(original.toMap());
        _expectDataBiayaRiderEqual(original, restored);
      },
    );

    Glados(_genDataBiayaRiderRinci()).test(
      'DataBiayaRiderRinci: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataBiayaRiderRinci.fromMap(original.toMap());
        _expectDataBiayaRiderRinciEqual(original, restored);
      },
    );

    Glados(_genDataHadiah()).test(
      'DataHadiah: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataHadiah.fromMap(original.toMap());
        _expectDataHadiahEqual(original, restored);
      },
    );

    Glados(_genDataKompetitor()).test(
      'DataKompetitor: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataKompetitor.fromMap(original.toMap());
        _expectDataKompetitorEqual(original, restored);
      },
    );

    Glados(_genDataPkb()).test(
      'DataPkb: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataPkb.fromMap(original.toMap());
        _expectDataPkbEqual(original, restored);
      },
    );

    Glados(_genDataSampel()).test(
      'DataSampel: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataSampel.fromMap(original.toMap());
        _expectDataSampelEqual(original, restored);
      },
    );

    Glados(_genDataTagihan()).test(
      'DataTagihan: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTagihan.fromMap(original.toMap());
        _expectDataTagihanEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Global()).test(
      'DataTarget2Global: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTarget2Global.fromMap(original.toMap());
        _expectDataTarget2GlobalEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Poin()).test(
      'DataTarget2Poin: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTarget2Poin.fromMap(original.toMap());
        _expectDataTarget2PoinEqual(original, restored);
      },
    );

    Glados(_genDataTarget2PoinKategori()).test(
      'DataTarget2PoinKategori: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTarget2PoinKategori.fromMap(original.toMap());
        _expectDataTarget2PoinKategoriEqual(original, restored);
      },
    );

    Glados(_genDataTarget2PoinProduk()).test(
      'DataTarget2PoinProduk: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTarget2PoinProduk.fromMap(original.toMap());
        _expectDataTarget2PoinProdukEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Customer()).test(
      'DataTarget2Customer: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTarget2Customer.fromMap(original.toMap());
        _expectDataTarget2CustomerEqual(original, restored);
      },
    );

    Glados(_genDataTarget2Produk()).test(
      'DataTarget2Produk: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTarget2Produk.fromMap(original.toMap());
        _expectDataTarget2ProdukEqual(original, restored);
      },
    );

    Glados(_genDataTracking()).test(
      'DataTracking: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataTracking.fromMap(original.toMap());
        _expectDataTrackingEqual(original, restored);
      },
    );

    Glados(_genDataMintaMuat()).test(
      'DataMintaMuat: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataMintaMuat.fromMap(original.toMap());
        _expectDataMintaMuatEqual(original, restored);
      },
    );

    Glados(_genDataMintaMuatDetail()).test(
      'DataMintaMuatDetail: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataMintaMuatDetail.fromMap(original.toMap());
        _expectDataMintaMuatDetailEqual(original, restored);
      },
    );

    Glados(_genDataRataAmbil()).test(
      'DataRataAmbil: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataRataAmbil.fromMap(original.toMap());
        _expectDataRataAmbilEqual(original, restored);
      },
    );

    Glados(_genDataLaporanso()).test(
      'DataLaporanso: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataLaporanso.fromMap(original.toMap());
        _expectDataLaporansoEqual(original, restored);
      },
    );

    Glados(_genDataCetakNota()).test(
      'DataCetakNota: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataCetakNota.fromMap(original.toMap());
        _expectDataCetakNotaEqual(original, restored);
      },
    );

    Glados(_genDataDenominasi()).test(
      'DataDenominasi: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataDenominasi.fromMap(original.toMap());
        _expectDataDenominasiEqual(original, restored);
      },
    );

    Glados(_genDataUbahkunjung()).test(
      'DataUbahkunjung: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataUbahkunjung.fromMap(original.toMap());
        _expectDataUbahkunjungEqual(original, restored);
      },
    );

    Glados(_genDataUbahkunjungDetail()).test(
      'DataUbahkunjungDetail: fromMap(toMap()) round-trip',
      (original) {
        final restored = DataUbahkunjungDetail.fromMap(original.toMap());
        _expectDataUbahkunjungDetailEqual(original, restored);
      },
    );
  });

  // ==========================================================================
  // Property 3: Model deserialization null safety
  // **Validates: Requirements 28.4**
  //
  // For any Map<String, dynamic> with arbitrarily null or missing fields,
  // calling fromJson or fromMap on any model class SHALL NOT throw an
  // exception, and SHALL assign type-appropriate defaults
  // ('' for String, 0 for int, 0.0 for double, [] for List).
  // ==========================================================================
  group('Property 3: Model deserialization null safety', () {
    // Test with completely empty maps
    Glados(any.always(<String, dynamic>{})).test(
      'All models handle empty map via fromJson without throwing',
      (emptyMap) {
        // fromJson with empty map — no exception
        final absen = DataAbsen.fromJson(emptyMap);
        assert(absen.tanggal == '' && absen.statusSync == '');

        final biayaRider = DataBiayaRider.fromJson(emptyMap);
        assert(biayaRider.total == 0 && biayaRider.tanggal == '');

        final biayaRiderRinci = DataBiayaRiderRinci.fromJson(emptyMap);
        assert(biayaRiderRinci.nominal == 0 && biayaRiderRinci.jenis == '');

        final hadiah = DataHadiah.fromJson(emptyMap);
        assert(hadiah.qty == 0 && hadiah.customer == '');

        final kompetitor = DataKompetitor.fromJson(emptyMap);
        assert(kompetitor.harga == 0 && kompetitor.qty == 0);

        final pkb = DataPkb.fromJson(emptyMap);
        assert(pkb.nopkb == '' && pkb.koordinat == '');

        final sampel = DataSampel.fromJson(emptyMap);
        assert(sampel.totalTransaksi == 0 && sampel.tgl == '');

        final tagihan = DataTagihan.fromJson(emptyMap);
        assert(tagihan.jmlTagihan == 0 && tagihan.sisa == 0);

        final target2Global = DataTarget2Global.fromJson(emptyMap);
        assert(target2Global.target == 0 && target2Global.percentage == 0.0);

        final target2Poin = DataTarget2Poin.fromJson(emptyMap);
        assert(target2Poin.targetPoin == 0 && target2Poin.percentage == 0.0);

        final target2PoinKategori = DataTarget2PoinKategori.fromJson(emptyMap);
        assert(target2PoinKategori.insentif == 0 &&
            target2PoinKategori.percentage == 0.0);

        final target2PoinProduk = DataTarget2PoinProduk.fromJson(emptyMap);
        assert(target2PoinProduk.targetPoin == 0 &&
            target2PoinProduk.idprod == '');

        final target2Customer = DataTarget2Customer.fromJson(emptyMap);
        assert(target2Customer.target == 0 && target2Customer.nama == '');

        final target2Produk = DataTarget2Produk.fromJson(emptyMap);
        assert(target2Produk.capaian == 0 && target2Produk.idprod == '');

        final tracking = DataTracking.fromJson(emptyMap);
        assert(tracking.lokasi == '' && tracking.idCust == '');

        final mintaMuat = DataMintaMuat.fromJson(emptyMap);
        assert(mintaMuat.details.isEmpty && mintaMuat.tanggal == '');

        final mintaMuatDetail = DataMintaMuatDetail.fromJson(emptyMap);
        assert(mintaMuatDetail.dus == 0 && mintaMuatDetail.tonage == 0.0);

        final rataAmbil = DataRataAmbil.fromJson(emptyMap);
        assert(rataAmbil.totalQty == 0 && rataAmbil.avgQty == 0.0);

        final laporanso = DataLaporanso.fromJson(emptyMap);
        assert(laporanso.qty == 0 && laporanso.harga == 0);

        final cetakNota = DataCetakNota.fromJson(emptyMap);
        assert(cetakNota.bruto == 0 && cetakNota.items.isEmpty);

        final denominasi = DataDenominasi.fromJson(emptyMap);
        assert(denominasi.nominal == 0 && denominasi.total == 0);

        final ubahkunjung = DataUbahkunjung.fromJson(emptyMap);
        assert(ubahkunjung.tanggal == '' && ubahkunjung.statsync == '');

        final ubahkunjungDetail = DataUbahkunjungDetail.fromJson(emptyMap);
        assert(ubahkunjungDetail.isipeti == 0 &&
            ubahkunjungDetail.bayarnominal == 0);
      },
    );

    Glados(any.always(<String, dynamic>{})).test(
      'All models handle empty map via fromMap without throwing',
      (emptyMap) {
        // fromMap with empty map — no exception
        final absen = DataAbsen.fromMap(emptyMap);
        assert(absen.tanggal == '' && absen.statusSync == '');

        final biayaRider = DataBiayaRider.fromMap(emptyMap);
        assert(biayaRider.total == 0 && biayaRider.tanggal == '');

        final biayaRiderRinci = DataBiayaRiderRinci.fromMap(emptyMap);
        assert(biayaRiderRinci.nominal == 0 && biayaRiderRinci.jenis == '');

        final hadiah = DataHadiah.fromMap(emptyMap);
        assert(hadiah.qty == 0 && hadiah.customer == '');

        final kompetitor = DataKompetitor.fromMap(emptyMap);
        assert(kompetitor.harga == 0 && kompetitor.qty == 0);

        final pkb = DataPkb.fromMap(emptyMap);
        assert(pkb.nopkb == '' && pkb.koordinat == '');

        final sampel = DataSampel.fromMap(emptyMap);
        assert(sampel.totalTransaksi == 0 && sampel.tgl == '');

        final tagihan = DataTagihan.fromMap(emptyMap);
        assert(tagihan.jmlTagihan == 0 && tagihan.sisa == 0);

        final target2Global = DataTarget2Global.fromMap(emptyMap);
        assert(target2Global.target == 0 && target2Global.percentage == 0.0);

        final target2Poin = DataTarget2Poin.fromMap(emptyMap);
        assert(target2Poin.targetPoin == 0 && target2Poin.percentage == 0.0);

        final target2PoinKategori = DataTarget2PoinKategori.fromMap(emptyMap);
        assert(target2PoinKategori.insentif == 0 &&
            target2PoinKategori.percentage == 0.0);

        final target2PoinProduk = DataTarget2PoinProduk.fromMap(emptyMap);
        assert(target2PoinProduk.targetPoin == 0 &&
            target2PoinProduk.idprod == '');

        final target2Customer = DataTarget2Customer.fromMap(emptyMap);
        assert(target2Customer.target == 0 && target2Customer.nama == '');

        final target2Produk = DataTarget2Produk.fromMap(emptyMap);
        assert(target2Produk.capaian == 0 && target2Produk.idprod == '');

        final tracking = DataTracking.fromMap(emptyMap);
        assert(tracking.lokasi == '' && tracking.idCust == '');

        final mintaMuat = DataMintaMuat.fromMap(emptyMap);
        assert(mintaMuat.details.isEmpty && mintaMuat.tanggal == '');

        final mintaMuatDetail = DataMintaMuatDetail.fromMap(emptyMap);
        assert(mintaMuatDetail.dus == 0 && mintaMuatDetail.tonage == 0.0);

        final rataAmbil = DataRataAmbil.fromMap(emptyMap);
        assert(rataAmbil.totalQty == 0 && rataAmbil.avgQty == 0.0);

        final laporanso = DataLaporanso.fromMap(emptyMap);
        assert(laporanso.qty == 0 && laporanso.harga == 0);

        final cetakNota = DataCetakNota.fromMap(emptyMap);
        assert(cetakNota.bruto == 0 && cetakNota.items.isEmpty);

        final denominasi = DataDenominasi.fromMap(emptyMap);
        assert(denominasi.nominal == 0 && denominasi.total == 0);

        final ubahkunjung = DataUbahkunjung.fromMap(emptyMap);
        assert(ubahkunjung.tanggal == '' && ubahkunjung.statsync == '');

        final ubahkunjungDetail = DataUbahkunjungDetail.fromMap(emptyMap);
        assert(ubahkunjungDetail.isipeti == 0 &&
            ubahkunjungDetail.bayarnominal == 0);
      },
    );

    // Test with maps containing explicit null values
    Glados(any.always(<String, dynamic>{
      'tanggal': null,
      'waktu': null,
      'nokend': null,
      'sales': null,
      'lokasi': null,
      'altitude': null,
      'kecepatan': null,
      'akurasi': null,
      'stat_mock': null,
      'stat_root': null,
      'status_sync': null,
      'total': null,
      'nominal': null,
      'qty': null,
      'harga': null,
      'percentage': null,
      'target': null,
      'actual': null,
      'target_poin': null,
      'actual_poin': null,
      'insentif': null,
      'capaian': null,
      'dus': null,
      'pcs': null,
      'tonage': null,
      'total_qty': null,
      'avg_qty': null,
      'bruto': null,
      'diskon': null,
      'netto': null,
      'total_poin': null,
      'nota': null,
      'jumlah': null,
      'isipeti': null,
      'isisatu': null,
      'turunpeti': null,
      'turunsatu': null,
      'bayarpeti': null,
      'bayarsatu': null,
      'bayarnominal': null,
      'isjadwal': null,
      'items': null,
      'details': null,
      'jml_tagihan': null,
      'jml_bayar': null,
      'sisa': null,
      'total_transaksi': null,
    })).test(
      'All models handle null values via fromJson without throwing',
      (nullMap) {
        // All these should not throw — they should use default values
        final absen = DataAbsen.fromJson(nullMap);
        assert(absen.tanggal == '' && absen.statusSync == '');

        final biayaRider = DataBiayaRider.fromJson(nullMap);
        assert(biayaRider.total == 0);

        final biayaRiderRinci = DataBiayaRiderRinci.fromJson(nullMap);
        assert(biayaRiderRinci.nominal == 0);

        final hadiah = DataHadiah.fromJson(nullMap);
        assert(hadiah.qty == 0);

        final kompetitor = DataKompetitor.fromJson(nullMap);
        assert(kompetitor.harga == 0 && kompetitor.qty == 0);

        final pkb = DataPkb.fromJson(nullMap);
        assert(pkb.nopkb == '');

        final sampel = DataSampel.fromJson(nullMap);
        assert(sampel.totalTransaksi == 0);

        final tagihan = DataTagihan.fromJson(nullMap);
        assert(tagihan.jmlTagihan == 0 && tagihan.sisa == 0);

        final target2Global = DataTarget2Global.fromJson(nullMap);
        assert(target2Global.target == 0 && target2Global.percentage == 0.0);

        final target2Poin = DataTarget2Poin.fromJson(nullMap);
        assert(target2Poin.targetPoin == 0);

        final target2PoinKategori = DataTarget2PoinKategori.fromJson(nullMap);
        assert(target2PoinKategori.insentif == 0);

        final target2PoinProduk = DataTarget2PoinProduk.fromJson(nullMap);
        assert(target2PoinProduk.targetPoin == 0);

        final target2Customer = DataTarget2Customer.fromJson(nullMap);
        assert(target2Customer.target == 0);

        final target2Produk = DataTarget2Produk.fromJson(nullMap);
        assert(target2Produk.capaian == 0);

        final tracking = DataTracking.fromJson(nullMap);
        assert(tracking.lokasi == '');

        final mintaMuat = DataMintaMuat.fromJson(nullMap);
        assert(mintaMuat.details.isEmpty);

        final mintaMuatDetail = DataMintaMuatDetail.fromJson(nullMap);
        assert(mintaMuatDetail.dus == 0 && mintaMuatDetail.tonage == 0.0);

        final rataAmbil = DataRataAmbil.fromJson(nullMap);
        assert(rataAmbil.totalQty == 0 && rataAmbil.avgQty == 0.0);

        final laporanso = DataLaporanso.fromJson(nullMap);
        assert(laporanso.qty == 0);

        final cetakNota = DataCetakNota.fromJson(nullMap);
        assert(cetakNota.bruto == 0 && cetakNota.items.isEmpty);

        final denominasi = DataDenominasi.fromJson(nullMap);
        assert(denominasi.nominal == 0 && denominasi.total == 0);

        final ubahkunjung = DataUbahkunjung.fromJson(nullMap);
        assert(ubahkunjung.tanggal == '');

        final ubahkunjungDetail = DataUbahkunjungDetail.fromJson(nullMap);
        assert(ubahkunjungDetail.isipeti == 0 &&
            ubahkunjungDetail.bayarnominal == 0);
      },
    );

    // Test with maps containing null values via fromMap
    Glados(any.always(<String, dynamic>{
      'tanggal': null,
      'waktu': null,
      'nokend': null,
      'sales': null,
      'lokasi': null,
      'altitude': null,
      'kecepatan': null,
      'akurasi': null,
      'stat_mock': null,
      'stat_root': null,
      'status_sync': null,
      'total': null,
      'nominal': null,
      'qty': null,
      'harga': null,
      'percentage': null,
      'target': null,
      'actual': null,
      'target_poin': null,
      'actual_poin': null,
      'insentif': null,
      'capaian': null,
      'dus': null,
      'pcs': null,
      'tonage': null,
      'total_qty': null,
      'avg_qty': null,
      'bruto': null,
      'diskon': null,
      'netto': null,
      'total_poin': null,
      'nota': null,
      'jumlah': null,
      'isipeti': null,
      'isisatu': null,
      'turunpeti': null,
      'turunsatu': null,
      'bayarpeti': null,
      'bayarsatu': null,
      'bayarnominal': null,
      'isjadwal': null,
      'items': null,
      'details': null,
      'jml_tagihan': null,
      'jml_bayar': null,
      'sisa': null,
      'total_transaksi': null,
    })).test(
      'All models handle null values via fromMap without throwing',
      (nullMap) {
        final absen = DataAbsen.fromMap(nullMap);
        assert(absen.tanggal == '' && absen.statusSync == '');

        final biayaRider = DataBiayaRider.fromMap(nullMap);
        assert(biayaRider.total == 0);

        final biayaRiderRinci = DataBiayaRiderRinci.fromMap(nullMap);
        assert(biayaRiderRinci.nominal == 0);

        final hadiah = DataHadiah.fromMap(nullMap);
        assert(hadiah.qty == 0);

        final kompetitor = DataKompetitor.fromMap(nullMap);
        assert(kompetitor.harga == 0 && kompetitor.qty == 0);

        final pkb = DataPkb.fromMap(nullMap);
        assert(pkb.nopkb == '');

        final sampel = DataSampel.fromMap(nullMap);
        assert(sampel.totalTransaksi == 0);

        final tagihan = DataTagihan.fromMap(nullMap);
        assert(tagihan.jmlTagihan == 0 && tagihan.sisa == 0);

        final target2Global = DataTarget2Global.fromMap(nullMap);
        assert(target2Global.target == 0 && target2Global.percentage == 0.0);

        final target2Poin = DataTarget2Poin.fromMap(nullMap);
        assert(target2Poin.targetPoin == 0);

        final target2PoinKategori = DataTarget2PoinKategori.fromMap(nullMap);
        assert(target2PoinKategori.insentif == 0);

        final target2PoinProduk = DataTarget2PoinProduk.fromMap(nullMap);
        assert(target2PoinProduk.targetPoin == 0);

        final target2Customer = DataTarget2Customer.fromMap(nullMap);
        assert(target2Customer.target == 0);

        final target2Produk = DataTarget2Produk.fromMap(nullMap);
        assert(target2Produk.capaian == 0);

        final tracking = DataTracking.fromMap(nullMap);
        assert(tracking.lokasi == '');

        final mintaMuat = DataMintaMuat.fromMap(nullMap);
        assert(mintaMuat.details.isEmpty);

        final mintaMuatDetail = DataMintaMuatDetail.fromMap(nullMap);
        assert(mintaMuatDetail.dus == 0 && mintaMuatDetail.tonage == 0.0);

        final rataAmbil = DataRataAmbil.fromMap(nullMap);
        assert(rataAmbil.totalQty == 0 && rataAmbil.avgQty == 0.0);

        final laporanso = DataLaporanso.fromMap(nullMap);
        assert(laporanso.qty == 0);

        final cetakNota = DataCetakNota.fromMap(nullMap);
        assert(cetakNota.bruto == 0 && cetakNota.items.isEmpty);

        final denominasi = DataDenominasi.fromMap(nullMap);
        assert(denominasi.nominal == 0 && denominasi.total == 0);

        final ubahkunjung = DataUbahkunjung.fromMap(nullMap);
        assert(ubahkunjung.tanggal == '');

        final ubahkunjungDetail = DataUbahkunjungDetail.fromMap(nullMap);
        assert(ubahkunjungDetail.isipeti == 0 &&
            ubahkunjungDetail.bayarnominal == 0);
      },
    );

    // Test with random maps that have some fields present and some missing
    Glados(any.map(any.letterOrDigits, any.letterOrDigits)).test(
      'Models handle random string maps via fromJson without throwing',
      (randomMap) {
        final map = randomMap.cast<String, dynamic>();
        // None of these should throw
        DataAbsen.fromJson(map);
        DataBiayaRider.fromJson(map);
        DataBiayaRiderRinci.fromJson(map);
        DataHadiah.fromJson(map);
        DataKompetitor.fromJson(map);
        DataPkb.fromJson(map);
        DataSampel.fromJson(map);
        DataTagihan.fromJson(map);
        DataTarget2Global.fromJson(map);
        DataTarget2Poin.fromJson(map);
        DataTarget2PoinKategori.fromJson(map);
        DataTarget2PoinProduk.fromJson(map);
        DataTarget2Customer.fromJson(map);
        DataTarget2Produk.fromJson(map);
        DataTracking.fromJson(map);
        DataMintaMuat.fromJson(map);
        DataMintaMuatDetail.fromJson(map);
        DataRataAmbil.fromJson(map);
        DataLaporanso.fromJson(map);
        DataCetakNota.fromJson(map);
        DataDenominasi.fromJson(map);
        DataUbahkunjung.fromJson(map);
        DataUbahkunjungDetail.fromJson(map);
      },
    );

    Glados(any.map(any.letterOrDigits, any.letterOrDigits)).test(
      'Models handle random string maps via fromMap without throwing',
      (randomMap) {
        final map = randomMap.cast<String, dynamic>();
        // None of these should throw
        DataAbsen.fromMap(map);
        DataBiayaRider.fromMap(map);
        DataBiayaRiderRinci.fromMap(map);
        DataHadiah.fromMap(map);
        DataKompetitor.fromMap(map);
        DataPkb.fromMap(map);
        DataSampel.fromMap(map);
        DataTagihan.fromMap(map);
        DataTarget2Global.fromMap(map);
        DataTarget2Poin.fromMap(map);
        DataTarget2PoinKategori.fromMap(map);
        DataTarget2PoinProduk.fromMap(map);
        DataTarget2Customer.fromMap(map);
        DataTarget2Produk.fromMap(map);
        DataTracking.fromMap(map);
        DataMintaMuat.fromMap(map);
        DataMintaMuatDetail.fromMap(map);
        DataRataAmbil.fromMap(map);
        DataLaporanso.fromMap(map);
        DataCetakNota.fromMap(map);
        DataDenominasi.fromMap(map);
        DataUbahkunjung.fromMap(map);
        DataUbahkunjungDetail.fromMap(map);
      },
    );
  });
}
