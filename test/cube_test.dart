import 'dart:convert';
import 'dart:math';

import 'package:cuber/cuber.dart';
import 'package:test/test.dart';

void main() {
  test('solved cube instance is ok', () {
    const cube = Cube.solved;
    expect(cube.computeCornerParity(), 0);
    expect(cube.computeEdgeParity(), 0);
    expect(cube.computeFlip(), 0);
    expect(cube.computeTwist(), 0);
    expect(cube.computeFrontRightToBottomRight(), 0);
    expect(cube.computeUpRightFrontToDownLeftBottom(), 0);
    expect(cube.computeUpRightToDownFront(), 0);
    expect(cube.computeUpRightToUpLeft(), 0);
    expect(cube.computeUpBottomToDownFront(), 114);
    expect(cube.computeUpRightFrontToDownLeftFront(), 0);
    expect(cube.computeUpRightToBottomRight(), 0);
    expect(cube.isOk, true);
    expect(cube.definition, 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB');
  });

  test('parse solved cube input is equals to solved cube', () {
    const input = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';
    final cube = Cube.from(input);
    expect(cube.isSolved, true);
    expect(cube.isOk, true);
    expect(cube, Cube.solved);
  });

  test('parse random cube input is not equals to solved cube', () {
    const input = 'DRLUUBFBRBLURRLRUBLRDDFDLFUFUFFDBRDUBRUFLLFDDBFLUBLRBD';
    final cube = Cube.from(input);
    expect(cube.isSolved, false);
    expect(cube.isOk, true);
    expect(cube.definition, input);
  });

  test('solved cube solution is empty', () {
    final s = Cube.solved.solve();
    expect(s, isEmpty);
  });

  test('valid random cube solutions', () {
    expectSolution('UUUUUUUUUFFFRRRRRRLLLFFFFFFDDDDDDDDDBBBLLLLLLRRRBBBBBB', 'U');
    expectSolution(
      'BBURUDBFUFFFRRFUUFLULUFUDLRRDBBDBDBLUDDFLLRRBRLLLBRDDF',
      "B U' L' D' R' D' L2 D' L F' L' D F2 R2 U R2 B2 U2 L2 F2 D'",
    );
    expectSolution(
      'FDLUUURLFLBDFRRDLBBBUBFLDDLFBBUDUBRLURDFLRUFRFLRFBDUDR',
      "U F' L2 U F' L2 F L2 F2 D L' F' U2 B2 D F2 D' R2 L2 D F2 U'",
    );
    expectSolution(
      'UDRFULDRBLDUBRDUFBFBDRFDFURLBBLDRDURLLRULUFBUFRBFBFDLL',
      "F U2 D2 L' F2 D' B R L2 U F U F2 D2 B2 D R2 U2 F2 L2 B2",
    );
    expectSolution(
      'LRLLURRLBDUULRFUFLFDRUFBRBLDUFDDRRBDDFURLLBFFBDBUBBFDU',
      "B2 D' R2 F U R F' D2 L' B D F2 R2 L2 U' B2 D2 B2 U B2",
    );
    expectSolution(
      'UUULULFLFDUBDRRDBBUFLFFLBRRLDFFDDBUUFBRRLDRUDLBLFBBRRD',
      "U2 F' D F U F' U F2 R' F R' D2 R2 F2 U2 D B2 U2 L2 F2",
    );
    expectSolution(
      'LRRFUUBDLFBBLRDLLRUFDLFURLFBBUBDDDDUDULRLFRRDUUBRBFFBF',
      "R' B' D' R' B' L F2 U' D F' R2 L2 U' R2 F2 U R2 U B2 D'",
    );
    expectSolution(
      'FBRDULFBRFBBRRRDLBRRUDFUUDFLBLFDUBFDLLDLLFRRBUUUDBFLUD',
      "U F R' D' R' U2 L D B' R L' U' B2 L2 U2 D2 B2 R2 D L2 B2",
    );
    expectSolution(
      'FLBUULFFLFDURRDBUBUUDDFFBRDDBLRDRFLLRLRULFUDRRBDBBBUFL',
      "U2 D B' U2 R' D2 L2 D R2 L B' U' L2 D L2 D F2 L2 B2 U'",
    );
    expectSolution(
      'UBLLURBDLDDFRRLRFLDFBLFURFFFLDBDULBUBDRRLBDDUUURUBFBRF',
      "U' R2 F U2 R' L' F' L U D' R' U' R2 B2 L2 B2 L2 U2 R2 D' F2",
    );
    expectSolution(
      'UDLFUBLRFRDDLRFDBDBBDDFUUUBFRRLDUFFLBLUFLRRBLFLRUBDBRU',
      "U R' L F L' U' F' D R F' L' B2 U L2 B2 D L2 U2 R2 B2 D",
    );
    expectSolution(
      'URBLUBDDBURDLRDLDBFBLLFFULDBBFUDFLRRRURBLDFFRLUFRBUDFU',
      "U2 R2 F' R B' D2 B L' B U' R2 B L2 F2 U2 F2 U' R2 D' L2 D R2",
    );
    expectSolution(
      'BLBDUULUDBLRDRFLBUUBLRFFURDLDFRDRRUFRBFLLUFFBDDULBBRFD',
      "U2 D2 B' D' F B L2 F2 L D2 L' U F2 U L2 D L2 U2 L2 D F2",
    );
    expectSolution(
      'ULFUUURRURLLLRRUBLDFFLFFBDRURBRDDDFBFBFFLDBBLDBLUBDDUR',
      "U2 B2 L2 B' D R U2 B2 L' U D2 F' U F2 L2 U2 D' R2 F2 U2 D' F2",
    );
    expectSolution(
      'LUFBUUUDDLLRDRRDDLBFFFFRUDBLLRRDBRBFDURFLRFUBUFBBBLULD',
      "D' L B2 U' F' B U B' R2 D2 R' B2 L2 U R2 U B2 R2 U' F2 D2",
    );
    expectSolution(
      'UDDBURDDBUFLFRLFDFRRLRFLUBRFDUBDFRFLBLBRLUFULBLRUBBDUD',
      "U2 B' U' B' R' F2 U' L' F' D B U F2 D2 F2 D F2 R2 U2 F2 D'",
    );
    expectSolution(
      'UUBUUBUDBDRLFRFDUDBBRBFRFBRUUFDDLLDFFRRDLLBRRUFLLBFLLD',
      "U2 R' B2 U' F2 D B R F2 R U2 B2 U2 R2 U' F2 U2 R2 D'",
    );
    expectSolution(
      'BDLRULLRRDFFBRLDRLBFFFFUUDBBRRLDURDDLBULLUUBRUBDUBDFFF',
      "F2 D' L2 U B' D B L F' B U' L2 D2 L2 B2 U R2 F2 U F2",
    );
    expectSolution(
      'LFRUULBBDBFBDRBLFRDDLLFLFRDRBFDDUBUUURRFLBLRDURFUBDFLU',
      "R' D' F' R U' L2 D2 R D L' D' F2 D' R2 U' R2 F2 B2 L2 U2",
    );
    expectSolution(
      'UBBRUDBLFRBRRRUFBBLFDDFFFULUFDDDLBLUFUDBLRLFRDULLBRRDU',
      "R' U B R U' R D' R2 L' F' R' F2 R2 U L2 D' B2 U2 L2 D'",
    );
    expectSolution(
      'FRRUUFURDBLFRRFFLUBDLRFBLFUFULLDDBBBULRDLURBDDFRDBBLUD',
      "U R2 U F R' B' R F2 D F' L' D' R2 D B2 D' L2 B2 D R2 L2",
    );
    expectSolution(
      'ULDFUBBRRBDLFRBFFLUUDBFLRFDUDRLDUFUDRRLDLUUDBBBFRBRFLL',
      "F' B' L' U D B U2 F' B' D2 R' B2 U L2 D' F2 R2 D2 R2 U R2",
    );
    expectSolution(
      'ULLLURFBBDUBBRUBLFURRDFDRFUDRRFDBUULLURRLLLDFDFBBBDDFF',
      "U' F2 D2 B2 R2 U B R B U L' B' U B2 D B2 R2 D L2 U D2",
    );
    expectSolution(
      'BDBDURFFRDFDRRLUBLLLFBFURFBBULDDURLDRFURLRUBDLLUUBDFBF',
      "U2 B2 U' F' D' R2 U F2 D' L' B R2 B2 U' B2 U' B2 D' B2 R2 U'",
    );
    expectSolution(
      'DRUUUDDBRULLBRBFFLLLBFFDBURLFUUDLRRURRFFLDFLDFDBUBRBBD',
      "D F R L B2 L' B U F' D' R U B2 U F2 U B2 U2 F2 U' L2",
    );
    expectSolution(
      'BDLLURUFRDBDRRRDFURLFLFUBFLRDBLDUBBLDDFFLBLUUFBRDBRFUU',
      "L' D R' U' B D F D F2 B' R B2 U' L2 U' F2 U D F2 R2 D2",
    );
    expectSolution(
      'RRRUURUUBDDBFRBFLURLRFFRLULDBDLDBLLLDFFULDUDBUBFDBRFFB',
      "U D2 R' F' R' U' B R' U' L F2 B2 U2 B2 D' F2 D R2 F2 D2",
    );
    expectSolution(
      'LFRLUUBBLBFUDRRUUFDDUDFFULLBUFLDBLFDFDRBLRBBRFRDUBRRLD',
      "F2 R U' F D2 B D B' L U2 R U F2 U2 R2 U2 R2 U' B2 D'",
    );
    expectSolution(
      'FRRBUBDDURLBDRDLUDRLFLFBLBFDUUFDRLUFRRBRLFUUBUDDFBFLLB',
      "U2 D F' B' R' D' L B' R B R L2 D2 L2 F2 U B2 R2 B2 D2 F2",
    );
    expectSolution(
      'DBUFUFDFUBLLLRURUBLRRDFBFLDUUBFDRDDLFUFBLLLDRFDRBBRURB',
      "F' B' U' B2 D' F L U' B R' D2 L2 U2 F2 D B2 U' F2 U2 L2",
    );
    expectSolution(
      'BFRFUBBLBLRFDRBDUUUBDFFRLFFULLDDRFDRDULLLRRLFDDRUBUBBU',
      "L F2 R F' U2 R F' L F R U F2 D2 R2 U R2 L2 B2 D2 F2",
    );
    expectSolution(
      'BFDDURFBRDBLURLBUUDLFRFBDRURURLDLFFFUBLFLDUFBBRLDBDRUL',
      "L2 U R2 B L' F L' F' R' L F R2 U2 R2 U F2 U F2 D R2 D2",
    );
    expectSolution(
      'LRBUULRDRDBLLRBDDUFRFDFURLLBFBUDBBFLFBUDLFURDUFDRBLFUR',
      "R' B' D' R2 L B' L D L' B' U2 L2 D2 R2 B2 U' L2 D' F2 B2",
    );
    expectSolution(
      'RBBDUBBRRFLDFRFFRRDUUFFUDFULLLLDBBLBDBRDLRLUFLUFDBRUDU',
      "U2 F2 U' D2 F U' R B' U L F B2 U D B2 R2 U2 B2 D' F2",
    );
    expectSolution(
      'FRBUURUDBLBRDRLDFDRBDDFLUFFLULDDLBLRLBFFLRUFBDUUUBRFBR',
      "D B' U' D' F' U2 F' R F D2 F B2 U D2 F2 R2 D2 L2 F2 D' B2",
    );
    expectSolution(
      'FLURURDBRBDBBRUUUUFLDFFULUFFLRDDRLBRLFRFLLBBDLDUFBDBRD',
      "F' U' F2 D2 F2 L' B' R2 U' R F U B2 D L2 D' F2 R2 D L2 U2",
    );
    expectSolution(
      'BULRUULFRDBDDRLUDRULFFFBLUBDRLFDLURBDBFLLDFRBFFRUBBUDR',
      "U' F2 R' D2 L2 U2 F' B' R' F' B2 U2 D L2 F2 L2 D' F2 U2 F2",
    );
    expectSolution(
      'FFRRULFBDRFBURLFBUDLBRFFDBRBUUDDDLRLRULRLDULLUDDUBFFBB',
      "U F D' B' U D' F L2 U R F' R2 F2 U' R2 F2 D' R2 U D' B2",
    );
    expectSolution(
      'DUFBUDBRDBRUFRURRBDFLLFDDLBLFULDURBLFDRDLBUUFLBRFBLURF',
      "U L2 B D' L' U B' R2 L2 D' R F2 B2 R2 U2 B2 U' D2 F2 B2 R2",
    );
    expectSolution(
      'DRRUURBRURUBDRLUBFDBFBFBLFLDRFFDULLDLFRDLLUDBUDFUBLRFB',
      "F2 B D2 R B' U2 B2 D2 F' L B2 R2 F2 L2 U' L2 U' R2 B2 U",
    );
    expectSolution(
      'BRLFUDLDRFLUFRUFFLFBURFRUUDFBRUDDRRBRLDLLBDLLBUUFBBDDB',
      "F2 D L F' B' L' F2 D F' U' R U F2 L2 F2 L2 F2 U2 L2 U' R2",
    );
    expectSolution(
      'UULFUFDLRFDBBRDBLFLFULFUDDURBRRDDURDFUFLLBBFBDRLRBURBL',
      "F' R U B2 D B U2 R' L' F' L' D' F2 R2 U F2 L2 U2 B2 U B2",
    );
    expectSolution(
      'DUDUUUDBUFRFRRBRDUBLLUFDUBFBDDFDLUFFRBLFLFBRRLLBRBDRLL',
      "B2 L U B' R' F2 B D2 R2 U2 R' U' R2 D' R2 D' R2 U B2 U' R2",
    );
    expectSolution(
      'LDRLUDRLFURBRRRRDDBBRFFUUBFLUDUDLLBFUFDFLUBLBUBFFBDLRD',
      "D F2 R' L2 D' B2 R' D' L B U' F2 R2 B2 R2 F2 U B2 U D",
    );
    expectSolution(
      'FUBUUFLBLURRDRFFUDDUFBFRUBDBLRRDLBFFURBLLDLBRDFRLBDLDU',
      "F R' U L B' U' R2 L F D' F' D L2 D B2 U' B2 U2 R2 B2 L2",
    );
    expectSolution(
      'DFRBURUDDLBDRRFUDULLFLFUULFFBRRDRFBRBDBFLUDFLBULDBLBUR',
      "U F2 R B' U L' U2 L' U' B2 L F U' R2 D2 F2 R2 D2 B2 D B2 U'",
    );
    expectSolution(
      'RLRUURDLFUFDBRLFRBLFRFFDDLUFULRDUDFLUBFRLULBRBDBBBDUDB',
      "U2 F2 D' F' L' F' B' U B' R' L2 B' U' F2 L2 D L2 U' F2 U2 L2 U2",
    );
    expectSolution(
      'BBURULRUULFLBRRBFBDFBFFDFRDUULUDRDDUDBFLLDFBRFLRDBURLL',
      "U F D L2 U2 R' L U2 B2 R B' D' R2 D' F2 B2 D F2 D L2 D2",
    );
    expectSolution(
      'LBLLUBUFUBRUURFDLRRLRDFLDFLFRBRDDLBDFBFRLFFDRBUDUBUBDU',
      "U L' D2 B U B D2 F R B U2 R' D' R2 U L2 D R2 D2 R2 D2 F2",
    );
    expectSolution(
      'FUFBUBURDFLRDRFBUFLDRFFLBDDDBLFDLURLLUBFLURDRURULBRDBB',
      "B' R L F U' B' U L U R' B U L2 U2 L2 F2 U' F2 L2 B2 U2",
    );
    expectSolution(
      'RURFUDDDFLBBFRULUBFFUDFLDLDRBFBDLBDLFRRULRDRBURUBBFULL',
      "U' D' R B2 U R2 F2 R' F' L' U' F2 B2 R2 D B2 U2 R2 U2 R2",
    );
    expectSolution(
      'DBRDULBFBUDUDRRULLDRLLFRLBRFUBUDUDDFBFRBLFRFDFLLUBRUBF',
      "L' U R2 L F2 D2 B' U' L U2 R2 U D' R2 D' F2 R2 F2",
    );
    expectSolution(
      'URBLUBFDUBRRLRFLULRLRBFFLDDBFFLDRFFBRBDBLUUUUDDFRBDDUL',
      "U' R L' F' R' U B R2 U B2 R' F2 R2 B2 U2 D R2 U D2 F2 U2",
    );
    expectSolution(
      'BUULURRDFRURFRBUFUBLDDFLFBFDRRBDRUULLBDRLFBULBFDDBDFLL',
      "R D L' U' R2 B' L2 B2 U F' D' R U2 D' F2 R2 F2 D' F2 U L2 D",
    );
    expectSolution(
      'FURBUDLRRUBDFRLBDFBUBFFRUDDRRLDDFULLRUUBLULLFBLDBBRDFF',
      "R B' U' F' B2 L2 D2 R' U2 F' L D L2 U2 D' F2 L2 U R2 B2 R2",
    );
    expectSolution(
      'LLRDUBUBBURBBRBLRRRLLLFUBFDDRFFDUULFDFFDLULURUDBDBRDFF',
      "R2 L2 U' B' U2 L' B' R L' D2 B D F2 B2 L2 U' F2 D B2 U",
    );
    expectSolution(
      'FDRUUBBBLDRBDRLFFFDUBLFRBURURUFDRFFUDLRFLBDLLUBLDBDLUR',
      "U D2 B' U' L' U' F U' B R' D2 L D' B2 U2 R2 D R2 L2 B2",
    );
    expectSolution(
      'FBBDULLFRUBRLRLDFUDRBBFFUURLLFUDDDBLURBFLRFRBDURDBUFDL',
      "U R' D L' U2 D L U2 L' D2 F' R D' L2 U2 R2 D' F2 R2 D' F2 D2",
    );
    expectSolution(
      'LLBDURRDURBDLRLRULBBFBFDDBBFUUFDRLFFBRDFLLDDRLUUFBRUUF',
      "U2 L' U2 B' R L2 U R' F2 R' B D R2 U2 D R2 F2 D R2 L2 F2",
    );
    expectSolution(
      'LFFDUBLRDLLDURLBDFDUFLFFFDUUBRRDRDBUBLBRLUBBRRDUFBFLUR',
      "D2 B2 L' F R' L' B' L2 F2 D' R' U2 B2 D2 B2 D L2 U F2 D' F2",
    );
    expectSolution(
      'FBUDUBBRBUURLRRUFLDBLLFDRFFDLRFDRFUBDBRRLUUDFBLLUBDDFL',
      "R2 U R F' U R2 D2 B' R' B' R' U2 F2 D F2 U F2 D2 L2 B2 D'",
    );
    expectSolution(
      'ULBFURBDBDDDFRRBFFUBRLFUFRURBRUDDDLURRLLLFFBDLDFUBULBL',
      "F2 L U' R' B2 L' D B2 L B' D' B2 U B2 L2 U B2 L2 D2 R2",
    );
    expectSolution(
      'DUBBUFLFFLRLDRBBLRDUUDFLLRRFBDDDURRUFLBFLRBFDUBRDBLFUU',
      "D' F' D' L' F2 D F D2 R' L2 D2 R2 D B2 D B2 L2 U R2",
    );
    expectSolution(
      'BRDFUUUUULBFDRDDDFRLBUFRLBBUDRFDLBLDRRFBLFDLFLUUFBRRBL',
      "L' U R' F B2 D F R B R L2 D R2 U2 F2 R2 B2 R2 U R2",
    );
    expectSolution(
      'DBRLUFFUBDLFBRFLBLLFRFFUBLBRUDDDDFUULDUBLRRRUDLFDBRBRU',
      "R2 B2 R' L' F2 R2 B' D L U B D B2 R2 D' R2 D B2 D2 F2",
    );
    expectSolution(
      'LLURULDUDLBLURBBRFRFFRFLFRURBRFDDBBRDFBFLULDDFDBUBLUDU',
      "U F D' R' B' U R' F' D' F U2 L B2 U2 D L2 F2 L2 U F2 L2 U",
    );
    expectSolution(
      'UFLRULBLUBUBBRFRDFDFRBFLFUFLRDDDRBBLRFRBLULLUDDFUBDDRU',
      "U R L' D2 B' L F2 U F L2 U2 L D' R2 D2 R2 B2 U' L2 F2 D' L2",
    );
    expectSolution(
      'BRRLUFBFFLRFDRUDLURDUFFRULFRDLRDUDBBLFULLUBUFDBDBBBLDR',
      "U' D' F D' B' L2 F' R D' F B R2 F2 R2 D' R2 F2 U2 D R2 F2",
    );
    expectSolution(
      'DRDUUBRRLBLLRRLUFDUFULFBFDLULFDDUDBBFRBDLUFFRBDRFBBRUL',
      "L' B R D' L B R D' F2 U2 F L2 F2 U B2 D F2 R2 D' B2 D2",
    );
    expectSolution(
      'LLFLUBRURDLUFRDRURUBFRFULBDDRBRDRLDUBUBDLDDFBLFUBBFFLF',
      "L B' R' U' F L U D2 B' R B2 R2 F2 D2 B2 U2 D B2 L2 U2",
    );
    expectSolution(
      'LLBRUFUBBUURURDLLRBDLRFBBLFLUUDDFRRFFDRRLFUFDDBDLBBDUF',
      "F L' U D B' L' U' D R' U2 F' D2 R2 U2 L2 F2 U L2 B2 L2 U",
    );
    expectSolution(
      'FLLUUULLULBDRRFUFDUDBBFBBFRLRBBDURDBURFDLLFDDFURLBRRFD',
      "F2 B2 U2 B' U F2 D2 F B2 R F R2 U R2 D R2 L2 B2 U F2 D2",
    );
    expectSolution(
      'FURFUDBUDFLBFRBDRDUBRBFRULBFFRBDULDFUULRLRBDLULRLBDLFD',
      "U R L D R B U D F2 B2 R' U L2 B2 R2 U F2 D R2 B2 U'",
    );
    expectSolution(
      'BFFBUFUBFDRDDRDFRDBRLFFBBDUDLLBDUUFLUURLLLFLRRDLRBUBUR',
      "F' B' U2 R' F' B2 R' F2 L U' R U' B2 L2 D L2 D B2 D' F2 D",
    );
    expectSolution(
      'UFFDUULUUBFRLRFLDUDLRRFBBRDDUFDDFFBLLLBRLDDBRURBLBBFUR',
      "U D' F' R2 L' B2 R' L' D' L2 F' D' L2 U2 R2 F2 D' R2 F2 D'",
    );
    expectSolution(
      'DDRBUUBUFUBFURLBRFDFRRFRFFULLRDDBLULBDRLLFUFUDRLDBBDLB',
      "U' R' B2 R F' R U2 D F2 U2 R' U' R2 U R2 D' B2 L2 F2 D2",
    );
    expectSolution(
      'BDRLUBDBDFRBFRRBFFRURRFUDDDLLLUDLFDUUUBBLFRRFUBLDBLLFU',
      "R2 F D L' D B U' L' D2 R' B' R2 D R2 F2 U' R2 D' F2 U'",
    );
    expectSolution(
      'RFLUUFFDFDRBLRBRBRULLBFFUUFFFDLDDUDDURRBLRBULDDBLBUBRL',
      "F2 L B2 U2 B' L' D R' U R' F2 U F2 B2 R2 D' F2 B2 U' F2",
    );
    expectSolution(
      'DURFULUBUFDFLRFRUBLRLRFBFDBUBUFDRDFRBRBULDFLRDLLDBBDUL',
      "U L B2 R2 D' R B D2 F R L F R2 D R2 B2 D2 F2 U' D2 L2 B2",
    );
    expectSolution(
      'BRDFUBUBULULRRUDFUFRBDFUDFFRDLDDLFLFRULLLRDBBBFULBBRDR',
      "F2 R D L B2 U L2 B' R' U D' F' R2 F2 R2 D F2 U2 D B2 R2 U'",
    );
    expectSolution(
      'LFDLUUDRDBBBRRUBFLFFLBFURDUFBRUDDUBFFDRRLLBLURLDFBDURL',
      "D' R B L' D R' D2 R F B L' U' R2 U' F2 L2 U' L2 D R2 U2",
    );
    expectSolution(
      'FUDLUBDLFLRBURFUDLLDUFFLBUFURRBDFRDBRFFDLRBLLRBDUBRDBU',
      "F' U D2 B2 L B' U' R2 F2 R' D' L2 U' B2 L2 D' R2 L2 B2 D",
    );
    expectSolution(
      'LUFFUURDFDLURRDBBFUBLUFFBRDDDLLDRRLDBLBBLRUDRLFUFBURBF',
      "L F' L2 F D2 R2 L2 B2 U' F U D R2 D' B2 L2 F2 R2 U2 D'",
    );
    expectSolution(
      'URDBUDLLBDFLBRUDLFBDRBFDDURLLFRDBULRBUUDLRLUFBFRFBRUFF',
      "B2 U2 L' B' R L2 F B R2 L F' U' B2 U B2 R2 U' R2 F2 B2 L2",
    );
    expectSolution(
      'RLFDUFFBLDUDBRLDFFLDBUFULLBBDRRDDFURURURLLLBURFBBBFURD',
      "U F' R2 F2 U' R F R2 D F2 R' F' D B2 U2 R2 B2 U2 R2 D F2 R2",
    );
    expectSolution(
      'BRDBUFBFBUURBRRFUUDLLDFDDDRLFULDLBULRURLLRDBFFFUBBDFRL',
      "F' D B2 R' L2 U2 B L' F' D L' U R2 U' L2 B2 D2 B2 D2 L2 B2",
    );
    expectSolution(
      'BRBFUURBFRRDURLBDDFRDFFBBLRUDDLDRUBFRUUFLDLULLFUBBLLDF',
      "U F' B R' D B' R U R' F U' L U' B2 U2 L2 U' R2 B2 L2 U F2",
    );
    expectSolution(
      'FLDRUBBRUBDRBRRLRFDFRDFUUUBFFDDDUULRDDRLLFBLLFULBBFUBL',
      "U R F' U' L' F R2 F R' U2 B L' F2 B2 U F2 L2 D L2 D R2 U2",
    );
    expectSolution(
      'BFRLURUFFLFBBRRDLDLLUDFRULFRDLFDURBRLBBRLBDUFUDDDBUFUB',
      "R B' D' L' U R D L' D R2 F D2 F2 D' R2 L2 B2 R2 U' R2",
    );
    expectSolution(
      'BDFBUUFDLUFDLRUFURDBFLFDUURLBUDDRDLBDRLFLFLRBRFRLBRUBB',
      "R L2 U F R2 D2 R' L2 U F' D' L' U' B2 U' L2 U F2 R2 D2 L2 D",
    );
    expectSolution(
      'FDLBUBRLUBUFDRURRBDURFFLLDUDFFRDFDLLDLFRLUBBBUBLRBDUFR',
      "U R D' R U' B2 D2 R' B' D' F' L' U L2 D' F2 L2 D F2 U2 L2 U",
    );
    expectSolution(
      'BBFRURDDLBFRDRFDLDFLUDFRFDFLBLUDBRULDURULFBLUURRLBFBBU',
      "U' F' D2 B' L' U2 R2 D R D2 R' F2 U L2 F2 D B2 D2 L2 D' R2",
    );
    expectSolution(
      'BDBBULRBRFBLLRDFFBURUDFUDUULFLUDRRFDDUBLLRFRFUBRLBFLDD',
      "U B' L' B L F B D' R L' F R U L2 F2 B2 D F2 D2 R2 U D2",
    );
    expectSolution(
      'URLBULDDULDBBRLRRFRRBFFLFLFDFDUDUURRBUBBLDLFLDFRUBDUBF',
      "U L2 U D2 R' D B2 L F D L2 B' R2 B2 D2 F2 U2 L2 F2 L2 U L2",
    );
    expectSolution(
      'LDUFULFRURDRLRULBDDFFRFBFBURDBBDUBFLULLDLURRDBFFLBRBUD',
      "F' U2 D' F U' F2 U' F D B' L' D2 F2 U R2 U' L2 B2 U' B2 U2",
    );
    expectSolution(
      'FDBBUDUBRDBLLRFBRRBUFRFULDDUFLFDURLUDRRLLDDUFULLRBFFBB',
      "R2 F' R L' U R' U2 F' D2 F R U' R2 U L2 U' B2 L2 U2 D B2",
    );
    expectSolution(
      'UFBBURLLBRFDBRRFURBDUDFLDBDLDRFDLUBDRUUFLRLDFLLFUBUBRF',
      "R D F' L F' L2 B' U' D' R D B' U2 F2 U' L2 B2 U' L2 D R2 L2",
    );
    expectSolution(
      'DURBULRULBUDRRRLDLDBULFFFBBULDDDRBBFLDFDLFUFRBFFUBLURR',
      "F U' R F' R L D2 L' B' D R F2 U' R2 B2 D R2 D2 R2 L2 B2",
    );
    expectSolution(
      'UFBLURRDLDURRRLUFFFBBFFDULRFFBRDUFBDLBUDLRLBLDDBUBLRUD',
      "B U R' D2 R2 D' B2 U' R B' U R2 D2 R2 B2 U F2 D' B2 U'",
    );
    expectSolution(
      'FLBUUDFBDBFURRRUBLLULRFFLLFBDRBDLDRDRLUFLDBDURFDBBUFUR',
      "U' D' R' F' R2 U' D2 F U' L U R2 U2 L2 F2 R2 L2 U' F2 D'",
    );
    expectSolution(
      'DRLUUBFBRBLURRLRUBLRDDFDLFUFUFFDBRDUBRUFLLFDDBFLUBLRBD',
      "D2 R' D' F2 B D R2 D2 R' F2 D' F2 U' B2 L2 U2 D R2 U",
    );
  });

  test('multiple solutions', () {
    final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');

    const solutions = [
      "U D R F U D2 R' U F' U' B' L2 U L2 U' R2 U2 B2 L2 U F2",
      "R' B D B2 L D F' L' F2 D L B2 U' B2 U' L2 D' L2 B2 D'",
      "D2 F D' L U' F D2 B U' F2 L F' D' F2 R2 B2 L2 U' F2",
      "R' B U2 B2 U R2 D2 R2 F U2 D' B2 R' U F2 U' F2 U'",
    ];

    // The last one takes some seconds, and the search goes on after it.
    expect(
      cube.solveDeeply(timeout: const Duration(seconds: 90)).take(solutions.length).map((s) => '$s'),
      emitsInOrder([...solutions, emitsDone]),
    );
  });

  test('solutions are found in less moves and more time', () async {
    final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');
    final solutions = await cube.solveDeeply().take(3).toList();

    expect([for (final s in solutions) s.length], [21, 20, 19]);
    expect(solutions[0].elapsedTime, lessThanOrEqualTo(solutions[1].elapsedTime));
    expect(solutions[1].elapsedTime, lessThanOrEqualTo(solutions[2].elapsedTime));

    for (final s in solutions) {
      expect(s.algorithm.apply(cube), Cube.solved);
      // The elapsed time isn't part of the equality.
      expect(s, Solution(algorithm: s.algorithm));
    }

    expect(await Cube.solved.solveDeeply().toList(), isEmpty);
  });

  test('solve pattern', () {
    expectPatternSolution(
      'UUUUUUUUUFFFRRRRRRLLLFFFFFFDDDDDDDDDBBBLLLLLLRRRBBBBBB',
      'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB',
      'U',
    );
    expectPatternSolution(
      'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB',
      'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB',
      isEmpty,
    );
    expectPatternSolution(
      'UUFLUFBULDLRURUUFBUBBFFLDBRFDBLDRDRRFDLBLDFBRURLFBRDDL',
      'RRRUUFRLBLDFRRDULLUBDBFUULLRUFFDFLLDBFBRLUURFDDDBBBFDB',
      "B2 D' F2 D2 B' D' R2 F D' R F2 R2 D2 R2 U B2 U2 R2 F2",
    );
    expectPatternSolution(
      'DLLLUULDRBFUFRRFFLFBDRFRUBRBUUDDLBLFFDDRLDDFRBBRBBUUUL',
      'UULRUFDFBRDFFRDFBDFRURFUUFLLLDDDLDDBRURBLBLRBULFLBURBB',
      "U2 F B L' U' B2 D F' B2 U2 D2 R' U2 R2 U R2 D' B2 U2 R2 B2 L2",
    );
    expectPatternSolution(
      'FBURUFDDLFDBLRLUBBFLDRFFRBFBLRFDUBRDLDRFLBURDLDUUBULUR',
      'LFBRUULLLUFRDRDUDFDDFRFRUBFLRRLDBUBDFFBBLURUBDLDFBURLB',
      "L' U' D2 B2 L D' B R L' B U2 D2 R2 F2 B2 U' B2 U2 L2 F2",
    );
    expectPatternSolution(
      'LRDBURRFDFBFBRUBLBUDRRFLLLRUFDFDURRLDDBDLDUUFLUBBBLUFF',
      'LDLLUBFRUBDBLRFLBRUBRDFDRBDDUFRDLLUDUFRULFUFFDRFUBRBLB',
      "U D2 B D' R' U' F' D' F' L2 F' U2 F2 D L2 U R2 U' L2 U'",
    );
    expectPatternSolution(
      'BBLFUFFRRBDFDRLUBURBDUFRUDBRLLRDUDBRLRDLLFFUFULDUBFBDL',
      'ULLFUUDURDRBLRDUBDLBFFFDLLRBUBRDRUBBFRFLLUFDUDFLFBBRDR',
      "R' D2 B' R F D2 F2 D F R' L2 F2 U' R2 D F2 U D R2 D'",
    );
    expectPatternSolution(
      'DRLLUUURBRBFBRUDLULBUFFDLDFDFLRDDDLFFBBRLUBFBUURLBDRFR',
      'LFFFUBDLDRLUBRRLDBFUBDFDRRBFBDFDRBUUFRRDLFLLULUDUBLRBU',
      "U' F R2 U B2 L' B2 U2 B R F U R2 B2 U D F2 U' B2 D'",
    );
    expectPatternSolution(
      'DDULUULFDFRRBRURDDDURFFDUBULRFUDFLFBLBBDLRFBBBLFLBRRLU',
      'FRLLULDFLFFUDRBRRRFDDUFRDBDBLBBDFUBULURDLFRDLBUUUBLFRB',
      "F L D R B U2 L B' L2 D2 R' D' B2 D F2 B2 D L2 D B2 R2",
    );
    expectPatternSolution(
      'DBBUUBUDBRRDRRDLUFLFUDFFRUFBLUFDRFBDLFBBLRRLDLUFLBLRDU',
      'RBRFULBBLUUUDRDBRRLUFBFLRLLDFUUDUDFDUDDRLLFFFFDBRBBBRL',
      "R' F' R B2 R D B L D2 L F' U' L2 D2 F2 U' B2 R2 F2 L2 D'",
    );
    expectPatternSolution(
      'DRFFUBLBFDRDBRULRRUDLLFURRBFFDFDDLDBRUFDLBULURUBLBLUFB',
      'DLUDUFUFRURFBRULLLLDBUFDDUFFRULDUDBDRRBBLFLFRRDBBBLFRB',
      "U2 R U2 R B' L' D B D F L' U B2 D2 R2 D2 R2 D L2 U B2",
    );
  });

  test('predefinied patterns', () {
    expect(Cube.checkerboard.isOk, true);
    expect(Cube.checkerboard.solve().toString(), "F' R L' F2 U D' R2 F' B R' U R2 L2 F2 B2 D B2 D2 B2 U2");

    expect(Cube.wire.isOk, true);
    expect(Cube.wire.solve().toString(), "R L U2 R L F2 U' D' F2 B2 R2 U D F2");

    expect(Cube.spiral.isOk, true);
    expect(Cube.spiral.solve().toString(), "R2 L U F D2 B R' U2 L' U B' R2 U2 R2 D' B2 U F2 U' B2 U");

    expect(Cube.stripes.isOk, true);
    expect(Cube.stripes.solve().toString(), "R L' F U D' L2 B2 L F B' U' F2 D F2 B2 U B2 R2 F2 D");

    expect(Cube.crossOne.isOk, true);
    expect(Cube.crossOne.solve().toString(), 'U R2 L2 F2 U2 D2 R2 L2 B2 U D2');

    expect(Cube.crossTwo.isOk, true);
    expect(Cube.crossTwo.solve().toString(), 'R U2 F2 B2 U2 F2 B2 R L2 U F2 B2 U2 R2 L2 D F2 B2');

    expect(Cube.cubeInCube.isOk, true);
    expect(Cube.cubeInCube.solve().toString(), "U' B2 D' F' L F' L F' L D B2 U' F2 R2 U2");

    expect(Cube.cubeInCubeInCube.isOk, true);
    expect(Cube.cubeInCubeInCube.solve().toString(), "U R D B R2 F2 R L2 B2 D B' R2 D2 R2 D' L2 F2 U' B2 D' F2");

    expect(Cube.anaconda.isOk, true);
    expect(Cube.anaconda.solve().toString(), "R B U' R' U' B2 U L B L' U B2 U' B2 U' L2 U' L2 U' B2");

    expect(Cube.python.isOk, true);
    expect(Cube.python.solve().toString(), "U R U F' L2 F U' R' F2 U' F2 U L2 U' F2 D L2 D'");

    expect(Cube.twister.isOk, true);
    expect(Cube.twister.solve().toString(), "U' F2 U R' U2 R F' R2 F' U2 R2 F2 R2 U2 F2 R2 U' F2 U");

    expect(Cube.tetris.isOk, true);
    expect(Cube.tetris.solve().toString(), "U D F B R L F2 R2 F2 R2 U' D' R2 F2 L2 B2");

    expect(Cube.chickenFeet.isOk, true);
    expect(Cube.chickenFeet.solve().toString(), "R B2 U2 L' F' U D R' L' F' L2 F2 D R2 F2 U B2 D L2 U'");

    expect(Cube.fourSpots.isOk, true);
    expect(Cube.fourSpots.solve().toString(), "U R2 L2 U D' F2 B2 D'");

    expect(Cube.sixSpots.isOk, true);
    expect(Cube.sixSpots.solve().toString(), "U D F B R L U2 L2 F2 R2 D2 L2 B2 U' D' F2");

    expect(Cube.sixTs.isOk, true);
    expect(Cube.sixTs.solve().toString(), "U D F2 R2 U D' L2 B2 D2");
  });

  test('scrambled cube', () {
    final cube = Cube.scrambled(random: Random(42));
    expect(cube, Cube.scrambled(random: Random(42)));
    expect(cube, isNot(Cube.scrambled(random: Random(43))));
    expect(cube.isOk, true);
    expect(cube.isSolved, false);

    final solution = cube.solve()!;
    expect(solution.length, inInclusiveRange(1, Solver.defaultMaxDepth));
    expect(solution.algorithm.apply(cube), Cube.solved);

    expect(Cube.scrambled(n: 0), Cube.solved);
    expect(Cube.scrambled().isOk, true);
  });

  group('move', () {
    const c = Cube.solved;

    test('up', () async {
      expect(c.move(Move.up).definition, 'UUUUUUUUUBBBRRRRRRRRRFFFFFFDDDDDDDDDFFFLLLLLLLLLBBBBBB');
      expect(c.move(Move.upInv).definition, 'UUUUUUUUUFFFRRRRRRLLLFFFFFFDDDDDDDDDBBBLLLLLLRRRBBBBBB');
      expect(c.move(Move.upDouble).definition, 'UUUUUUUUULLLRRRRRRBBBFFFFFFDDDDDDDDDRRRLLLLLLFFFBBBBBB');
    });

    test('right', () async {
      expect(c.move(Move.right).definition, 'UUFUUFUUFRRRRRRRRRFFDFFDFFDDDBDDBDDBLLLLLLLLLUBBUBBUBB');
      expect(c.move(Move.rightInv).definition, 'UUBUUBUUBRRRRRRRRRFFUFFUFFUDDFDDFDDFLLLLLLLLLDBBDBBDBB');
      expect(c.move(Move.rightDouble).definition, 'UUDUUDUUDRRRRRRRRRFFBFFBFFBDDUDDUDDULLLLLLLLLFBBFBBFBB');
    });

    test('front', () async {
      expect(c.move(Move.front).definition, 'UUUUUULLLURRURRURRFFFFFFFFFRRRDDDDDDLLDLLDLLDBBBBBBBBB');
      expect(c.move(Move.frontInv).definition, 'UUUUUURRRDRRDRRDRRFFFFFFFFFLLLDDDDDDLLULLULLUBBBBBBBBB');
      expect(c.move(Move.frontDouble).definition, 'UUUUUUDDDLRRLRRLRRFFFFFFFFFUUUDDDDDDLLRLLRLLRBBBBBBBBB');
    });

    test('down', () async {
      expect(c.move(Move.down).definition, 'UUUUUUUUURRRRRRFFFFFFFFFLLLDDDDDDDDDLLLLLLBBBBBBBBBRRR');
      expect(c.move(Move.downInv).definition, 'UUUUUUUUURRRRRRBBBFFFFFFRRRDDDDDDDDDLLLLLLFFFBBBBBBLLL');
      expect(c.move(Move.downDouble).definition, 'UUUUUUUUURRRRRRLLLFFFFFFBBBDDDDDDDDDLLLLLLRRRBBBBBBFFF');
    });

    test('left', () async {
      expect(c.move(Move.left).definition, 'BUUBUUBUURRRRRRRRRUFFUFFUFFFDDFDDFDDLLLLLLLLLBBDBBDBBD');
      expect(c.move(Move.leftInv).definition, 'FUUFUUFUURRRRRRRRRDFFDFFDFFBDDBDDBDDLLLLLLLLLBBUBBUBBU');
      expect(c.move(Move.leftDouble).definition, 'DUUDUUDUURRRRRRRRRBFFBFFBFFUDDUDDUDDLLLLLLLLLBBFBBFBBF');
    });

    test('bottom', () async {
      expect(c.move(Move.bottom).definition, 'RRRUUUUUURRDRRDRRDFFFFFFFFFDDDDDDLLLULLULLULLBBBBBBBBB');
      expect(c.move(Move.bottomInv).definition, 'LLLUUUUUURRURRURRUFFFFFFFFFDDDDDDRRRDLLDLLDLLBBBBBBBBB');
      expect(c.move(Move.bottomDouble).definition, 'DDDUUUUUURRLRRLRRLFFFFFFFFFDDDDDDUUURLLRLLRLLBBBBBBBBB');
    });
  });

  test('correct orientation', () {
    const d = 'DUUDDDDUULLRRRRLLRBBBFBFFBFDDUUUUDDURRLLLLRRLBFBBFBFFF';
    final cube = Cube.from(d);
    expect(cube, Cube.sixTs);
  });

  test('svg', () {
    int count(String svg, String text) => text.allMatches(svg).length;

    final svg = Cube.solved.svg();
    expect(svg, startsWith('<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="1024" height="1024"'));
    expect(svg, endsWith('</svg>'));
    expect(count(svg, '<polygon '), 30);
    // The up, right and front faces are the visible ones.
    expect(count(svg, 'fill="#FFFF00"'), 9);
    expect(count(svg, 'fill="#FF9800"'), 9);
    expect(count(svg, 'fill="#4CAF50"'), 9);

    // After X, they show the front, right and down colors.
    final rotated = Cube.solved.svg(width: 64, height: 32, orientation: const [Rotation.x()]);
    expect(rotated, contains(' width="64" height="32"'));
    expect(count(rotated, 'fill="#4CAF50"'), 9);
    expect(count(rotated, 'fill="#FF9800"'), 9);
    expect(count(rotated, 'fill="#FFFFFF"'), 9);

    final custom = Cube.solved.svg(colors: const {Color.up: 'red'});
    expect(count(custom, 'fill="red"'), 9);
    expect(count(custom, 'fill="#FFFF00"'), 0);
    expect(count(custom, 'fill="#FF9800"'), 9);

    expect(Cube.checkerboard.svg(), isNot(svg));
  });

  test('solutions solve the cube', () {
    for (final cube in [Cube.checkerboard, Cube.anaconda, Cube.tetris, Cube.feliksZemdegs422, Cube.yushengDu347]) {
      final solution = cube.solve()!;
      expect(solution.isNotEmpty, true);
      expect(solution.length, solution.algorithm.length);
      expect(solution.algorithm.apply(cube), Cube.solved);
    }
  });

  test('no solution within the maximum depth', () {
    expect(Cube.checkerboard.solve(maxDepth: 5), isNull);
    expect(Cube.solved.move(Move.up).solve(maxDepth: 1).toString(), "U'");
  });

  test('invalid cubes are not solved', () {
    // A single edge flipped.
    final cube = Cube.fromJson({
      ...Cube.solved.toJson(),
      'eo': [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    });

    expect(cube.isNotOk, true);
    expect(cube.solve(), isNull);
  });

  test('verify', () {
    expect(Cube.solved.verify(), CubeStatus.ok);
    expect(Cube.checkerboard.verify(), CubeStatus.ok);

    CubeStatus verify(String key, List<int> value) => Cube.fromJson({...Cube.solved.toJson(), key: value}).verify();

    expect(verify('ep', [0, 0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), CubeStatus.missingEdge);
    expect(verify('eo', [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]), CubeStatus.twistedEdge);
    expect(verify('cp', [0, 0, 2, 3, 4, 5, 6, 7]), CubeStatus.missingCorner);
    expect(verify('co', [1, 0, 0, 0, 0, 0, 0, 0]), CubeStatus.twistedCorner);
    expect(verify('ep', [1, 0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), CubeStatus.parityError);
  });

  test('json', () {
    for (final cube in [Cube.solved, Cube.checkerboard, Cube.feliksZemdegs422]) {
      final json = cube.toJson();
      expect(json.keys, ['cp', 'co', 'ep', 'eo']);
      expect(Cube.fromJson(json), cube);
      expect(Cube.fromJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>), cube);
    }

    // The cube can't be changed through its json.
    final json = Cube.checkerboard.toJson();
    (json['co'] as List<int>)[0] = 2;
    (json['eo'] as List<int>)[0] = 1;
    expect(Cube.checkerboard.isOk, true);
    expect(Cube.checkerboard.toJson(), isNot(json));
  });

  test('equality', () {
    const definition = 'DRLUUBFBRBLURRLRUBLRDDFDLFUFUFFDBRDUBRUFLLFDDBFLUBLRBD';
    final a = Cube.from(definition);
    final b = Cube.from(definition);

    expect(identical(a, b), false);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(Cube.solved));
    expect(a, isNot(a.move(Move.up)));
    expect(a.move(Move.up).move(Move.upInv), a);
    expect(a.move(Move.right).move(Move.right), a.move(Move.rightDouble));
    expect({a, b, Cube.solved, Cube.from(Cube.solved.definition)}, hasLength(2));
  });

  test('definition', () {
    const definition = 'DRLUUBFBRBLURRLRUBLRDDFDLFUFUFFDBRDUBRUFLLFDDBFLUBLRBD';
    final cube = Cube.from(definition);

    expect(cube.definition, definition);
    expect(cube.toString(), definition);
    expect(cube.colors, [for (final letter in definition.split('')) Color.of(letter)]);
    expect(Cube.of(cube.colors), cube);
    expect(cube.prettyDefinition, contains('|**D**R**L**|'));
    expect(() => Cube.from('UUU'), throwsArgumentError);
    expect(() => Cube.from(definition.replaceFirst('D', 'X')), throwsArgumentError);
    expect(() => Cube.of(const [Color.up]), throwsArgumentError);
  });

  test('inverse and multiply', () {
    final cube = Cube.feliksZemdegs422;

    expect(cube.inverse().multiply(cube), Cube.solved);
    expect(cube.multiply(cube.inverse()), Cube.solved);
    expect(cube.inverse().inverse(), cube);
    expect(Cube.solved.multiply(cube), cube);
    expect(cube.multiply(Cube.solved), cube);
    expect(cube.multiply(Cube.solved.move(Move.front)), cube.move(Move.front));
  });

  test('coordinates', () {
    final cube = Cube.feliksZemdegs422;
    const solved = Cube.solved;

    expect(solved.twist(cube.computeTwist()).computeTwist(), cube.computeTwist());
    expect(solved.flip(cube.computeFlip()).computeFlip(), cube.computeFlip());
    expect(
      solved.frontRightToBottomRight(cube.computeFrontRightToBottomRight()).computeFrontRightToBottomRight(),
      cube.computeFrontRightToBottomRight(),
    );
    expect(
      solved
          .upRightFrontToDownLeftFront(cube.computeUpRightFrontToDownLeftFront())
          .computeUpRightFrontToDownLeftFront(),
      cube.computeUpRightFrontToDownLeftFront(),
    );
    expect(
      solved.upRightToDownFront(cube.computeUpRightToDownFront()).computeUpRightToDownFront(),
      cube.computeUpRightToDownFront(),
    );
    expect(
      solved.upRightToUpLeft(cube.computeUpRightToUpLeft()).computeUpRightToUpLeft(),
      cube.computeUpRightToUpLeft(),
    );
    expect(
      solved.upBottomToDownFront(cube.computeUpBottomToDownFront()).computeUpBottomToDownFront(),
      cube.computeUpBottomToDownFront(),
    );

    // The four coordinates that tell the whole cube.
    expect(
      solved
          .twist(cube.computeTwist())
          .flip(cube.computeFlip())
          .upRightFrontToDownLeftBottom(cube.computeUpRightFrontToDownLeftBottom())
          .upRightToBottomRight(cube.computeUpRightToBottomRight()),
      cube,
    );
  });

  test('predefined patterns are valid', () {
    final patterns = [
      Cube.checkerboard, Cube.wire, Cube.spiral, Cube.stripes, Cube.crossOne, Cube.crossTwo, //
      Cube.cubeInCube, Cube.cubeInCubeInCube, Cube.anaconda, Cube.python, Cube.twister, Cube.tetris, //
      Cube.chickenFeet, Cube.fourSpots, Cube.sixSpots, Cube.sixTs, Cube.feliksZemdegs422, Cube.yushengDu347,
    ];

    for (final cube in patterns) {
      expect(cube.verify(), CubeStatus.ok, reason: cube.definition);
      expect(cube.isSolved, false);
      expect(Cube.from(cube.definition), cube);
    }

    expect(patterns.toSet(), hasLength(patterns.length));
  });

  test('colors that are not the ones of a piece give a cube that is not ok', () {
    const solved = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';

    String replace(Map<Facelet, String> letters) {
      final definition = solved.split('');
      letters.forEach((facelet, letter) => definition[facelet.index] = letter);
      return definition.join();
    }

    // The colors of the up-right-front corner aren't the ones of a corner.
    var cube = Cube.from(replace({Facelet.r1: 'L', Facelet.f3: 'L'}));
    expect(cube.verify(), CubeStatus.missingCorner);
    expect(cube.isSolved, false);
    expect(cube.solve(), isNull);

    // No up or down color in it.
    cube = Cube.from(replace({Facelet.u9: 'L'}));
    expect(cube.verify(), CubeStatus.missingCorner);

    // The up and down colors swapped between two corners, which makes each of
    // them a corner seen in a mirror.
    cube = Cube.from(replace({Facelet.u9: 'D', Facelet.d3: 'U'}));
    expect(cube.verify(), CubeStatus.missingCorner);

    // A corner of the cube, but in two places.
    cube = Cube.from(replace({Facelet.d3: 'U', Facelet.f9: 'R', Facelet.r7: 'F'}));
    expect(cube.verify(), CubeStatus.missingCorner);

    // The colors of the up-right edge aren't the ones of an edge.
    cube = Cube.from(replace({Facelet.r2: 'U'}));
    expect(cube.verify(), CubeStatus.missingEdge);
    expect(cube.isSolved, false);

    cube = Cube.from(replace({Facelet.u6: 'L', Facelet.r2: 'L'}));
    expect(cube.verify(), CubeStatus.missingEdge);

    // Only the centers are right.
    cube = Cube.from([for (final center in 'URFDLB'.split('')) 'UUUU${center}UUUU'].join());
    expect(cube.verify(), CubeStatus.missingEdge);

    // Twisted and flipped pieces are pieces of the cube.
    expect(Cube.from(replace({Facelet.u9: 'F', Facelet.r1: 'U', Facelet.f3: 'R'})).verify(), CubeStatus.twistedCorner);
    expect(Cube.from(replace({Facelet.u6: 'R', Facelet.r2: 'U'})).verify(), CubeStatus.twistedEdge);
  });

  test('centers that are not the ones of a cube are rejected', () {
    const solved = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';

    String withCenters(String centers) {
      final definition = solved.split('');

      for (var face = 0; face < 6; face++) {
        definition[face * 9 + 4] = centers[face];
      }

      return definition.join();
    }

    // A color twice, no up color, no right color, and the front and bottom
    // colors swapped, as in a mirror.
    for (final centers in ['URFDLF', 'RRFDLB', 'UUFDLB', 'FRFDLB', 'URBDLF', 'DRFULB']) {
      expect(() => Cube.from(withCenters(centers)), throwsArgumentError, reason: centers);
    }

    expect(Cube.from(withCenters('URFDLB')), Cube.solved);
  });

  test('json that is not the one of a cube is rejected', () {
    final json = Cube.checkerboard.toJson();

    for (final key in ['cp', 'co', 'ep', 'eo']) {
      final values = json[key] as List<int>;

      for (final Object? value in [
        null,
        'x',
        values.sublist(1),
        [...values, 0],
        [...values.sublist(1), -1],
        [...values.sublist(1), 12],
        [...values.sublist(1), 0.5],
        [...values.sublist(1), 'x'],
      ]) {
        expect(() => Cube.fromJson({...json, key: value}), throwsArgumentError, reason: '$key: $value');
      }

      expect(() => Cube.fromJson({...json}..remove(key)), throwsArgumentError, reason: key);
    }

    // An orientation that no corner or edge has.
    expect(() => Cube.fromJson({...json, 'co': List.filled(8, 3)}), throwsArgumentError);
    expect(() => Cube.fromJson({...json, 'eo': List.filled(12, 2)}), throwsArgumentError);

    expect(Cube.fromJson(json), Cube.checkerboard);
  });

  test('coordinates make valid cubes', () {
    const solved = Cube.solved;
    final cube = Cube.feliksZemdegs422;

    expect(solved.twist(solved.computeTwist()), solved);
    expect(solved.flip(solved.computeFlip()), solved);
    expect(solved.frontRightToBottomRight(solved.computeFrontRightToBottomRight()), solved);
    expect(solved.upRightFrontToDownLeftFront(solved.computeUpRightFrontToDownLeftFront()), solved);
    expect(solved.upRightToDownFront(solved.computeUpRightToDownFront()), solved);
    expect(solved.upRightFrontToDownLeftBottom(solved.computeUpRightFrontToDownLeftBottom()), solved);
    expect(solved.upRightToBottomRight(solved.computeUpRightToBottomRight()), solved);

    // Each piece once, whatever the coordinate.
    bool hasEachPieceOnce(Cube cube) {
      final json = cube.toJson();
      return (json['cp'] as List<int>).toSet().length == 8 && (json['ep'] as List<int>).toSet().length == 12;
    }

    for (final index in [0, 1, 23, 24, 5000, cube.computeFrontRightToBottomRight(), 11879]) {
      expect(hasEachPieceOnce(solved.frontRightToBottomRight(index)), true, reason: '$index');
    }

    for (final index in [0, 1, 719, 720, cube.computeUpRightFrontToDownLeftFront(), 20159]) {
      expect(hasEachPieceOnce(solved.upRightFrontToDownLeftFront(index)), true, reason: '$index');
    }

    for (final index in [0, 1, 719, 720, cube.computeUpRightToDownFront(), 665279]) {
      expect(hasEachPieceOnce(solved.upRightToDownFront(index)), true, reason: '$index');
    }

    expect(hasEachPieceOnce(solved.upRightFrontToDownLeftBottom(40319)), true);
    expect(hasEachPieceOnce(solved.upRightToBottomRight(479001599)), true);
    expect(solved.upRightToBottomRight(479001599).computeUpRightToBottomRight(), 479001599);
    expect(solved.twist(2186).computeTwist(), 2186);
    expect(solved.flip(2047).computeFlip(), 2047);
  });

  test('coordinates out of range are rejected', () {
    const solved = Cube.solved;

    final coordinates = <Cube Function(int), int>{
      solved.twist: 2186,
      solved.flip: 2047,
      solved.frontRightToBottomRight: 11879,
      solved.upRightFrontToDownLeftFront: 20159,
      solved.upRightToDownFront: 665279,
      solved.upRightToUpLeft: 1319,
      solved.upBottomToDownFront: 1319,
      solved.upRightFrontToDownLeftBottom: 40319,
      solved.upRightToBottomRight: 479001599,
    };

    coordinates.forEach((cube, max) {
      expect(() => cube(-1), throwsRangeError, reason: '$max');
      expect(() => cube(max + 1), throwsRangeError, reason: '$max');
      cube(0);
      cube(max);
    });
  });

  test('coordinates of a cube with missing pieces are rejected', () {
    // They were computed by rotating the pieces until they were in order,
    // which never happened without one of them.
    Cube fromJson(String key, List<int> value) => Cube.fromJson({...Cube.solved.toJson(), key: value});

    final corners = fromJson('cp', [0, 0, 2, 3, 4, 5, 6, 6]);
    expect(corners.computeUpRightFrontToDownLeftFront, throwsStateError);
    expect(corners.computeUpRightFrontToDownLeftBottom, throwsStateError);
    expect(fromJson('cp', [1, 1, 2, 3, 4, 5, 6, 7]).computeUpRightFrontToDownLeftBottom, throwsStateError);

    final edges = fromJson('ep', [0, 0, 2, 3, 3, 5, 6, 7, 8, 8, 10, 10]);
    expect(edges.computeFrontRightToBottomRight, throwsStateError);
    expect(edges.computeUpRightToDownFront, throwsStateError);
    expect(edges.computeUpRightToUpLeft, throwsStateError);
    expect(edges.computeUpBottomToDownFront, throwsStateError);
    expect(edges.computeUpRightToBottomRight, throwsStateError);

    // More of those edges than there are in a cube, and less.
    expect(fromJson('ep', [8, 9, 10, 11, 8, 5, 6, 7, 0, 1, 2, 3]).computeFrontRightToBottomRight, throwsStateError);
    expect(fromJson('ep', [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 0]).computeFrontRightToBottomRight, throwsStateError);
    expect(fromJson('ep', [0, 1, 11, 3, 4, 5, 6, 7, 8, 9, 10, 11]).computeUpRightToUpLeft, throwsStateError);

    // The coordinates that don't depend on the places of the pieces.
    expect(edges.computeFlip(), 0);
    expect(corners.computeTwist(), 0);
    expect(edges.verify(), CubeStatus.missingEdge);
    expect(corners.verify(), CubeStatus.missingCorner);
  });

  test('patternize gives the moves from a cube to another', () {
    final from = Cube.from('UUFLUFBULDLRURUUFBUBBFFLDBRFDBLDRDRRFDLBLDFBRURLFBRDDL');
    final to = Cube.from('RRRUUFRLBLDFRRDULLUBDBFUULLRUFFDFLLDBFBRLUURFDDDBBBFDB');

    expect(from.patternize(to).solve()!.algorithm.apply(from), to);
    expect(to.patternize(from).solve()!.algorithm.apply(to), from);
    expect(from.patternize(from), Cube.solved);
    expect(from.patternize(Cube.solved), from);
  });

  test('solveTo gives the moves from a cube to another', () {
    const solved = Cube.solved;
    final from = Cube.from('UUFLUFBULDLRURUUFBUBBFFLDBRFDBLDRDRRFDLBLDFBRURLFBRDDL');
    final to = Cube.from('RRRUUFRLBLDFRRDULLUBDBFUULLRUFFDFLLDBFBRLUURFDDDBBBFDB');

    final solution = from.solveTo(to)!;
    expect(solution.algorithm.apply(from), to);
    expect(solution, from.patternize(to).solve());
    expect(to.solveTo(from)!.algorithm.apply(to), from);
    expect(from.solveTo(solved), from.solve());
    expect(from.solveTo(from), Solution.empty);

    // With the limits of a solution.
    expect(from.solveTo(to, maxDepth: 20)!.length, lessThanOrEqualTo(20));
    expect(from.solveTo(to, maxDepth: 20)!.algorithm.apply(from), to);
    expect(from.solveTo(to, maxDepth: 5), isNull);
    expect(from.solveTo(to, timeout: Duration.zero), isNull);
  });

  test('solveTo gives a scramble for the case that an algorithm solves', () {
    const solved = Cube.solved;

    // The T permutation and Sune, of the last layer.
    for (final text in ["R U R' U' R' F R2 U' R' U' R U R' F'", "R U R' U R U2 R'"]) {
      final algorithm = Algorithm.parse(text);
      final caseOf = algorithm.inverse().apply(solved);
      final scramble = solved.solveTo(caseOf)!.algorithm;

      expect(caseOf, algorithm.apply(solved).inverse());
      expect(scramble.apply(solved), caseOf);
      expect(algorithm.apply(scramble.apply(solved)), solved);
    }

    final sune = Algorithm.parse("R U R' U R U2 R'");
    expect(solved.solveTo(sune.inverse().apply(solved)).toString(), "R U2 R' U' R U' R'");
  });

  test('solveTo takes cubes that are not ok, where the moves take one to the other', () {
    // A flipped edge, which no move unflips.
    final flipped = Cube.fromJson({
      ...Cube.solved.toJson(),
      'eo': [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    });
    // A twisted corner.
    final twisted = Cube.fromJson({
      ...Cube.solved.toJson(),
      'co': [2, 0, 0, 0, 0, 0, 0, 0],
    });

    for (final cube in [flipped, twisted]) {
      final to = Algorithm.parse("R U2 F' L D B2").apply(cube);

      expect(cube.isOk, false);
      expect(to.isOk, false);
      expect(cube.solveTo(cube.move(Move.right)).toString(), 'R');
      expect(cube.solveTo(to)!.algorithm.apply(cube), to);
      expect(cube.solveTo(cube), Solution.empty);

      // Not to the solved cube, nor from it.
      expect(cube.solveTo(Cube.solved), isNull);
      expect(Cube.solved.solveTo(cube), isNull);
    }

    expect(flipped.solveTo(twisted), isNull);
  });

  test('solveDeeplyTo gives the moves from a cube to another', () async {
    final from = Cube.from('UUFLUFBULDLRURUUFBUBBFFLDBRFDBLDRDRRFDLBLDFBRURLFBRDDL');
    final to = Cube.from('RRRUUFRLBLDFRRDULLUBDBFUULLRUFFDFLLDBFBRLUURFDDDBBBFDB');
    final solutions = await from.solveDeeplyTo(to, timeout: const Duration(seconds: 2)).take(2).toList();

    expect(solutions, isNotEmpty);
    expect(solutions.first, from.solveTo(to));

    for (final solution in solutions) {
      expect(solution.algorithm.apply(from), to);
    }

    expect(await from.solveDeeplyTo(from).toList(), isEmpty);
    expect(await from.solveDeeplyTo(to, timeout: Duration.zero).toList(), isEmpty);
  });

  test('the timeout of a solution is not exceeded', () {
    // In less than 18 moves, there is no solution to find in this time.
    final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');
    final sw = Stopwatch()..start();

    // With the timeout only checked between the depths of the search, it took
    // several times as long. The limit is far from the timeout, for the
    // slowest machines.
    expect(cube.solve(maxDepth: 17, timeout: const Duration(seconds: 3)), isNull);
    expect(sw.elapsed, lessThan(const Duration(seconds: 8)));
    expect(sw.elapsed, greaterThanOrEqualTo(const Duration(seconds: 3)));

    expect(cube.solve(timeout: Duration.zero), isNull);
    expect(cube.solve(timeout: const Duration(seconds: -1)), isNull);
  });

  test('the timeout of the solutions is not exceeded', () async {
    final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');
    final sw = Stopwatch()..start();
    final solutions = await cube.solveDeeply(timeout: const Duration(seconds: 1)).toList();

    expect(sw.elapsed, lessThan(const Duration(seconds: 6)));
    expect(solutions, isNotEmpty);
    expect(solutions.first.length, 21);
    expect(await cube.solveDeeply(timeout: Duration.zero).toList(), isEmpty);
  });

  test('maximum depth of a solution', () {
    final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');

    // More moves than the search ever needs.
    expect(cube.solve(maxDepth: 1000).toString(), cube.solve().toString());
    expect(cube.solve(maxDepth: 0x7fffffff).toString(), cube.solve().toString());
    expect(cube.solve(maxDepth: 21)!.length, lessThanOrEqualTo(21));
    expect(cube.solve(maxDepth: 20)!.length, lessThanOrEqualTo(20));

    for (final maxDepth in [0, -1]) {
      expect(cube.solve(maxDepth: maxDepth), isNull);
      expect(Cube.solved.move(Move.up).solve(maxDepth: maxDepth), isNull);
      expect(Cube.solved.solve(maxDepth: maxDepth), Solution.empty);
    }
  });

  test('random cube', () {
    final cubes = [for (var seed = 0; seed < 200; seed++) Cube.random(random: Random(seed))];

    for (final cube in cubes) {
      expect(cube.verify(), CubeStatus.ok);
    }

    expect(cubes.toSet(), hasLength(cubes.length));
    expect(Cube.random(random: Random(7)), Cube.random(random: Random(7)));
    expect(Cube.random().isOk, true);
    expect(Cube.random(), isNot(Cube.random()));

    // Any piece anywhere, in any orientation, and both parities.
    for (final position in Corner.values) {
      expect({for (final cube in cubes) cube.cornerAt(position).corner}, hasLength(Corner.count));
      expect({for (final cube in cubes) cube.cornerAt(position).orientation}, {0, 1, 2});
    }

    for (final position in Edge.values) {
      expect({for (final cube in cubes) cube.edgeAt(position).edge}, hasLength(Edge.count));
      expect({for (final cube in cubes) cube.edgeAt(position).orientation}, {0, 1});
    }

    expect({for (final cube in cubes) cube.computeCornerParity()}, {0, 1});

    // The moves that scramble the solved cube into one of them.
    final scramble = Cube.solved.solveTo(cubes.first)!;
    expect(scramble.algorithm.apply(Cube.solved), cubes.first);
    expect(cubes.first.solve()!.algorithm.apply(cubes.first), Cube.solved);
  });

  test('tryFrom and tryOf return null for what from and of reject', () {
    const solved = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';
    const definition = 'DRLUUBFBRBLURRLRUBLRDDFDLFUFUFFDBRDUBRUFLLFDDBFLUBLRBD';

    expect(Cube.tryFrom(solved), Cube.solved);
    expect(Cube.tryFrom(definition), Cube.from(definition));
    expect(Cube.tryOf(Cube.checkerboard.colors), Cube.checkerboard);

    final rejected = [
      '',
      'UUU',
      '${solved}U',
      solved.replaceFirst('U', 'X'),
      solved.toLowerCase(),
      // The centers of two faces with the same color.
      solved.replaceRange(22, 23, 'B'),
    ];

    for (final text in rejected) {
      expect(Cube.tryFrom(text), isNull, reason: text);
      expect(() => Cube.from(text), throwsArgumentError, reason: text);
    }

    expect(Cube.tryOf(const [Color.up]), isNull);
    expect(Cube.tryOf(List.filled(54, Color.up)), isNull);
    expect(() => Cube.of(List.filled(54, Color.up)), throwsArgumentError);

    // A cube that is not ok is a cube.
    final twisted = Cube.tryFrom(solved.replaceRange(8, 10, 'FU').replaceRange(20, 21, 'R'))!;
    expect(twisted.verify(), CubeStatus.twistedCorner);
  });

  test('whitespace in a definition is ignored', () {
    const definition = 'DRLUUBFBR BLURRLRUB LRDDFDLFU FUFFDBRDU BRUFLLFDD BFLUBLRBD';
    final cube = Cube.from(definition.replaceAll(' ', ''));

    expect(Cube.from(definition), cube);
    expect(Cube.tryFrom(definition), cube);
    expect(Cube.from('  ${definition.replaceAll(' ', '\n\t')}\r\n'), cube);
    expect(() => Cube.from(definition.replaceFirst('D', ' ')), throwsArgumentError);
  });

  test('fromStickers takes the colors from the centers of the faces', () {
    // White on the up face and green on the front one.
    expect(Cube.fromStickers('WWWWWWWWW RRRRRRRRR GGGGGGGGG YYYYYYYYY OOOOOOOOO BBBBBBBBB'), Cube.solved);

    final cube = Cube.feliksZemdegs422;
    String stickers(String letters) =>
        cube.definition.split('').map((letter) => letters['URFDLB'.indexOf(letter)]).join();

    expect(Cube.fromStickers(stickers('WRGYOB')), cube);
    expect(Cube.fromStickers(stickers('012345')), cube);
    expect(Cube.fromStickers(stickers('ubdfrl')), cube);
    expect(Cube.fromStickers(cube.definition), cube);

    const solved = 'WWWWWWWWWRRRRRRRRRGGGGGGGGGYYYYYYYYYOOOOOOOOOBBBBBBBBB';

    for (final text in [
      '',
      solved.substring(1),
      '${solved}W',
      // The centers of two faces with the same sticker.
      solved.replaceRange(22, 23, 'B'),
      // A sticker that no center has.
      solved.replaceRange(0, 1, 'X'),
    ]) {
      expect(() => Cube.fromStickers(text), throwsArgumentError, reason: text);
    }

    // Stickers that make no piece.
    expect(Cube.fromStickers(solved.replaceRange(0, 1, 'R')).verify(), CubeStatus.missingCorner);
  });

  test('apply', () {
    final algorithm = Algorithm.parse("R U R' U'");

    expect(Cube.solved.apply(algorithm), algorithm.apply(Cube.solved));
    expect(Cube.solved.apply(algorithm), isNot(Cube.solved));
    expect(Cube.solved.apply(algorithm, n: 6), Cube.solved);
    expect(Cube.checkerboard.apply(Algorithm.empty), Cube.checkerboard);
    expect(Cube.checkerboard.apply(algorithm).apply(algorithm.inverse()), Cube.checkerboard);
  });

  test('colors of a face and of a facelet', () {
    const definition = 'DRLUUBFBRBLURRLRUBLRDDFDLFUFUFFDBRDUBRUFLLFDDBFLUBLRBD';
    final cube = Cube.from(definition);

    for (final face in Color.values) {
      expect(
        cube.face(face).map((color) => color.letter).join(),
        definition.substring(face.index * 9, face.index * 9 + 9),
      );
      expect(Cube.solved.face(face), List.filled(9, face));
    }

    for (final facelet in Facelet.values) {
      expect(cube.colorAt(facelet), cube.colors[facelet.index]);
      expect(cube.colorAt(facelet).letter, definition[facelet.index]);
      expect(Cube.solved.colorAt(facelet), facelet.face);
    }

    // The up face takes the colors of the right face to the front one.
    final turned = Cube.solved.move(Move.up);
    expect(turned.face(Color.front).map((color) => color.letter).join(), 'RRRFFFFFF');
    expect(turned.colorAt(Facelet.f1), Color.right);
    expect(turned.colorAt(Facelet.f5), Color.front);
  });

  test('pieces in their positions', () {
    for (final position in Corner.values) {
      expect(Cube.solved.cornerAt(position), (corner: position, orientation: 0));
    }

    for (final position in Edge.values) {
      expect(Cube.solved.edgeAt(position), (edge: position, orientation: 0));
    }

    final right = Cube.solved.move(Move.right);
    expect(right.cornerAt(Corner.upRightFront), (corner: Corner.downFrontRight, orientation: 2));
    expect(right.cornerAt(Corner.upBottomRight), (corner: Corner.upRightFront, orientation: 1));
    expect(right.cornerAt(Corner.upFrontLeft), (corner: Corner.upFrontLeft, orientation: 0));
    expect(right.edgeAt(Edge.upRight), (edge: Edge.frontRight, orientation: 0));
    expect(right.edgeAt(Edge.upFront), (edge: Edge.upFront, orientation: 0));

    // The front face flips its edges.
    expect(Cube.solved.move(Move.front).edgeAt(Edge.upFront), (edge: Edge.frontLeft, orientation: 1));

    // They are where the colors of the cube say.
    final cube = Cube.random(random: Random(3));

    for (final position in Corner.values) {
      final (:corner, :orientation) = cube.cornerAt(position);

      for (var i = 0; i < 3; i++) {
        expect(cube.colorAt(position.facelets[(i + orientation) % 3]), corner.colors[i]);
      }
    }

    for (final position in Edge.values) {
      final (:edge, :orientation) = cube.edgeAt(position);

      for (var i = 0; i < 2; i++) {
        expect(cube.colorAt(position.facelets[(i + orientation) % 2]), edge.colors[i]);
      }
    }
  });

  test('patterns by their names', () {
    expect(Cube.patterns, hasLength(16));
    expect(Cube.patterns['checkerboard'], Cube.checkerboard);
    expect(Cube.patterns['cubeInCubeInCube'], Cube.cubeInCubeInCube);
    expect(Cube.patterns['sixTs'], Cube.sixTs);
    expect(Cube.patterns.keys.first, 'checkerboard');
    expect(Cube.patterns.values.toSet(), hasLength(16));
    expect(Cube.patterns.values.every((cube) => cube.isOk && !cube.isSolved), true);
    expect(() => Cube.patterns['solved'] = Cube.solved, throwsUnsupportedError);
  });

  test('solveBest returns the shortest solution that is found', () {
    final cube = Cube.from('BLRRULDLRFDDBRFLFRFFUBFULRDBBFUDRFRBLDRULDUFUBBDDBLUUL');

    // Its solutions are found with 21, 20, 19 and 18 moves, each one in much
    // more time than the one before.
    final best = cube.solveBest()!;
    expect(best.length, 20);
    expect(best.algorithm.apply(cube), Cube.solved);
    expect(kociemba.solveBest(cube), best);

    expect(cube.solveBest(targetLength: 25), cube.solve());
    expect(cube.solveBest(targetLength: 21)!.length, 21);
    expect(cube.solveBest(targetLength: 19)!.length, 19);

    // The best one in the time that there is, without a number of moves to
    // stop at.
    final sw = Stopwatch()..start();
    final inTime = cube.solveBest(targetLength: 0, timeout: const Duration(milliseconds: 700))!;

    expect(sw.elapsed, lessThan(const Duration(seconds: 6)));
    expect(inTime.length, inInclusiveRange(18, 21));
    expect(inTime.algorithm.apply(cube), Cube.solved);
    expect(inTime.elapsedTime, lessThanOrEqualTo(sw.elapsed));

    expect(cube.solveBest(timeout: Duration.zero), isNull);
    expect(Cube.solved.solveBest(), Solution.empty);
    expect(Cube.solved.move(Move.up).solveBest().toString(), "U'");
    expect(Cube.fromJson({...Cube.solved.toJson(), 'co': List.filled(8, 1)}).solveBest(), isNull);
  });

  test('solvers that are not the default one', () {
    final cube = Cube.solved.move(Move.up);
    final solver = _FixedSolver();

    // It returns the same solution, whatever it is asked for, so the search
    // for a shorter one ends.
    expect(cube.solve(solver: solver), solver.solution);
    expect(cube.solveBest(solver: solver, targetLength: 1), solver.solution);
    expect(solver.calls, lessThanOrEqualTo(1 + Solver.defaultMaxDepth));
    expect(cube.solveBest(solver: solver, targetLength: 5), solver.solution);
    expect(cube.solveTo(Cube.solved, solver: solver), solver.solution);

    expect(cube.solveDeeply(solver: solver), emitsInOrder([solver.solution, emitsDone]));

    // Nothing to get ready, unlike the tables of the default one.
    solver.warmUp();
    kociemba.warmUp();
    const KociembaSolver().warmUp();
    expect(cube.solve().toString(), "U'");
  });

  test('svgNet', () {
    int count(String svg, String text) => text.allMatches(svg).length;

    final svg = Cube.solved.svgNet();
    expect(
      svg,
      startsWith(
        '<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="1024" height="768" viewBox="0 0 1200 900">',
      ),
    );
    expect(svg, endsWith('</svg>'));
    // A background for each face, and the facelets.
    expect(count(svg, '<rect '), 6 + 54);

    for (final color in ['#FFFF00', '#FF9800', '#4CAF50', '#FFFFFF', '#F44336', '#3F51B5']) {
      expect(count(svg, 'fill="$color"'), 9, reason: color);
    }

    // The first facelet of each face: up, left, front, right, bottom and down.
    expect(svg, contains('<rect x="306" y="6" width="88" height="88" rx="12" fill="#FFFF00" />'));
    expect(svg, contains('<rect x="6" y="306" width="88" height="88" rx="12" fill="#F44336" />'));
    expect(svg, contains('<rect x="306" y="306" width="88" height="88" rx="12" fill="#4CAF50" />'));
    expect(svg, contains('<rect x="606" y="306" width="88" height="88" rx="12" fill="#FF9800" />'));
    expect(svg, contains('<rect x="906" y="306" width="88" height="88" rx="12" fill="#3F51B5" />'));
    expect(svg, contains('<rect x="306" y="606" width="88" height="88" rx="12" fill="#FFFFFF" />'));
    // And the last one of the bottom face.
    expect(svg, contains('<rect x="1106" y="506" width="88" height="88" rx="12" fill="#3F51B5" />'));

    final custom = Cube.solved.svgNet(width: 400, height: 300, colors: const {Color.up: 'red'});
    expect(custom, contains(' width="400" height="300"'));
    expect(count(custom, 'fill="red"'), 9);
    expect(count(custom, 'fill="#FFFF00"'), 0);
    expect(count(custom, 'fill="#FF9800"'), 9);

    // The facelets of the up face that a turn of the right face takes from
    // the front one.
    final turned = Cube.solved.move(Move.right).svgNet();
    expect(turned, isNot(svg));
    expect(turned, contains('<rect x="506" y="6" width="88" height="88" rx="12" fill="#4CAF50" />'));
    expect(turned, contains('<rect x="306" y="6" width="88" height="88" rx="12" fill="#FFFF00" />'));
  });

  test('feliksZemdegs422', () async {
    final feliksZemdegs422 = Cube.feliksZemdegs422;
    expect(feliksZemdegs422.isOk, true);
  });

  test('yushengDu347', () async {
    final yushengDu347 = Cube.yushengDu347;
    expect(yushengDu347.isOk, true);
  });
}

/// A solver that returns the same solution for any cube.
final class _FixedSolver extends Solver {
  final solution = Solution(algorithm: Algorithm.parse("R U R' U' R U R' U' R U R' U'"));

  int calls = 0;

  @override
  Solution? solve(Cube cube, {int maxDepth = Solver.defaultMaxDepth, Duration timeout = Solver.defaultTimeout}) {
    calls++;
    return solution;
  }
}

void expectSolution(String definition, Object solution) {
  final cube = Cube.from(definition);
  expect(cube.solve().toString(), solution);
}

void expectPatternSolution(String from, String to, Object solution) {
  final a = Cube.from(from);
  final b = Cube.from(to);
  final p = a.patternize(b);
  expect(p.solve().toString(), solution);
}
