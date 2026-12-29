class_name Lecture
extends RefCounted
## What Pak RT says at the end of a run.

const LINES := [
	"Rem blong itu diperbaiki, bukan dibawa kabur!",
	"Kamu ini tawuran apa balapan sepeda?",
	"Besok ikut kerja bakti. Jangan alasan!",
	"Bengkel cuma lima ribu. Malunya seumur hidup!",
	"Saya lagi makan, lho. Lagi makan!",
	"Sepedanya parkir di pos ronda. Kamu juga!",
	"Nanti malam ronda. Bawa kopi sendiri!",
	"Bapakmu saya telepon, ya. Sekarang!",
	"Itu gorengannya buat barang bukti.",
	"Lubang di jalan itu dihindari, bukan dikoleksi!",
]

var _last := -1


func next() -> String:
	var pick := randi_range(0, LINES.size() - 2)
	if pick >= _last and _last >= 0:
		pick += 1
	_last = pick
	return LINES[pick]
