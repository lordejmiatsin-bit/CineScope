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
    cast: [
      CastMember(name: 'Leonardo DiCaprio', role: 'Դոմ Կոբբ'),
      CastMember(name: 'Tom Hardy', role: 'Իմս'),
      CastMember(name: 'Cillian Murphy', role: 'Ռոբերտ Ֆիշեր'),
      CastMember(name: 'Joseph Gordon-Levitt', role: 'Արթուր'),
      CastMember(name: 'Michael Caine', role: 'Պրոֆեսոր Մայլս'),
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
    cast: [
      CastMember(name: 'Matthew McConaughey', role: 'Կուպեր'),
      CastMember(name: 'Anne Hathaway', role: 'Ամելիա Բրենդ'),
      CastMember(name: 'Jessica Chastain', role: 'Մըրֆ'),
      CastMember(name: 'Michael Caine', role: 'Պրոֆեսոր Բրենդ'),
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
    cast: [
      CastMember(name: 'Christian Bale', role: 'Բրյուս Ուեյն / Բեթմեն'),
      CastMember(name: 'Heath Ledger', role: 'Ջոկեր'),
      CastMember(name: 'Gary Oldman', role: 'Ջեյմս Գորդոն'),
      CastMember(name: 'Michael Caine', role: 'Ալֆրեդ'),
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
    cast: [
      CastMember(name: 'Joaquin Phoenix', role: 'Արթուր Ֆլեք / Ջոկեր'),
      CastMember(name: 'Robert De Niro', role: 'Մյուրեյ Ֆրանկլին'),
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
    cast: [
      CastMember(name: 'Keanu Reeves', role: 'Նեո'),
      CastMember(name: 'Laurence Fishburne', role: 'Մորֆեուս'),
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
    cast: [
      CastMember(name: 'Russell Crowe', role: 'Մաքսիմուս'),
      CastMember(name: 'Joaquin Phoenix', role: 'Կոմմոդուս'),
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
    cast: [
      CastMember(name: 'Tom Hardy', role: 'Մաքս Ռոկատանսկի'),
      CastMember(name: 'Charlize Theron', role: 'Ֆյուրիոզա'),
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
    cast: [
      CastMember(name: 'Tom Hanks', role: 'Ֆորեսթ Գամփ'),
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
    cast: [
      CastMember(name: 'Tim Robbins', role: 'Էնդի Դյուֆրեյն'),
      CastMember(name: 'Morgan Freeman', role: 'Ռեդ'),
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
    cast: [
      CastMember(name: 'Timothée Chalamet', role: 'Փոլ Ատրեյդես'),
      CastMember(name: 'Rebecca Ferguson', role: 'Լեդի Ջեսիկա'),
      CastMember(name: 'Zendaya', role: 'Չանի'),
    ],
  ),
];