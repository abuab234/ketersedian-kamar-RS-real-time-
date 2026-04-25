// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SistemKamarRS {
    
    // VARIABEL UTAMA
    address public kementerianKesehatan; // Super Admin

    struct RumahSakit {
        string namaRS;
        uint kamarTersedia;
        bool statusAktif;
    }

    // Mapping dompet digital RS ke data Rumah Sakit
    mapping(address => RumahSakit) public databaseRS;
    
    // LOG & TRANSPARANSI (Events)
    event RSBaruTerdaftar(address indexed walletRS, string namaRS);
    event StatusKamarDiperbarui(address indexed walletRS, string namaRS, uint jumlahKamar);

    // KONTROL AKSES (Verifikasi)
    modifier hanyaKemenkes() {
        require(msg.sender == kementerianKesehatan, "Akses ditolak: Hanya Kemenkes.");
        _;
    }

    modifier hanyaRSTerdaftar() {
        require(databaseRS[msg.sender].statusAktif == true, "Akses ditolak: RS tidak terdaftar.");
        _;
    }

    // INISIALISASI (Dijalankan saat deploy)
    constructor() {
        kementerianKesehatan = msg.sender; // Akun yang deploy menjadi Super Admin
    }

    // FUNGSI 1: Mendaftarkan RS Baru (Integritas Data & Verifikasi)
    function daftarRS(address _walletRS, string memory _namaRS) public hanyaKemenkes {
        require(!databaseRS[_walletRS].statusAktif, "RS sudah terdaftar.");
        
        databaseRS[_walletRS] = RumahSakit({
            namaRS: _namaRS,
            kamarTersedia: 0,
            statusAktif: true
        });

        emit RSBaruTerdaftar(_walletRS, _namaRS);
    }

    // FUNGSI 2: Update Ketersediaan Kamar (Otomatisasi Pembaruan Data)
    function updateKamar(uint _jumlahSisa) public hanyaRSTerdaftar {
        databaseRS[msg.sender].kamarTersedia = _jumlahSisa;
        
        emit StatusKamarDiperbarui(msg.sender, databaseRS[msg.sender].namaRS, _jumlahSisa);
    }

    // FUNGSI 3: Cek Kamar oleh Masyarakat (Transparansi - Info Only)
    function cekKamar(address _walletRS) public view returns (string memory nama, uint sisaKamar) {
        require(databaseRS[_walletRS].statusAktif == true, "RS tidak ditemukan atau tidak aktif.");
        
        return (databaseRS[_walletRS].namaRS, databaseRS[_walletRS].kamarTersedia);
    }
}