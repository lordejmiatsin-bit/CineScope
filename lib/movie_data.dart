import 'movie_model.dart';

const Map<String, String> actorBios = {
  'Leonardo DiCaprio':
  'Օսկարակիր ամերիկացի դերասան, հայտնի է Քրիստոֆեր Նոլանի և Մարտին Սկորսեզեի ֆիլմերից։',
  'Tom Hardy':
  'Բրիտանացի դերասան, ով հայտնի է իր խարիզմատիկ ու բարդ կերպարներով։',
  'Cillian Murphy':
  'Իռլանդացի դերասան, Օսկարի դափնեկիր, Նոլանի մշտական դերասաններից։',
  'Joseph Gordon-Levitt':
  'Ամերիկացի դերասան և ռեժիսոր, խաղացել է բազմաթիվ գիտաֆանտաստիկ ֆիլմերում։',
  'Michael Caine':
  'Լեգենդար բրիտանացի դերասան, երկու Օսկարի դափնեկիր։',
  'Matthew McConaughey':
  'Օսկարակիր ամերիկացի դերասան, հայտնի է դրամատիկ և գիտաֆանտաստիկ դերերով։',
  'Anne Hathaway':
  'Օսկարակիր ամերիկացի դերասանուհի, խաղացել է «Ինտերստելլար» և այլ հիթերում։',
  'Jessica Chastain':
  'Օսկարակիր դերասանուհի, հայտնի է ուժեղ կանանց կերպարներով։',
  'Christian Bale':
  'Բրիտանացի դերասան, հայտնի է իր անհավատալի կերպարանափոխություններով։',
  'Heath Ledger':
  'Ավստրալացի տաղանդավոր դերասան, ով ստացել է Օսկար Ջոկերի դերի համար։',
  'Gary Oldman':
  'Բրիտանացի Օսկարակիր դերասան, բազմակողմանի կերպարների վարպետ։',
  'Joaquin Phoenix':
  'Օսկարակիր ամերիկացի դերասան, հոգեբանական բարդ դերերի վարպետ։',
  'Robert De Niro':
  'Համաշխարհային կինոյի կենդանի լեգենդ, երկու Օսկարի դափնեկիր։',
  'Keanu Reeves':
  'Կանադացի դերասան, «Մատրիցա» և «Ջոն Ուիք» ֆիլմերի գլխավոր աստղը։',
  'Laurence Fishburne':
  'Ամերիկացի դերասան և պրոդյուսեր, Մորֆեուսի լեգենդար դերակատարը։',
  'Russell Crowe':
  'Նորզելանդացի-ավստրալացի դերասան, Օսկարի դափնեկիր «Գլադիատոր» ֆիլմի համար։',
  'Charlize Theron':
  'Հարավաֆրիկացի և ամերիկացի դերասանուհի, Օսկարի դափնեկիր։',
  'Tom Hanks':
  'Հոլիվուդի ամենասիրված դերասաններից մեկը, երկու Օսկարի դափնեկիր։',
  'Morgan Freeman':
  'Հռչակավոր ամերիկացի դերասան՝ յուրահատուկ ձայնով և Օսկարի մրցանակով։',
  'Tim Robbins':
  'Ամերիկացի դերասան և ռեժիսոր, Էնդի Դյուֆրեյնի դերակատարը։',
  'Timothée Chalamet':
  'Նոր սերնդի ամենահայտնի դերասաններից, Փոլ Ատրեյդեսի դերակատարը։',
  'Rebecca Ferguson':
  'Շվեդ դերասանուհի, խաղացել է «Դյունա» և «Առաքելությունն անիրագործելի է» ֆիլմերում։',
  'Zendaya':
  'Երիտասարդ ամերիկացի դերասանուհի և երգչուհի, «Էմմի» մրցանակակիր։',
};

const List<Movie> movieList = [
  Movie(
    id: 1,
    title: 'Inception',
    genre: 'Sci-Fi',
    rating: 8.8,
    kinopoiskRating: 8.7,
    year: 2010,
    director: 'Քրիստոֆեր Նոլան',
    duration: '2 ժ 28 ր',
    description:
    'Գողը, ով գաղտնիքներ է կորզում մարդկանց երազներից, ստանում է հակառակ առաջադրանքը՝ գաղափար ներդնել մարդու ենթագիտակցության մեջ։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=YoHD9XEInc0',
    cast: [
      CastMember(name: 'Leonardo DiCaprio', role: 'Դոմ Կոբբ', photoUrl: 'https://image.tmdb.org/t/p/w185/wo2hJpn04vbtmh0B9utCFdsQhxM.jpg'),
      CastMember(name: 'Tom Hardy', role: 'Իմս', photoUrl: 'https://image.tmdb.org/t/p/w185/d81K0RH8UX7tZj49tZaQhZ9ewH.jpg'),
      CastMember(name: 'Cillian Murphy', role: 'Ռոբերտ Ֆիշեր', photoUrl: 'https://image.tmdb.org/t/p/w185/dm6V24NjjvjMiCtbMkc8Y2WPm2e.jpg'),
      CastMember(name: 'Joseph Gordon-Levitt', role: 'Արթուր', photoUrl: 'https://image.tmdb.org/t/p/w185/z2FA8js799xqtfiFjBTicFYdfk.jpg'),
      CastMember(name: 'Michael Caine', role: 'Պրոֆեսոր Մայլս', photoUrl: 'https://image.tmdb.org/t/p/w185/bVZRMlpjTAO2pJK6v90buFgVbSW.jpg'),
    ],
  ),
  Movie(
    id: 2,
    title: 'Interstellar',
    genre: 'Adventure',
    rating: 8.7,
    kinopoiskRating: 8.6,
    year: 2014,
    director: 'Քրիստոֆեր Նոլան',
    duration: '2 ժ 49 ր',
    description:
    'Հետազոտողների խումբը ճանապարհվում է տիեզերքի որդնանցքով՝ մարդկության համար նոր տուն գտնելու։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=zSWdZVtXT7E',
    cast: [
      CastMember(name: 'Matthew McConaughey', role: 'Կուպեր', photoUrl: 'https://image.tmdb.org/t/p/w185/sY2mwpafcwqyYS1sOySu1MENDse.jpg'),
      CastMember(name: 'Anne Hathaway', role: 'Ամելիա Բրենդ', photoUrl: 'https://image.tmdb.org/t/p/w185/tLelKoPNiyJCSEtQTz1FGv4TLGc.jpg'),
      CastMember(name: 'Jessica Chastain', role: 'Մըրֆ', photoUrl: 'https://image.tmdb.org/t/p/w185/lodMzLKSdrPcBry6TdoDsMN3Vge.jpg'),
      CastMember(name: 'Michael Caine', role: 'Պրոֆեսոր Բրենդ', photoUrl: 'https://image.tmdb.org/t/p/w185/bVZRMlpjTAO2pJK6v90buFgVbSW.jpg'),
    ],
  ),
  Movie(
    id: 3,
    title: 'The Dark Knight',
    genre: 'Action',
    rating: 9.0,
    kinopoiskRating: 8.5,
    year: 2008,
    director: 'Քրիստոֆեր Նոլան',
    duration: '2 ժ 32 ր',
    description:
    'Բեթմենը պայքարում է խորհրդավոր Ջոկերի դեմ, ով Գոթեմ քաղաքը կատարյալ քաոսի մեջ է գցում։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=EXeTwQWrcwY',
    cast: [
      CastMember(name: 'Christian Bale', role: 'Բրյուս Ուեյն / Բեթմեն', photoUrl: 'https://image.tmdb.org/t/p/w185/7Pxez9J8fuPd2Mn9kex13YALrCQ.jpg'),
      CastMember(name: 'Heath Ledger', role: 'Ջոկեր', photoUrl: 'https://image.tmdb.org/t/p/w185/5Y9HnYYa9jF4NunY9lSgJGjSe8E.jpg'),
      CastMember(name: 'Gary Oldman', role: 'Ջեյմս Գորդոն', photoUrl: 'https://image.tmdb.org/t/p/w185/2v9FVVBUrrkW2m3QOcYkuhq9A6o.jpg'),
      CastMember(name: 'Michael Caine', role: 'Ալֆրեդ', photoUrl: 'https://image.tmdb.org/t/p/w185/bVZRMlpjTAO2pJK6v90buFgVbSW.jpg'),
    ],
  ),
  Movie(
    id: 4,
    title: 'Joker',
    genre: 'Drama',
    rating: 8.4,
    kinopoiskRating: 8.0,
    year: 2019,
    director: 'Թոդ Ֆիլիփս',
    duration: '2 ժ 02 ր',
    description:
    'Հասարակությունից մերժված կատակերգու Արթուր Ֆլեքը Գոթեմի փողոցներում աստիճանաբար վերածվում է Ջոկերի։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=zAGVQLHvwOY',
    cast: [
      CastMember(name: 'Joaquin Phoenix', role: 'Արթուր Ֆլեք / Ջոկեր', photoUrl: 'https://image.tmdb.org/t/p/w185/ls72wfQl8AhRVFeBnotmnAdy3JR.jpg'),
      CastMember(name: 'Robert De Niro', role: 'Մյուրեյ Ֆրանկլին', photoUrl: 'https://image.tmdb.org/t/p/w185/cT8htcckIuyI1Lqwt1CvD02ynTh.jpg'),
    ],
  ),
  Movie(
    id: 5,
    title: 'The Matrix',
    genre: 'Sci-Fi',
    rating: 8.7,
    kinopoiskRating: 8.5,
    year: 1999,
    director: 'Լանա և Լիլի Վաչովսկիներ',
    duration: '2 ժ 16 ր',
    description:
    'Ծրագրավորող Նեոն բացահայտում է, որ իրեն ծանոթ աշխարհը մեքենաների ստեղծած թվային սիմուլյացիա է։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=vKQi3bBA1y8',
    cast: [
      CastMember(name: 'Keanu Reeves', role: 'Նեո', photoUrl: 'https://image.tmdb.org/t/p/w185/4D0PpNI0kmP58hgrwGC3wCjxhnm.jpg'),
      CastMember(name: 'Laurence Fishburne', role: 'Մորֆեուս', photoUrl: 'https://image.tmdb.org/t/p/w185/iwx7h0AfWMm9K4sMmhru3ShSra.jpg'),
    ],
  ),
  Movie(
    id: 6,
    title: 'Gladiator',
    genre: 'Action',
    rating: 8.5,
    kinopoiskRating: 8.6,
    year: 2000,
    director: 'Ռիդլի Սքոթ',
    duration: '2 ժ 35 ր',
    description:
    'Դավաճանության զոհ դարձած հռոմեացի զորավարը դառնում է գլադիատոր և ձգտում արդար վրեժ լուծել կայսրից։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/ty8TGRuvJLPUmAR1H1nRIsgwvim.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=P5ieIbInFpg',
    cast: [
      CastMember(name: 'Russell Crowe', role: 'Մաքսիմուս', photoUrl: 'https://image.tmdb.org/t/p/w185/fbzD4utSGJlsV8XbYMLoMdEZ1Fc.jpg'),
      CastMember(name: 'Joaquin Phoenix', role: 'Կոմմոդուս', photoUrl: 'https://image.tmdb.org/t/p/w185/ls72wfQl8AhRVFeBnotmnAdy3JR.jpg'),
    ],
  ),
  Movie(
    id: 7,
    title: 'Mad Max: Fury Road',
    genre: 'Action',
    rating: 8.1,
    kinopoiskRating: 7.8,
    year: 2015,
    director: 'Ջորջ Միլեր',
    duration: '2 ժ 00 ր',
    description:
    'Հետապոկալիպտիկ անապատում Մաքսը և Ֆյուրիոզան փախչում են դաժան բռնապետից՝ ազատություն փնտրելով։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/8tZYtuWezp8JbcsvHYO0O46tFbo.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=hEJnMQG9ev8',
    cast: [
      CastMember(name: 'Tom Hardy', role: 'Մաքս Ռոկատանսկի', photoUrl: 'https://image.tmdb.org/t/p/w185/d81K0RH8UX7tZj49tZaQhZ9ewH.jpg'),
      CastMember(name: 'Charlize Theron', role: 'Ֆյուրիոզա', photoUrl: 'https://image.tmdb.org/t/p/w185/1hpjbiC7zcyQYRYhx3boBDR5gKu.jpg'),
    ],
  ),
  Movie(
    id: 8,
    title: 'Forrest Gump',
    genre: 'Drama',
    rating: 8.8,
    kinopoiskRating: 8.9,
    year: 1994,
    director: 'Ռոբերտ Զեմեկիս',
    duration: '2 ժ 22 ր',
    description:
    'Բարի և անկեղծ մարդու կյանքի պատմությունը, ով ակամա դառնում է պատմական մեծ իրադարձությունների մասնակից։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=bLvqoHBptjg',
    cast: [
      CastMember(name: 'Tom Hanks', role: 'Ֆորեսթ Գամփ', photoUrl: 'https://image.tmdb.org/t/p/w185/xndWFsBlClOJFRdhSt4NBwiPq2o.jpg'),
    ],
  ),
  Movie(
    id: 9,
    title: 'The Shawshank Redemption',
    genre: 'Drama',
    rating: 9.3,
    kinopoiskRating: 9.1,
    year: 1994,
    director: 'Ֆրենկ Դարաբոնտ',
    duration: '2 ժ 22 ր',
    description:
    'Անարդարացիորեն դատապարտված բանկիրը բանտում տարիներ շարունակ պահպանում է հույսը և ընկերանում Ռեդի հետ։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/9cqNxx0GxF0bflZmeSMuL5tnGzr.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=6hB3S9bIaco',
    cast: [
      CastMember(name: 'Tim Robbins', role: 'Էնդի Դյուֆրեյն', photoUrl: 'https://image.tmdb.org/t/p/w185/djLVFETFTvPyVUdrd7aLVykobof.jpg'),
      CastMember(name: 'Morgan Freeman', role: 'Ռեդ', photoUrl: 'https://image.tmdb.org/t/p/w185/jPsLqiYGSofU4s6BjrxnefMfabb.jpg'),
    ],
  ),
  Movie(
    id: 10,
    title: 'Dune',
    genre: 'Adventure',
    rating: 8.0,
    kinopoiskRating: 7.7,
    year: 2021,
    director: 'Դենի Վիլնյով',
    duration: '2 ժ 35 ր',
    description:
    'Երիտասարդ Փոլ Ատրեյդեսը հայտնվում է վտանգավոր անապատային մոլորակում, որի համար պայքարում են տիեզերքի հզոր ուժերը։',
    posterUrl: 'https://image.tmdb.org/t/p/w500/d5NXSklXo0qyIYkgV94XAgMIckC.jpg',
    trailerUrl: 'https://www.youtube.com/watch?v=n9xhJrPXop4',
    cast: [
      CastMember(name: 'Timothée Chalamet', role: 'Փոլ Ատրեյդես', photoUrl: 'https://image.tmdb.org/t/p/w185/BE2sdjpgsa2rNTFa66f7upkaOP.jpg'),
      CastMember(name: 'Rebecca Ferguson', role: 'Լեդի Ջեսիկա', photoUrl: 'https://image.tmdb.org/t/p/w185/lJloTOheuQSirSLXNA3JHsrMNfH.jpg'),
      CastMember(name: 'Zendaya', role: 'Չանի', photoUrl: 'https://image.tmdb.org/t/p/w185/tylFh0K48CZIIhvKlA7WA1XBAtE.jpg'),
    ],
  ),
];