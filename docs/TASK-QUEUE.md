# Antrean Task per Jam — Sprint 14 Hari Nusantara MMORPG

Scheduler tiap 1 jam mengambil **task pertama yang belum tercentang** dari atas, mengerjakannya (±45–55 menit), menguji, commit, lalu mencentang task ini dan menulis entri di `docs/PROGRESS.md`. Jam 02:00, 08:00, 22:00 WIB adalah task RINGAN (build video Realita 02:00, sesi Nusantara RPG 08:00, build Ashabul 22:00) — jangan render/export berat di jam itu. Format: `- [ ] D<hari>-H<jam WIB> | judul | definisi selesai`.


## Hari 1 — 26 Dec 2026 — Art direction, pipeline asset & UI theme navy-emas

- [x] D01-H00 | Audit visual screenshot sekarang vs referensi Nusantara RPG, daftar gap detail | Selesai bila: smoke/headless test PASS + commit.
- [x] D01-H01 | Moodboard & palet final: navy gelap, emas, coklat batu, hijau lumut, merah bata | Selesai bila: screenshot diperiksa visual + commit.
- [x] D01-H02 | RINGAN: review palet & catat keputusan warna (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [x] D01-H03 | Style guide pixel 16-bit: sprite karakter 48x64, tile 32x32, outline & shading | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [x] D01-H04 | Pipeline asset: struktur folder, penamaan, atlas, setting import pixel-crisp | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [x] D01-H05 | Generator sprite prosedural tingkat lanjut: shading berlapis, ukiran, glow | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [x] D01-H06 | UI theme Godot: StyleBox panel navy, border emas, sudut ukiran | Selesai bila: smoke/headless test PASS + commit.
- [x] D01-H07 | Font pixel untuk judul + font body terbaca, cek lisensi bersih | Selesai bila: screenshot diperiksa visual + commit.
- [x] D01-H08 | RINGAN: catat lisensi font/asset ke docs (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [x] D01-H09 | Redesign layar login: latar candi batu berukir, kabut, lentera menyala | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [x] D01-H10 | Kartu pilih karakter 3 kelas dengan portrait detail berbusana Nusantara | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [x] D01-H11 | HUD baru: kartu HP/MP/XP, portrait, gold, frame emas | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [x] D01-H12 | Ikon tombol serang, skill, potion gaya pixel detail | Selesai bila: smoke/headless test PASS + commit.
- [x] D01-H13 | Panel chat, quest tracker, frame minimap navy-emas | Selesai bila: screenshot diperiksa visual + commit.
- [x] D01-H14 | Panel dialog NPC: nama, portrait, tombol pilihan | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [x] D01-H15 | Tooltip item/skill dengan frame & rarity color | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [x] D01-H16 | Loading screen art candi + tips bermain berganti | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [x] D01-H17 | Overlay vignette + kabut tepi layar, transisi fade antar scene | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [x] D01-H18 | Pencahayaan lentera: point light flicker hangat di titik kunci | Selesai bila: smoke/headless test PASS + commit.
- [x] D01-H19 | Partikel ambient: debu emas & kunang-kunang melayang | Selesai bila: screenshot diperiksa visual + commit.
- [x] D01-H20 | Screenshot login + world UI baru, periksa visual | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [x] D01-H21 | Perbaiki kontras teks & scaling UI layar kecil/mobile | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [x] D01-H22 | RINGAN: laporan harian Hari 1 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D01-H23 | Uji headless UI baru + commit checkpoint visual Hari 1 | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.

## Hari 2 — 27 Dec 2026 — Sprite karakter 3 kelas, 4 arah, jalan & serang

- [ ] D02-H00 | Spec sprite sheet: 4 arah, frame idle/walk/attack/hurt/death per kelas | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D02-H01 | Pendekar idle 4 arah: busana, ikat kepala, keris di pinggang | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D02-H02 | RINGAN: review siluet Pendekar dari contact sheet (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D02-H03 | Pendekar walk cycle 4 arah 6 frame | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D02-H04 | Pendekar attack: ayunan keris menyala + trail cahaya | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D02-H05 | Pendekar hurt & death animation | Selesai bila: smoke/headless test PASS + commit.
- [ ] D02-H06 | Dukun idle 4 arah: jubah, tongkat, tasbih/kantong jimat | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D02-H07 | Dukun walk cycle 4 arah | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D02-H08 | RINGAN: cek konsistensi palet Dukun vs style guide (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D02-H09 | Dukun cast: angkat tongkat, lingkaran mantra, projectile | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D02-H10 | Dukun hurt & death animation | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D02-H11 | Pemburu idle 4 arah: busur, tabung panah, rompi kulit | Selesai bila: smoke/headless test PASS + commit.
- [ ] D02-H12 | Pemburu walk cycle 4 arah | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D02-H13 | Pemburu shoot: tarik busur, lepas panah, recoil | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D02-H14 | Pemburu hurt & death animation | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D02-H15 | Integrasi AnimatedSprite2D: arah gerak memilih animasi | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D02-H16 | Sinkron animasi pemain lain dari state network (arah + aksi) | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D02-H17 | Bayangan elips, nameplate, HP bar gaya baru di atas karakter | Selesai bila: smoke/headless test PASS + commit.
- [ ] D02-H18 | Efek glow senjata tiap kelas saat menyerang | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D02-H19 | Emote dasar: wave, sit, dance sederhana (tombol + hotkey) | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D02-H20 | Contact sheet screenshot 3 kelas x 4 arah, periksa visual | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D02-H21 | Optimasi atlas karakter, texture filter pixel-crisp, ukuran file | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D02-H22 | RINGAN: laporan harian Hari 2 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D02-H23 | Uji headless animasi semua kelas + commit Hari 2 | Selesai bila: smoke/headless test PASS + commit.

## Hari 3 — 28 Dec 2026 — Peta desa detail & NPC hidup

- [ ] D03-H00 | Layout desa final: alun-alun, pasar, sumur, gerbang, jalan utama grid | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D03-H01 | Tileset detail: rumput bertekstur, tanah, jalan batu paving, tepi jalan | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D03-H02 | RINGAN: review seam antar-tile dari screenshot (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D03-H03 | Rumah joglo: atap genteng, dinding kayu ukir, jendela menyala | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D03-H04 | Warung & pasar: tenda, gerobak, peti, gentong, kain warna | Selesai bila: smoke/headless test PASS + commit.
- [ ] D03-H05 | Gerbang candi desa: batu berukir, lumut, patung penjaga | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D03-H06 | Pohon beringin, bambu, pagar batu, semak berbunga | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D03-H07 | Sungai desa + jembatan kayu, air beranimasi riak | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D03-H08 | RINGAN: daftar collision map desa untuk dicek (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D03-H09 | Collision & y-sort depth: karakter di belakang pohon/rumah benar | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D03-H10 | NPC Tetua Wirya: sprite detail + portrait dialog | Selesai bila: smoke/headless test PASS + commit.
- [ ] D03-H11 | NPC pedagang Mbok Sari: sprite + lapak dagangan | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D03-H12 | NPC tabib Nyai Laras: sprite + rumah pengobatan | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D03-H13 | NPC penjaga gerbang + 4 warga ambient wander & dialog sapaan | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D03-H14 | Papan quest & signpost arah zona, interaksi tombol E/sentuh | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D03-H15 | Lentera jalan desa menyala + titik cahaya malam | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D03-H16 | Masuk warung/tabib: interior sederhana dengan fade transisi | Selesai bila: smoke/headless test PASS + commit.
- [ ] D03-H17 | Spawn & respawn alun-alun dengan marker lingkaran ukiran | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D03-H18 | Minimap desa: render warna tile + titik NPC/pemain | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D03-H19 | Ambient desa: asap cerobong, burung lewat, daun jatuh | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D03-H20 | Screenshot desa siang penuh, periksa detail & keterbacaan | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D03-H21 | Perf test desa: draw call, chunk tile, FPS headless | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D03-H22 | RINGAN: laporan harian Hari 3 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D03-H23 | Smoke test gerak + collision desa + commit Hari 3 | Selesai bila: screenshot diperiksa visual + commit.

## Hari 4 — 29 Dec 2026 — Zona hutan, reruntuhan, candi & musuh baru

- [ ] D04-H00 | Layout zona hutan utara: jalur, clearing, sarang musuh | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D04-H01 | Tiles hutan: pohon mati, akar, tanah gelap, kabut tanah | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D04-H02 | RINGAN: review keterbacaan musuh di latar hutan (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D04-H03 | Reruntuhan: pilar patah, patung pecah, lantai batu retak | Selesai bila: smoke/headless test PASS + commit.
- [ ] D04-H04 | Candi: tangga batu, altar, obor, relief dinding | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D04-H05 | Portal/transisi antar zona dengan loading singkat | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D04-H06 | Sprite Tuyul detail + animasi jalan/serang (ganti prosedural lama) | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D04-H07 | Sprite Hantu melayang transparan + animasi melayang/serang | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D04-H08 | RINGAN: cek siluet 3 musuh lama di screenshot (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D04-H09 | Sprite Macan Kumbang loreng + animasi lari/terkam | Selesai bila: smoke/headless test PASS + commit.
- [ ] D04-H10 | Musuh baru Leak: sprite terbang, kepala melayang, api hijau | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D04-H11 | Musuh baru Raksasa: mini-boss hutan, sprite besar, serangan tanah | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D04-H12 | Spawn table per zona & scaling level di server | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D04-H13 | Indikator aggro '!' + HP bar elite berwarna beda | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D04-H14 | Visual loot drop: gem, kantong gold, daun obat berkilau | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D04-H15 | Hazard zona: rawa lambat, api obor, server hitung efeknya | Selesai bila: smoke/headless test PASS + commit.
- [ ] D04-H16 | Titik patroli musuh & respawn timer per zona | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D04-H17 | Fog overlay hutan/reruntuhan + vignette lebih gelap | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D04-H18 | Kunang-kunang & spora melayang sebagai ambient zona | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D04-H19 | Screenshot 3 zona (hutan, reruntuhan, candi) contact sheet | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D04-H20 | Tabel balance stat musuh vs level pemain 1-10 | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D04-H21 | Load test AI 50 musuh tick server, ukur CPU | Selesai bila: smoke/headless test PASS + commit.
- [ ] D04-H22 | RINGAN: laporan harian Hari 4 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D04-H23 | Combat smoke test zona baru + commit Hari 4 | Selesai bila: test otomatis PASS, tanpa error console + commit.

## Hari 5 — 30 Dec 2026 — Skill aktif per kelas, MP & cooldown

- [ ] D05-H00 | Desain 9 skill (3 per kelas): damage, MP, cooldown, range, efek | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D05-H01 | Server: MP, regen, cost & cooldown authoritative, tolak spam | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D05-H02 | RINGAN: review tabel balance skill (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D05-H03 | Pendekar: Tebasan Pusaka AoE depan + efek sabit cahaya | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D05-H04 | Pendekar: Lompatan Macan dash, server validasi jarak & i-frame singkat | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D05-H05 | Pendekar: Benteng Batin shield buff menyerap damage | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D05-H06 | Dukun: Bola Api projectile server-authoritative + ledakan | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D05-H07 | Dukun: Sembuh Agung heal diri/party + efek cahaya hijau | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D05-H08 | RINGAN: cek ikon skill konsisten gaya pixel (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D05-H09 | Dukun: Kutuk Kabut slow + damage over time | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D05-H10 | Pemburu: Panah Beruntun 3 proyektil menyebar | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D05-H11 | Pemburu: Jebakan Duri root musuh yang menginjak | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D05-H12 | Pemburu: Mata Elang buff crit & range sementara | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D05-H13 | Hotbar UI skill 1-3: ikon, cooldown sweep, MP cost, hotkey | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D05-H14 | Telegraph AoE di tanah: lingkaran peringatan sebelum skill musuh | Selesai bila: smoke/headless test PASS + commit.
- [ ] D05-H15 | Efek partikel tiap skill sesuai warna kelas | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D05-H16 | Damage number variasi: crit besar oranye, heal hijau, miss abu | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D05-H17 | Ikon status buff/debuff + timer di HUD & target | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D05-H18 | Anti-cheat test: skill tanpa MP/cooldown/range ditolak server | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D05-H19 | Skill khusus musuh: Leak sembur api, Raksasa hantam tanah AoE | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D05-H20 | Screenshot skill tiap kelas saat cast | Selesai bila: smoke/headless test PASS + commit.
- [ ] D05-H21 | Simulasi balance time-to-kill semua skill vs musuh selevel | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D05-H22 | RINGAN: laporan harian Hari 5 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D05-H23 | Combat test suite skill 9/9 + commit Hari 5 | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.

## Hari 6 — 31 Dec 2026 — Inventory, equipment, toko & loot

- [ ] D06-H00 | Skema DB item, inventory, equipment per karakter | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D06-H01 | Katalog 30 item: senjata, armor, aksesoris, consumable, rarity | Selesai bila: smoke/headless test PASS + commit.
- [ ] D06-H02 | RINGAN: review harga & rarity katalog (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D06-H03 | Loot table musuh/quest & drop rate di server | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D06-H04 | UI inventory grid: klik detail, jumlah stack, gold | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D06-H05 | Equipment slot: equip/unequip, stat recalc server | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D06-H06 | Tooltip perbandingan stat vs item terpasang, warna rarity | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D06-H07 | Toko Mbok Sari: beli/jual, server validasi gold & harga | Selesai bila: smoke/headless test PASS + commit.
- [ ] D06-H08 | RINGAN: spec toko tabib — daftar potion/herb/ether, harga & stok (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D06-H09 | Gold sink: repair equipment / biaya tempa sederhana | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D06-H10 | 30 ikon item pixel detail dalam satu atlas | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D06-H11 | Tampilan karakter berubah: tint senjata/armor sesuai equipment | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D06-H12 | Pakai potion dari inventory + hotkey, stack berkurang benar | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D06-H13 | Anti-dupe: transaksi atomik DB, test beli bersamaan | Selesai bila: smoke/headless test PASS + commit.
- [ ] D06-H14 | Reward quest berupa item masuk inventory | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D06-H15 | Drop pickup: radius ambil, claim timer anti rebut | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D06-H16 | Sort & filter inventory per jenis/rarity | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D06-H17 | Save/load equipment setelah relog, stat utuh | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D06-H18 | Simulasi ekonomi: faucet vs sink gold 100 pemain | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D06-H19 | Screenshot inventory + toko, periksa visual | Selesai bila: smoke/headless test PASS + commit.
- [ ] D06-H20 | Migrasi DB karakter lama ke skema item tanpa kehilangan data | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D06-H21 | Load test transaksi toko bersamaan 50 pemain | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D06-H22 | RINGAN: laporan harian Hari 6 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D06-H23 | Smoke test ekonomi & inventory + commit Hari 6 | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.

## Hari 7 — 01 Jan 2027 — Quest berantai 10 tahap & dialog bercabang

- [ ] D07-H00 | Story arc 'Pusaka Tiga Pecahan': outline 10 quest + tokoh | Selesai bila: smoke/headless test PASS + commit.
- [ ] D07-H01 | Skema DB quest chain: prerequisite, objective counter, reward | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D07-H02 | RINGAN: proofread dialog quest awal (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D07-H03 | Q1-Q2 tutorial: gerak, bicara Tetua, combat pertama | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D07-H04 | Q3 kalahkan Tuyul (migrasi quest lama ke sistem baru) | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D07-H05 | Q4 kumpulkan daun obat untuk tabib di hutan | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D07-H06 | Q5 kalahkan Macan Kumbang (migrasi tahap 2 lama) | Selesai bila: smoke/headless test PASS + commit.
- [ ] D07-H07 | Q6 antar paket pedagang ke penjaga gerbang dengan timer | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D07-H08 | RINGAN: cek marker quest di minimap & dunia (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D07-H09 | Q7 reruntuhan: ambil Pecahan Pusaka pertama | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D07-H10 | Q8 candi: nyalakan 4 lentera ritual, lawan Hantu | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D07-H11 | Q9 mini-boss Leak di hutan dalam | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D07-H12 | Q10 Pecahan kedua + gerbang boss terbuka (cliffhanger) | Selesai bila: smoke/headless test PASS + commit.
- [ ] D07-H13 | Dialog bercabang: pilihan jawaban mengubah reward/dialog lanjutan | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D07-H14 | Quest tracker multi-objective + panah arah & jarak target | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D07-H15 | Cutscene sederhana: kamera pan + dialog saat momen kunci | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D07-H16 | Daily quest repeatable rotasi 3 jenis | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D07-H17 | Achievement & gelar pertama: 10 pencapaian | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D07-H18 | Anti-exploit: claim reward ganda & lompat tahap ditolak server | Selesai bila: smoke/headless test PASS + commit.
- [ ] D07-H19 | Rapikan semua teks Bahasa Indonesia + glossary istilah game | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D07-H20 | Screenshot dialog bercabang + quest tracker | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D07-H21 | Simulasi playtest Q1-Q10 scripted, ukur durasi & reward total | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D07-H22 | RINGAN: laporan harian Hari 7 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D07-H23 | Quest test suite 10 tahap + commit Hari 7 | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.

## Hari 8 — 02 Jan 2027 — Party, guild & channel chat

- [ ] D08-H00 | Desain party maks 4: invite, accept, leave, leader | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D08-H01 | Server party state: XP share radius, loot, member online | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D08-H02 | RINGAN: review mock UI party frame (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D08-H03 | Party frame UI: portrait, HP/MP anggota, jarak | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D08-H04 | Marker target party & assist attack | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D08-H05 | Loot roll need/greed sederhana untuk drop langka | Selesai bila: smoke/headless test PASS + commit.
- [ ] D08-H06 | Guild: skema DB, buat/gabung/keluar, rank ketua-anggota | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D08-H07 | UI guild: daftar anggota, online status, motto | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D08-H08 | RINGAN: desain channel chat guild & officer, aturan akses (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D08-H09 | RINGAN: susun daftar kata filter chat (sesi RPG 08:00) | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D08-H10 | Channel chat: dunia, zona, party, guild, whisper | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D08-H11 | Whisper /w nama + reply cepat | Selesai bila: smoke/headless test PASS + commit.
- [ ] D08-H12 | Chat bubble di atas kepala pemain + emote teks | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D08-H13 | Friend list: tambah, online status, undang party | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D08-H14 | Block, mute, report pemain + log laporan server | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D08-H15 | Papan party finder: cari party dungeon/quest | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D08-H16 | Emblem guild: editor simbol & warna sederhana | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D08-H17 | Papan pengumuman guild oleh ketua/officer | Selesai bila: smoke/headless test PASS + commit.
- [ ] D08-H18 | Rate limit & anti-spam chat test | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D08-H19 | Reconnect: state party/guild pulih setelah putus | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D08-H20 | Screenshot party + guild + channel chat | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D08-H21 | Load test 100 pesan chat & broadcast party | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D08-H22 | RINGAN: laporan harian Hari 8 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D08-H23 | Social test suite party/guild/chat + commit Hari 8 | Selesai bila: smoke/headless test PASS + commit.

## Hari 9 — 03 Jan 2027 — Dungeon instanced & boss Kala

- [ ] D09-H00 | Desain dungeon Candi Bawah Tanah: 5 ruang + arena boss | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D09-H01 | Tileset dungeon: batu gelap, obor, genangan, lava retak | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D09-H02 | RINGAN: review layout arena boss dari sketsa grid (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D09-H03 | Instance server per party: state terpisah, masuk/keluar | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D09-H04 | Mob pack dungeon elite dengan mekanik tarik/ledak | Selesai bila: smoke/headless test PASS + commit.
- [ ] D09-H05 | Trap lantai: panah & api, server tick damage | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D09-H06 | Puzzle tuas: nyalakan urutan lentera membuka gerbang | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D09-H07 | Mini-boss Penjaga Gerbang: charge & hantam area | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D09-H08 | RINGAN: cek keterbacaan telegraph boss (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D09-H09 | Boss Kala fase 1: serangan area, lingkaran api, target acak | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D09-H10 | Boss Kala fase 2: summon Tuyul, enrage HP rendah, kabut arena | Selesai bila: smoke/headless test PASS + commit.
- [ ] D09-H11 | Loot table boss: Pecahan Pusaka, equipment langka, gold besar | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D09-H12 | Checkpoint dungeon: wipe respawn di pintu ruang terakhir | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D09-H13 | Timer clear dungeon + catatan waktu party terbaik | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D09-H14 | Pintu masuk dungeon: syarat level & quest Q10 | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D09-H15 | Boss HP bar besar + indikator fase di atas layar | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D09-H16 | Efek arena: kabut, lentera runtuh, guncangan layar boss | Selesai bila: smoke/headless test PASS + commit.
- [ ] D09-H17 | Loot lock harian per karakter, anti farm exploit | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D09-H18 | Disconnect di dungeon: reconnect kembali ke instance | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D09-H19 | Screenshot dungeon + boss Kala | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D09-H20 | Balance scaling boss solo vs party 4 | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D09-H21 | Load test 10 instance dungeon bersamaan | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D09-H22 | RINGAN: laporan harian Hari 9 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D09-H23 | Dungeon test suite end-to-end + commit Hari 9 | Selesai bila: screenshot diperiksa visual + commit.

## Hari 10 — 04 Jan 2027 — Arena PvP & leaderboard

- [ ] D10-H00 | Desain arena: duel 1v1 & 3v3, aturan menang ronde | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D10-H01 | Map arena pendopo batu + tribun penonton NPC | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D10-H02 | RINGAN: review aturan fair-play & scaling gear (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D10-H03 | Matchmaking queue + rating MMR sederhana | Selesai bila: smoke/headless test PASS + commit.
- [ ] D10-H04 | Server PvP: damage antar pemain, friendly fire off di party | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D10-H05 | Countdown, ronde best-of-3, respawn antar ronde | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D10-H06 | Mode spectator: kamera bebas mengikuti petarung | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D10-H07 | Leaderboard DB: poin season, menang/kalah, kelas | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D10-H08 | RINGAN: cek mock UI leaderboard (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D10-H09 | Token arena & toko kosmetik (skin warna, gelar) | Selesai bila: smoke/headless test PASS + commit.
- [ ] D10-H10 | Audit log PvP anti-cheat: damage/cooldown/speed anomali | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D10-H11 | Disconnect saat match: grace reconnect & forfeit | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D10-H12 | Badge ranking & gelar di nameplate pemain | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D10-H13 | Log ringkas pertarungan untuk review hasil match | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D10-H14 | Simulasi duel bot antar kelas untuk balance PvP | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D10-H15 | Announcer arena: teks KO, ronde, pemenang + efek | Selesai bila: smoke/headless test PASS + commit.
- [ ] D10-H16 | Queue 3v3 premade party | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D10-H17 | Deteksi wintrade pola dasar: lawan sama berulang | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D10-H18 | Screenshot arena + leaderboard | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D10-H19 | Load test 20 match bersamaan | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D10-H20 | Slowmode chat arena anti-spam penonton | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D10-H21 | Script reset season leaderboard dry-run | Selesai bila: smoke/headless test PASS + commit.
- [ ] D10-H22 | RINGAN: laporan harian Hari 10 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D10-H23 | PvP test suite + commit Hari 10 | Selesai bila: test otomatis PASS, tanpa error console + commit.

## Hari 11 — 05 Jan 2027 — Audio gamelan, siang-malam, cuaca & partikel

- [ ] D11-H00 | Audio direction: gamelan pentatonik, tempo per zona, spec loop | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D11-H01 | Musik desa: loop gamelan tenang lisensi bersih/prosedural | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D11-H02 | RINGAN: dengar & catat review loop musik desa (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D11-H03 | Musik hutan/reruntuhan: tegang, perkusi jarang | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D11-H04 | Musik dungeon & boss: intens, lapisan saat fase 2 | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D11-H05 | SFX combat: ayun, kena, crit, mati, skill tiap kelas | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D11-H06 | SFX UI & dunia: klik, quest selesai, level up, loot, pintu | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D11-H07 | Ambience: burung, angin, sungai, jangkrik malam | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D11-H08 | RINGAN: daftar cek loudness semua audio (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D11-H09 | Audio bus music/SFX/ambience + slider & mute tersimpan | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D11-H10 | Siklus siang-malam 24 menit: tint warna & cahaya berubah | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D11-H11 | Matahari/bulan, bayangan memanjang, lentera dominan malam | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D11-H12 | Cuaca hujan: partikel, cipratan, suara hujan | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D11-H13 | Kabut pagi: density berubah menurut jam & zona | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D11-H14 | Petir sesekali saat hujan deras: kilat + guntur tertunda | Selesai bila: smoke/headless test PASS + commit.
- [ ] D11-H15 | Partikel daun jatuh hutan & debu emas desa | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D11-H16 | Shader air sungai: riak & pantulan cahaya | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D11-H17 | Shader api obor/lentera: flicker & asap tipis | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D11-H18 | Setting grafis low/medium/high untuk mobile & web | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D11-H19 | Screenshot siang vs malam vs hujan di desa | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D11-H20 | Perf test FPS & budget partikel di scene terberat | Selesai bila: smoke/headless test PASS + commit.
- [ ] D11-H21 | Optimasi ukuran audio web: preload & kompresi | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D11-H22 | RINGAN: laporan harian Hari 11 + update PROGRESS (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D11-H23 | Uji headless scene audio/cuaca + commit Hari 11 | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.

## Hari 12 — 06 Jan 2027 — Export Web, persiapan deploy subdomain & Android

- [ ] D12-H00 | Audit export preset Web single-thread & ukuran target | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D12-H01 | Unduh export templates versi cocok + verifikasi checksum (cek disk dulu) | Selesai bila: smoke/headless test PASS + commit.
- [ ] D12-H02 | RINGAN: cek kuota disk & daftar file besar (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D12-H03 | Export build Web lokal pertama | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D12-H04 | Serve build Web lokal + header COOP/COEP, screenshot browser headless | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D12-H05 | Optimasi ukuran .wasm/.pck: kompresi & strip asset tak terpakai | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D12-H06 | Config client production: URL API/WSS dari environment | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D12-H07 | Dokumen reverse proxy api./game. subdomain (Nginx/Caddy contoh) | Selesai bila: smoke/headless test PASS + commit.
- [ ] D12-H08 | RINGAN: checklist DNS subdomain untuk user (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D12-H09 | Uji TLS/WSS staging lokal: sertifikat & koneksi aman | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D12-H10 | Script migrasi SQLite ke PostgreSQL + uji dump/restore | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D12-H11 | Script backup & restore DB terjadwal + uji restore | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D12-H12 | Export preset Android: cek SDK, JDK, keystore debug | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D12-H13 | Build APK debug bila SDK tersedia, atau dokumentasikan blocker persis | Selesai bila: smoke/headless test PASS + commit.
- [ ] D12-H14 | Ikon & splash screen Android/iOS dari art candi emas | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D12-H15 | Kontrol sentuh final: virtual joystick + tombol skill besar | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D12-H16 | Safe area notch & scaling UI berbagai rasio mobile | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D12-H17 | PWA manifest: installable dari browser, ikon & nama | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D12-H18 | Cache versioning client web: paksa update versi baru | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D12-H19 | Screenshot build Web: login & world dari browser | Selesai bila: smoke/headless test PASS + commit.
- [ ] D12-H20 | Smoke test production-like: server + client web protokol penuh | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D12-H21 | Dokumen rollback deploy bila rilis bermasalah | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D12-H22 | RINGAN: laporan kesiapan deploy Hari 12 (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D12-H23 | Commit config export & dokumen deploy Hari 12 | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.

## Hari 13 — 07 Jan 2027 — Balance, load test & security audit

- [ ] D13-H00 | Audit balance: kurva XP, gold, stat per level 1-20 | Selesai bila: smoke/headless test PASS + commit.
- [ ] D13-H01 | Simulasi combat semua kelas vs semua musuh selevel | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D13-H02 | RINGAN: review tabel outlier balance (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D13-H03 | Simulasi ekonomi 100 pemain: faucet vs sink gold/item | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D13-H04 | Load test 100 client WebSocket gerak + chat | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D13-H05 | Load test 300 client: cari bottleneck server | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D13-H06 | Optimasi tick server: spatial grid untuk entity & broadcast | Selesai bila: smoke/headless test PASS + commit.
- [ ] D13-H07 | Profil query DB + tambah index yang terbukti perlu | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D13-H08 | RINGAN: kategorisasi log error server (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D13-H09 | Keamanan auth: rate limit login & lockout percobaan gagal | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D13-H10 | JWT expiry pendek + refresh token rotation | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D13-H11 | Fuzzing pesan WebSocket: payload rusak/oversize ditolak aman | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D13-H12 | Validasi collision server: anti tembus dinding & speed hack | Selesai bila: smoke/headless test PASS + commit.
- [ ] D13-H13 | Audit SQL injection & XSS lewat chat/nama karakter | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D13-H14 | Audit secret & permission file .env, DB, backup | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D13-H15 | Backup terenkripsi AES + prosedur rotasi kunci, uji restore | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D13-H16 | Endpoint ekspor & hapus data akun (privasi pemain) | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D13-H17 | Crash recovery: server restart, state pemain tersimpan rapi | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D13-H18 | Telemetry error client opt-in + log terstruktur server | Selesai bila: smoke/headless test PASS + commit.
- [ ] D13-H19 | Screenshot overlay debug performa (FPS, ping, entity) | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D13-H20 | Perbaiki bug prioritas tinggi hasil audit hari ini | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D13-H21 | Regression full test suite: auth, combat, quest, sosial, dungeon, PvP | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D13-H22 | RINGAN: laporan risiko tersisa Hari 13 (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D13-H23 | Commit hardening & balance Hari 13 | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.

## Hari 14 — 08 Jan 2027 — Polish, screenshot README, rilis & buffer

- [ ] D14-H00 | Triage daftar bug P0/P1/P2 dari seluruh sprint | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D14-H01 | Perbaiki bug P0 penghambat gameplay | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D14-H02 | RINGAN: review draft changelog rilis (build video 02:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D14-H03 | Polish microinteraction UI: hover, klik, transisi panel | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D14-H04 | Polish sprite final pass: outline & warna konsisten semua asset | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D14-H05 | Polish map: prop detail tambahan desa & zona | Selesai bila: smoke/headless test PASS + commit.
- [ ] D14-H06 | Polish boss: telegraph, efek fase, timing serangan | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D14-H07 | Tutorial onboarding pemain baru: hint bertahap 5 menit pertama | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D14-H08 | RINGAN: audit checklist setting volume/grafis/keybind/bahasa (sesi RPG 08:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D14-H09 | Aksesibilitas: kontras, ukuran teks, ikon rarity selain warna | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D14-H10 | README: screenshot terbaru semua fitur utama (wajib bergambar) | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D14-H11 | README: animasi pendek gameplay (webp/svg) + caption | Selesai bila: smoke/headless test PASS + commit.
- [ ] D14-H12 | Dokumen panduan pemain: kontrol, kelas, quest, dungeon, arena | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D14-H13 | Changelog v0.2.0 & release notes Bahasa Indonesia | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D14-H14 | Version bump client/server + cek kompatibilitas protokol | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D14-H15 | Playtest scripted end-to-end: akun baru sampai boss Kala | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D14-H16 | Final load smoke 50 client sebelum rilis | Selesai bila: hasil terverifikasi (uji/screenshot/log) + commit.
- [ ] D14-H17 | Backup bundle repo + snapshot DB lokal terenkripsi | Selesai bila: smoke/headless test PASS + commit.
- [ ] D14-H18 | Buffer: selesaikan task tertunda prioritas tertinggi | Selesai bila: screenshot diperiksa visual + commit.
- [ ] D14-H19 | Buffer: polish visual overflow dari hari sebelumnya | Selesai bila: test otomatis PASS, tanpa error console + commit.
- [ ] D14-H20 | Contact sheet screenshot final untuk review user | Selesai bila: cek manual terstruktur tercatat di PROGRESS + commit.
- [ ] D14-H21 | Paket rilis Web zip + checksum SHA256 | Selesai bila: perbandingan sebelum/sesudah tercatat + commit.
- [ ] D14-H22 | RINGAN: laporan akhir sprint & ringkasan capaian (build video 22:00) | Selesai bila: catatan tertulis di PROGRESS, tanpa render/export berat.
- [ ] D14-H23 | Commit rilis + tag v0.2.0 lokal (push oleh parent) | Selesai bila: smoke/headless test PASS + commit.
