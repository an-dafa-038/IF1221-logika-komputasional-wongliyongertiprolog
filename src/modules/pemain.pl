% pemain.pl
% fakta dan rule terkait pemain

:- dynamic(pemain/4). % player(Name,PosX,PosY,MovesLeft)

% menetapkan pemain baru dengan input Nama, posisi random, dan MovesLeft 20
set_pemain(Nama):-
    set_lokasi_pemain(X,Y),         % panggil set_lokasi_pemain untuk dapatkan posisi X dan Y secara random
    assertz(pemain(Nama,X,Y,20)).   % simpan fakta pemain dengan nama, posisi, dan moves left 20

% input nama pemain dari user, cek validitas, dan set pemain
input_pemain:-
    write('Masukkan nama pemain: '),
    read(Nama),                    % baca input user sebagai Nama
    (
        atom(Nama),                % cek apakah input berupa atom (simbol, huruf kecil)
        set_pemain(Nama), !        % jika valid, set pemain dan hentikan backtracking (cut)
    ;  
        write('Nama harus diawali huruf kecil!'), nl,   % jika tidak valid, beri pesan error
        input_pemain                                    % ulang input_pemain sampai valid
    ).

% Memberikan koordinat X dan Y secara random dari 1 sampai 8
set_lokasi_pemain(X,Y):-
    random(0,8,X),    % generate angka random X antara 1 dan 8
    random(0,8,Y).    % generate angka random Y antara 1 dan 8
