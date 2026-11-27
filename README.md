# Sinclair Inferno

## Struktur Proyek

```text
sinclair-inferno/
├── assets/                  # Aset mentah game (tekstur, audio, font, shader)
│   ├── audio/               # Musik latar (BGM) dan efek suara (SFX)
│   ├── fonts/               # File font untuk UI dan teks kartu
│   ├── shaders/             # Shader kustom (.gdshader)
│   └── textures/            # Sprite karakter, ilustrasi kartu, background, dan ikon UI
├── src/                     # Seluruh scene (.tscn), script (.gd), dan resource (.tres)
│   ├── autoload/            # Global singleton (EventBus, GameManager, SoundManager, dll.)
│   ├── cards/               # Scene, script, dan logika efek kartu
│   ├── core/                # Sistem inti (turn-based combat manager, deck/hand/discard, komponen HP/status)
│   ├── entities/            # Entitas dalam pertarungan
│   │   ├── enemy/           # Scene, script, dan AI/intent musuh
│   │   └── player/          # State Sinclair (HP, deck, progresi Dosa / Purify)
│   ├── resources/           # Custom Resource (.tres) untuk data kartu, musuh, dan status/efek
│   ├── ui/                  # Tampilan antarmuka (Main Menu, Battle HUD, deck/hand UI, layar menang/kalah)
│   └── world/               # Scene arena pertarungan, alur stage/peta keluar dari neraka, dan transisi scene
├── .gitignore               # Daftar file/folder yang diabaikan Git (.godot/, build/, dll.)
├── project.godot            # Konfigurasi utama proyek Godot Engine
└── README.md                # Dokumentasi struktur proyek
```
