program TUNI_SHOP_POS;

{$mode objfpc}{$H+}

uses
  Crt, SysUtils;

const
  MAX_PRODUK = 10;

type
  TProduk = record
    kode: string;
    nama: string;
    harga: Int64;
    stok: Integer;
  end;

var
  Produk: array[1..MAX_PRODUK] of TProduk;
  Keranjang: array[1..MAX_PRODUK] of Integer;
  JumlahTransaksi: Integer;
  TotalPenjualan, TotalDiskon, TotalItemTerjual: Int64;
  NomorTransaksi: Integer;
  Pilihan: string;

var
  W, M: Integer;

procedure Chip(bg, fg: Byte; teks: string);
begin
  TextBackground(bg);
  TextColor(fg);
  Write(teks);
  TextBackground(Black);
  TextColor(White);
end;

function Pas(teks: string; n: Integer): string;
begin
  Pas := Copy(teks + StringOfChar(' ', n), 1, n);
end;

procedure Blok(bg, fg: Byte; teks: string);
begin
  Write(StringOfChar(' ', M));
  Chip(bg, fg, Pas(teks, W));
  Writeln;
end;

procedure Sisi(bg, fg: Byte; kiri, kanan: string);
begin
  Blok(bg, fg, '  ' + Pas(kiri, W - 4 - Length(kanan)) + kanan);
end;

procedure Kartu(bg: Byte; judul, isi: string);
begin
  if bg <> Green then bg := LightGray;
  Blok(bg, Black, '');
  Sisi(bg, Black, judul, isi);
  Blok(bg, Black, '');
  Writeln;
end;

procedure Tanya(teks: string);
begin
  Write(StringOfChar(' ', M));
  Chip(Blue, White, ' ' + teks + ' ');
  Write(' ');
end;

procedure Tulis(warna: Byte; teks: string);
var
  bg: Byte;
begin
  if warna = LightRed then bg := Red
  else if warna = LightGreen then bg := Green
  else bg := Blue;
  Blok(bg, White, '  ' + teks);
end;

function FormatRupiah(nilai: Int64): string;
var
  hasil: string;
  i: Integer;
begin
  hasil := IntToStr(nilai);
  i := Length(hasil) - 3;
  while i > 0 do
  begin
    Insert('.', hasil, i + 1);
    i := i - 3;
  end;
  FormatRupiah := 'Rp ' + hasil;
end;

function Ribuan(nilai: Int64): string;
begin
  Ribuan := Copy(FormatRupiah(nilai), 4, 30);
end;

function Pola(c: Char): string;
const
  DIGIT: array['0'..'9'] of string = (
    '111101101101111', '010110010010111', '111001111100111',
    '111001111001111', '101101111001001', '111100111001111',
    '111100111101111', '111001001001001', '111101111101111',
    '111101111001111');
begin
  case c of
    '0'..'9': Pola := DIGIT[c];
    'T': Pola := '111010010010010';
    'U': Pola := '101101101101111';
    'N': Pola := '110101101101101';
    'I': Pola := '111010010010111';
    'S': Pola := '111100111001111';
    'H': Pola := '101101111101101';
    'O': Pola := '111101101101111';
    'P': Pola := '111101111100100';
  else
    Pola := '000000000000000';
  end;
end;

procedure Titik(nyala: Boolean; bg, warna: Byte; lebar: Integer);
begin
  if nyala then bg := warna;
  Chip(bg, White, StringOfChar(' ', lebar));
end;

{ huruf dan angka raksasa dari blok warna }
procedure Besar(teks: string; bg, warna: Byte);
var
  baris, i, k, s, n, sisa: Integer;
  p: string;
begin
  n := -1;
  for i := 1 to Length(teks) do
    if (teks[i] = '.') or (teks[i] = ' ') then n := n + 2
    else n := n + 4;

  if n > W then
  begin
    Blok(bg, warna, '  ' + teks);
    Exit;
  end;

  s := 2;
  if n * 2 > W - 2 then s := 1;
  sisa := (W - n * s) div 2;

  for baris := 0 to 4 do
  begin
    Write(StringOfChar(' ', M));
    Titik(False, bg, warna, sisa);
    for i := 1 to Length(teks) do
    begin
      if (teks[i] = '.') or (teks[i] = ' ') then
        Titik((teks[i] = '.') and (baris = 4), bg, warna, s)
      else
      begin
        p := Pola(teks[i]);
        for k := 1 to 3 do
          Titik(p[baris * 3 + k] = '1', bg, warna, s);
      end;
      if i < Length(teks) then Titik(False, bg, warna, s);
    end;
    Titik(False, bg, warna, W - sisa - n * s);
    Writeln;
  end;
end;

procedure Layar(judul: string; nilai: Int64; bg: Byte);
begin
  Blok(bg, Black, '');
  Sisi(bg, Black, judul, 'Rupiah');
  Blok(bg, Black, '');
  Besar(Ribuan(nilai), bg, Black);
  Blok(bg, Black, '');
end;

procedure Header(judul: string);
begin
  TextBackground(Black);
  TextColor(White);
  ClrScr;
  Writeln;
  Blok(Blue, White, '');
  Sisi(Blue, Yellow, 'TUNI SHOP', 'ONLINE');
  Sisi(Blue, White, judul, '');
  Blok(Blue, White, '');
  Writeln;
end;

procedure Jeda;
begin
  Writeln;
  Write(StringOfChar(' ', M));
  Chip(LightGray, Black, ' ENTER ');
  Write(' untuk lanjut ');
  ReadLn;
end;

function InputAngka(pesan: string): Int64;
var
  teks: string;
  nilai: Int64;
  errorCode: Integer;
begin
  repeat
    Tanya(pesan);
    ReadLn(teks);
    Val(Trim(teks), nilai, errorCode);
    if errorCode <> 0 then
      Tulis(LightRed, 'Input harus berupa angka.');
  until errorCode = 0;
  InputAngka := nilai;
end;

function InputJumlah(pesan: string): Integer;
var
  nilai: Int64;
begin
  repeat
    nilai := InputAngka(pesan);
    if (nilai < 1) or (nilai > 100000) then
      Tulis(LightRed, 'Jumlah harus 1 sampai 100000.');
  until (nilai >= 1) and (nilai <= 100000);
  InputJumlah := nilai;
end;

procedure IsiProduk(i: Integer; kode, nama: string;
  harga: Int64; stok: Integer);
begin
  Produk[i].kode := kode;
  Produk[i].nama := nama;
  Produk[i].harga := harga;
  Produk[i].stok := stok;
end;

procedure InisialisasiProduk;
begin
  IsiProduk(1, 'P001', 'Indomie Goreng', 3500, 500);
  IsiProduk(2, 'P002', 'Aqua 600 ml', 4000, 300);
  IsiProduk(3, 'P003', 'Roti Cokelat', 5000, 100);
  IsiProduk(4, 'P004', 'Kopi Sachet', 2500, 400);
  IsiProduk(5, 'P005', 'Susu UHT', 6000, 150);
  IsiProduk(6, 'P006', 'Teh Botol', 5000, 200);
  IsiProduk(7, 'P007', 'Biskuit', 7500, 120);
  IsiProduk(8, 'P008', 'Minyak Goreng', 18000, 80);
  IsiProduk(9, 'P009', 'Gula Pasir', 16000, 90);
  IsiProduk(10, 'P010', 'Beras 5 Kg', 75000, 40);
end;

function CariProduk(kodeCari: string): Integer;
var
  i, n: Integer;
begin
  n := StrToIntDef(kodeCari, 0);
  if (n >= 1) and (n <= MAX_PRODUK) then
  begin
    CariProduk := n;
    Exit;
  end;

  CariProduk := 0;
  for i := 1 to MAX_PRODUK do
    if UpperCase(Produk[i].kode) = UpperCase(kodeCari) then
    begin
      CariProduk := i;
      Exit;
    end;
end;

procedure JudulTabel;
begin
  Blok(Blue, White, ' KODE  ' + Pas('PRODUK', W - 22) +
    Format('%10s%5s', ['HARGA', 'STOK']));
end;

procedure BarisProduk(i: Integer);
var
  bg, fg: Byte;
begin
  bg := Black;
  fg := White;
  if Odd(i) then
  begin
    bg := LightGray;
    fg := Black;
  end;
  Blok(bg, fg, ' ' + Pas(Produk[i].kode, 6) +
    Pas(Produk[i].nama, W - 22) +
    Format('%10s%5d', [Ribuan(Produk[i].harga), Produk[i].stok]));
end;

procedure TampilkanKatalog;
var
  i: Integer;
begin
  Header('Katalog');
  JudulTabel;
  for i := 1 to MAX_PRODUK do
    BarisProduk(i);
end;

procedure CariProdukNama;
var
  kata: string;
  i, ditemukan: Integer;
begin
  Header('Cari Produk');
  Tanya('Nama / kode');
  ReadLn(kata);
  kata := UpperCase(Trim(kata));
  ditemukan := 0;

  Writeln;
  JudulTabel;
  for i := 1 to MAX_PRODUK do
    if (Pos(kata, UpperCase(Produk[i].nama)) > 0) or
       (Pos(kata, UpperCase(Produk[i].kode)) > 0) then
    begin
      Inc(ditemukan);
      BarisProduk(i);
    end;

  if ditemukan = 0 then
    Tulis(LightRed, 'Produk tidak ditemukan.');
  Jeda;
end;

function HitungSubtotal: Int64;
var
  i: Integer;
  hasil: Int64;
begin
  hasil := 0;
  for i := 1 to MAX_PRODUK do
    hasil := hasil + (Produk[i].harga * Keranjang[i]);
  HitungSubtotal := hasil;
end;

function HitungItem: Integer;
var
  i, hasil: Integer;
begin
  hasil := 0;
  for i := 1 to MAX_PRODUK do
    hasil := hasil + Keranjang[i];
  HitungItem := hasil;
end;

procedure HitungDiskon(subtotal: Int64;
  var persen: Integer; var potongan: Int64); forward;

procedure Sel(r, lbr: Integer);
begin
  if r = 0 then
    Chip(Blue, White, Pas(' NO  PRODUK', lbr))
  else if r <= MAX_PRODUK then
    Chip(LightGray, Black, Pas(Format(' %2d  %s', [r, Produk[r].nama]),
      lbr - 10) + Format('%9s ', [Ribuan(Produk[r].harga)]))
  else
    Chip(LightGray, Black, Pas('', lbr));
end;

procedure TampilkanKeranjang;
var
  i, n, r, lk, lr, persen: Integer;
  potongan: Int64;
  isi: array[1..12] of string;

  procedure SelKanan(k: Integer);
  begin
    if k = 0 then
      Chip(Green, Black, Pas(' KERANJANG  ' +
        IntToStr(HitungItem) + ' item', lr))
    else if k <= n then
      Chip(LightGray, Black, Pas(isi[k], lr))
    else
      Chip(LightGray, Black, Pas('', lr));
  end;

begin
  HitungDiskon(HitungSubtotal, persen, potongan);
  lk := W;
  lr := W;
  if W >= 60 then
  begin
    lk := (W - 2) div 2;
    lr := W - lk - 2;
  end;

  n := 0;
  for i := 1 to MAX_PRODUK do
    if Keranjang[i] > 0 then
    begin
      Inc(n);
      isi[n] := Pas(Format('%3dx %s', [Keranjang[i], Produk[i].nama]),
        lr - 10) + Format('%9s ', [Ribuan(Produk[i].harga * Keranjang[i])]);
    end;

  if n = 0 then
  begin
    n := 1;
    isi[1] := '  belum ada barang';
  end;

  if persen > 0 then
  begin
    Inc(n);
    isi[n] := Pas('  Diskon ' + IntToStr(persen) + '%', lr - 10) +
      Format('%9s ', ['-' + Ribuan(potongan)]);
  end;

  if W >= 60 then
  begin
    i := MAX_PRODUK;
    if n > i then i := n;
    for r := 0 to i do
    begin
      Write(StringOfChar(' ', M));
      Sel(r, lk);
      Write('  ');
      SelKanan(r);
      Writeln;
    end;
  end
  else
  begin
    for r := 0 to MAX_PRODUK do
    begin
      Write(StringOfChar(' ', M));
      Sel(r, lk);
      Writeln;
    end;
    Writeln;
    for r := 0 to n do
    begin
      Write(StringOfChar(' ', M));
      SelKanan(r);
      Writeln;
    end;
  end;

  Writeln;
  Layar('TOTAL', HitungSubtotal - potongan, Green);
end;

procedure Aksi;
const
  NAMA: array[1..4] of string = ('UBAH', 'HAPUS', 'BAYAR', 'BATAL');
  WARNA: array[1..4] of Byte = (Blue, Brown, Green, Red);
var
  r, k, b: Integer;
begin
  b := (W - 3) div 4;
  for r := 1 to 3 do
  begin
    Write(StringOfChar(' ', M));
    for k := 1 to 4 do
    begin
      if r = 2 then
        Chip(WARNA[k], White, Pas(StringOfChar(' ',
          (b - Length(NAMA[k])) div 2) + NAMA[k], b))
      else
        Chip(WARNA[k], White, StringOfChar(' ', b));
      if k < 4 then Write(' ');
    end;
    Writeln;
  end;
end;

procedure TambahProduk(indeks, jumlah: Integer);
begin
  if Keranjang[indeks] + jumlah > Produk[indeks].stok then
  begin
    Tulis(LightRed, 'Stok tidak cukup. Stok: ' +
      IntToStr(Produk[indeks].stok));
    Exit;
  end;

  Keranjang[indeks] := Keranjang[indeks] + jumlah;
  Tulis(LightGreen, 'Masuk keranjang.');
end;

procedure HapusProduk;
var
  kodeHapus: string;
  indeks: Integer;
begin
  Tanya('Kode dihapus');
  ReadLn(kodeHapus);
  indeks := CariProduk(Trim(kodeHapus));

  if indeks = 0 then
    Tulis(LightRed, 'Kode tidak ditemukan.')
  else if Keranjang[indeks] = 0 then
    Tulis(LightRed, 'Produk tidak ada di keranjang.')
  else
  begin
    Keranjang[indeks] := 0;
    Tulis(LightGreen, 'Produk dihapus.');
  end;
end;

procedure UbahJumlah;
var
  kodeUbah: string;
  indeks: Integer;
  jumlahBaru: Int64;
begin
  Tanya('Kode produk');
  ReadLn(kodeUbah);
  indeks := CariProduk(Trim(kodeUbah));

  if indeks = 0 then
  begin
    Tulis(LightRed, 'Produk tidak ditemukan.');
    Exit;
  end;

  if Keranjang[indeks] = 0 then
  begin
    Tulis(LightRed, 'Produk belum ada di keranjang.');
    Exit;
  end;

  Writeln('Jumlah sekarang: ', Keranjang[indeks]);
  jumlahBaru := InputAngka('Jumlah baru (0 = hapus): ');

  if (jumlahBaru < 0) or (jumlahBaru > Produk[indeks].stok) then
  begin
    Tulis(LightRed, 'Jumlah tidak valid / stok kurang.');
    Exit;
  end;

  Keranjang[indeks] := jumlahBaru;
  Tulis(LightGreen, 'Keranjang diperbarui.');
end;

procedure HitungDiskon(subtotal: Int64;
  var persen: Integer; var potongan: Int64);
begin
  if subtotal >= 100000 then
    persen := 10
  else if subtotal >= 50000 then
    persen := 5
  else
    persen := 0;

  potongan := (subtotal * persen) div 100;
end;

function LokasiData(nama: string): string;
begin
  LokasiData := ExtractFilePath(ParamStr(0)) + nama;
end;

procedure SimpanData;
var
  f: TextFile;
  i: Integer;
begin
  try
    AssignFile(f, LokasiData('data_toko.tmp'));
    Rewrite(f);
    Writeln(f, JumlahTransaksi);
    Writeln(f, NomorTransaksi);
    Writeln(f, TotalPenjualan);
    Writeln(f, TotalDiskon);
    Writeln(f, TotalItemTerjual);
    for i := 1 to MAX_PRODUK do
      Writeln(f, Produk[i].stok);
    CloseFile(f);
    if not RenameFile(LokasiData('data_toko.tmp'),
      LokasiData('data_toko.txt')) then
      Tulis(LightRed, 'Data gagal disimpan.');
  except
    Tulis(LightRed, 'Data gagal disimpan.');
  end;
end;

procedure MuatData;
var
  f: TextFile;
  i: Integer;
begin
  if not FileExists(LokasiData('data_toko.txt')) then Exit;
  try
    AssignFile(f, LokasiData('data_toko.txt'));
    Reset(f);
    Readln(f, JumlahTransaksi);
    Readln(f, NomorTransaksi);
    Readln(f, TotalPenjualan);
    Readln(f, TotalDiskon);
    Readln(f, TotalItemTerjual);
    for i := 1 to MAX_PRODUK do
      Readln(f, Produk[i].stok);
    CloseFile(f);
  except
    Writeln('data_toko.txt rusak. Hapus file itu lalu jalankan lagi.');
    Halt(1);
  end;
end;

procedure CatatRiwayat(total: Int64);
var
  f: TextFile;
begin
  try
    AssignFile(f, LokasiData('riwayat.txt'));
    if FileExists(LokasiData('riwayat.txt')) then
      Append(f)
    else
      Rewrite(f);
    Writeln(f, 'TRX-', Format('%.6d', [NomorTransaksi]), '  ',
      FormatDateTime('yyyy-mm-dd hh:nn', Now), '  ', FormatRupiah(total));
    CloseFile(f);
  except
    Tulis(LightRed, 'Riwayat gagal dicatat.');
  end;
end;

procedure Struk(kiri, kanan: string);
begin
  Blok(LightGray, Black, ' ' + Pas(kiri, 14) + Format('%20s', [kanan]));
end;

procedure CetakInvoice(subtotal, potongan, totalBayar,
  uangDiterima, kembalian: Int64; persen: Integer);
var
  i, lamaW, lamaM: Integer;
begin
  Header('Bukti Pembayaran');
  lamaW := W;
  lamaM := M;
  M := M + (W - 36) div 2;
  W := 36;
  Blok(LightGray, Black, '');
  Blok(LightGray, Black, '             TUNI SHOP');
  Struk('No', 'TRX-' + Format('%.6d', [NomorTransaksi]));
  Struk('Metode', 'TUNAI');
  Struk('Status', 'LUNAS');
  Blok(LightGray, Black, '');

  for i := 1 to MAX_PRODUK do
    if Keranjang[i] > 0 then
    begin
      Blok(LightGray, Black, ' ' + Produk[i].nama);
      Struk('  ' + IntToStr(Keranjang[i]) + ' x ' +
        Copy(FormatRupiah(Produk[i].harga), 4, 20),
        FormatRupiah(Produk[i].harga * Keranjang[i]));
    end;

  Blok(LightGray, Black, '');
  Struk('Subtotal', FormatRupiah(subtotal));
  Struk('Diskon ' + IntToStr(persen) + '%', '-' + FormatRupiah(potongan));
  Struk('TOTAL BAYAR', FormatRupiah(totalBayar));
  Struk('Tunai', FormatRupiah(uangDiterima));
  Blok(LightGray, Black, '');
  Blok(LightGray, Black, '   Terima kasih telah berbelanja');
  Blok(LightGray, Black, '');
  W := lamaW;
  M := lamaM;
  Writeln;
  Layar('KEMBALIAN', kembalian, Green);
end;

function ProsesPembayaran: Boolean;
var
  subtotal, potongan, totalBayar: Int64;
  uangDiterima, kembalian: Int64;
  persen, i: Integer;
begin
  ProsesPembayaran := False;
  subtotal := HitungSubtotal;
  HitungDiskon(subtotal, persen, potongan);
  totalBayar := subtotal - potongan;

  Header('Pembayaran');
  Kartu(Blue, 'Subtotal', FormatRupiah(subtotal));
  Kartu(Magenta, 'Diskon ' + IntToStr(persen) + '%',
    FormatRupiah(potongan));
  Layar('TOTAL BAYAR', totalBayar, Green);

  repeat
    uangDiterima := InputAngka('Uang (0 = batal): ');
    if uangDiterima = 0 then Exit;
    if uangDiterima < 0 then
      Tulis(LightRed, 'Tidak boleh minus.')
    else if uangDiterima < totalBayar then
      Tulis(LightRed, 'Kurang ' +
        FormatRupiah(totalBayar - uangDiterima));
  until uangDiterima >= totalBayar;

  kembalian := uangDiterima - totalBayar;

  for i := 1 to MAX_PRODUK do
  begin
    Produk[i].stok := Produk[i].stok - Keranjang[i];
    TotalItemTerjual := TotalItemTerjual + Keranjang[i];
  end;

  Inc(JumlahTransaksi);
  TotalPenjualan := TotalPenjualan + totalBayar;
  TotalDiskon := TotalDiskon + potongan;

  CetakInvoice(subtotal, potongan, totalBayar,
    uangDiterima, kembalian, persen);

  CatatRiwayat(totalBayar);
  Inc(NomorTransaksi);
  SimpanData;
  ProsesPembayaran := True;
  Jeda;
end;

procedure TransaksiBaru;
var
  perintah: string;
  indeks, jumlah: Integer;
  selesai: Boolean;
begin
  FillChar(Keranjang, SizeOf(Keranjang), 0);
  selesai := False;

  repeat
    Header('Transaksi TRX-' + Format('%.6d', [NomorTransaksi]));
    TampilkanKeranjang;
    Writeln;
    Aksi;
    Writeln;
    Tanya('No/Kode/Perintah');
    ReadLn(perintah);
    perintah := UpperCase(Trim(perintah));

    if perintah = 'BAYAR' then
    begin
      if HitungItem = 0 then
      begin
        Tulis(LightRed, 'Keranjang masih kosong.');
        Jeda;
      end
      else
      begin
        selesai := ProsesPembayaran;
      end;
    end
    else if perintah = 'BATAL' then
    begin
      Tulis(LightRed, 'Transaksi dibatalkan.');
      Jeda;
      selesai := True;
    end
    else if perintah = 'HAPUS' then
    begin
      HapusProduk;
      Jeda;
    end
    else if perintah = 'UBAH' then
    begin
      UbahJumlah;
      Jeda;
    end
    else
    begin
      indeks := CariProduk(perintah);
      if indeks = 0 then
        Tulis(LightRed, 'Kode tidak ditemukan.')
      else
      begin
        Writeln;
        Kartu(Blue, Produk[indeks].nama,
          FormatRupiah(Produk[indeks].harga) + '   stok ' +
          IntToStr(Produk[indeks].stok));
        jumlah := InputJumlah('Jumlah: ');
        TambahProduk(indeks, jumlah);
      end;
      Jeda;
    end;
  until selesai;
end;

procedure LaporanPenjualan;
begin
  Header('Laporan Penjualan');
  Kartu(Green, 'Total pendapatan', FormatRupiah(TotalPenjualan));
  Kartu(Blue, 'Transaksi berhasil', IntToStr(JumlahTransaksi));
  Kartu(Magenta, 'Item terjual', IntToStr(TotalItemTerjual));
  Kartu(Brown, 'Total diskon', FormatRupiah(TotalDiskon));
  Blok(Black, DarkGray, ' Tersimpan di data_toko.txt');
  Jeda;
end;

procedure Ubin(w1: Byte; t1: string; w2: Byte; t2: string);
var
  r, b: Integer;
begin
  b := (W - 2) div 2;
  for r := 1 to 3 do
  begin
    if r <> 2 then
    begin
      Write(StringOfChar(' ', M));
      Chip(w1, White, Pas('', b));
      Write('  ');
      Chip(w2, White, Pas('', W - b - 2));
    end
    else
    begin
      Write(StringOfChar(' ', M));
      Chip(w1, White, Pas('  ' + t1, b));
      Write('  ');
      Chip(w2, White, Pas('  ' + t2, W - b - 2));
    end;
    Writeln;
  end;
  Writeln;
end;

procedure Dashboard;
begin
  TextBackground(Black);
  TextColor(White);
  ClrScr;
  Writeln;
  Blok(Blue, White, '');
  Besar('TUNI SHOP', Blue, LightGray);
  Blok(Blue, White, '');
  Blok(Blue, Yellow, StringOfChar(' ', (W - 26) div 2) +
    'KASIR MINI MARKET * ONLINE');
  Blok(Blue, White, '');
  Writeln;
  Kartu(Green, 'Pendapatan (' + IntToStr(JumlahTransaksi) +
    ' transaksi)', FormatRupiah(TotalPenjualan));
  Ubin(Green, '1  Transaksi', Blue, '2  Katalog');
  Ubin(Blue, '3  Cari', Blue, '4  Laporan');
  Blok(Red, White, '');
  Blok(Red, White, '  5  Keluar');
  Blok(Red, White, '');
  Writeln;
end;

begin
  W := ScreenWidth - 4;
  if W > 68 then W := 68;
  if W < 36 then W := 36;
  M := (ScreenWidth - W) div 2;
  if M < 0 then M := 0;

  InisialisasiProduk;
  JumlahTransaksi := 0;
  TotalPenjualan := 0;
  TotalDiskon := 0;
  TotalItemTerjual := 0;
  NomorTransaksi := 1;

  MuatData;

  repeat
    Dashboard;
    Tanya('Pilih menu');
    ReadLn(Pilihan);

    case Trim(Pilihan) of
      '1': TransaksiBaru;
      '2':
        begin
          TampilkanKatalog;
          Jeda;
        end;
      '3': CariProdukNama;
      '4': LaporanPenjualan;
      '5': Writeln('Sistem ditutup. Sampai jumpa!');
    else
      begin
        Tulis(LightRed, 'Menu tidak tersedia.');
        Jeda;
      end;
    end;
  until Trim(Pilihan) = '5';
end.
