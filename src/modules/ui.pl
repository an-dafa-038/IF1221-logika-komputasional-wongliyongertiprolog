initMainMenu:-
    nl,nl,nl,
    write('========================================================================================================================================================================='),nl,
    write('                                                                  ,`\\ '),nl,
    write('                                                _.----.        ____         ,`  _\\   ___    ___     ____'),nl,
    write('                                            _,-`       `.     |    |  /`.   \\,-`    |   \\  /   |   |    \\  |`.'),nl,
    write('                                            \\      __    \\    -.  `| /   `.  ___    |    \\/    |   `-.   \\ |  |'),nl,
    write('                                             \\.    \\ \\   |  __  |  |/    ,`,`_  `.  |          | __  |    \\|  |'),nl,
    write('                                               \\    \\/   /,` _`.|      ,` / / / /   |          ,` _`.|     |  |'),nl,
    write('                                                \\     ,-`/  /   \\    ,`   | \\/ / ,`.|         /  /   \\  |     |'),nl,
    write('                                                 \\    \\ |   \\_/  |   `-.  \\    ``  /|  |    ||   \\_/  | |\\    |'),nl,
    write('                                                  \\    \\ \\      /       `-.`.___,-` |  |\\  /| \\      /  | |   |'),nl,
    write('                                                   \\    \\ `.__,`|  |`-._    `|      |__| \\/ |  `.__,`|  | |   |'),nl,
    write('                                                    \\_.-`       |__|    `-._ |              `-.|     `-.| |   |'),nl,
    write('                                                                             ``                            `-._|'),nl,
    nl,nl,
    write('========================================================================================================================================================================='),nl,
    nl,
    write('                                                                 Ketik startGame. untuk memulai permainan'),nl, !.

help:-
    phase(exploring),nl,
    write('Perintah yang bisa dijalankan :'),nl,
    write('moveRight. (bergerak 1 langkah ke kanan)'),nl,
    write('moveDown. (bergerak 1 langkah ke bawah)'),nl,
    write('moveLeft. (bergerak 1 langkah ke kiri)'),nl,
    write('moveUp. (bergerak 1 langkah ke atas)'),nl,
    write('showMap. (menampilkan Peta dan Turn tersisa)'),nl,
    write('showBag. (menampilkan isi Tas)'),nl,
    write('setParty({PokemonParty}, {PokemonTas}). (menukar Pokemon ke - PokemonParty di party dengan pokemon ke - PokemonTas di tas)'),nl,
    write('showParty. (menampilkan party pemain)'),nl,
    write('use_item({nama_item}, {PokemonParty}). (pemain akan menggunakan item(potion) untuk menyembuhkan HP satu PokemonParty)'), nl,
    (
        pokeCenter(X,Y,_),
        pemain(_,X,Y,_),
        write('heal. (memulihkan HP seluruh pokemonmu (menggunakan 1 Turn))'),nl  
    ;
        pokeCenter(X,Y,_),
        \+ pemain(_,X,Y,_)
    ),
    write('resetGame. (Keluar Game, menghapus semua kemajuan permainan)'),nl,
    !.
help:- 
    phase(battling),nl,
    write('Perintah yang bisa dijalankan :'),nl,
    write('attack. (Melakukan serangan fisik standar(ATK) dari monster aktif pemain ke monster lawan dengan damage yang telah ditentukan)'),nl,
    write('defend. (Meningkatkan pertahanan monster selama 1 serangan dengan mengurangi dampak serangan sebesar 30%.)'),nl,
    write('skill({idxSkill}). (Menggunakan skill ke-idxSkill Pokemon)'),nl,
    write('resetGame. (Keluar Game, menghapus semua kemajuan permainan)'),nl,
    !.