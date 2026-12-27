# Ownership graph verdicts

Base `8889679e02cb4cda43f493c8c7d3fcf6daa50d41`.

`OgSample1` checks the validator and `OgRuns` checks execution. The latter starts at PC 0 with 400 steps of fuel and returns unit with an empty store and trace. The other graphs use the same validator, including the receiver lookup at each PC. The contracts give the descriptors, instructions and ordered evidence separately. They use the unit return body in the descriptors, not the executable nodes.

`OgRows` splits the list that the validator visits. Each node still looks up its successors in the full table. `OgRejected` checks every row outside the specified PCs and requires a failing row at each of those PCs. The two checks differ: `verdict` uses `validate11`, while `only_at` and `only_at2` use `node9_ok`. The map records the comparison to Rocq. Lean checks the stated results, not equivalence between provers.

| Source | Git blob | SHA-256 |
| --- | --- | --- |
| `formal/theories/OgAltBind.v` | `06313e862b71cc66f8c5e2127e8937563b15c9aa` | `02b54b9da41a6da28ac9773ccbb04314ac66a51c7e4a8ab380120dc931d47fc1` |
| `formal/theories/OgAltBindBad.v` | `6721630b1e5c3eb87815c12a7bff4b3f5f27ad6e` | `2836688ce09d510a2850fa5923b1045575ad72d346a870f12ac771a331f65b72` |
| `formal/theories/OgApartView.v` | `08119fa9c31a8ddb619c7e5c8f37c556b5880c43` | `327d90e732610cc4bc4b9981c3fe0235e3366203d7aec95d538d2249a8311ca0` |
| `formal/theories/OgApartViewBad.v` | `22d337d87b7cc2b315d15479ee55028f10d0d61f` | `7901ba219c0b5b2fc0c76d7e7acd2b91002f00ea8d9fe882d6246b428ab706cc` |
| `formal/theories/OgAssignBuilt.v` | `23c9f0d8e1f856b18448d5842570bdf4b6c05ddc` | `5334d37d88bec8974e2ceef8ef95759036977f753721f542f3bb3736d2ffcf7c` |
| `formal/theories/OgAssignBuiltBad.v` | `055f940e13de040bc724a96bc60885a446bdadc7` | `bc8867c6841aae67d824ce7d07bf7468f50384baeba35cc05572f89d4e902c21` |
| `formal/theories/OgBindingLend.v` | `2e5c8a7151bc48ea1e278bc3f5cebe6cda7a5314` | `29dd54965d56ec05e73157a075778cf2432a372d5a5d1d4373cf9692228c7cb6` |
| `formal/theories/OgBindingLendBad.v` | `0495327009ee382bb5a6fb3871f0104ebdb30810` | `1c1f0581a217f27b3bb86189e47b5019e6c99071b35332e1dd007adde36875ee` |
| `formal/theories/OgBindingLoopBad.v` | `7d45192f024371676ed5e3b8b35aefab463004e2` | `fccf915a03ae76376d80d88db749009633dbbf77a868ef241a93124c59ddf02a` |
| `formal/theories/OgBindingStoreBad.v` | `3a7ed9719ab1be3b92b43f1ece2e73108211ebc6` | `6af42d4102885139d2e0db3e0b28f8e55b7fcfdb23f56f3ced8d5922b34c989f` |
| `formal/theories/OgBindingValue.v` | `c909a9d878a6fcc79bd6f6f7af384dbc9e047134` | `ffb9e4e0e3157cd194236ec8bd361afe1ba283aea7256f5574ae8e775e9695b1` |
| `formal/theories/OgBindingValueBad.v` | `6bc715aa75191c69795b6d291c4685c168968549` | `f26fe046d97bb8e3c9423b3e42931e20150eca88aa83c6f9281879010deb243e` |
| `formal/theories/OgBoxContents.v` | `deea04b0130beaebd97d582d22e705c2aacee510` | `9ded430c7c3fe464cb726c42c3ec15ec6cddbd64e43f05fb5609c39e5e04477b` |
| `formal/theories/OgBoxContentsBad.v` | `39e7fd97ef91da58c07adef4508cc69e8cc914ea` | `0dcae792f430c581b37798739df21734fc7bc5a2b3d11a9b4694566d11c20d34` |
| `formal/theories/OgBoxField.v` | `8710c0bd39cacef9694244fc4934fe2b40535a26` | `24743115beb15a98c16e33ec252f1f0994669feed07dc0427c1c08be746321aa` |
| `formal/theories/OgBranchLiveBad.v` | `f6514a11c5b1b8e4fafd1cf5a0175d6d03329a93` | `98ed9f3a6fe7d99c589bbdba775584aa5b03e2146fd5a6489c703032f0f94fb6` |
| `formal/theories/OgBranchPart.v` | `994a22164e024f599e0e6c28915abb6d37fd661b` | `200f77fba1c291ef8e5d230d2c7bb5d00d01f4b936aa896403f3879ad909bdc1` |
| `formal/theories/OgBranchPartBad.v` | `efb670db07ab4e86c4b91ba7dd291cfc94ef403f` | `d46919d880f64b4fb60872e2f7cef0d648a257e7391032699087cf0a9b94dd08` |
| `formal/theories/OgBranchValue.v` | `3bf1f1a45cedc3f47d8d359fed6edbb86ea7e2f0` | `41af2aa7ee3fe1f2dd93f258efdb58bfda2f2ef995165d85557ca1fbbb838afc` |
| `formal/theories/OgBranchValueBad.v` | `af60525fc52591b53e1906f817ed91a9f2fd42c8` | `653ced494990474e729425dd3bded4c8c19e64703688199a45ab01992b996610` |
| `formal/theories/OgBuiltLend.v` | `c28a39a6896c0d21f94f2155d9b9700a8631f1c5` | `6bbd195a0e62eebf126af30ef9c98f6ec31bf0a4d6ac1c45169861ffb2c1f70b` |
| `formal/theories/OgBuiltLendBad.v` | `d0c697b4b6ba659307e2022337560610edcb5bfb` | `80d6e671db2dde7814b53574cb3fb50e842ba13e894eb9adf02806e57a725285` |
| `formal/theories/OgBuiltTake.v` | `6a2cf68f45315c2a737205d306dc48b08854523e` | `407f76e1ca8cb91f8a11e778aa8278079adc79de2ded4ce7f37e4903fe435293` |
| `formal/theories/OgBuiltTakeBad.v` | `f98ca32a7bef533fa9b57504eb02996a462a604b` | `a9c7082eb62865a29e9bb8da8b342da2d240abd603548b3ebf3e6500c8b7a715` |
| `formal/theories/OgBuiltTakeMethod.v` | `2562b01decd1596e1d1b1b8aa8482d35839b0ee9` | `e09f6c1e2c79135ff7353a650789271c06b3ed1d9005b198022e75829b7b80cd` |
| `formal/theories/OgBuiltTakeMethodBad.v` | `8e8545df64baa9e0f322d226dcf61346622ef8b5` | `f67ffd9cfb5c8054f0652315e084adb327c7e8a42a43f003140cbeb1d38c36f4` |
| `formal/theories/OgBuiltTakeMoved.v` | `89b3bd46b7c2171aa466f8ec877900385072272e` | `008f951491e40eaf3550f7a370bde66fcb4be3c5f8596eedbd42b29143604b12` |
| `formal/theories/OgBuiltinTemp.v` | `d01498d7931172c3a8dafc08dae2ac2569e19f30` | `04f66445a1189f3d5cb637661a11c1e016cffed55d13e3bc48dbd6c1ee57a020` |
| `formal/theories/OgBuiltinTempBad.v` | `a57fb5b5516e53908ab5706c1fc8fb0d8894b4d7` | `9105c221ad5c7d1c5bf46632f5d1a06a661e75248fe76db797ccb307e2556371` |
| `formal/theories/OgCallView.v` | `c756440e155e994473c3ea0406430505818ea4e6` | `60d78d5bb02134ec92b203f6a16b167f1a4c3e3927085da6a37c63b4d0778284` |
| `formal/theories/OgCallViewBad.v` | `78268b0733cc6b714fabd130af2f64b515b97342` | `833336ae8ae338b9007da6d0df67fec66ea2a6a874d49ff7955724930bac25c7` |
| `formal/theories/OgCallViewHoldBad.v` | `5fa330f96c5706f7ab1988b9a10db0303f0c1e75` | `628dcbeb706b920778f0898bfa139466884fec67d586504e4be151701351b5d7` |
| `formal/theories/OgCallViewTwo.v` | `90f4b59bdca301b90f1f35d2d4e8864285d0c3b1` | `caf6c72a6711ff0e15c2f664f7fa6dacfb9c59378b0dcedf1cab70d5d5c7bb23` |
| `formal/theories/OgClosureField.v` | `6be50292d4563420046d5730a0eaa6822ba314dc` | `b77991b9e1c8325652cd2f310734bcb6331a4dc8fae5e42fc827f7bb2ea88675` |
| `formal/theories/OgClosureLoop.v` | `227a5455bb9df8bb33261401e7ca5ab193b2d8c8` | `27cd49ad5e45eed3576100ab550ccd2c0004659d8c55dc71206da4fb819560cf` |
| `formal/theories/OgClosureLoopBad.v` | `6e0e962d0ccb3b68cbf0dc7b12f4ab5c49830165` | `23c99dd74f74473bff8df14ba87b1a0b8f426eeb11d357bc3c5588c2b97036f4` |
| `formal/theories/OgComputedIndex.v` | `6fd20607c98fb3465eaa4de081b16cd3766299fa` | `6fb9f6bc63fd3523c65c485e68a38d7854f876d5de97deaccece15c0fdf8b5b1` |
| `formal/theories/OgComputedIndexBad.v` | `6031dcd8436bf1132d36473c0f618016bd213324` | `c606254ace9fba7258fb7b223b3909f5085a0995b2328c770a54e53b92bebfee` |
| `formal/theories/OgContinue.v` | `a3914fce1bd228b62d9fcd43f9c82ea677d3a04c` | `03a40c764dd732bda97c22bda614df0ba0932df9c7b35b3c080e350c4cb1dcc9` |
| `formal/theories/OgContinueBad.v` | `392e014263855016ef021263c916f68f80b8c0bd` | `a1b030a6c7cd29dc4e749c4b098dfdc24937ca09d4049a48af90cc89e3c8030c` |
| `formal/theories/OgCopyArrayBad.v` | `af9e9d24320e78d36a2aa2a099060aede85f307c` | `98fc74bc73c27b4bbbbb57e7d566b42552ffe6fe37896aeae0763b38bd08bf40` |
| `formal/theories/OgCopyLend.v` | `0ebed2ae10617a86901cdf01ee9689f3bd575932` | `e4cb9812b6089f0af09ed68d3c1f1eaae42b6f9a4554fdd46a05ac461fefdd86` |
| `formal/theories/OgCopyLendBad.v` | `3bd1a5acbc2a40740f8160b371c89be239226ab8` | `4a00c48a09a345fd54210d34d0e91c843fb06963508dd47cd74bfb7be04dfeb9` |
| `formal/theories/OgCopyParts.v` | `ac344dcda95161a883793b6dcfacdb615f797106` | `726e5b2f96664ce958947bc54babb1dc78339d3a67b9ed0d0dd8708538836191` |
| `formal/theories/OgCopyPartsBad.v` | `d5cd5de40f781dfa652ddf9adcf5c766e48274f1` | `28d80ed83a88996a0ec7b87e0f123d83151bc1716c5a8ba697b788a204a51ba6` |
| `formal/theories/OgCopySelf.v` | `aa2bd9c4fac835195f7706d4a509a9a0166dd897` | `5b7a795c439a1b006efab49e56311ccf9276bfc3eeb640d621a9bf6a989410d7` |
| `formal/theories/OgCopyTake.v` | `61c43f2700888031a6de26580ab382f1e880a28b` | `3db6d5293469c16ea0da39dad3652045034199c4112269882809217df4436e2f` |
| `formal/theories/OgCopyTakeBad.v` | `d63b6e69a18871fcea19269418aab801aab87e5f` | `e5fcbcbacac9ea67ad5c272d4cdd7b8d5b89935582edc82ae256c04fdeb659f3` |
| `formal/theories/OgCopyUnitBad.v` | `72565ac3b588799ae207812c57ab34d344734520` | `2cf50b5cf43e5fcce0b1831e48f3bd48751b032030d0c564922940cafa8bba92` |
| `formal/theories/OgCopyUnits.v` | `709619deb498dd2e30ebe8f49af612aaa44eda62` | `75d35ac8070e960a5a5d8dd0cc97d2a8c1fa938cbb1d98f5132ef984fec9eebd` |
| `formal/theories/OgCopyViewBad.v` | `7f928360ccdc5072c170d504753c4a0fe33395bf` | `c8be917721726d6e3a9a8c9eb747d604545f16de60e8aa63e555b99a151a9cb1` |
| `formal/theories/OgDeferWriteBad.v` | `4e7f04443ef9d63e1670063f81ea59a44215a518` | `96bb98350831e4a05a01faa8587f286c368c284d407cdca25124b9aa7e909e72` |
| `formal/theories/OgDestructure.v` | `3598440c2502e9f05bfd5e154affbf0994a92ec8` | `873be2d6565379054da2a0e49dcbab39bf52549fb4d0055f892a80f895f0c6e5` |
| `formal/theories/OgDestructureBad.v` | `50186fb1af9ca576afb7d16ff1dfb06b542e29ce` | `d64ea783764e607d93d6f851067ebf1ff0e08dd1f41ae7738f1ec43184dec186` |
| `formal/theories/OgElementArg.v` | `70b9ddd9265a627311fdad43924c53728af4ead4` | `2cf6da029ad527ad2d9fe989dc78b0f9dc726040173210fcd92300ac6d35e177` |
| `formal/theories/OgElementArgBad.v` | `4a523de788754bae3ef108ba5c74125779471091` | `81a78a76712cbb32fae64781b24f0c955d0de2377190530c3890168eaaa2caf4` |
| `formal/theories/OgElementBind.v` | `3c3ed67913b311def8dff387cf856c5c208cd5d3` | `efc7922880219c75fe576c8be5f5cf515184e46b1e7c56720a34235c94e9ad89` |
| `formal/theories/OgElementBindBad.v` | `c50b0e5235c52e2773df482951c7ae72fa8151cc` | `c2d2a0638b11b3c9007362b9dda2b15870dfe63400fa8384c9a4e600a2fc407c` |
| `formal/theories/OgElementBuiltin.v` | `c03a76208da09144ceb0b2cc35e555bf243850cf` | `2d56340468d9487b197010823ad02db616eeb8758fdb3ea33ad5f3378e9ad166` |
| `formal/theories/OgElementBuiltinBad.v` | `30eb409ddce0c10118774d31034c81790011cf2b` | `19d2e9b1b9738d712ef214f2eacef808ab717503207f01045e61285505fb9858` |
| `formal/theories/OgElementLend.v` | `bdf97837c0bea74ce06d29c81d985c66c85e322c` | `9090c645831f4c74a91fce591ee7bbdf4e6fa8dadc2f8ba0c85ecf8b44bb5ed4` |
| `formal/theories/OgElementLendBad.v` | `3defe6c1ec7e3c26491d9a1db29cb101abc87dff` | `7df95d0f98058f0440fe47feb4666b6bf535cd621c9ada19cfbf4f1860a926a3` |
| `formal/theories/OgElementMatch.v` | `f05fe4ec2e153080cc95da172825c693b3936fe3` | `8fc0893b3eafa3eca32be975b0cfd37b3be9b2039c1057116f5ef92cb5237082` |
| `formal/theories/OgElementMatchBad.v` | `49fed3f70e181dd8251ef3f0b18831cb8a1ec9b2` | `61ef2036563fd1d6e1dfa5fa2a13410ea9f1245d7d13762c64f1677542aa24dd` |
| `formal/theories/OgElementRead.v` | `04d6d8489f5e1edab214d4a10423ac38e2c799d1` | `4398764bbab237d3867bf0dda9d4a021e3fa5f31035c3ab3829afccdc2695cb3` |
| `formal/theories/OgElementReadBad.v` | `cbb2d9c8f0a0bfe8512450fb45c6ff86bd088e51` | `3b556fe56da779836ec2048cd29978a8cfc91b8fe5089377560327ec5556aa3f` |
| `formal/theories/OgElementStore.v` | `487115d25d1b5e4e73ceb715d4bc18a741d4322f` | `1f0f9443bce27b6e350b188d6066fb2518ea91ddb90e4f7691bee460688d4086` |
| `formal/theories/OgElementStoreBad.v` | `c3397014f7742c57a9e866cdbb05838e6f1c9575` | `f58e9cd5ef88b5641ae62d2148e34dc3c9ab4b890594ee7fad6a900b25912036` |
| `formal/theories/OgElementWriteBad.v` | `76d9972f32599669a6d85adb2e9423d7ac38713c` | `422a28c2816960c83206f34d399f80dc432db259efa3f9d70d19dfd1752e51aa` |
| `formal/theories/OgEnumCopy.v` | `35e3e65db4606751bace46a58a51a3889b3914c0` | `7bd15560779f69f95287ef5fe0147b0694e6e7e082aec6b754d77e9e56467793` |
| `formal/theories/OgEnumView.v` | `f347c2f3ff7925554fdb99b844a6dfe040fb6c77` | `0e7c9c1a6e40d958b5513887b62256accb8ae5caad5fc80fc439f4c6e8664298` |
| `formal/theories/OgFieldIndex.v` | `d427fc7bede629d1dd40053286771a2717b83263` | `3e824aa417a0fd616bfe3cacbec88506d266d75f2d140102d0c30d0f965c757d` |
| `formal/theories/OgFieldIndexBad.v` | `32dc783bd06843efc4dafdaf8baababab781afcf` | `7c55d5ce1865f6f06df04e20460b2d3ab33b7553843b64965f251bd526a4acff` |
| `formal/theories/OgFlow.v` | `f7a7c5dc5965dae795075f69932cdc3a4c6d27cb` | `85981189ed56dbfdf25e7b0301e42eef6f5c86eda3f71663d45057e7541ec6cc` |
| `formal/theories/OgForEach.v` | `dd7164a4d013e766a2704e68a60a59e033ebb85d` | `61ab202b280d5708df079b0fc5b864e1fd763a1cbd41a70b40c86a4a12e7b588` |
| `formal/theories/OgForEachMut.v` | `f25db98ed5250f2264a4eeb8d41aa938b3abdae4` | `0be3837b1a5704831c37a806f99c72d1eac274d312ea774690712de9db07f2e9` |
| `formal/theories/OgForEachShared.v` | `2f1d01f55543741b03dad15db2ea796407c3fc3b` | `b975582ac221c7e6592bf3a2c463e6ee935f802daef8c64b64bb2dd5a05c4a3b` |
| `formal/theories/OgForMutFieldBad.v` | `20f70698a4cb9c9b5baa28fe9ae2081e2adcdc95` | `15227c5d76c00d0bd7d2dfcb093ae010a625dc703fd0aa2922af70e8b7d23acf` |
| `formal/theories/OgForMutParam.v` | `f94ac4922f856698ee96631292de0ed870716b9b` | `652c711dc8b47f38f8139a93ca915c367defe5b3431f0c07d744e06ebc8545fb` |
| `formal/theories/OgForMutParamBad.v` | `173d99a78ed30bfdaee5e895c9f9e6ca03c42677` | `37c2e2b6a593c491dfff3dbe363dbd1e0afc3180cf65518b6f0babc2f5bd471d` |
| `formal/theories/OgForTemp.v` | `6d8f71f6ecb1a8e7f8fe3ce3b95fd11467e15db6` | `033cc36478ee2fb8281a1b9780970a5a2601bcd50c841a658add2d475b54d5a9` |
| `formal/theories/OgForTempBad.v` | `a09b6cce3f26eb45916b98d9b875a2fe1b521834` | `5b6d22310fcd4c3ad9d12e1ffc5eaf7579ba6190869550ee07659321fe99f996` |
| `formal/theories/OgForeign.v` | `6296ebaa0e0f973d39814fa56e21889ff0c7d8e1` | `9084887e245458505468e86daacf8979ed91cc3f16d1396916ffc9414a8b515a` |
| `formal/theories/OgForeignBad.v` | `d294fbd1e2900c363bac4c249ca9ee6bf1c8dcd1` | `878ec47d09bd9a575c61548204eabdba9ab813ffd8c11572b17a1a7900ac9660` |
| `formal/theories/OgFormatCallBad.v` | `f7e3d96757036f91946d00fec30614df133ba4b6` | `b5da0665bb4e4fdd59f57bb9e90049e85a60033c30e9a69b68d7dfd415a6bada` |
| `formal/theories/OgFormatHoldBad.v` | `557897d2e993f83299cb978548f98dc095d1c640` | `2a521582713837870d596c7dd3527b462f798513e5f0e322b810f007d7b452f7` |
| `formal/theories/OgFormatTemp.v` | `ceda16f653d14a2ea6b7269992ad47e39e68c0ef` | `090814f2e1e74af114d9176daa34740e60d1097e2be4c8c72b87f8d5b0c9fbed` |
| `formal/theories/OgFormatTempBad.v` | `e5197e729e93ccc35f14c498f0c1bed844b485e6` | `410e0a95f76aaec92d6b25b8fd2d6c18bba801ed0bc9ef366a8584a2b206ed98` |
| `formal/theories/OgFormatValue.v` | `17c2a86e1e575cbe4d5caad6d92dabfb692e11e2` | `1302a7d45e0e78d723af3cd8fa1a372bd63a59bb981d2e4d9a5a172a3ba116b7` |
| `formal/theories/OgFormatValueBad.v` | `b0f05f9b13aac8ba6abcc4889655c964347ac6b5` | `b3ae0911ef9b59266c25fc400c4baccb9c31e3d4f0ba8a8da5fad1f7738f8a3b` |
| `formal/theories/OgFrozenPush.v` | `8c6d4ba54619c4e21ad5754cd750e8b9c5978a3c` | `018eea62e1097a4febab7a218a1741085e40ab9cc69d41d052c67d291f7f6950` |
| `formal/theories/OgFrozenPushBad.v` | `3da6774d4a21651e51a3f566a44f3b154c976b39` | `ef384431e0b8fa4b22b00842d3bee018ea2754dee9459679f28940a79671da22` |
| `formal/theories/OgFrozenSlots.v` | `b6c8eebc75182988a5f78d8e4ce2b66719fcd140` | `cdedaa6f7075d480a2910d86d64b6789485f08e23025013db2638d989c6c2be9` |
| `formal/theories/OgFrozenView.v` | `e93b789f61b23bb930f03544e9a1560e38f7cf3f` | `2bcd2c4c94aa402232fa8245b329a2cf78c39b15e4feec1ee3daf9933164789a` |
| `formal/theories/OgGuard.v` | `7fef7b7280b58b3668ab18b4e8bfb9d8dda3d589` | `f32d966533aea4ead9b11df847d31260d4cbfc5f6a9113c8eb38a18bc9ffa296` |
| `formal/theories/OgGuardBad.v` | `c1a6e75abd132aa6ced1c2820c57773d225560fb` | `265c9211ff39a9d63d8886b11219a76768de817e4195c0d66f83fa92d091823c` |
| `formal/theories/OgGuardIndexBad.v` | `ca9fa31c9919656f52babde716c0ea46e02d1e4e` | `0ab2270e80872922c6f3dd507716572d14c4c3c4cc3ad6e95ce4a83f15c1defd` |
| `formal/theories/OgGuardLiveBad.v` | `8d748adb9648deeeb16799089da64d54c688fafd` | `3381f7e94d55ef9c029c586a5fc2f70a125e45d5cd82031a38c140528b9ba903` |
| `formal/theories/OgGuardMoveBad.v` | `3f47772951ebfb914ee650a911950eb3deffdf3e` | `e04ba9471f9ae575237b40e55bedc7136d96c42dda908d964be33ce6b53eb4b6` |
| `formal/theories/OgGuardSelfBad.v` | `11ba92bfabec0b82c2dbd8b526e2742e03c0b345` | `d987cd11b1bc4faadec633a01acf45cd35eb9d721f73b25574ee128cfd127a50` |
| `formal/theories/OgHeadLend.v` | `2ff05d60b6df2b785fc86d9b1a402b825700d181` | `ef04e6ee55bfd41a42853a54780c6765043dd9f34c0a7de6b588ffb2db53f13b` |
| `formal/theories/OgHeadLendBad.v` | `e6a245c6106d2cda72c7fbeeed5be0356b6b5407` | `26f02910171305b216ad7487c68be3a6e012cfe1bf81b64064c8c5dc38c5d7d6` |
| `formal/theories/OgHeldViaBad.v` | `4a8264ef828653a4ba7c01384bfa4c1eaf8df742` | `c127e25ff938baddd337fba03241a30a7db04be53ce11eb1d0fbc28c14bf3676` |
| `formal/theories/OgHoist.v` | `c6ba7818d8ee9195fe23ab5c928860afc4da3a52` | `514c2dfd6e98426ea9b02437154b79c2f3c58ed3e4c642a6386a282a07aed89e` |
| `formal/theories/OgHoistBad.v` | `bb99e6746cf859bc86aab774cc2d64ffa61e651d` | `998f66d63796e5c8cd4d62b934daa69d927b4414884e9c2d7150dd4314f8d920` |
| `formal/theories/OgHoistBranch.v` | `23c0c4e922600a0b578b4dde3499f85f6d16d2ec` | `32bbe9eb72ef5b15da5f9ea6a6630c0c140b5345a9ca4b12eeb6f37be38fdf24` |
| `formal/theories/OgHoistBranchBad.v` | `4f7ac205ec45d029799fa36b78290755f7d5b778` | `6723eaece73ea8fac38abb9d569b51995a265776293a463c67120adc3c425bd7` |
| `formal/theories/OgHoistLogicBad.v` | `67007ccc4e7ac9ad19f7092964a0d5494fd58307` | `d900d800385c400585116c2c377956b1e60140fd5e416fbcfe3a641d400e6ccc` |
| `formal/theories/OgHoldParams.v` | `e9067b46c5136487f08fe61634dda89dc1b8f5ce` | `60bdbd03daa1f87f688bd0de72a8eaa7001c11a940683c474f79fb05f53d417c` |
| `formal/theories/OgHoldParamsBad.v` | `bd8965e4db025392af23cccfc4c801c3db903b09` | `0495bb2626716448ad3e1448c2bed2735f7beaba7872137ed9bcdb8917bef586` |
| `formal/theories/OgIfBranch.v` | `6c08c2ebeced2a4cf0b0ae0fbf5e787eb3facc52` | `db6e8d37e7706ce9b5650770edbb54a0245a0c453a7d298e2856a93b68de9f46` |
| `formal/theories/OgIfBranchBad.v` | `6039a885210ef5ad3e970b51e693cc5e9cabd787` | `17c42a65ccb2a22d6dcbc4cfc64a5d7beed0b7a85d0e83ea6bf71b22b83890c1` |
| `formal/theories/OgIfKeepBad.v` | `e14727c96f26fc97b4e9524f4fe01aef2fcc87f5` | `1477ad88836eb0c781feb8d9d9a5ea8c846f4b9aba42eacb972e3febd8b4ff09` |
| `formal/theories/OgInstance.v` | `505b630e4cab793e5d0bd6b185aea9b3bea02ac2` | `6990e304ab79ac9223a0de3fa8e101c76669cdc8bffbaecb2087697b1fee333c` |
| `formal/theories/OgInstanceBad.v` | `6d308dcb35b925a9e0c1efab1ef2e86f7cb0a61f` | `284580ad69b4c20689a70a3c3a8d37fb6a085761de77bee48e87d825a4c4776c` |
| `formal/theories/OgIsChain.v` | `b930b6432840c248b4fa962dcc9627e296654b6c` | `dd06237aee85e90abe47207eb5929f39af2484e7b499d11575cf5c304b19715b` |
| `formal/theories/OgIsChainBad.v` | `e1bf27b742fbf628beabe5096b3da4229e0abe6b` | `051a870325bb1a7b946cadf761ed6062a6ed05cd8f93c29e9964f8a87360d79e` |
| `formal/theories/OgLiteralTemp.v` | `75a709e2a6df3c6018cc151133d7b2ccef75c870` | `67db5cefdf5883aa0e3707bd0215c0d5588371b2b11844508999991ed5264f7a` |
| `formal/theories/OgLiteralTempBad.v` | `5796cb97f4aacdca36833d87710945ffc9fb6502` | `ba1fcd3dfb3009505c06052e6762f41e54cf0e20954f634353e6be46fe6ab880` |
| `formal/theories/OgLogic.v` | `0fd3ba34e2e8df9908effab12bc3be9f6527a9cc` | `9d7f3402a0c12bf9ebbd273f02f336ce8e1bb439e980e66ba385659377d334d3` |
| `formal/theories/OgLogicBad.v` | `7f820714fcdb35efeb1719cf1e5b19ff95b15de9` | `cb8391453661171fd9428967047bb629493f95e3e325ea45285df29cf90342c3` |
| `formal/theories/OgLogicCalls.v` | `890b8dc70c69bd4aadceb5d6cd16f2114e66b21b` | `44edef2a0f05eaa3e1adc9a11c3d80b4617d2aee4a6690893c822891c232b28f` |
| `formal/theories/OgLoopBreak.v` | `6e4f8d393c13ffbb0b6b956ff83e6c19c98c99b3` | `e37b6435c279a4b61b3c8f784030ab9fe3067b0fae38e6f09012694fd0adcc34` |
| `formal/theories/OgMatchMove.v` | `ef0211350888afbd19c4e042181dbac9c641f1d3` | `62b1e71d1ad07ce7bd2b6a652578535cdd4ac2a32e7406d527ebf0ba5e300541` |
| `formal/theories/OgMatchText.v` | `9eecf02cb74e25c5e0026ed7b39fba5ffd4cd683` | `df57fbfea37b75b4bb32e13cf1fe879be47c080ab6d1156c794cdb1fb136e3ec` |
| `formal/theories/OgMatchTextBad.v` | `75767ff28b32a90875671c9d37b8bb4256406a38` | `4a84ac0bad25810a9ac82a35dc1f6bb624892f8c7b16a1c802da75c90e5ef6bf` |
| `formal/theories/OgMatchViewBad.v` | `f88afcb9bbc9ea1447815d21bb642c5ea86060a7` | `6bed14b1c04c6b021e0d7d68876dab7302a82ee29b95ac024f8e9d733e37fb11` |
| `formal/theories/OgMethodView.v` | `6e57343b029804aed1d190c83801ffc39a105170` | `bc5baf5e156b457013f7e4edb228ea38d8f9d28ca960aea8beff6c8a2aa84aec` |
| `formal/theories/OgNestedPat.v` | `6ccd91d421fd71088dd4f4ee89e655a600551221` | `a399089cac550edbcfe4f61e95a33ebdc22cf5f6e10161626a62165b198d986e` |
| `formal/theories/OgNestedPatBad.v` | `6fa6a76af21b9c033c2ab50c345d0aef0e9d7a42` | `605e52fc0ee1c5154e0e11045fa32aec5ec8bfa08fe2282b790ddf3e86edc457` |
| `formal/theories/OgNever.v` | `a208866d6cc74eee488272da9ce18848edae0cd5` | `5f418475f9d71b209c96f92a34468072d3e97fe05aec2d8e515d13637e6ba521` |
| `formal/theories/OgNeverBad.v` | `28738351beba7a4383b4cbd409579fbd4e5bdbd8` | `899281983cb6b211cfa3c556557a487aee9d31887bc10273f50cf7de0f44fbcd` |
| `formal/theories/OgOrCopy.v` | `f109f934427d4aae2dfbbefa981ead512df71257` | `e49e841da5a131e0a98c76edc75907b5661cb38e8e9bdbd3ebd97b814f61a319` |
| `formal/theories/OgOrCopyBad.v` | `bc4821db8b05d608c4a1ca348c16036d37cd1616` | `00af87657560c85529d628f2fcfcde71a4f15447c7ac631d0f345977b78146af` |
| `formal/theories/OgOrPattern.v` | `4481bc15aee874e10419997c624e785d71074dc1` | `f0c75dfe27a76f1fa0ab6b16fff521f4930ae9e8e474e256cc08a4339f5b3ed8` |
| `formal/theories/OgOrPatternBad.v` | `fb058305dc3f378eb956ef484c5e848996c58a93` | `6079312fc97df5338bd548468310c82b571f0df1beb1ab6d2d2861e9869666cb` |
| `formal/theories/OgOwnIndex.v` | `7d32dda03d596174a79a4065098f72d963e4ef80` | `7d0fe93048f093fd66b7540b457d32da17bb61c35f09a06babf625d0cae86e04` |
| `formal/theories/OgOwnIndexBad.v` | `6c6d29f9d0b59de8577263a176856ca1ac5f3774` | `88e0d0721073922326ed66faab3c023316d07ec260f2a187f53b6e4fa3ff710c` |
| `formal/theories/OgOwnedFirst.v` | `283661a094ca02da1e35887b0659e181cd4a0195` | `8f4726fe901b155a531ffe22a8968502a0ed05b2d3ca33939fc6d07304963407` |
| `formal/theories/OgOwnedFirstBad.v` | `9242eae8c0e6763b6d0e788a92c37fba763c4aec` | `74405af4e9768a115c30e98493313e5eb8e877f4fb99cbc4860d9f8137767091` |
| `formal/theories/OgOwnedSecondBad.v` | `e732fbe894a789737efcbcd5faf5473493628044` | `1f2c418be96af471f7ba01511b7db03638f3f2355266b542e7be283318205669` |
| `formal/theories/OgPairAlias.v` | `edf3331cc955b4244190e1fe035220ee22949cf7` | `882e029d33386164bfcbf04361c9982dd84d2e9ad1bafb1cdd055f6987a90dea` |
| `formal/theories/OgPairArgument.v` | `591272c789576e18b8bfdaa11f4cd6e5c991919a` | `ae953faee9ced7ce0183386e81638dd5287e8ca0c4980af7204175133bfa3c16` |
| `formal/theories/OgPairArgumentBad.v` | `e38f6716a34c6cfa70dc8942e42e4abf0d99b29a` | `4c0ed6c44b7889d7052e8502385b527ecdd20537e168a23cc17528fa0b365c92` |
| `formal/theories/OgPairArgumentClosure.v` | `1280200b817b243bb0f37aa0ccb207438369be88` | `5e39cb9c00d0b77fa654f890625abca5a66de77a0ab83c15309262e58ddc6dd1` |
| `formal/theories/OgPairArgumentClosureBad.v` | `45023a558989e508b85a717c129b906757ed0321` | `0c8ad4c26c5506fefeaa5372d0366972632d3df70494bcf3f0dcc07d341d1a81` |
| `formal/theories/OgPairArgumentTake.v` | `bb0b776db230cbd78a78f6724d71d1d2259c1e80` | `017fa0844d7793b0649a20986d172c592e83c2872fe4c98c8d2a75617a56eb13` |
| `formal/theories/OgPairArgumentTakeBad.v` | `bf0272d10865908777f43f20b9459ef2e3de4407` | `4dac4886b070e8bd5458a826188712ddf76b7f410c21a38493766dbc9a0fb5af` |
| `formal/theories/OgPairBackEdge.v` | `a7c680ba21a31185d787c8a7d55dd7aced71eb3f` | `ea1b76fc4591618f6c42a01ec310ff56959b4e4351e2c52ef3b72f26f5975354` |
| `formal/theories/OgPairBackEdgeBad.v` | `a196a76f574443dc89503d47b07240a70bf3ecd7` | `cd196ef83ad480a812107c39906c45408df2f0955be4d37dfb144690a212b07d` |
| `formal/theories/OgPairBranchGap.v` | `dd77e3b2f9893798dfe6869978c20c407047a305` | `6479d764506f7a7669e77c937f92b47f31490c5bc2ccf3c4557f321bfc1a25a7` |
| `formal/theories/OgPairBranchGapBad.v` | `2072a8017d78cdae01cddf206d0ca781058efb5f` | `892a7b4901b21ba317396f3df5cecf815aa575827f33677fc729c1fcb301a2de` |
| `formal/theories/OgPairBreakValue.v` | `0ed7cb64d4537e580917a50e30ae2606f35ac083` | `0c838dde926ffc5b67bded8eedc85ce550f60933af822fb1c1739f7658cc1fb2` |
| `formal/theories/OgPairBreakValueBad.v` | `6b2a55f4628b1ab70f234ba29eca8d2d39ecaecd` | `542f3909e65de67880286228f7f3058a321da7aed7a323fa55321e3842e58e17` |
| `formal/theories/OgPairCapture.v` | `073a74a49c893985a2a78e5ae143d587b557010d` | `74d9111ecd9de5665140073298e1b4d8b233aaf753dbfd52be95970a7eb4cdb1` |
| `formal/theories/OgPairCaptureBad.v` | `8e2d90fb0523f91590f2fdf7814575e278dc7078` | `e501d7f46725fb3067245bad26bf77360b39412ffa4e82ab571e1673dd207130` |
| `formal/theories/OgPairCaptureView.v` | `d385b89bbdaafb119122fc50c14bec099cf3b3fa` | `bd2142fac1dd70b39d4cc90e35d856f677908448567dad15b5b4e482e3662a1b` |
| `formal/theories/OgPairCaptureViewBad.v` | `8bd82d967a97c206b3b2c86b6e877a9c5c9546b4` | `a6d1fbcb9bc5f1709b4bf9a1c7206a99e47a60a20a401e1d04589adcb12d93ac` |
| `formal/theories/OgPairClosureGap.v` | `4b782ea9f403accbba596c5dc50652cd4658d749` | `f8baaea8ca6e14fae1c37ad70cc95456416aeb5c6a02312fc0a3cb6368758107` |
| `formal/theories/OgPairClosureGapBad.v` | `62e2a60cf2cf39b8f1362f6d2a7e47c2e19b0718` | `483c67ea3803a466c44675123a633169cc2984e418fe5d006ab47b0562715a23` |
| `formal/theories/OgPairCopyPayload.v` | `032cdc3b21c082ac01da17fd77480c72636edeb0` | `1177087b49edc60002273b12885a37d8296bdf8f1736f30ad9d8285489cf747b` |
| `formal/theories/OgPairDeferOrder.v` | `ba81a7287fa7e51111d68bfd847b55f354bd487b` | `065877d2da98e3aab91ef31cb6b0533fc243f59329d057b50d8954774638be6e` |
| `formal/theories/OgPairDeferOrderBad.v` | `c07fdb86c335081933dac5965f992c9026e795a4` | `6a3ede74dfbc526d13a438d6161a5e140f4608575f02a2aae09beed47b0c234e` |
| `formal/theories/OgPairFields.v` | `73cbe2d51061b08a28333474a122d0a9ae0da3ed` | `e1401f77941ae8cf6fe119123f076855fa5de6e28d375d6a80af564250fd108f` |
| `formal/theories/OgPairIndex.v` | `d1eb9e19221c6dcb79954d79386afd8d136f0634` | `26138cc6c477c68b1a131499b6de46d8074439922c40348f0ee732eec374ce43` |
| `formal/theories/OgPairIndexBad.v` | `f4ac541f39448995f9d7d0904a6769a7b471f531` | `b62139fe4c0f49332e1b9177250f861b996649427446ccd42603d555b1af11ce` |
| `formal/theories/OgPairJoin.v` | `3d48bba1a75c8cd3a5563331f8762260368e90bb` | `7512147bfba0949a92bd78dfd498b77927e9688254e192a321c44bbefefb40d2` |
| `formal/theories/OgPairJoinBad.v` | `baa5df2e97c85d23e479c90ba1077c826891a014` | `03306928048186366c0d705aa6293735df87e59305046db14e721e8bae9120c2` |
| `formal/theories/OgPairMatchArm.v` | `61d3a90bcb694cdb014b516255d704954e7890d0` | `407d829403ecb403c133756a44a784dcc8c58afc1508b8a333de104cd580cf2d` |
| `formal/theories/OgPairPattern.v` | `b71272a0392566d07219cc26da71089687fb49d5` | `cbe2b437d093b290ef21f73aff3d3008bfd9a5d6654708cfb9afd8facd528463` |
| `formal/theories/OgPairReassign.v` | `f531e50b5dff9f7ff46a87d974380e8384f1dc45` | `5196d994bc328f9e22840ca275132304a38fa818328c8280f9c92534392974c6` |
| `formal/theories/OgPairReceiver.v` | `cbf77fb6796eb270b595c3cd38a63103562ff903` | `aab6100f5f4ec67ff8fe25fa3e89c2101b366032568acdcd2858a3892ef77e98` |
| `formal/theories/OgPairReturned.v` | `7b7dc6d70835595b5823b583a4065eeb94ad84d9` | `dc6719968dbacbfe123e24564656508a9bf3179f623146ce83f4a09b3c4ad44f` |
| `formal/theories/OgPairReturnedBad.v` | `54329d8559d2600298a0d0186897d656dc85e657` | `35080574ee0e0ec62b440dd670c3f09e6f55eb5a70b7e7852186d358f0e28dae` |
| `formal/theories/OgPairSaved.v` | `b9970ead2600ff716f36bb4b5f567e9d08cf6e94` | `d6f071f600eb6b427d34afccfc2d022072b8cbd54484f4ce834eb46e7cb92441` |
| `formal/theories/OgPairSavedBad.v` | `1f130759aa49e8414632c374145d972e455256da` | `2339d8112723ff18482a4aa069576439eee4758aed8b4712005d05a7684c5333` |
| `formal/theories/OgPairStored.v` | `644cb06bb0386d4a964d0848b309517825377e91` | `61d8b979ff17f43ba03732a2677e3b6e480d3a9e057df8052cfecbbd7b44f37e` |
| `formal/theories/OgPairStoredBad.v` | `2982400fb12fa00d69c75e5a4bd541f15f6794e3` | `e35cc734752637e67f1f085ff8ea077709348b4c3dffe8d849a5e7238fbe36f7` |
| `formal/theories/OgParamAlias.v` | `1a5134d0c8d4b312623817f5fbd46a25fed280d1` | `a5e0d7f753dcd651d334e13a14a42d080a31ea497e8e9392f6e49cdbec4af403` |
| `formal/theories/OgPrintHold.v` | `168770042e07a0ed22916b76bfe2517e9713323d` | `1a1b11578660fe91eeb87cdb96bb828534c1ce51da6c9b7ab705295a2e41d989` |
| `formal/theories/OgPrintHoldBad.v` | `15d9e782f135a0c7568b0f35d0452994afadd332` | `c00a7d3aa5a970a629eda35b53898d4464aae51ca38248eaa16d83cd2c5d5ec2` |
| `formal/theories/OgQuestion.v` | `b19efa01d5a25ba1804bdaf3a0e29f99a90b0c3d` | `098dde1ac651bd7b80106f2cb81b3af48789aaf1b69426a89b6f747a82fee88c` |
| `formal/theories/OgQuestionBad.v` | `71ff0b902fb8b8cdb3a11cd7faa07dddafe98c67` | `2efefa240975d9ae3742531b05134d7c10618311035f46d991e566818534fcf0` |
| `formal/theories/OgQuestionTwiceBad.v` | `3ef67fff31d836f47423403a3e21177f067482f1` | `1b27434ee63c0f6ab57eaa4aba9e37a96f76720f29a12f81b74f0aacc5fcc592` |
| `formal/theories/OgReceiverLater.v` | `5960edda73bd4f5bd54cddc0cc0f5ac4536ab482` | `12d338c2b35e862e8e932731779cdea4e1ff6613f0502772db269399e83f006c` |
| `formal/theories/OgReceiverLaterBad.v` | `d849e09ae5806861f851ea633fca0095d07ce7d6` | `31e34094d7f3234a2e02f63176421bd180fea1ad80e65aa1d1eb812084206a34` |
| `formal/theories/OgReceiverRead.v` | `56d570af4653b943f8f2d8774acb053b944d1d5c` | `810f4913916f3542b6c60b56d3de9b86409826a94609eb3626270d94c5b1e89d` |
| `formal/theories/OgReceiverReadBad.v` | `38eda6c17c15cd2c9107f343ac08d0dc95386da9` | `3e646ce79ff7218ec41ff0232f71c0fcb1854f0ba20e2906a8917325e19de1df` |
| `formal/theories/OgRecursiveList.v` | `5d6a341ddb12e545843676b873219c5faa57b591` | `96f826711aab34ec4c2e978c9cc82aca7ff2df04cf1c61aa01adfc4d32303dbe` |
| `formal/theories/OgRefEarlyBad.v` | `597706c811cc5336c28b0ddb9de178876c15c7ce` | `96a0d01e08270f88ea72a9531e58ebeefae3f30e75c5486d36255f15f6d6bded` |
| `formal/theories/OgRefLater.v` | `0da1211153be8a50caf58bf9235be2ab1c13ba64` | `20b7d798112241cfd6f0678e839d284ddbc0536b4c954006fbc4b0dc3e7b154c` |
| `formal/theories/OgRefLaterBad.v` | `bf8774608c644c05b724a41ac03d3a0ceac5fd4d` | `bb316b34d834070205beaee6a87de1f2628e7c13ec67d4a8aeaf62ff5aded9d0` |
| `formal/theories/OgRefParam.v` | `759c17a579abdc6a56ae127cd144cd1d15d43ea2` | `63bbebbf2aa495b97cc8faec088bce5130758c8d4e1c3fa09aaa8d2364bd2f43` |
| `formal/theories/OgRefParamBad.v` | `d62f639fb16bf3c5e2100478e503a8d091091ed0` | `f92fed5732d30917f2f56425281f329df8c0c8df11f018a1701de104e2c1d544` |
| `formal/theories/OgRefWatch.v` | `946a81df53e4f662a63dc8cbc547cb96f23f4aa3` | `233328b0b76f4803c242c29d08bbcf4de93683106c1636e114f5e5ccadd25a6c` |
| `formal/theories/OgRefWatchBad.v` | `8cc1325b7cdbad65c237af5b7f465052815e51b7` | `cfc49e8895c22d7242e5cbd09ffad38bb64bad5010e96b543222d63ff5b47cc5` |
| `formal/theories/OgRefWideBad.v` | `b9dc57406a693cd0136a0c2449d8736ce4edce22` | `bf4ca51d599776add694121e32bd51d67053dfe1b045a217268a80089b679189` |
| `formal/theories/OgRejected.v` | `ba9383b2d66ca491a8d799fc8f6331bc044a2cc8` | `0cd775d4946499ef90914527c69a05449b30ba8b5b8a56bdca3d7056a65ccd0a` |
| `formal/theories/OgReturnAfter.v` | `beee21fb9440017c41e019ec701585e41ff051b4` | `8d1df6579a163f7f05814b4f6bc25195394039c6877a16885f8127871b315ff9` |
| `formal/theories/OgReturnLive.v` | `45928881b0d66ffef8d9a5a21377f821cfe80026` | `0df79b4be3f0cddc4ed8006c428620ac01d2cd8dcfcf8fc9276c5e1410b89a3c` |
| `formal/theories/OgReturnNames.v` | `43ebc0bc08b2a60621c5ac903e60b49562b3a43b` | `bf609697b09f55fe1c443f5e55bf00b3c992a7a489a553d2853e4c5e3414ef77` |
| `formal/theories/OgRuns.v` | `1a2c5feafa7a08b08464a2831d6709a21fb8fe85` | `0973aca56f73720c04469e0ac85b6de354102dee22d4ff83ea6eb9cab3834b85` |
| `formal/theories/OgSample1.v` | `838c5306261023da030d08d814dbe5118678de10` | `2ea26f2325cdd8bdbc560ec9896597a05a1218a8be221c60725930e88a9dd6d8` |
| `formal/theories/OgSettledTest.v` | `f302d09d77cd25f3cc377f3b05e42c8526bdd0fe` | `7b460bbefda7018d5ccce6deafde0db462c3ca41da82108647b681c92e223638` |
| `formal/theories/OgSettledTestBad.v` | `cdd631197fb1e5eca9cbcd0c14ac60ea80c2061e` | `bb783f532b1a748d8dcb4023f6caee6d75603da3d0c63f3781b08c8ffe8166ad` |
| `formal/theories/OgSliceBounds.v` | `af7a1e105bf553d755222b86a87bfce481d843e5` | `7e2572ea84498c7754e2aeddd68bdaf9811414e1185045bfb698b8d4aeb1d9ce` |
| `formal/theories/OgSliceBoundsBad.v` | `cc6cb34cf3e84d2a909d12dccec5e74923652218` | `1cedaf8dbfa1e86fec814e8f498ecb021f928933495b4c815481b1ea39951dca` |
| `formal/theories/OgSliceParam.v` | `1dced2010b577f519c751cf0aa613d0dfe4cbf2e` | `425a25ed74454da7c93c7cbe5111f0c22f11c11dc696bf06f783e215624b6c50` |
| `formal/theories/OgStaticText.v` | `607313e31bfb3670e0c87ecedc2142b5cd4ed553` | `18826a8200f1e6bca35bbaf5bb775690a81a4a957f595b7ee62ccece1ab8ffcb` |
| `formal/theories/OgStaticTextBad.v` | `84a598b03dafdca81acb3ced980f20e4a943f471` | `108358f54017c11db76f9e99cb21a0489ed9817848c27390601f7fa4cd752cf3` |
| `formal/theories/OgStoreHeld.v` | `f6c9c05e1d9b06fac1df815080dbe3fe346b808c` | `9306d873459feb854925d6e8beb78fe3e41386e29b75e2ad342a56f0a36c17f3` |
| `formal/theories/OgStoreHeldBad.v` | `3da05b4870fc9447b04704046001be18ea324f38` | `91dc55b99c926c4aabf5e0166504a3716c23c7eaacbed569ab11a931155abec7` |
| `formal/theories/OgStrName.v` | `708ab6502ac12f5f983b55c41fdc3271ae8d0721` | `7f4885559595dae41bc41582a6ee41f178a6e1b4acd249e8e8e364c47e8584ec` |
| `formal/theories/OgStrParam.v` | `520d0c588007c1d9afe14fc44edfa0fe3c73c28c` | `631995a3e46587be65a65c3cf87fdc5325ced1793a7f65a58775562607f50498` |
| `formal/theories/OgStrResult.v` | `1b76bf266db4a59759bb55819239c411d7bd62b0` | `98e313bfa6495876bf8934336af0d769705dbeb11f61d5b44249edcf90304103` |
| `formal/theories/OgTakeLiteral.v` | `7404bff6c93a627663909fb24c8089787871baec` | `76d72da5e69d32be339e090d94f38f387de2e7d64d25d39b5754af2eb652a805` |
| `formal/theories/OgTakeLiteralBad.v` | `e662f84bd97f5a43916bfb09127e6df66d636b8e` | `fd0725ae40cf78d2dcf3a75c5ebe0062b8a00c4a22e5c8e4ade62b3f956d66d9` |
| `formal/theories/OgTempIs.v` | `3b07c3ebf5f2016bf39f4e66aebdcb9e57a5aca0` | `5a9a4c46cca2145137836b50df2b40fa17757f65e1f049a1bffdc584329d3d3c` |
| `formal/theories/OgTempIsBad.v` | `a899f34d1a1f9f23987330623ea6b84ed25e4f3e` | `d185ed2669b6cd38d5cf9c2427ee8e1f6e1d4c6652f8bd1a2e85ad12035aefb1` |
| `formal/theories/OgTempScrutinee.v` | `48c60b3b79e19a06c08df46ce51d13b370905b75` | `13edada0b62fbfdac2a128bb5ed8eb583e7a74876df23fb3c0abafa6498a5f66` |
| `formal/theories/OgTempScrutineeBad.v` | `fbecc583ba3861a85064136ab9e0232d5645c518` | `675255db886c76755a93110bd0c098fb81c9c4c50f760f45dbac0c539a4487ac` |
| `formal/theories/OgTempScrutineeCapture.v` | `a867e7d5a914ba95adae1311d62163a97d2f845f` | `779a84c7e1a2295670573a3eacc51a5e89d408dc05b9b87b2437cf14e5e438b5` |
| `formal/theories/OgTextBuiltin.v` | `436cbf0e8da9b4b1b561bb6c91d34cb19d570c04` | `5ad4919beed095971550b929119d95ad77a0e88f6aa9d8b5269381ef4792f93c` |
| `formal/theories/OgTextBuiltinBad.v` | `6fafb158faabe20de47bc631c8a71f70ebd9422e` | `5154a0cc05d6d00968f18ec6fdbd4bf6b7788090897085c75ec4405113dc534e` |
| `formal/theories/OgTextCompare.v` | `f0da9914062a9f80c5c35fbebc2133277489845b` | `4ef8e95eb43ab1b83d5d3189f6a495c173e5e7b2da7ede67b35e88ca34e7b764` |
| `formal/theories/OgTextCompareBad.v` | `11a12a260a56148e40b68f7d4ab112c7cfb4cbc2` | `04dd70cf290475dc875f23bcd0dfcec92cd75a137e14002ebcdbdb2e334534ba` |
| `formal/theories/OgTextIter.v` | `be6c5e6cc586339cdcad73baaca721326c76376e` | `589110015366013f61992153f81317fcd3af97e7cc79cc4ed123bc38d069ed08` |
| `formal/theories/OgTextIterBad.v` | `96ce6c2bcd366b0a92caf9fe5c537a27b1e6caa9` | `017a335e5f742b8fe9597ac011eb7479d83d7fd89dd0648a5a7ff53aa5370f23` |
| `formal/theories/OgUnusedBinding.v` | `14fcd17d21537c932c2f932a73fda28e687f355c` | `47a38dacd0065f6832ac5e9613aa0daa68454aff1a634e685eca4f5cd09838a4` |
| `formal/theories/OgUnusedBindingBad.v` | `75f2c2de01ce1bc91bbe09655c4ab70337a9c507` | `c91f6fbcb5097057e655f22a0e5b0ab160a548505fb8b6285263c8387edcf66a` |
| `formal/theories/OgUnusedDerivedBad.v` | `d25ed23ba1cd51155b45a378fa50b586443ea6f0` | `7894a219ba2c6c63a5f544443f8d0c5b6db476c49f4a9d30a84ee13826d55aa1` |
| `formal/theories/OgViewBranch.v` | `e140daab364f9cc5a1f115a2c425da5aa600c07b` | `7e984df7e82f0fc3bdc50a6addffb2deb4f9e2b1119863fc9365fbe1175c45ec` |
| `formal/theories/OgViewBranchBad.v` | `5ad286f4fa29b6c97cb44f36babad442d1f85cbd` | `77a2f2918be486b1f7e31d24d6dd9af7fa7d39c6d6543a3fabeeeb7a2629dbf7` |
| `formal/theories/OgViewField.v` | `cc9758c1db38bd6d2dae2030f290d96005bf36d8` | `5e710ee2c5d9e118a8ff302a1feab527fcf9ff411b74d948bcae97bca3d4de09` |
| `formal/theories/OgViewListAlias.v` | `874862e269808fbe2b2318bf4b1bffba106d5afd` | `a88d2b6be0269e59beed49575c53bcafc9eef67316d4041108f11e70ee62d53c` |
| `formal/theories/OgViewListSort.v` | `bdabc5cf16fa26e86490dba301b85a80b666da98` | `8c20fc52e6c6345cf9d1dc2213a4c891d5d68c3ef44181b4a679389e2e51eb4e` |
| `formal/theories/OgViewRead.v` | `a9975b54aedf5b3d7206caff44db9d818689a64a` | `7f3e3a54eaab98976ccce8d72fe9da1e49e4aa4f186acb5051e85c89def68781` |
| `formal/theories/OgViewReadBad.v` | `8424fcacefd6a053a9d1823fcf9ffe00a2eadbec` | `60135f801fb9c3c7d80c4e6d1402cb62dd926edd224ec153afba08bd113409f4` |
| `formal/theories/OgViewReturnBad.v` | `16ac47af8338e88304bbb4bde89a77d69782fada` | `97bf48614e7d77ac24fc38eb7d9b73a287e157f20f34caf49d53be3bcfba155b` |
| `formal/theories/OgWhileLogic.v` | `58b6c0b3cec840119007009536663f0599883aa2` | `5ca64039ef916d215d44d4d5d708e331916d14aaa98a7b3c663e21a13f924805` |
| `formal/theories/OgWhileLogicBad.v` | `80456a25717122aac110f55a111c9f3d93c6b784` | `bdbbd873e8c5b19b5660f37d70beb5dadd96fe8b1b19f0c99a1a6b38bce1c103` |

Lean-only declarations split the literals, prove the row checks and specify the expected inputs and conclusions.
`Core0.OgAltBind.Contracts.evidence_eq`
`Core0.OgAltBind.Contracts.g_eq`
`Core0.OgAltBind.Contracts.request_eq`
`Core0.OgAltBind.Contracts.verdict_type`
`Core0.OgAltBind.code_0`
`Core0.OgAltBind.code_22`
`Core0.OgAltBind.code_44`
`Core0.OgAltBind.code_66`
`Core0.OgAltBind.frame_1`
`Core0.OgAltBind.frame_1_0`
`Core0.OgAltBind.frame_1_10`
`Core0.OgAltBind.frame_1_5`
`Core0.OgAltBind.frame_2`
`Core0.OgAltBind.frame_2_0`
`Core0.OgAltBind.frame_2_10`
`Core0.OgAltBind.frame_2_15`
`Core0.OgAltBind.frame_2_20`
`Core0.OgAltBind.frame_2_25`
`Core0.OgAltBind.frame_2_30`
`Core0.OgAltBind.frame_2_35`
`Core0.OgAltBind.frame_2_5`
`Core0.OgAltBind.frame_3`
`Core0.OgAltBind.frame_3_0`
`Core0.OgAltBind.frame_3_10`
`Core0.OgAltBind.frame_3_5`
`Core0.OgAltBind.function_0`
`Core0.OgAltBind.function_1`
`Core0.OgAltBind.function_2`
`Core0.OgAltBind.function_3`
`Core0.OgAltBind.function_4`
`Core0.OgAltBind.function_5`
`Core0.OgAltBind.function_6`
`Core0.OgAltBind.function_7`
`Core0.OgAltBind.function_8`
`Core0.OgAltBind.function_9`
`Core0.OgAltBind.table_0_0`
`Core0.OgAltBind.table_1_0`
`Core0.OgAltBind.table_1_8`
`Core0.OgAltBind.table_2_0`
`Core0.OgAltBind.table_2_16`
`Core0.OgAltBind.table_2_24`
`Core0.OgAltBind.table_2_32`
`Core0.OgAltBind.table_2_8`
`Core0.OgAltBind.table_3_0`
`Core0.OgAltBind.table_3_8`
`Core0.OgAltBind.table_4_0`
`Core0.OgAltBind.table_5_0`
`Core0.OgAltBind.table_6_0`
`Core0.OgAltBind.table_7_0`
`Core0.OgAltBind.table_8_0`
`Core0.OgAltBind.table_9_0`
`Core0.OgAltBindBad.Contracts.evidence_eq`
`Core0.OgAltBindBad.Contracts.g_eq`
`Core0.OgAltBindBad.Contracts.request_eq`
`Core0.OgAltBindBad.Contracts.verdict_type`
`Core0.OgAltBindBad.code_0`
`Core0.OgAltBindBad.code_22`
`Core0.OgAltBindBad.code_44`
`Core0.OgAltBindBad.table_0_0`
`Core0.OgAltBindBad.table_0_16`
`Core0.OgAltBindBad.table_0_24`
`Core0.OgAltBindBad.table_0_8`
`Core0.OgAltBindBad.table_1_0`
`Core0.OgAltBindBad.table_2_0`
`Core0.OgAltBindBad.table_3_0`
`Core0.OgAltBindBad.table_4_0`
`Core0.OgAltBindBad.table_5_0`
`Core0.OgApartView.Contracts.evidence_eq`
`Core0.OgApartView.Contracts.g_eq`
`Core0.OgApartView.Contracts.request_eq`
`Core0.OgApartView.Contracts.verdict_type`
`Core0.OgApartView.code_0`
`Core0.OgApartView.code_22`
`Core0.OgApartView.code_44`
`Core0.OgApartView.code_66`
`Core0.OgApartView.frame_0`
`Core0.OgApartView.frame_0_0`
`Core0.OgApartView.frame_0_10`
`Core0.OgApartView.frame_0_5`
`Core0.OgApartView.frame_2`
`Core0.OgApartView.frame_2_0`
`Core0.OgApartView.frame_2_10`
`Core0.OgApartView.frame_2_15`
`Core0.OgApartView.frame_2_20`
`Core0.OgApartView.frame_2_25`
`Core0.OgApartView.frame_2_30`
`Core0.OgApartView.frame_2_35`
`Core0.OgApartView.frame_2_40`
`Core0.OgApartView.frame_2_5`
`Core0.OgApartView.frame_3`
`Core0.OgApartView.frame_3_0`
`Core0.OgApartView.frame_3_10`
`Core0.OgApartView.frame_3_5`
`Core0.OgApartView.function_0`
`Core0.OgApartView.function_1`
`Core0.OgApartView.function_2`
`Core0.OgApartView.function_3`
`Core0.OgApartView.function_4`
`Core0.OgApartView.function_5`
`Core0.OgApartView.function_6`
`Core0.OgApartView.function_7`
`Core0.OgApartView.function_8`
`Core0.OgApartView.function_9`
`Core0.OgApartView.table_0_0`
`Core0.OgApartView.table_0_8`
`Core0.OgApartView.table_1_0`
`Core0.OgApartView.table_2_0`
`Core0.OgApartView.table_2_16`
`Core0.OgApartView.table_2_24`
`Core0.OgApartView.table_2_32`
`Core0.OgApartView.table_2_40`
`Core0.OgApartView.table_2_8`
`Core0.OgApartView.table_3_0`
`Core0.OgApartView.table_3_8`
`Core0.OgApartView.table_4_0`
`Core0.OgApartView.table_5_0`
`Core0.OgApartView.table_6_0`
`Core0.OgApartView.table_7_0`
`Core0.OgApartView.table_8_0`
`Core0.OgApartView.table_9_0`
`Core0.OgApartViewBad.Contracts.evidence_eq`
`Core0.OgApartViewBad.Contracts.g_eq`
`Core0.OgApartViewBad.Contracts.request_eq`
`Core0.OgApartViewBad.Contracts.verdict_type`
`Core0.OgApartViewBad.code_0`
`Core0.OgApartViewBad.code_22`
`Core0.OgApartViewBad.code_44`
`Core0.OgApartViewBad.table_0_0`
`Core0.OgApartViewBad.table_0_8`
`Core0.OgApartViewBad.table_1_0`
`Core0.OgApartViewBad.table_2_0`
`Core0.OgApartViewBad.table_2_8`
`Core0.OgApartViewBad.table_3_0`
`Core0.OgApartViewBad.table_4_0`
`Core0.OgApartViewBad.table_5_0`
`Core0.OgApartViewBad.table_6_0`
`Core0.OgApartViewBad.table_7_0`
`Core0.OgApartViewBad.table_8_0`
`Core0.OgApartViewBad.table_9_0`
`Core0.OgAssignBuilt.Contracts.evidence_eq`
`Core0.OgAssignBuilt.Contracts.g_eq`
`Core0.OgAssignBuilt.Contracts.request_eq`
`Core0.OgAssignBuilt.Contracts.verdict_type`
`Core0.OgAssignBuilt.code_0`
`Core0.OgAssignBuilt.code_22`
`Core0.OgAssignBuilt.code_44`
`Core0.OgAssignBuilt.code_66`
`Core0.OgAssignBuilt.frame_1`
`Core0.OgAssignBuilt.frame_1_0`
`Core0.OgAssignBuilt.frame_1_10`
`Core0.OgAssignBuilt.frame_1_5`
`Core0.OgAssignBuilt.frame_2`
`Core0.OgAssignBuilt.frame_2_0`
`Core0.OgAssignBuilt.frame_2_10`
`Core0.OgAssignBuilt.frame_2_5`
`Core0.OgAssignBuilt.frame_3`
`Core0.OgAssignBuilt.frame_3_0`
`Core0.OgAssignBuilt.frame_3_5`
`Core0.OgAssignBuilt.frame_4`
`Core0.OgAssignBuilt.frame_4_0`
`Core0.OgAssignBuilt.frame_4_10`
`Core0.OgAssignBuilt.frame_4_15`
`Core0.OgAssignBuilt.frame_4_20`
`Core0.OgAssignBuilt.frame_4_25`
`Core0.OgAssignBuilt.frame_4_5`
`Core0.OgAssignBuilt.function_0`
`Core0.OgAssignBuilt.function_1`
`Core0.OgAssignBuilt.function_10`
`Core0.OgAssignBuilt.function_11`
`Core0.OgAssignBuilt.function_2`
`Core0.OgAssignBuilt.function_3`
`Core0.OgAssignBuilt.function_4`
`Core0.OgAssignBuilt.function_5`
`Core0.OgAssignBuilt.function_6`
`Core0.OgAssignBuilt.function_7`
`Core0.OgAssignBuilt.function_8`
`Core0.OgAssignBuilt.function_9`
`Core0.OgAssignBuilt.table_0_0`
`Core0.OgAssignBuilt.table_10_0`
`Core0.OgAssignBuilt.table_11_0`
`Core0.OgAssignBuilt.table_1_0`
`Core0.OgAssignBuilt.table_1_8`
`Core0.OgAssignBuilt.table_2_0`
`Core0.OgAssignBuilt.table_2_8`
`Core0.OgAssignBuilt.table_3_0`
`Core0.OgAssignBuilt.table_3_8`
`Core0.OgAssignBuilt.table_4_0`
`Core0.OgAssignBuilt.table_4_16`
`Core0.OgAssignBuilt.table_4_24`
`Core0.OgAssignBuilt.table_4_8`
`Core0.OgAssignBuilt.table_5_0`
`Core0.OgAssignBuilt.table_6_0`
`Core0.OgAssignBuilt.table_7_0`
`Core0.OgAssignBuilt.table_8_0`
`Core0.OgAssignBuilt.table_9_0`
`Core0.OgAssignBuiltBad.Contracts.evidence_eq`
`Core0.OgAssignBuiltBad.Contracts.g_eq`
`Core0.OgAssignBuiltBad.Contracts.request_eq`
`Core0.OgAssignBuiltBad.Contracts.verdict_type`
`Core0.OgAssignBuiltBad.code_0`
`Core0.OgAssignBuiltBad.code_22`
`Core0.OgAssignBuiltBad.table_0_0`
`Core0.OgAssignBuiltBad.table_0_16`
`Core0.OgAssignBuiltBad.table_0_8`
`Core0.OgAssignBuiltBad.table_1_0`
`Core0.OgAssignBuiltBad.table_2_0`
`Core0.OgAssignBuiltBad.table_3_0`
`Core0.OgBindingLend.Contracts.evidence_eq`
`Core0.OgBindingLend.Contracts.g_eq`
`Core0.OgBindingLend.Contracts.request_eq`
`Core0.OgBindingLend.Contracts.verdict_type`
`Core0.OgBindingLend.code_0`
`Core0.OgBindingLend.code_22`
`Core0.OgBindingLend.code_44`
`Core0.OgBindingLend.frame_1`
`Core0.OgBindingLend.frame_1_0`
`Core0.OgBindingLend.frame_1_5`
`Core0.OgBindingLend.frame_2`
`Core0.OgBindingLend.frame_2_0`
`Core0.OgBindingLend.frame_2_10`
`Core0.OgBindingLend.frame_2_15`
`Core0.OgBindingLend.frame_2_20`
`Core0.OgBindingLend.frame_2_25`
`Core0.OgBindingLend.frame_2_30`
`Core0.OgBindingLend.frame_2_35`
`Core0.OgBindingLend.frame_2_40`
`Core0.OgBindingLend.frame_2_5`
`Core0.OgBindingLend.table_0_0`
`Core0.OgBindingLend.table_1_0`
`Core0.OgBindingLend.table_1_8`
`Core0.OgBindingLend.table_2_0`
`Core0.OgBindingLend.table_2_16`
`Core0.OgBindingLend.table_2_24`
`Core0.OgBindingLend.table_2_32`
`Core0.OgBindingLend.table_2_40`
`Core0.OgBindingLend.table_2_8`
`Core0.OgBindingLend.table_3_0`
`Core0.OgBindingLend.table_4_0`
`Core0.OgBindingLend.table_5_0`
`Core0.OgBindingLend.table_6_0`
`Core0.OgBindingLend.table_7_0`
`Core0.OgBindingLend.table_8_0`
`Core0.OgBindingLendBad.Contracts.evidence_eq`
`Core0.OgBindingLendBad.Contracts.g_eq`
`Core0.OgBindingLendBad.Contracts.request_eq`
`Core0.OgBindingLendBad.Contracts.verdict_type`
`Core0.OgBindingLendBad.code_0`
`Core0.OgBindingLendBad.code_22`
`Core0.OgBindingLendBad.table_0_0`
`Core0.OgBindingLendBad.table_1_0`
`Core0.OgBindingLendBad.table_2_0`
`Core0.OgBindingLendBad.table_2_8`
`Core0.OgBindingLendBad.table_3_0`
`Core0.OgBindingLendBad.table_4_0`
`Core0.OgBindingLendBad.table_5_0`
`Core0.OgBindingLendBad.table_6_0`
`Core0.OgBindingLoopBad.Contracts.evidence_eq`
`Core0.OgBindingLoopBad.Contracts.g_eq`
`Core0.OgBindingLoopBad.Contracts.request_eq`
`Core0.OgBindingLoopBad.Contracts.verdict_type`
`Core0.OgBindingLoopBad.code_0`
`Core0.OgBindingLoopBad.code_22`
`Core0.OgBindingLoopBad.table_0_0`
`Core0.OgBindingLoopBad.table_0_16`
`Core0.OgBindingLoopBad.table_0_8`
`Core0.OgBindingLoopBad.table_1_0`
`Core0.OgBindingLoopBad.table_2_0`
`Core0.OgBindingLoopBad.table_3_0`
`Core0.OgBindingStoreBad.Contracts.evidence_eq`
`Core0.OgBindingStoreBad.Contracts.g_eq`
`Core0.OgBindingStoreBad.Contracts.request_eq`
`Core0.OgBindingStoreBad.Contracts.verdict_type`
`Core0.OgBindingStoreBad.code_0`
`Core0.OgBindingStoreBad.code_22`
`Core0.OgBindingStoreBad.table_0_0`
`Core0.OgBindingStoreBad.table_1_0`
`Core0.OgBindingStoreBad.table_1_8`
`Core0.OgBindingStoreBad.table_2_0`
`Core0.OgBindingStoreBad.table_3_0`
`Core0.OgBindingStoreBad.table_4_0`
`Core0.OgBindingStoreBad.table_5_0`
`Core0.OgBindingValue.Contracts.evidence_eq`
`Core0.OgBindingValue.Contracts.g_eq`
`Core0.OgBindingValue.Contracts.request_eq`
`Core0.OgBindingValue.Contracts.verdict_type`
`Core0.OgBindingValue.code_0`
`Core0.OgBindingValue.code_22`
`Core0.OgBindingValue.code_44`
`Core0.OgBindingValue.code_66`
`Core0.OgBindingValue.code_88`
`Core0.OgBindingValue.frame_0`
`Core0.OgBindingValue.frame_0_0`
`Core0.OgBindingValue.frame_0_10`
`Core0.OgBindingValue.frame_0_15`
`Core0.OgBindingValue.frame_0_20`
`Core0.OgBindingValue.frame_0_25`
`Core0.OgBindingValue.frame_0_30`
`Core0.OgBindingValue.frame_0_35`
`Core0.OgBindingValue.frame_0_5`
`Core0.OgBindingValue.frame_1`
`Core0.OgBindingValue.frame_1_0`
`Core0.OgBindingValue.frame_1_10`
`Core0.OgBindingValue.frame_1_5`
`Core0.OgBindingValue.frame_2`
`Core0.OgBindingValue.frame_2_0`
`Core0.OgBindingValue.frame_2_10`
`Core0.OgBindingValue.frame_2_15`
`Core0.OgBindingValue.frame_2_20`
`Core0.OgBindingValue.frame_2_25`
`Core0.OgBindingValue.frame_2_30`
`Core0.OgBindingValue.frame_2_35`
`Core0.OgBindingValue.frame_2_5`
`Core0.OgBindingValue.function_0`
`Core0.OgBindingValue.function_1`
`Core0.OgBindingValue.function_2`
`Core0.OgBindingValue.function_3`
`Core0.OgBindingValue.function_4`
`Core0.OgBindingValue.function_5`
`Core0.OgBindingValue.function_6`
`Core0.OgBindingValue.function_7`
`Core0.OgBindingValue.table_0_0`
`Core0.OgBindingValue.table_0_16`
`Core0.OgBindingValue.table_0_24`
`Core0.OgBindingValue.table_0_32`
`Core0.OgBindingValue.table_0_8`
`Core0.OgBindingValue.table_1_0`
`Core0.OgBindingValue.table_1_8`
`Core0.OgBindingValue.table_2_0`
`Core0.OgBindingValue.table_2_16`
`Core0.OgBindingValue.table_2_24`
`Core0.OgBindingValue.table_2_32`
`Core0.OgBindingValue.table_2_8`
`Core0.OgBindingValue.table_3_0`
`Core0.OgBindingValue.table_4_0`
`Core0.OgBindingValue.table_5_0`
`Core0.OgBindingValue.table_6_0`
`Core0.OgBindingValue.table_7_0`
`Core0.OgBindingValueBad.Contracts.evidence_eq`
`Core0.OgBindingValueBad.Contracts.g_eq`
`Core0.OgBindingValueBad.Contracts.request_eq`
`Core0.OgBindingValueBad.Contracts.verdict_type`
`Core0.OgBindingValueBad.code_0`
`Core0.OgBindingValueBad.code_22`
`Core0.OgBindingValueBad.table_0_0`
`Core0.OgBindingValueBad.table_1_0`
`Core0.OgBindingValueBad.table_1_8`
`Core0.OgBindingValueBad.table_2_0`
`Core0.OgBindingValueBad.table_3_0`
`Core0.OgBindingValueBad.table_4_0`
`Core0.OgBindingValueBad.table_5_0`
`Core0.OgBoxContents.Contracts.evidence_eq`
`Core0.OgBoxContents.Contracts.g_eq`
`Core0.OgBoxContents.Contracts.request_eq`
`Core0.OgBoxContents.Contracts.verdict_type`
`Core0.OgBoxContents.code_0`
`Core0.OgBoxContents.code_22`
`Core0.OgBoxContents.code_44`
`Core0.OgBoxContents.frame_0`
`Core0.OgBoxContents.frame_0_0`
`Core0.OgBoxContents.frame_0_10`
`Core0.OgBoxContents.frame_0_5`
`Core0.OgBoxContents.frame_2`
`Core0.OgBoxContents.frame_2_0`
`Core0.OgBoxContents.frame_2_5`
`Core0.OgBoxContents.frame_3`
`Core0.OgBoxContents.frame_3_0`
`Core0.OgBoxContents.frame_3_10`
`Core0.OgBoxContents.frame_3_15`
`Core0.OgBoxContents.frame_3_5`
`Core0.OgBoxContents.table_0_0`
`Core0.OgBoxContents.table_0_8`
`Core0.OgBoxContents.table_10_0`
`Core0.OgBoxContents.table_1_0`
`Core0.OgBoxContents.table_2_0`
`Core0.OgBoxContents.table_3_0`
`Core0.OgBoxContents.table_3_16`
`Core0.OgBoxContents.table_3_8`
`Core0.OgBoxContents.table_4_0`
`Core0.OgBoxContents.table_5_0`
`Core0.OgBoxContents.table_6_0`
`Core0.OgBoxContents.table_7_0`
`Core0.OgBoxContents.table_8_0`
`Core0.OgBoxContents.table_9_0`
`Core0.OgBoxContentsBad.Contracts.evidence_eq`
`Core0.OgBoxContentsBad.Contracts.g_eq`
`Core0.OgBoxContentsBad.Contracts.request_eq`
`Core0.OgBoxContentsBad.Contracts.verdict_type`
`Core0.OgBoxContentsBad.code_0`
`Core0.OgBoxContentsBad.code_22`
`Core0.OgBoxContentsBad.table_0_0`
`Core0.OgBoxContentsBad.table_1_0`
`Core0.OgBoxContentsBad.table_1_16`
`Core0.OgBoxContentsBad.table_1_24`
`Core0.OgBoxContentsBad.table_1_8`
`Core0.OgBoxContentsBad.table_2_0`
`Core0.OgBoxContentsBad.table_3_0`
`Core0.OgBoxContentsBad.table_4_0`
`Core0.OgBoxContentsBad.table_5_0`
`Core0.OgBoxContentsBad.table_6_0`
`Core0.OgBoxContentsBad.table_7_0`
`Core0.OgBoxField.Contracts.evidence_eq`
`Core0.OgBoxField.Contracts.g_eq`
`Core0.OgBoxField.Contracts.request_eq`
`Core0.OgBoxField.Contracts.verdict_type`
`Core0.OgBoxField.code_0`
`Core0.OgBoxField.table_0_0`
`Core0.OgBoxField.table_1_0`
`Core0.OgBoxField.table_2_0`
`Core0.OgBoxField.table_3_0`
`Core0.OgBranchLiveBad.Contracts.evidence_eq`
`Core0.OgBranchLiveBad.Contracts.g_eq`
`Core0.OgBranchLiveBad.Contracts.request_eq`
`Core0.OgBranchLiveBad.Contracts.verdict_type`
`Core0.OgBranchLiveBad.code_0`
`Core0.OgBranchLiveBad.code_22`
`Core0.OgBranchLiveBad.code_44`
`Core0.OgBranchLiveBad.table_0_0`
`Core0.OgBranchLiveBad.table_0_8`
`Core0.OgBranchLiveBad.table_1_0`
`Core0.OgBranchLiveBad.table_1_8`
`Core0.OgBranchLiveBad.table_2_0`
`Core0.OgBranchLiveBad.table_3_0`
`Core0.OgBranchLiveBad.table_4_0`
`Core0.OgBranchLiveBad.table_5_0`
`Core0.OgBranchLiveBad.table_6_0`
`Core0.OgBranchLiveBad.table_7_0`
`Core0.OgBranchLiveBad.table_8_0`
`Core0.OgBranchPart.Contracts.evidence_eq`
`Core0.OgBranchPart.Contracts.g_eq`
`Core0.OgBranchPart.Contracts.request_eq`
`Core0.OgBranchPart.Contracts.verdict_type`
`Core0.OgBranchPart.code_0`
`Core0.OgBranchPart.code_110`
`Core0.OgBranchPart.code_132`
`Core0.OgBranchPart.code_154`
`Core0.OgBranchPart.code_176`
`Core0.OgBranchPart.code_198`
`Core0.OgBranchPart.code_22`
`Core0.OgBranchPart.code_44`
`Core0.OgBranchPart.code_66`
`Core0.OgBranchPart.code_88`
`Core0.OgBranchPart.frame_0`
`Core0.OgBranchPart.frame_0_0`
`Core0.OgBranchPart.frame_0_5`
`Core0.OgBranchPart.frame_1`
`Core0.OgBranchPart.frame_1_0`
`Core0.OgBranchPart.frame_1_10`
`Core0.OgBranchPart.frame_1_15`
`Core0.OgBranchPart.frame_1_20`
`Core0.OgBranchPart.frame_1_25`
`Core0.OgBranchPart.frame_1_30`
`Core0.OgBranchPart.frame_1_35`
`Core0.OgBranchPart.frame_1_40`
`Core0.OgBranchPart.frame_1_5`
`Core0.OgBranchPart.frame_2`
`Core0.OgBranchPart.frame_2_0`
`Core0.OgBranchPart.frame_2_10`
`Core0.OgBranchPart.frame_2_15`
`Core0.OgBranchPart.frame_2_20`
`Core0.OgBranchPart.frame_2_5`
`Core0.OgBranchPart.frame_3`
`Core0.OgBranchPart.frame_3_0`
`Core0.OgBranchPart.frame_3_10`
`Core0.OgBranchPart.frame_3_100`
`Core0.OgBranchPart.frame_3_105`
`Core0.OgBranchPart.frame_3_110`
`Core0.OgBranchPart.frame_3_15`
`Core0.OgBranchPart.frame_3_20`
`Core0.OgBranchPart.frame_3_25`
`Core0.OgBranchPart.frame_3_30`
`Core0.OgBranchPart.frame_3_35`
`Core0.OgBranchPart.frame_3_40`
`Core0.OgBranchPart.frame_3_45`
`Core0.OgBranchPart.frame_3_5`
`Core0.OgBranchPart.frame_3_50`
`Core0.OgBranchPart.frame_3_55`
`Core0.OgBranchPart.frame_3_60`
`Core0.OgBranchPart.frame_3_65`
`Core0.OgBranchPart.frame_3_70`
`Core0.OgBranchPart.frame_3_75`
`Core0.OgBranchPart.frame_3_80`
`Core0.OgBranchPart.frame_3_85`
`Core0.OgBranchPart.frame_3_90`
`Core0.OgBranchPart.frame_3_95`
`Core0.OgBranchPart.function_0`
`Core0.OgBranchPart.function_1`
`Core0.OgBranchPart.function_10`
`Core0.OgBranchPart.function_11`
`Core0.OgBranchPart.function_2`
`Core0.OgBranchPart.function_3`
`Core0.OgBranchPart.function_4`
`Core0.OgBranchPart.function_5`
`Core0.OgBranchPart.function_6`
`Core0.OgBranchPart.function_7`
`Core0.OgBranchPart.function_8`
`Core0.OgBranchPart.function_9`
`Core0.OgBranchPart.table_0_0`
`Core0.OgBranchPart.table_0_8`
`Core0.OgBranchPart.table_10_0`
`Core0.OgBranchPart.table_11_0`
`Core0.OgBranchPart.table_1_0`
`Core0.OgBranchPart.table_1_16`
`Core0.OgBranchPart.table_1_24`
`Core0.OgBranchPart.table_1_32`
`Core0.OgBranchPart.table_1_40`
`Core0.OgBranchPart.table_1_8`
`Core0.OgBranchPart.table_2_0`
`Core0.OgBranchPart.table_2_16`
`Core0.OgBranchPart.table_2_8`
`Core0.OgBranchPart.table_3_0`
`Core0.OgBranchPart.table_3_104`
`Core0.OgBranchPart.table_3_16`
`Core0.OgBranchPart.table_3_24`
`Core0.OgBranchPart.table_3_32`
`Core0.OgBranchPart.table_3_40`
`Core0.OgBranchPart.table_3_48`
`Core0.OgBranchPart.table_3_56`
`Core0.OgBranchPart.table_3_64`
`Core0.OgBranchPart.table_3_72`
`Core0.OgBranchPart.table_3_8`
`Core0.OgBranchPart.table_3_80`
`Core0.OgBranchPart.table_3_88`
`Core0.OgBranchPart.table_3_96`
`Core0.OgBranchPart.table_4_0`
`Core0.OgBranchPart.table_5_0`
`Core0.OgBranchPart.table_6_0`
`Core0.OgBranchPart.table_7_0`
`Core0.OgBranchPart.table_8_0`
`Core0.OgBranchPart.table_9_0`
`Core0.OgBranchPartBad.Contracts.evidence_eq`
`Core0.OgBranchPartBad.Contracts.g_eq`
`Core0.OgBranchPartBad.Contracts.request_eq`
`Core0.OgBranchPartBad.Contracts.verdict_type`
`Core0.OgBranchPartBad.code_0`
`Core0.OgBranchPartBad.code_22`
`Core0.OgBranchPartBad.code_44`
`Core0.OgBranchPartBad.table_0_0`
`Core0.OgBranchPartBad.table_0_8`
`Core0.OgBranchPartBad.table_1_0`
`Core0.OgBranchPartBad.table_1_8`
`Core0.OgBranchPartBad.table_2_0`
`Core0.OgBranchPartBad.table_3_0`
`Core0.OgBranchPartBad.table_4_0`
`Core0.OgBranchPartBad.table_5_0`
`Core0.OgBranchPartBad.table_6_0`
`Core0.OgBranchPartBad.table_7_0`
`Core0.OgBranchPartBad.table_8_0`
`Core0.OgBranchValue.Contracts.evidence_eq`
`Core0.OgBranchValue.Contracts.g_eq`
`Core0.OgBranchValue.Contracts.request_eq`
`Core0.OgBranchValue.Contracts.verdict_type`
`Core0.OgBranchValue.code_0`
`Core0.OgBranchValue.code_22`
`Core0.OgBranchValue.code_44`
`Core0.OgBranchValue.frame_0`
`Core0.OgBranchValue.frame_0_0`
`Core0.OgBranchValue.frame_0_10`
`Core0.OgBranchValue.frame_0_15`
`Core0.OgBranchValue.frame_0_5`
`Core0.OgBranchValue.frame_1`
`Core0.OgBranchValue.frame_1_0`
`Core0.OgBranchValue.frame_1_10`
`Core0.OgBranchValue.frame_1_5`
`Core0.OgBranchValue.frame_2`
`Core0.OgBranchValue.frame_2_0`
`Core0.OgBranchValue.frame_2_5`
`Core0.OgBranchValue.table_0_0`
`Core0.OgBranchValue.table_0_16`
`Core0.OgBranchValue.table_0_8`
`Core0.OgBranchValue.table_1_0`
`Core0.OgBranchValue.table_1_8`
`Core0.OgBranchValue.table_2_0`
`Core0.OgBranchValue.table_2_8`
`Core0.OgBranchValue.table_3_0`
`Core0.OgBranchValue.table_4_0`
`Core0.OgBranchValue.table_5_0`
`Core0.OgBranchValue.table_6_0`
`Core0.OgBranchValueBad.Contracts.evidence_eq`
`Core0.OgBranchValueBad.Contracts.g_eq`
`Core0.OgBranchValueBad.Contracts.request_eq`
`Core0.OgBranchValueBad.Contracts.verdict_type`
`Core0.OgBranchValueBad.code_0`
`Core0.OgBranchValueBad.code_22`
`Core0.OgBranchValueBad.table_0_0`
`Core0.OgBranchValueBad.table_1_0`
`Core0.OgBranchValueBad.table_1_8`
`Core0.OgBranchValueBad.table_2_0`
`Core0.OgBranchValueBad.table_3_0`
`Core0.OgBranchValueBad.table_4_0`
`Core0.OgBranchValueBad.table_5_0`
`Core0.OgBranchValueBad.table_6_0`
`Core0.OgBranchValueBad.table_7_0`
`Core0.OgBuiltLend.Contracts.evidence_eq`
`Core0.OgBuiltLend.Contracts.g_eq`
`Core0.OgBuiltLend.Contracts.request_eq`
`Core0.OgBuiltLend.Contracts.verdict_type`
`Core0.OgBuiltLend.code_0`
`Core0.OgBuiltLend.code_22`
`Core0.OgBuiltLend.code_44`
`Core0.OgBuiltLend.frame_2`
`Core0.OgBuiltLend.frame_2_0`
`Core0.OgBuiltLend.frame_2_10`
`Core0.OgBuiltLend.frame_2_5`
`Core0.OgBuiltLend.frame_4`
`Core0.OgBuiltLend.frame_4_0`
`Core0.OgBuiltLend.frame_4_10`
`Core0.OgBuiltLend.frame_4_15`
`Core0.OgBuiltLend.frame_4_20`
`Core0.OgBuiltLend.frame_4_25`
`Core0.OgBuiltLend.frame_4_30`
`Core0.OgBuiltLend.frame_4_5`
`Core0.OgBuiltLend.table_0_0`
`Core0.OgBuiltLend.table_10_0`
`Core0.OgBuiltLend.table_11_0`
`Core0.OgBuiltLend.table_1_0`
`Core0.OgBuiltLend.table_2_0`
`Core0.OgBuiltLend.table_2_8`
`Core0.OgBuiltLend.table_3_0`
`Core0.OgBuiltLend.table_4_0`
`Core0.OgBuiltLend.table_4_16`
`Core0.OgBuiltLend.table_4_24`
`Core0.OgBuiltLend.table_4_8`
`Core0.OgBuiltLend.table_5_0`
`Core0.OgBuiltLend.table_6_0`
`Core0.OgBuiltLend.table_7_0`
`Core0.OgBuiltLend.table_8_0`
`Core0.OgBuiltLend.table_9_0`
`Core0.OgBuiltLendBad.Contracts.evidence_eq`
`Core0.OgBuiltLendBad.Contracts.g_eq`
`Core0.OgBuiltLendBad.Contracts.request_eq`
`Core0.OgBuiltLendBad.Contracts.verdict_type`
`Core0.OgBuiltLendBad.code_0`
`Core0.OgBuiltLendBad.code_22`
`Core0.OgBuiltLendBad.table_0_0`
`Core0.OgBuiltLendBad.table_1_0`
`Core0.OgBuiltLendBad.table_2_0`
`Core0.OgBuiltLendBad.table_2_8`
`Core0.OgBuiltLendBad.table_3_0`
`Core0.OgBuiltLendBad.table_4_0`
`Core0.OgBuiltLendBad.table_5_0`
`Core0.OgBuiltLendBad.table_6_0`
`Core0.OgBuiltLendBad.table_7_0`
`Core0.OgBuiltTake.Contracts.evidence_eq`
`Core0.OgBuiltTake.Contracts.g_eq`
`Core0.OgBuiltTake.Contracts.request_eq`
`Core0.OgBuiltTake.Contracts.verdict_type`
`Core0.OgBuiltTake.code_0`
`Core0.OgBuiltTake.code_22`
`Core0.OgBuiltTake.code_44`
`Core0.OgBuiltTake.frame_0`
`Core0.OgBuiltTake.frame_0_0`
`Core0.OgBuiltTake.frame_0_10`
`Core0.OgBuiltTake.frame_0_5`
`Core0.OgBuiltTake.frame_2`
`Core0.OgBuiltTake.frame_2_0`
`Core0.OgBuiltTake.frame_2_10`
`Core0.OgBuiltTake.frame_2_15`
`Core0.OgBuiltTake.frame_2_20`
`Core0.OgBuiltTake.frame_2_25`
`Core0.OgBuiltTake.frame_2_5`
`Core0.OgBuiltTake.table_0_0`
`Core0.OgBuiltTake.table_0_8`
`Core0.OgBuiltTake.table_1_0`
`Core0.OgBuiltTake.table_2_0`
`Core0.OgBuiltTake.table_2_16`
`Core0.OgBuiltTake.table_2_24`
`Core0.OgBuiltTake.table_2_8`
`Core0.OgBuiltTake.table_3_0`
`Core0.OgBuiltTake.table_4_0`
`Core0.OgBuiltTake.table_5_0`
`Core0.OgBuiltTake.table_6_0`
`Core0.OgBuiltTake.table_7_0`
`Core0.OgBuiltTake.table_8_0`
`Core0.OgBuiltTake.table_9_0`
`Core0.OgBuiltTakeBad.Contracts.evidence_eq`
`Core0.OgBuiltTakeBad.Contracts.g_eq`
`Core0.OgBuiltTakeBad.Contracts.request_eq`
`Core0.OgBuiltTakeBad.Contracts.verdict_type`
`Core0.OgBuiltTakeBad.code_0`
`Core0.OgBuiltTakeBad.code_22`
`Core0.OgBuiltTakeBad.table_0_0`
`Core0.OgBuiltTakeBad.table_1_0`
`Core0.OgBuiltTakeBad.table_2_0`
`Core0.OgBuiltTakeBad.table_2_8`
`Core0.OgBuiltTakeBad.table_3_0`
`Core0.OgBuiltTakeBad.table_4_0`
`Core0.OgBuiltTakeMethod.Contracts.evidence_eq`
`Core0.OgBuiltTakeMethod.Contracts.g_eq`
`Core0.OgBuiltTakeMethod.Contracts.request_eq`
`Core0.OgBuiltTakeMethod.Contracts.verdict_type`
`Core0.OgBuiltTakeMethod.code_0`
`Core0.OgBuiltTakeMethod.code_22`
`Core0.OgBuiltTakeMethod.frame_1`
`Core0.OgBuiltTakeMethod.frame_1_0`
`Core0.OgBuiltTakeMethod.frame_1_10`
`Core0.OgBuiltTakeMethod.frame_1_15`
`Core0.OgBuiltTakeMethod.frame_1_5`
`Core0.OgBuiltTakeMethod.table_0_0`
`Core0.OgBuiltTakeMethod.table_1_0`
`Core0.OgBuiltTakeMethod.table_1_16`
`Core0.OgBuiltTakeMethod.table_1_8`
`Core0.OgBuiltTakeMethod.table_2_0`
`Core0.OgBuiltTakeMethod.table_3_0`
`Core0.OgBuiltTakeMethod.table_4_0`
`Core0.OgBuiltTakeMethod.table_5_0`
`Core0.OgBuiltTakeMethod.table_6_0`
`Core0.OgBuiltTakeMethodBad.Contracts.evidence_eq`
`Core0.OgBuiltTakeMethodBad.Contracts.g_eq`
`Core0.OgBuiltTakeMethodBad.Contracts.request_eq`
`Core0.OgBuiltTakeMethodBad.Contracts.verdict_type`
`Core0.OgBuiltTakeMethodBad.code_0`
`Core0.OgBuiltTakeMethodBad.code_22`
`Core0.OgBuiltTakeMethodBad.table_0_0`
`Core0.OgBuiltTakeMethodBad.table_1_0`
`Core0.OgBuiltTakeMethodBad.table_1_8`
`Core0.OgBuiltTakeMethodBad.table_2_0`
`Core0.OgBuiltTakeMethodBad.table_3_0`
`Core0.OgBuiltTakeMethodBad.table_4_0`
`Core0.OgBuiltTakeMethodBad.table_5_0`
`Core0.OgBuiltTakeMoved.Contracts.evidence_eq`
`Core0.OgBuiltTakeMoved.Contracts.g_eq`
`Core0.OgBuiltTakeMoved.Contracts.request_eq`
`Core0.OgBuiltTakeMoved.Contracts.verdict_type`
`Core0.OgBuiltTakeMoved.code_0`
`Core0.OgBuiltTakeMoved.table_0_0`
`Core0.OgBuiltTakeMoved.table_0_8`
`Core0.OgBuiltTakeMoved.table_1_0`
`Core0.OgBuiltTakeMoved.table_2_0`
`Core0.OgBuiltinTemp.Contracts.evidence_eq`
`Core0.OgBuiltinTemp.Contracts.g_eq`
`Core0.OgBuiltinTemp.Contracts.request_eq`
`Core0.OgBuiltinTemp.Contracts.verdict_type`
`Core0.OgBuiltinTemp.code_0`
`Core0.OgBuiltinTemp.code_22`
`Core0.OgBuiltinTemp.code_44`
`Core0.OgBuiltinTemp.code_66`
`Core0.OgBuiltinTemp.code_88`
`Core0.OgBuiltinTemp.frame_0`
`Core0.OgBuiltinTemp.frame_0_0`
`Core0.OgBuiltinTemp.frame_0_5`
`Core0.OgBuiltinTemp.frame_1`
`Core0.OgBuiltinTemp.frame_1_0`
`Core0.OgBuiltinTemp.frame_1_10`
`Core0.OgBuiltinTemp.frame_1_15`
`Core0.OgBuiltinTemp.frame_1_20`
`Core0.OgBuiltinTemp.frame_1_25`
`Core0.OgBuiltinTemp.frame_1_5`
`Core0.OgBuiltinTemp.frame_2`
`Core0.OgBuiltinTemp.frame_2_0`
`Core0.OgBuiltinTemp.frame_2_5`
`Core0.OgBuiltinTemp.frame_4`
`Core0.OgBuiltinTemp.frame_4_0`
`Core0.OgBuiltinTemp.frame_4_10`
`Core0.OgBuiltinTemp.frame_4_15`
`Core0.OgBuiltinTemp.frame_4_20`
`Core0.OgBuiltinTemp.frame_4_25`
`Core0.OgBuiltinTemp.frame_4_30`
`Core0.OgBuiltinTemp.frame_4_5`
`Core0.OgBuiltinTemp.function_0`
`Core0.OgBuiltinTemp.function_1`
`Core0.OgBuiltinTemp.function_10`
`Core0.OgBuiltinTemp.function_11`
`Core0.OgBuiltinTemp.function_2`
`Core0.OgBuiltinTemp.function_3`
`Core0.OgBuiltinTemp.function_4`
`Core0.OgBuiltinTemp.function_5`
`Core0.OgBuiltinTemp.function_6`
`Core0.OgBuiltinTemp.function_7`
`Core0.OgBuiltinTemp.function_8`
`Core0.OgBuiltinTemp.function_9`
`Core0.OgBuiltinTemp.table_0_0`
`Core0.OgBuiltinTemp.table_10_0`
`Core0.OgBuiltinTemp.table_11_0`
`Core0.OgBuiltinTemp.table_1_0`
`Core0.OgBuiltinTemp.table_1_16`
`Core0.OgBuiltinTemp.table_1_24`
`Core0.OgBuiltinTemp.table_1_8`
`Core0.OgBuiltinTemp.table_2_0`
`Core0.OgBuiltinTemp.table_2_8`
`Core0.OgBuiltinTemp.table_3_0`
`Core0.OgBuiltinTemp.table_4_0`
`Core0.OgBuiltinTemp.table_4_16`
`Core0.OgBuiltinTemp.table_4_24`
`Core0.OgBuiltinTemp.table_4_32`
`Core0.OgBuiltinTemp.table_4_8`
`Core0.OgBuiltinTemp.table_5_0`
`Core0.OgBuiltinTemp.table_6_0`
`Core0.OgBuiltinTemp.table_7_0`
`Core0.OgBuiltinTemp.table_8_0`
`Core0.OgBuiltinTemp.table_9_0`
`Core0.OgBuiltinTempBad.Contracts.evidence_eq`
`Core0.OgBuiltinTempBad.Contracts.g_eq`
`Core0.OgBuiltinTempBad.Contracts.request_eq`
`Core0.OgBuiltinTempBad.Contracts.verdict_type`
`Core0.OgBuiltinTempBad.code_0`
`Core0.OgBuiltinTempBad.code_22`
`Core0.OgBuiltinTempBad.table_0_0`
`Core0.OgBuiltinTempBad.table_0_8`
`Core0.OgBuiltinTempBad.table_1_0`
`Core0.OgBuiltinTempBad.table_1_8`
`Core0.OgBuiltinTempBad.table_2_0`
`Core0.OgBuiltinTempBad.table_3_0`
`Core0.OgBuiltinTempBad.table_4_0`
`Core0.OgBuiltinTempBad.table_5_0`
`Core0.OgBuiltinTempBad.table_6_0`
`Core0.OgCallView.Contracts.evidence_eq`
`Core0.OgCallView.Contracts.g_eq`
`Core0.OgCallView.Contracts.request_eq`
`Core0.OgCallView.Contracts.verdict_type`
`Core0.OgCallView.code_0`
`Core0.OgCallView.code_22`
`Core0.OgCallView.code_44`
`Core0.OgCallView.frame_2`
`Core0.OgCallView.frame_2_0`
`Core0.OgCallView.frame_2_10`
`Core0.OgCallView.frame_2_15`
`Core0.OgCallView.frame_2_5`
`Core0.OgCallView.frame_3`
`Core0.OgCallView.frame_3_0`
`Core0.OgCallView.frame_3_10`
`Core0.OgCallView.frame_3_15`
`Core0.OgCallView.frame_3_20`
`Core0.OgCallView.frame_3_25`
`Core0.OgCallView.frame_3_5`
`Core0.OgCallView.table_0_0`
`Core0.OgCallView.table_10_0`
`Core0.OgCallView.table_1_0`
`Core0.OgCallView.table_2_0`
`Core0.OgCallView.table_2_16`
`Core0.OgCallView.table_2_8`
`Core0.OgCallView.table_3_0`
`Core0.OgCallView.table_3_16`
`Core0.OgCallView.table_3_24`
`Core0.OgCallView.table_3_8`
`Core0.OgCallView.table_4_0`
`Core0.OgCallView.table_5_0`
`Core0.OgCallView.table_6_0`
`Core0.OgCallView.table_7_0`
`Core0.OgCallView.table_8_0`
`Core0.OgCallView.table_9_0`
`Core0.OgCallViewBad.Contracts.evidence_eq`
`Core0.OgCallViewBad.Contracts.g_eq`
`Core0.OgCallViewBad.Contracts.request_eq`
`Core0.OgCallViewBad.Contracts.verdict_type`
`Core0.OgCallViewBad.code_0`
`Core0.OgCallViewBad.code_22`
`Core0.OgCallViewBad.table_0_0`
`Core0.OgCallViewBad.table_1_0`
`Core0.OgCallViewBad.table_2_0`
`Core0.OgCallViewBad.table_2_16`
`Core0.OgCallViewBad.table_2_8`
`Core0.OgCallViewBad.table_3_0`
`Core0.OgCallViewBad.table_4_0`
`Core0.OgCallViewBad.table_5_0`
`Core0.OgCallViewHoldBad.Contracts.evidence_eq`
`Core0.OgCallViewHoldBad.Contracts.g_eq`
`Core0.OgCallViewHoldBad.Contracts.request_eq`
`Core0.OgCallViewHoldBad.Contracts.verdict_type`
`Core0.OgCallViewHoldBad.code_0`
`Core0.OgCallViewHoldBad.code_22`
`Core0.OgCallViewHoldBad.code_44`
`Core0.OgCallViewHoldBad.table_0_0`
`Core0.OgCallViewHoldBad.table_1_0`
`Core0.OgCallViewHoldBad.table_2_0`
`Core0.OgCallViewHoldBad.table_2_8`
`Core0.OgCallViewHoldBad.table_3_0`
`Core0.OgCallViewHoldBad.table_3_8`
`Core0.OgCallViewHoldBad.table_4_0`
`Core0.OgCallViewHoldBad.table_5_0`
`Core0.OgCallViewHoldBad.table_6_0`
`Core0.OgCallViewHoldBad.table_7_0`
`Core0.OgCallViewHoldBad.table_8_0`
`Core0.OgCallViewTwo.Contracts.evidence_eq`
`Core0.OgCallViewTwo.Contracts.g_eq`
`Core0.OgCallViewTwo.Contracts.request_eq`
`Core0.OgCallViewTwo.Contracts.verdict_type`
`Core0.OgCallViewTwo.code_0`
`Core0.OgCallViewTwo.code_22`
`Core0.OgCallViewTwo.frame_2`
`Core0.OgCallViewTwo.frame_2_0`
`Core0.OgCallViewTwo.frame_2_5`
`Core0.OgCallViewTwo.frame_3`
`Core0.OgCallViewTwo.frame_3_0`
`Core0.OgCallViewTwo.frame_3_5`
`Core0.OgCallViewTwo.frame_4`
`Core0.OgCallViewTwo.frame_4_0`
`Core0.OgCallViewTwo.frame_4_10`
`Core0.OgCallViewTwo.frame_4_5`
`Core0.OgCallViewTwo.table_0_0`
`Core0.OgCallViewTwo.table_1_0`
`Core0.OgCallViewTwo.table_2_0`
`Core0.OgCallViewTwo.table_2_8`
`Core0.OgCallViewTwo.table_3_0`
`Core0.OgCallViewTwo.table_3_8`
`Core0.OgCallViewTwo.table_4_0`
`Core0.OgCallViewTwo.table_4_8`
`Core0.OgCallViewTwo.table_5_0`
`Core0.OgCallViewTwo.table_6_0`
`Core0.OgCallViewTwo.table_7_0`
`Core0.OgCallViewTwo.table_8_0`
`Core0.OgCallViewTwo.table_9_0`
`Core0.OgClosureField.Contracts.evidence_eq`
`Core0.OgClosureField.Contracts.g_eq`
`Core0.OgClosureField.Contracts.request_eq`
`Core0.OgClosureField.Contracts.verdict_type`
`Core0.OgClosureField.code_0`
`Core0.OgClosureField.code_22`
`Core0.OgClosureField.table_0_0`
`Core0.OgClosureField.table_1_0`
`Core0.OgClosureField.table_2_0`
`Core0.OgClosureField.table_3_0`
`Core0.OgClosureLoop.Contracts.evidence_eq`
`Core0.OgClosureLoop.Contracts.g_eq`
`Core0.OgClosureLoop.Contracts.request_eq`
`Core0.OgClosureLoop.Contracts.verdict_type`
`Core0.OgClosureLoop.code_0`
`Core0.OgClosureLoop.code_22`
`Core0.OgClosureLoop.frame_0`
`Core0.OgClosureLoop.frame_0_0`
`Core0.OgClosureLoop.frame_0_10`
`Core0.OgClosureLoop.frame_0_15`
`Core0.OgClosureLoop.frame_0_20`
`Core0.OgClosureLoop.frame_0_5`
`Core0.OgClosureLoop.table_0_0`
`Core0.OgClosureLoop.table_0_16`
`Core0.OgClosureLoop.table_0_8`
`Core0.OgClosureLoop.table_1_0`
`Core0.OgClosureLoop.table_2_0`
`Core0.OgClosureLoop.table_3_0`
`Core0.OgClosureLoopBad.Emitted.Contracts.evidence_eq`
`Core0.OgClosureLoopBad.Emitted.Contracts.g_eq`
`Core0.OgClosureLoopBad.Emitted.Contracts.request_eq`
`Core0.OgClosureLoopBad.Emitted.Contracts.verdict_type`
`Core0.OgClosureLoopBad.Emitted.code_0`
`Core0.OgClosureLoopBad.Emitted.table_0_0`
`Core0.OgClosureLoopBad.Emitted.table_0_8`
`Core0.OgClosureLoopBad.Emitted.table_1_0`
`Core0.OgClosureLoopBad.Emitted.table_2_0`
`Core0.OgClosureLoopBad.Emitted.table_3_0`
`Core0.OgClosureLoopBad.Emitted.table_4_0`
`Core0.OgComputedIndex.Contracts.evidence_eq`
`Core0.OgComputedIndex.Contracts.g_eq`
`Core0.OgComputedIndex.Contracts.request_eq`
`Core0.OgComputedIndex.Contracts.verdict_type`
`Core0.OgComputedIndex.code_0`
`Core0.OgComputedIndex.code_22`
`Core0.OgComputedIndex.frame_0`
`Core0.OgComputedIndex.frame_0_0`
`Core0.OgComputedIndex.frame_0_10`
`Core0.OgComputedIndex.frame_0_15`
`Core0.OgComputedIndex.frame_0_20`
`Core0.OgComputedIndex.frame_0_25`
`Core0.OgComputedIndex.frame_0_5`
`Core0.OgComputedIndex.table_0_0`
`Core0.OgComputedIndex.table_0_16`
`Core0.OgComputedIndex.table_0_24`
`Core0.OgComputedIndex.table_0_8`
`Core0.OgComputedIndex.table_1_0`
`Core0.OgComputedIndex.table_2_0`
`Core0.OgComputedIndex.table_3_0`
`Core0.OgComputedIndexBad.Contracts.evidence_eq`
`Core0.OgComputedIndexBad.Contracts.g_eq`
`Core0.OgComputedIndexBad.Contracts.request_eq`
`Core0.OgComputedIndexBad.Contracts.verdict_type`
`Core0.OgComputedIndexBad.code_0`
`Core0.OgComputedIndexBad.table_0_0`
`Core0.OgComputedIndexBad.table_0_8`
`Core0.OgComputedIndexBad.table_1_0`
`Core0.OgComputedIndexBad.table_2_0`
`Core0.OgComputedIndexBad.table_3_0`
`Core0.OgContinue.Contracts.evidence_eq`
`Core0.OgContinue.Contracts.g_eq`
`Core0.OgContinue.Contracts.request_eq`
`Core0.OgContinue.Contracts.verdict_type`
`Core0.OgContinue.code_0`
`Core0.OgContinue.code_22`
`Core0.OgContinue.code_44`
`Core0.OgContinue.code_66`
`Core0.OgContinue.code_88`
`Core0.OgContinue.frame_0`
`Core0.OgContinue.frame_0_0`
`Core0.OgContinue.frame_0_10`
`Core0.OgContinue.frame_0_15`
`Core0.OgContinue.frame_0_20`
`Core0.OgContinue.frame_0_25`
`Core0.OgContinue.frame_0_30`
`Core0.OgContinue.frame_0_35`
`Core0.OgContinue.frame_0_40`
`Core0.OgContinue.frame_0_45`
`Core0.OgContinue.frame_0_5`
`Core0.OgContinue.frame_0_50`
`Core0.OgContinue.frame_0_55`
`Core0.OgContinue.frame_0_60`
`Core0.OgContinue.frame_0_65`
`Core0.OgContinue.frame_0_70`
`Core0.OgContinue.frame_2`
`Core0.OgContinue.frame_2_0`
`Core0.OgContinue.frame_2_10`
`Core0.OgContinue.frame_2_5`
`Core0.OgContinue.function_0`
`Core0.OgContinue.function_1`
`Core0.OgContinue.function_2`
`Core0.OgContinue.function_3`
`Core0.OgContinue.function_4`
`Core0.OgContinue.function_5`
`Core0.OgContinue.function_6`
`Core0.OgContinue.function_7`
`Core0.OgContinue.table_0_0`
`Core0.OgContinue.table_0_16`
`Core0.OgContinue.table_0_24`
`Core0.OgContinue.table_0_32`
`Core0.OgContinue.table_0_40`
`Core0.OgContinue.table_0_48`
`Core0.OgContinue.table_0_56`
`Core0.OgContinue.table_0_64`
`Core0.OgContinue.table_0_72`
`Core0.OgContinue.table_0_8`
`Core0.OgContinue.table_1_0`
`Core0.OgContinue.table_2_0`
`Core0.OgContinue.table_2_8`
`Core0.OgContinue.table_3_0`
`Core0.OgContinue.table_4_0`
`Core0.OgContinue.table_5_0`
`Core0.OgContinue.table_6_0`
`Core0.OgContinue.table_7_0`
`Core0.OgContinueBad.Contracts.evidence_eq`
`Core0.OgContinueBad.Contracts.g_eq`
`Core0.OgContinueBad.Contracts.request_eq`
`Core0.OgContinueBad.Contracts.verdict_type`
`Core0.OgContinueBad.code_0`
`Core0.OgContinueBad.code_22`
`Core0.OgContinueBad.table_0_0`
`Core0.OgContinueBad.table_0_16`
`Core0.OgContinueBad.table_0_24`
`Core0.OgContinueBad.table_0_32`
`Core0.OgContinueBad.table_0_8`
`Core0.OgContinueBad.table_1_0`
`Core0.OgContinueBad.table_2_0`
`Core0.OgContinueBad.table_3_0`
`Core0.OgCopyArrayBad.Contracts.evidence_eq`
`Core0.OgCopyArrayBad.Contracts.g_eq`
`Core0.OgCopyArrayBad.Contracts.request_eq`
`Core0.OgCopyArrayBad.Contracts.verdict_type`
`Core0.OgCopyArrayBad.code_0`
`Core0.OgCopyArrayBad.code_22`
`Core0.OgCopyArrayBad.table_0_0`
`Core0.OgCopyArrayBad.table_1_0`
`Core0.OgCopyArrayBad.table_2_0`
`Core0.OgCopyArrayBad.table_3_0`
`Core0.OgCopyArrayBad.table_4_0`
`Core0.OgCopyLend.Contracts.evidence_eq`
`Core0.OgCopyLend.Contracts.g_eq`
`Core0.OgCopyLend.Contracts.request_eq`
`Core0.OgCopyLend.Contracts.verdict_type`
`Core0.OgCopyLend.code_0`
`Core0.OgCopyLend.code_22`
`Core0.OgCopyLend.frame_0`
`Core0.OgCopyLend.frame_0_0`
`Core0.OgCopyLend.frame_0_10`
`Core0.OgCopyLend.frame_0_5`
`Core0.OgCopyLend.frame_2`
`Core0.OgCopyLend.frame_2_0`
`Core0.OgCopyLend.frame_2_10`
`Core0.OgCopyLend.frame_2_15`
`Core0.OgCopyLend.frame_2_5`
`Core0.OgCopyLend.table_0_0`
`Core0.OgCopyLend.table_0_8`
`Core0.OgCopyLend.table_1_0`
`Core0.OgCopyLend.table_2_0`
`Core0.OgCopyLend.table_2_16`
`Core0.OgCopyLend.table_2_8`
`Core0.OgCopyLend.table_3_0`
`Core0.OgCopyLend.table_4_0`
`Core0.OgCopyLend.table_5_0`
`Core0.OgCopyLend.table_6_0`
`Core0.OgCopyLendBad.Contracts.evidence_eq`
`Core0.OgCopyLendBad.Contracts.g_eq`
`Core0.OgCopyLendBad.Contracts.request_eq`
`Core0.OgCopyLendBad.Contracts.verdict_type`
`Core0.OgCopyLendBad.code_0`
`Core0.OgCopyLendBad.code_22`
`Core0.OgCopyLendBad.table_0_0`
`Core0.OgCopyLendBad.table_1_0`
`Core0.OgCopyLendBad.table_2_0`
`Core0.OgCopyLendBad.table_2_8`
`Core0.OgCopyLendBad.table_3_0`
`Core0.OgCopyLendBad.table_4_0`
`Core0.OgCopyLendBad.table_5_0`
`Core0.OgCopyLendBad.table_6_0`
`Core0.OgCopyLendBad.table_7_0`
`Core0.OgCopyParts.Contracts.evidence_eq`
`Core0.OgCopyParts.Contracts.g_eq`
`Core0.OgCopyParts.Contracts.request_eq`
`Core0.OgCopyParts.Contracts.verdict_type`
`Core0.OgCopyParts.code_0`
`Core0.OgCopyParts.code_22`
`Core0.OgCopyParts.frame_0`
`Core0.OgCopyParts.frame_0_0`
`Core0.OgCopyParts.frame_0_10`
`Core0.OgCopyParts.frame_0_5`
`Core0.OgCopyParts.frame_1`
`Core0.OgCopyParts.frame_1_0`
`Core0.OgCopyParts.frame_1_10`
`Core0.OgCopyParts.frame_1_15`
`Core0.OgCopyParts.frame_1_5`
`Core0.OgCopyParts.table_0_0`
`Core0.OgCopyParts.table_0_8`
`Core0.OgCopyParts.table_1_0`
`Core0.OgCopyParts.table_1_8`
`Core0.OgCopyParts.table_2_0`
`Core0.OgCopyParts.table_3_0`
`Core0.OgCopyParts.table_4_0`
`Core0.OgCopyPartsBad.Contracts.evidence_eq`
`Core0.OgCopyPartsBad.Contracts.g_eq`
`Core0.OgCopyPartsBad.Contracts.request_eq`
`Core0.OgCopyPartsBad.Contracts.verdict_type`
`Core0.OgCopyPartsBad.code_0`
`Core0.OgCopyPartsBad.table_0_0`
`Core0.OgCopyPartsBad.table_1_0`
`Core0.OgCopyPartsBad.table_2_0`
`Core0.OgCopySelf.Contracts.evidence_eq`
`Core0.OgCopySelf.Contracts.g_eq`
`Core0.OgCopySelf.Contracts.request_eq`
`Core0.OgCopySelf.Contracts.verdict_type`
`Core0.OgCopySelf.code_0`
`Core0.OgCopySelf.table_0_0`
`Core0.OgCopySelf.table_1_0`
`Core0.OgCopyTake.Contracts.evidence_eq`
`Core0.OgCopyTake.Contracts.g_eq`
`Core0.OgCopyTake.Contracts.request_eq`
`Core0.OgCopyTake.Contracts.verdict_type`
`Core0.OgCopyTake.code_0`
`Core0.OgCopyTake.code_22`
`Core0.OgCopyTake.code_44`
`Core0.OgCopyTake.code_66`
`Core0.OgCopyTake.frame_0`
`Core0.OgCopyTake.frame_0_0`
`Core0.OgCopyTake.frame_0_10`
`Core0.OgCopyTake.frame_0_15`
`Core0.OgCopyTake.frame_0_20`
`Core0.OgCopyTake.frame_0_5`
`Core0.OgCopyTake.frame_2`
`Core0.OgCopyTake.frame_2_0`
`Core0.OgCopyTake.frame_2_10`
`Core0.OgCopyTake.frame_2_15`
`Core0.OgCopyTake.frame_2_20`
`Core0.OgCopyTake.frame_2_25`
`Core0.OgCopyTake.frame_2_30`
`Core0.OgCopyTake.frame_2_35`
`Core0.OgCopyTake.frame_2_40`
`Core0.OgCopyTake.frame_2_5`
`Core0.OgCopyTake.function_0`
`Core0.OgCopyTake.function_1`
`Core0.OgCopyTake.function_2`
`Core0.OgCopyTake.function_3`
`Core0.OgCopyTake.function_4`
`Core0.OgCopyTake.function_5`
`Core0.OgCopyTake.function_6`
`Core0.OgCopyTake.function_7`
`Core0.OgCopyTake.function_8`
`Core0.OgCopyTake.table_0_0`
`Core0.OgCopyTake.table_0_16`
`Core0.OgCopyTake.table_0_8`
`Core0.OgCopyTake.table_1_0`
`Core0.OgCopyTake.table_2_0`
`Core0.OgCopyTake.table_2_16`
`Core0.OgCopyTake.table_2_24`
`Core0.OgCopyTake.table_2_32`
`Core0.OgCopyTake.table_2_40`
`Core0.OgCopyTake.table_2_8`
`Core0.OgCopyTake.table_3_0`
`Core0.OgCopyTake.table_4_0`
`Core0.OgCopyTake.table_5_0`
`Core0.OgCopyTake.table_6_0`
`Core0.OgCopyTake.table_7_0`
`Core0.OgCopyTake.table_8_0`
`Core0.OgCopyTakeBad.Contracts.evidence_eq`
`Core0.OgCopyTakeBad.Contracts.g_eq`
`Core0.OgCopyTakeBad.Contracts.request_eq`
`Core0.OgCopyTakeBad.Contracts.verdict_type`
`Core0.OgCopyTakeBad.code_0`
`Core0.OgCopyTakeBad.code_22`
`Core0.OgCopyTakeBad.table_0_0`
`Core0.OgCopyTakeBad.table_1_0`
`Core0.OgCopyTakeBad.table_2_0`
`Core0.OgCopyTakeBad.table_3_0`
`Core0.OgCopyUnitBad.Contracts.evidence_eq`
`Core0.OgCopyUnitBad.Contracts.g_eq`
`Core0.OgCopyUnitBad.Contracts.request_eq`
`Core0.OgCopyUnitBad.Contracts.verdict_type`
`Core0.OgCopyUnitBad.code_0`
`Core0.OgCopyUnitBad.code_22`
`Core0.OgCopyUnitBad.table_0_0`
`Core0.OgCopyUnitBad.table_1_0`
`Core0.OgCopyUnitBad.table_2_0`
`Core0.OgCopyUnits.Contracts.evidence_eq`
`Core0.OgCopyUnits.Contracts.g_eq`
`Core0.OgCopyUnits.Contracts.request_eq`
`Core0.OgCopyUnits.Contracts.verdict_type`
`Core0.OgCopyUnits.code_0`
`Core0.OgCopyUnits.table_0_0`
`Core0.OgCopyUnits.table_1_0`
`Core0.OgCopyViewBad.Contracts.evidence_eq`
`Core0.OgCopyViewBad.Contracts.g_eq`
`Core0.OgCopyViewBad.Contracts.request_eq`
`Core0.OgCopyViewBad.Contracts.verdict_type`
`Core0.OgCopyViewBad.code_0`
`Core0.OgCopyViewBad.table_0_0`
`Core0.OgCopyViewBad.table_1_0`
`Core0.OgCopyViewBad.table_2_0`
`Core0.OgCopyViewBad.table_3_0`
`Core0.OgDeferWriteBad.Contracts.evidence_eq`
`Core0.OgDeferWriteBad.Contracts.g_eq`
`Core0.OgDeferWriteBad.Contracts.request_eq`
`Core0.OgDeferWriteBad.Contracts.verdict_type`
`Core0.OgDeferWriteBad.code_0`
`Core0.OgDeferWriteBad.code_22`
`Core0.OgDeferWriteBad.table_0_0`
`Core0.OgDeferWriteBad.table_1_0`
`Core0.OgDeferWriteBad.table_1_16`
`Core0.OgDeferWriteBad.table_1_24`
`Core0.OgDeferWriteBad.table_1_32`
`Core0.OgDeferWriteBad.table_1_8`
`Core0.OgDeferWriteBad.table_2_0`
`Core0.OgDeferWriteBad.table_3_0`
`Core0.OgDeferWriteBad.table_4_0`
`Core0.OgDeferWriteBad.table_5_0`
`Core0.OgDeferWriteBad.table_6_0`
`Core0.OgDestructure.Contracts.evidence_eq`
`Core0.OgDestructure.Contracts.g_eq`
`Core0.OgDestructure.Contracts.request_eq`
`Core0.OgDestructure.Contracts.verdict_type`
`Core0.OgDestructure.code_0`
`Core0.OgDestructure.code_22`
`Core0.OgDestructure.code_44`
`Core0.OgDestructure.frame_1`
`Core0.OgDestructure.frame_1_0`
`Core0.OgDestructure.frame_1_10`
`Core0.OgDestructure.frame_1_15`
`Core0.OgDestructure.frame_1_5`
`Core0.OgDestructure.frame_2`
`Core0.OgDestructure.frame_2_0`
`Core0.OgDestructure.frame_2_5`
`Core0.OgDestructure.frame_3`
`Core0.OgDestructure.frame_3_0`
`Core0.OgDestructure.frame_3_10`
`Core0.OgDestructure.frame_3_15`
`Core0.OgDestructure.frame_3_20`
`Core0.OgDestructure.frame_3_5`
`Core0.OgDestructure.table_0_0`
`Core0.OgDestructure.table_1_0`
`Core0.OgDestructure.table_1_8`
`Core0.OgDestructure.table_2_0`
`Core0.OgDestructure.table_2_8`
`Core0.OgDestructure.table_3_0`
`Core0.OgDestructure.table_3_16`
`Core0.OgDestructure.table_3_8`
`Core0.OgDestructure.table_4_0`
`Core0.OgDestructure.table_5_0`
`Core0.OgDestructure.table_6_0`
`Core0.OgDestructure.table_7_0`
`Core0.OgDestructure.table_8_0`
`Core0.OgDestructure.table_9_0`
`Core0.OgDestructureBad.Contracts.evidence_eq`
`Core0.OgDestructureBad.Contracts.g_eq`
`Core0.OgDestructureBad.Contracts.request_eq`
`Core0.OgDestructureBad.Contracts.verdict_type`
`Core0.OgDestructureBad.code_0`
`Core0.OgDestructureBad.table_0_0`
`Core0.OgDestructureBad.table_0_8`
`Core0.OgDestructureBad.table_1_0`
`Core0.OgElementArg.Contracts.evidence_eq`
`Core0.OgElementArg.Contracts.g_eq`
`Core0.OgElementArg.Contracts.request_eq`
`Core0.OgElementArg.Contracts.verdict_type`
`Core0.OgElementArg.code_0`
`Core0.OgElementArg.code_22`
`Core0.OgElementArg.code_44`
`Core0.OgElementArg.frame_2`
`Core0.OgElementArg.frame_2_0`
`Core0.OgElementArg.frame_2_10`
`Core0.OgElementArg.frame_2_15`
`Core0.OgElementArg.frame_2_5`
`Core0.OgElementArg.frame_3`
`Core0.OgElementArg.frame_3_0`
`Core0.OgElementArg.frame_3_10`
`Core0.OgElementArg.frame_3_15`
`Core0.OgElementArg.frame_3_20`
`Core0.OgElementArg.frame_3_5`
`Core0.OgElementArg.table_0_0`
`Core0.OgElementArg.table_10_0`
`Core0.OgElementArg.table_1_0`
`Core0.OgElementArg.table_2_0`
`Core0.OgElementArg.table_2_16`
`Core0.OgElementArg.table_2_8`
`Core0.OgElementArg.table_3_0`
`Core0.OgElementArg.table_3_16`
`Core0.OgElementArg.table_3_8`
`Core0.OgElementArg.table_4_0`
`Core0.OgElementArg.table_5_0`
`Core0.OgElementArg.table_6_0`
`Core0.OgElementArg.table_7_0`
`Core0.OgElementArg.table_8_0`
`Core0.OgElementArg.table_9_0`
`Core0.OgElementArgBad.Contracts.evidence_eq`
`Core0.OgElementArgBad.Contracts.g_eq`
`Core0.OgElementArgBad.Contracts.request_eq`
`Core0.OgElementArgBad.Contracts.verdict_type`
`Core0.OgElementArgBad.code_0`
`Core0.OgElementArgBad.code_22`
`Core0.OgElementArgBad.table_0_0`
`Core0.OgElementArgBad.table_1_0`
`Core0.OgElementArgBad.table_1_8`
`Core0.OgElementArgBad.table_2_0`
`Core0.OgElementArgBad.table_3_0`
`Core0.OgElementArgBad.table_4_0`
`Core0.OgElementArgBad.table_5_0`
`Core0.OgElementBind.Contracts.evidence_eq`
`Core0.OgElementBind.Contracts.g_eq`
`Core0.OgElementBind.Contracts.request_eq`
`Core0.OgElementBind.Contracts.verdict_type`
`Core0.OgElementBind.code_0`
`Core0.OgElementBind.code_22`
`Core0.OgElementBind.code_44`
`Core0.OgElementBind.code_66`
`Core0.OgElementBind.frame_0`
`Core0.OgElementBind.frame_0_0`
`Core0.OgElementBind.frame_0_10`
`Core0.OgElementBind.frame_0_15`
`Core0.OgElementBind.frame_0_20`
`Core0.OgElementBind.frame_0_5`
`Core0.OgElementBind.frame_1`
`Core0.OgElementBind.frame_1_0`
`Core0.OgElementBind.frame_1_10`
`Core0.OgElementBind.frame_1_15`
`Core0.OgElementBind.frame_1_5`
`Core0.OgElementBind.frame_2`
`Core0.OgElementBind.frame_2_0`
`Core0.OgElementBind.frame_2_10`
`Core0.OgElementBind.frame_2_15`
`Core0.OgElementBind.frame_2_20`
`Core0.OgElementBind.frame_2_5`
`Core0.OgElementBind.table_0_0`
`Core0.OgElementBind.table_0_16`
`Core0.OgElementBind.table_0_8`
`Core0.OgElementBind.table_1_0`
`Core0.OgElementBind.table_1_8`
`Core0.OgElementBind.table_2_0`
`Core0.OgElementBind.table_2_16`
`Core0.OgElementBind.table_2_8`
`Core0.OgElementBind.table_3_0`
`Core0.OgElementBind.table_4_0`
`Core0.OgElementBind.table_5_0`
`Core0.OgElementBind.table_6_0`
`Core0.OgElementBind.table_7_0`
`Core0.OgElementBind.table_8_0`
`Core0.OgElementBind.table_9_0`
`Core0.OgElementBindBad.Contracts.evidence_eq`
`Core0.OgElementBindBad.Contracts.g_eq`
`Core0.OgElementBindBad.Contracts.request_eq`
`Core0.OgElementBindBad.Contracts.verdict_type`
`Core0.OgElementBindBad.code_0`
`Core0.OgElementBindBad.code_22`
`Core0.OgElementBindBad.table_0_0`
`Core0.OgElementBindBad.table_1_0`
`Core0.OgElementBindBad.table_2_0`
`Core0.OgElementBindBad.table_3_0`
`Core0.OgElementBindBad.table_4_0`
`Core0.OgElementBindBad.table_5_0`
`Core0.OgElementBindBad.table_6_0`
`Core0.OgElementBindBad.table_7_0`
`Core0.OgElementBuiltin.Contracts.evidence_eq`
`Core0.OgElementBuiltin.Contracts.g_eq`
`Core0.OgElementBuiltin.Contracts.request_eq`
`Core0.OgElementBuiltin.Contracts.verdict_type`
`Core0.OgElementBuiltin.code_0`
`Core0.OgElementBuiltin.code_22`
`Core0.OgElementBuiltin.frame_1`
`Core0.OgElementBuiltin.frame_1_0`
`Core0.OgElementBuiltin.frame_1_10`
`Core0.OgElementBuiltin.frame_1_15`
`Core0.OgElementBuiltin.frame_1_20`
`Core0.OgElementBuiltin.frame_1_25`
`Core0.OgElementBuiltin.frame_1_5`
`Core0.OgElementBuiltin.table_0_0`
`Core0.OgElementBuiltin.table_1_0`
`Core0.OgElementBuiltin.table_1_16`
`Core0.OgElementBuiltin.table_1_24`
`Core0.OgElementBuiltin.table_1_8`
`Core0.OgElementBuiltin.table_2_0`
`Core0.OgElementBuiltin.table_3_0`
`Core0.OgElementBuiltin.table_4_0`
`Core0.OgElementBuiltin.table_5_0`
`Core0.OgElementBuiltin.table_6_0`
`Core0.OgElementBuiltinBad.Contracts.evidence_eq`
`Core0.OgElementBuiltinBad.Contracts.g_eq`
`Core0.OgElementBuiltinBad.Contracts.request_eq`
`Core0.OgElementBuiltinBad.Contracts.verdict_type`
`Core0.OgElementBuiltinBad.code_0`
`Core0.OgElementBuiltinBad.code_22`
`Core0.OgElementBuiltinBad.table_0_0`
`Core0.OgElementBuiltinBad.table_0_16`
`Core0.OgElementBuiltinBad.table_0_8`
`Core0.OgElementBuiltinBad.table_1_0`
`Core0.OgElementBuiltinBad.table_2_0`
`Core0.OgElementBuiltinBad.table_3_0`
`Core0.OgElementBuiltinBad.table_4_0`
`Core0.OgElementBuiltinBad.table_5_0`
`Core0.OgElementBuiltinBad.table_6_0`
`Core0.OgElementLend.Contracts.evidence_eq`
`Core0.OgElementLend.Contracts.g_eq`
`Core0.OgElementLend.Contracts.request_eq`
`Core0.OgElementLend.Contracts.verdict_type`
`Core0.OgElementLend.code_0`
`Core0.OgElementLend.code_22`
`Core0.OgElementLend.code_44`
`Core0.OgElementLend.code_66`
`Core0.OgElementLend.frame_1`
`Core0.OgElementLend.frame_1_0`
`Core0.OgElementLend.frame_1_10`
`Core0.OgElementLend.frame_1_15`
`Core0.OgElementLend.frame_1_5`
`Core0.OgElementLend.frame_2`
`Core0.OgElementLend.frame_2_0`
`Core0.OgElementLend.frame_2_10`
`Core0.OgElementLend.frame_2_15`
`Core0.OgElementLend.frame_2_20`
`Core0.OgElementLend.frame_2_25`
`Core0.OgElementLend.frame_2_5`
`Core0.OgElementLend.frame_3`
`Core0.OgElementLend.frame_3_0`
`Core0.OgElementLend.frame_3_10`
`Core0.OgElementLend.frame_3_15`
`Core0.OgElementLend.frame_3_20`
`Core0.OgElementLend.frame_3_25`
`Core0.OgElementLend.frame_3_5`
`Core0.OgElementLend.function_0`
`Core0.OgElementLend.function_1`
`Core0.OgElementLend.function_10`
`Core0.OgElementLend.function_11`
`Core0.OgElementLend.function_2`
`Core0.OgElementLend.function_3`
`Core0.OgElementLend.function_4`
`Core0.OgElementLend.function_5`
`Core0.OgElementLend.function_6`
`Core0.OgElementLend.function_7`
`Core0.OgElementLend.function_8`
`Core0.OgElementLend.function_9`
`Core0.OgElementLend.table_0_0`
`Core0.OgElementLend.table_10_0`
`Core0.OgElementLend.table_11_0`
`Core0.OgElementLend.table_1_0`
`Core0.OgElementLend.table_1_8`
`Core0.OgElementLend.table_2_0`
`Core0.OgElementLend.table_2_16`
`Core0.OgElementLend.table_2_24`
`Core0.OgElementLend.table_2_8`
`Core0.OgElementLend.table_3_0`
`Core0.OgElementLend.table_3_16`
`Core0.OgElementLend.table_3_24`
`Core0.OgElementLend.table_3_8`
`Core0.OgElementLend.table_4_0`
`Core0.OgElementLend.table_5_0`
`Core0.OgElementLend.table_6_0`
`Core0.OgElementLend.table_7_0`
`Core0.OgElementLend.table_8_0`
`Core0.OgElementLend.table_9_0`
`Core0.OgElementLendBad.Contracts.evidence_eq`
`Core0.OgElementLendBad.Contracts.g_eq`
`Core0.OgElementLendBad.Contracts.request_eq`
`Core0.OgElementLendBad.Contracts.verdict_type`
`Core0.OgElementLendBad.code_0`
`Core0.OgElementLendBad.code_22`
`Core0.OgElementLendBad.table_0_0`
`Core0.OgElementLendBad.table_1_0`
`Core0.OgElementLendBad.table_1_8`
`Core0.OgElementLendBad.table_2_0`
`Core0.OgElementLendBad.table_3_0`
`Core0.OgElementLendBad.table_4_0`
`Core0.OgElementLendBad.table_5_0`
`Core0.OgElementLendBad.table_6_0`
`Core0.OgElementMatch.Contracts.evidence_eq`
`Core0.OgElementMatch.Contracts.g_eq`
`Core0.OgElementMatch.Contracts.request_eq`
`Core0.OgElementMatch.Contracts.verdict_type`
`Core0.OgElementMatch.code_0`
`Core0.OgElementMatch.code_110`
`Core0.OgElementMatch.code_22`
`Core0.OgElementMatch.code_44`
`Core0.OgElementMatch.code_66`
`Core0.OgElementMatch.code_88`
`Core0.OgElementMatch.frame_0`
`Core0.OgElementMatch.frame_0_0`
`Core0.OgElementMatch.frame_0_10`
`Core0.OgElementMatch.frame_0_15`
`Core0.OgElementMatch.frame_0_20`
`Core0.OgElementMatch.frame_0_25`
`Core0.OgElementMatch.frame_0_5`
`Core0.OgElementMatch.frame_1`
`Core0.OgElementMatch.frame_1_0`
`Core0.OgElementMatch.frame_1_10`
`Core0.OgElementMatch.frame_1_15`
`Core0.OgElementMatch.frame_1_20`
`Core0.OgElementMatch.frame_1_25`
`Core0.OgElementMatch.frame_1_30`
`Core0.OgElementMatch.frame_1_5`
`Core0.OgElementMatch.frame_2`
`Core0.OgElementMatch.frame_2_0`
`Core0.OgElementMatch.frame_2_10`
`Core0.OgElementMatch.frame_2_15`
`Core0.OgElementMatch.frame_2_20`
`Core0.OgElementMatch.frame_2_5`
`Core0.OgElementMatch.frame_3`
`Core0.OgElementMatch.frame_3_0`
`Core0.OgElementMatch.frame_3_10`
`Core0.OgElementMatch.frame_3_15`
`Core0.OgElementMatch.frame_3_20`
`Core0.OgElementMatch.frame_3_25`
`Core0.OgElementMatch.frame_3_5`
`Core0.OgElementMatch.function_0`
`Core0.OgElementMatch.function_1`
`Core0.OgElementMatch.function_10`
`Core0.OgElementMatch.function_11`
`Core0.OgElementMatch.function_12`
`Core0.OgElementMatch.function_13`
`Core0.OgElementMatch.function_14`
`Core0.OgElementMatch.function_2`
`Core0.OgElementMatch.function_3`
`Core0.OgElementMatch.function_4`
`Core0.OgElementMatch.function_5`
`Core0.OgElementMatch.function_6`
`Core0.OgElementMatch.function_7`
`Core0.OgElementMatch.function_8`
`Core0.OgElementMatch.function_9`
`Core0.OgElementMatch.table_0_0`
`Core0.OgElementMatch.table_0_16`
`Core0.OgElementMatch.table_0_24`
`Core0.OgElementMatch.table_0_8`
`Core0.OgElementMatch.table_10_0`
`Core0.OgElementMatch.table_11_0`
`Core0.OgElementMatch.table_12_0`
`Core0.OgElementMatch.table_13_0`
`Core0.OgElementMatch.table_14_0`
`Core0.OgElementMatch.table_1_0`
`Core0.OgElementMatch.table_1_16`
`Core0.OgElementMatch.table_1_24`
`Core0.OgElementMatch.table_1_32`
`Core0.OgElementMatch.table_1_8`
`Core0.OgElementMatch.table_2_0`
`Core0.OgElementMatch.table_2_16`
`Core0.OgElementMatch.table_2_24`
`Core0.OgElementMatch.table_2_8`
`Core0.OgElementMatch.table_3_0`
`Core0.OgElementMatch.table_3_16`
`Core0.OgElementMatch.table_3_24`
`Core0.OgElementMatch.table_3_8`
`Core0.OgElementMatch.table_4_0`
`Core0.OgElementMatch.table_5_0`
`Core0.OgElementMatch.table_6_0`
`Core0.OgElementMatch.table_7_0`
`Core0.OgElementMatch.table_8_0`
`Core0.OgElementMatch.table_9_0`
`Core0.OgElementMatchBad.Contracts.evidence_eq`
`Core0.OgElementMatchBad.Contracts.g_eq`
`Core0.OgElementMatchBad.Contracts.request_eq`
`Core0.OgElementMatchBad.Contracts.verdict_type`
`Core0.OgElementMatchBad.code_0`
`Core0.OgElementMatchBad.code_22`
`Core0.OgElementMatchBad.table_0_0`
`Core0.OgElementMatchBad.table_1_0`
`Core0.OgElementMatchBad.table_2_0`
`Core0.OgElementMatchBad.table_3_0`
`Core0.OgElementMatchBad.table_4_0`
`Core0.OgElementMatchBad.table_5_0`
`Core0.OgElementMatchBad.table_6_0`
`Core0.OgElementMatchBad.table_7_0`
`Core0.OgElementMatchBad.table_8_0`
`Core0.OgElementRead.Contracts.evidence_eq`
`Core0.OgElementRead.Contracts.g_eq`
`Core0.OgElementRead.Contracts.request_eq`
`Core0.OgElementRead.Contracts.verdict_type`
`Core0.OgElementRead.code_0`
`Core0.OgElementRead.code_22`
`Core0.OgElementRead.code_44`
`Core0.OgElementRead.code_66`
`Core0.OgElementRead.frame_0`
`Core0.OgElementRead.frame_0_0`
`Core0.OgElementRead.frame_0_10`
`Core0.OgElementRead.frame_0_15`
`Core0.OgElementRead.frame_0_5`
`Core0.OgElementRead.frame_2`
`Core0.OgElementRead.frame_2_0`
`Core0.OgElementRead.frame_2_10`
`Core0.OgElementRead.frame_2_15`
`Core0.OgElementRead.frame_2_20`
`Core0.OgElementRead.frame_2_25`
`Core0.OgElementRead.frame_2_30`
`Core0.OgElementRead.frame_2_35`
`Core0.OgElementRead.frame_2_40`
`Core0.OgElementRead.frame_2_5`
`Core0.OgElementRead.function_0`
`Core0.OgElementRead.function_1`
`Core0.OgElementRead.function_2`
`Core0.OgElementRead.function_3`
`Core0.OgElementRead.function_4`
`Core0.OgElementRead.function_5`
`Core0.OgElementRead.function_6`
`Core0.OgElementRead.function_7`
`Core0.OgElementRead.function_8`
`Core0.OgElementRead.table_0_0`
`Core0.OgElementRead.table_0_16`
`Core0.OgElementRead.table_0_8`
`Core0.OgElementRead.table_1_0`
`Core0.OgElementRead.table_2_0`
`Core0.OgElementRead.table_2_16`
`Core0.OgElementRead.table_2_24`
`Core0.OgElementRead.table_2_32`
`Core0.OgElementRead.table_2_40`
`Core0.OgElementRead.table_2_8`
`Core0.OgElementRead.table_3_0`
`Core0.OgElementRead.table_4_0`
`Core0.OgElementRead.table_5_0`
`Core0.OgElementRead.table_6_0`
`Core0.OgElementRead.table_7_0`
`Core0.OgElementRead.table_8_0`
`Core0.OgElementReadBad.Contracts.evidence_eq`
`Core0.OgElementReadBad.Contracts.g_eq`
`Core0.OgElementReadBad.Contracts.request_eq`
`Core0.OgElementReadBad.Contracts.verdict_type`
`Core0.OgElementReadBad.code_0`
`Core0.OgElementReadBad.code_22`
`Core0.OgElementReadBad.code_44`
`Core0.OgElementReadBad.table_0_0`
`Core0.OgElementReadBad.table_1_0`
`Core0.OgElementReadBad.table_1_8`
`Core0.OgElementReadBad.table_2_0`
`Core0.OgElementReadBad.table_2_8`
`Core0.OgElementReadBad.table_3_0`
`Core0.OgElementReadBad.table_4_0`
`Core0.OgElementReadBad.table_5_0`
`Core0.OgElementReadBad.table_6_0`
`Core0.OgElementReadBad.table_7_0`
`Core0.OgElementReadBad.table_8_0`
`Core0.OgElementReadBad.table_9_0`
`Core0.OgElementStore.Contracts.evidence_eq`
`Core0.OgElementStore.Contracts.g_eq`
`Core0.OgElementStore.Contracts.request_eq`
`Core0.OgElementStore.Contracts.verdict_type`
`Core0.OgElementStore.code_0`
`Core0.OgElementStore.code_22`
`Core0.OgElementStore.frame_1`
`Core0.OgElementStore.frame_1_0`
`Core0.OgElementStore.frame_1_10`
`Core0.OgElementStore.frame_1_15`
`Core0.OgElementStore.frame_1_20`
`Core0.OgElementStore.frame_1_5`
`Core0.OgElementStore.table_0_0`
`Core0.OgElementStore.table_1_0`
`Core0.OgElementStore.table_1_16`
`Core0.OgElementStore.table_1_8`
`Core0.OgElementStore.table_2_0`
`Core0.OgElementStore.table_3_0`
`Core0.OgElementStore.table_4_0`
`Core0.OgElementStore.table_5_0`
`Core0.OgElementStoreBad.Contracts.evidence_eq`
`Core0.OgElementStoreBad.Contracts.g_eq`
`Core0.OgElementStoreBad.Contracts.request_eq`
`Core0.OgElementStoreBad.Contracts.verdict_type`
`Core0.OgElementStoreBad.code_0`
`Core0.OgElementStoreBad.code_22`
`Core0.OgElementStoreBad.table_0_0`
`Core0.OgElementStoreBad.table_0_16`
`Core0.OgElementStoreBad.table_0_8`
`Core0.OgElementStoreBad.table_1_0`
`Core0.OgElementStoreBad.table_2_0`
`Core0.OgElementStoreBad.table_3_0`
`Core0.OgElementWriteBad.Contracts.evidence_eq`
`Core0.OgElementWriteBad.Contracts.g_eq`
`Core0.OgElementWriteBad.Contracts.request_eq`
`Core0.OgElementWriteBad.Contracts.verdict_type`
`Core0.OgElementWriteBad.code_0`
`Core0.OgElementWriteBad.code_22`
`Core0.OgElementWriteBad.table_0_0`
`Core0.OgElementWriteBad.table_1_0`
`Core0.OgElementWriteBad.table_1_16`
`Core0.OgElementWriteBad.table_1_24`
`Core0.OgElementWriteBad.table_1_8`
`Core0.OgElementWriteBad.table_2_0`
`Core0.OgElementWriteBad.table_3_0`
`Core0.OgElementWriteBad.table_4_0`
`Core0.OgElementWriteBad.table_5_0`
`Core0.OgElementWriteBad.table_6_0`
`Core0.OgEnumCopy.Contracts.evidence_eq`
`Core0.OgEnumCopy.Contracts.g_eq`
`Core0.OgEnumCopy.Contracts.request_eq`
`Core0.OgEnumCopy.Contracts.verdict_type`
`Core0.OgEnumCopy.code_0`
`Core0.OgEnumCopy.code_22`
`Core0.OgEnumCopy.frame_0`
`Core0.OgEnumCopy.frame_0_0`
`Core0.OgEnumCopy.frame_0_10`
`Core0.OgEnumCopy.frame_0_15`
`Core0.OgEnumCopy.frame_0_20`
`Core0.OgEnumCopy.frame_0_25`
`Core0.OgEnumCopy.frame_0_5`
`Core0.OgEnumCopy.table_0_0`
`Core0.OgEnumCopy.table_0_16`
`Core0.OgEnumCopy.table_0_24`
`Core0.OgEnumCopy.table_0_8`
`Core0.OgEnumCopy.table_1_0`
`Core0.OgEnumCopy.table_2_0`
`Core0.OgEnumView.Contracts.evidence_eq`
`Core0.OgEnumView.Contracts.g_eq`
`Core0.OgEnumView.Contracts.request_eq`
`Core0.OgEnumView.Contracts.verdict_type`
`Core0.OgEnumView.code_0`
`Core0.OgEnumView.table_0_0`
`Core0.OgEnumView.table_0_8`
`Core0.OgEnumView.table_1_0`
`Core0.OgEnumView.table_2_0`
`Core0.OgFieldIndex.Contracts.evidence_eq`
`Core0.OgFieldIndex.Contracts.g_eq`
`Core0.OgFieldIndex.Contracts.request_eq`
`Core0.OgFieldIndex.Contracts.verdict_type`
`Core0.OgFieldIndex.code_0`
`Core0.OgFieldIndex.code_22`
`Core0.OgFieldIndex.code_44`
`Core0.OgFieldIndex.frame_1`
`Core0.OgFieldIndex.frame_1_0`
`Core0.OgFieldIndex.frame_1_10`
`Core0.OgFieldIndex.frame_1_15`
`Core0.OgFieldIndex.frame_1_5`
`Core0.OgFieldIndex.frame_3`
`Core0.OgFieldIndex.frame_3_0`
`Core0.OgFieldIndex.frame_3_10`
`Core0.OgFieldIndex.frame_3_15`
`Core0.OgFieldIndex.frame_3_20`
`Core0.OgFieldIndex.frame_3_25`
`Core0.OgFieldIndex.frame_3_5`
`Core0.OgFieldIndex.table_0_0`
`Core0.OgFieldIndex.table_1_0`
`Core0.OgFieldIndex.table_1_16`
`Core0.OgFieldIndex.table_1_8`
`Core0.OgFieldIndex.table_2_0`
`Core0.OgFieldIndex.table_3_0`
`Core0.OgFieldIndex.table_3_16`
`Core0.OgFieldIndex.table_3_24`
`Core0.OgFieldIndex.table_3_8`
`Core0.OgFieldIndex.table_4_0`
`Core0.OgFieldIndex.table_5_0`
`Core0.OgFieldIndex.table_6_0`
`Core0.OgFieldIndex.table_7_0`
`Core0.OgFieldIndex.table_8_0`
`Core0.OgFieldIndex.table_9_0`
`Core0.OgFieldIndexBad.Contracts.evidence_eq`
`Core0.OgFieldIndexBad.Contracts.g_eq`
`Core0.OgFieldIndexBad.Contracts.request_eq`
`Core0.OgFieldIndexBad.Contracts.verdict_type`
`Core0.OgFieldIndexBad.code_0`
`Core0.OgFieldIndexBad.code_22`
`Core0.OgFieldIndexBad.table_0_0`
`Core0.OgFieldIndexBad.table_0_8`
`Core0.OgFieldIndexBad.table_1_0`
`Core0.OgFieldIndexBad.table_2_0`
`Core0.OgFieldIndexBad.table_3_0`
`Core0.OgFieldIndexBad.table_4_0`
`Core0.OgFieldIndexBad.table_5_0`
`Core0.OgFlow.Contracts.evidence_eq`
`Core0.OgFlow.Contracts.g_eq`
`Core0.OgFlow.Contracts.request_eq`
`Core0.OgFlow.Contracts.verdict_type`
`Core0.OgFlow.code_0`
`Core0.OgFlow.code_22`
`Core0.OgFlow.frame_1`
`Core0.OgFlow.frame_1_0`
`Core0.OgFlow.frame_1_10`
`Core0.OgFlow.frame_1_15`
`Core0.OgFlow.frame_1_20`
`Core0.OgFlow.frame_1_5`
`Core0.OgFlow.table_0_0`
`Core0.OgFlow.table_1_0`
`Core0.OgFlow.table_1_16`
`Core0.OgFlow.table_1_8`
`Core0.OgFlow.table_2_0`
`Core0.OgFlow.table_3_0`
`Core0.OgFlow.table_4_0`
`Core0.OgFlow.table_5_0`
`Core0.OgForEach.Contracts.evidence_eq`
`Core0.OgForEach.Contracts.g_eq`
`Core0.OgForEach.Contracts.request_eq`
`Core0.OgForEach.Contracts.verdict_type`
`Core0.OgForEach.code_0`
`Core0.OgForEach.code_22`
`Core0.OgForEach.code_44`
`Core0.OgForEach.frame_1`
`Core0.OgForEach.frame_1_0`
`Core0.OgForEach.frame_1_10`
`Core0.OgForEach.frame_1_15`
`Core0.OgForEach.frame_1_20`
`Core0.OgForEach.frame_1_25`
`Core0.OgForEach.frame_1_30`
`Core0.OgForEach.frame_1_35`
`Core0.OgForEach.frame_1_5`
`Core0.OgForEach.table_0_0`
`Core0.OgForEach.table_1_0`
`Core0.OgForEach.table_1_16`
`Core0.OgForEach.table_1_24`
`Core0.OgForEach.table_1_32`
`Core0.OgForEach.table_1_8`
`Core0.OgForEach.table_2_0`
`Core0.OgForEach.table_3_0`
`Core0.OgForEach.table_4_0`
`Core0.OgForEach.table_5_0`
`Core0.OgForEach.table_6_0`
`Core0.OgForEach.table_7_0`
`Core0.OgForEachMut.Contracts.evidence_eq`
`Core0.OgForEachMut.Contracts.g_eq`
`Core0.OgForEachMut.Contracts.request_eq`
`Core0.OgForEachMut.Contracts.verdict_type`
`Core0.OgForEachMut.code_0`
`Core0.OgForEachMut.code_22`
`Core0.OgForEachMut.code_44`
`Core0.OgForEachMut.table_0_0`
`Core0.OgForEachMut.table_1_0`
`Core0.OgForEachMut.table_1_16`
`Core0.OgForEachMut.table_1_24`
`Core0.OgForEachMut.table_1_32`
`Core0.OgForEachMut.table_1_8`
`Core0.OgForEachMut.table_2_0`
`Core0.OgForEachMut.table_3_0`
`Core0.OgForEachMut.table_4_0`
`Core0.OgForEachMut.table_5_0`
`Core0.OgForEachMut.table_6_0`
`Core0.OgForEachMut.table_7_0`
`Core0.OgForEachShared.Contracts.evidence_eq`
`Core0.OgForEachShared.Contracts.g_eq`
`Core0.OgForEachShared.Contracts.request_eq`
`Core0.OgForEachShared.Contracts.verdict_type`
`Core0.OgForEachShared.code_0`
`Core0.OgForEachShared.code_22`
`Core0.OgForEachShared.frame_0`
`Core0.OgForEachShared.frame_0_0`
`Core0.OgForEachShared.frame_0_10`
`Core0.OgForEachShared.frame_0_5`
`Core0.OgForEachShared.frame_1`
`Core0.OgForEachShared.frame_1_0`
`Core0.OgForEachShared.frame_1_10`
`Core0.OgForEachShared.frame_1_15`
`Core0.OgForEachShared.frame_1_20`
`Core0.OgForEachShared.frame_1_5`
`Core0.OgForEachShared.table_0_0`
`Core0.OgForEachShared.table_0_8`
`Core0.OgForEachShared.table_1_0`
`Core0.OgForEachShared.table_1_16`
`Core0.OgForEachShared.table_1_8`
`Core0.OgForEachShared.table_2_0`
`Core0.OgForEachShared.table_3_0`
`Core0.OgForEachShared.table_4_0`
`Core0.OgForEachShared.table_5_0`
`Core0.OgForEachShared.table_6_0`
`Core0.OgForEachShared.table_7_0`
`Core0.OgForMutFieldBad.Contracts.evidence_eq`
`Core0.OgForMutFieldBad.Contracts.g_eq`
`Core0.OgForMutFieldBad.Contracts.request_eq`
`Core0.OgForMutFieldBad.Contracts.verdict_type`
`Core0.OgForMutFieldBad.code_0`
`Core0.OgForMutFieldBad.code_22`
`Core0.OgForMutFieldBad.table_0_0`
`Core0.OgForMutFieldBad.table_0_16`
`Core0.OgForMutFieldBad.table_0_8`
`Core0.OgForMutFieldBad.table_1_0`
`Core0.OgForMutFieldBad.table_1_8`
`Core0.OgForMutFieldBad.table_2_0`
`Core0.OgForMutFieldBad.table_3_0`
`Core0.OgForMutFieldBad.table_4_0`
`Core0.OgForMutFieldBad.table_5_0`
`Core0.OgForMutParam.Contracts.evidence_eq`
`Core0.OgForMutParam.Contracts.g_eq`
`Core0.OgForMutParam.Contracts.request_eq`
`Core0.OgForMutParam.Contracts.verdict_type`
`Core0.OgForMutParam.code_0`
`Core0.OgForMutParam.code_110`
`Core0.OgForMutParam.code_22`
`Core0.OgForMutParam.code_44`
`Core0.OgForMutParam.code_66`
`Core0.OgForMutParam.code_88`
`Core0.OgForMutParam.frame_0`
`Core0.OgForMutParam.frame_0_0`
`Core0.OgForMutParam.frame_0_10`
`Core0.OgForMutParam.frame_0_15`
`Core0.OgForMutParam.frame_0_20`
`Core0.OgForMutParam.frame_0_5`
`Core0.OgForMutParam.frame_1`
`Core0.OgForMutParam.frame_1_0`
`Core0.OgForMutParam.frame_1_10`
`Core0.OgForMutParam.frame_1_15`
`Core0.OgForMutParam.frame_1_20`
`Core0.OgForMutParam.frame_1_25`
`Core0.OgForMutParam.frame_1_30`
`Core0.OgForMutParam.frame_1_35`
`Core0.OgForMutParam.frame_1_40`
`Core0.OgForMutParam.frame_1_5`
`Core0.OgForMutParam.frame_2`
`Core0.OgForMutParam.frame_2_0`
`Core0.OgForMutParam.frame_2_10`
`Core0.OgForMutParam.frame_2_15`
`Core0.OgForMutParam.frame_2_5`
`Core0.OgForMutParam.frame_3`
`Core0.OgForMutParam.frame_3_0`
`Core0.OgForMutParam.frame_3_10`
`Core0.OgForMutParam.frame_3_15`
`Core0.OgForMutParam.frame_3_20`
`Core0.OgForMutParam.frame_3_25`
`Core0.OgForMutParam.frame_3_30`
`Core0.OgForMutParam.frame_3_5`
`Core0.OgForMutParam.function_0`
`Core0.OgForMutParam.function_1`
`Core0.OgForMutParam.function_10`
`Core0.OgForMutParam.function_2`
`Core0.OgForMutParam.function_3`
`Core0.OgForMutParam.function_4`
`Core0.OgForMutParam.function_5`
`Core0.OgForMutParam.function_6`
`Core0.OgForMutParam.function_7`
`Core0.OgForMutParam.function_8`
`Core0.OgForMutParam.function_9`
`Core0.OgForMutParam.table_0_0`
`Core0.OgForMutParam.table_0_16`
`Core0.OgForMutParam.table_0_24`
`Core0.OgForMutParam.table_0_8`
`Core0.OgForMutParam.table_10_0`
`Core0.OgForMutParam.table_1_0`
`Core0.OgForMutParam.table_1_16`
`Core0.OgForMutParam.table_1_24`
`Core0.OgForMutParam.table_1_32`
`Core0.OgForMutParam.table_1_40`
`Core0.OgForMutParam.table_1_8`
`Core0.OgForMutParam.table_2_0`
`Core0.OgForMutParam.table_2_16`
`Core0.OgForMutParam.table_2_8`
`Core0.OgForMutParam.table_3_0`
`Core0.OgForMutParam.table_3_16`
`Core0.OgForMutParam.table_3_24`
`Core0.OgForMutParam.table_3_32`
`Core0.OgForMutParam.table_3_8`
`Core0.OgForMutParam.table_4_0`
`Core0.OgForMutParam.table_5_0`
`Core0.OgForMutParam.table_6_0`
`Core0.OgForMutParam.table_7_0`
`Core0.OgForMutParam.table_8_0`
`Core0.OgForMutParam.table_9_0`
`Core0.OgForMutParamBad.Contracts.evidence_eq`
`Core0.OgForMutParamBad.Contracts.g_eq`
`Core0.OgForMutParamBad.Contracts.request_eq`
`Core0.OgForMutParamBad.Contracts.verdict_type`
`Core0.OgForMutParamBad.code_0`
`Core0.OgForMutParamBad.code_22`
`Core0.OgForMutParamBad.table_0_0`
`Core0.OgForMutParamBad.table_0_16`
`Core0.OgForMutParamBad.table_0_8`
`Core0.OgForMutParamBad.table_1_0`
`Core0.OgForMutParamBad.table_1_8`
`Core0.OgForMutParamBad.table_2_0`
`Core0.OgForMutParamBad.table_3_0`
`Core0.OgForMutParamBad.table_4_0`
`Core0.OgForMutParamBad.table_5_0`
`Core0.OgForMutParamBad.table_6_0`
`Core0.OgForTemp.Contracts.evidence_eq`
`Core0.OgForTemp.Contracts.g_eq`
`Core0.OgForTemp.Contracts.request_eq`
`Core0.OgForTemp.Contracts.verdict_type`
`Core0.OgForTemp.code_0`
`Core0.OgForTemp.code_22`
`Core0.OgForTemp.code_44`
`Core0.OgForTemp.code_66`
`Core0.OgForTemp.code_88`
`Core0.OgForTemp.frame_0`
`Core0.OgForTemp.frame_0_0`
`Core0.OgForTemp.frame_0_5`
`Core0.OgForTemp.frame_1`
`Core0.OgForTemp.frame_1_0`
`Core0.OgForTemp.frame_1_10`
`Core0.OgForTemp.frame_1_5`
`Core0.OgForTemp.frame_2`
`Core0.OgForTemp.frame_2_0`
`Core0.OgForTemp.frame_2_10`
`Core0.OgForTemp.frame_2_15`
`Core0.OgForTemp.frame_2_20`
`Core0.OgForTemp.frame_2_25`
`Core0.OgForTemp.frame_2_30`
`Core0.OgForTemp.frame_2_35`
`Core0.OgForTemp.frame_2_40`
`Core0.OgForTemp.frame_2_45`
`Core0.OgForTemp.frame_2_5`
`Core0.OgForTemp.frame_2_50`
`Core0.OgForTemp.frame_2_55`
`Core0.OgForTemp.frame_2_60`
`Core0.OgForTemp.function_0`
`Core0.OgForTemp.function_1`
`Core0.OgForTemp.function_2`
`Core0.OgForTemp.function_3`
`Core0.OgForTemp.function_4`
`Core0.OgForTemp.function_5`
`Core0.OgForTemp.function_6`
`Core0.OgForTemp.function_7`
`Core0.OgForTemp.function_8`
`Core0.OgForTemp.function_9`
`Core0.OgForTemp.table_0_0`
`Core0.OgForTemp.table_1_0`
`Core0.OgForTemp.table_1_8`
`Core0.OgForTemp.table_2_0`
`Core0.OgForTemp.table_2_16`
`Core0.OgForTemp.table_2_24`
`Core0.OgForTemp.table_2_32`
`Core0.OgForTemp.table_2_40`
`Core0.OgForTemp.table_2_48`
`Core0.OgForTemp.table_2_56`
`Core0.OgForTemp.table_2_8`
`Core0.OgForTemp.table_3_0`
`Core0.OgForTemp.table_4_0`
`Core0.OgForTemp.table_5_0`
`Core0.OgForTemp.table_6_0`
`Core0.OgForTemp.table_7_0`
`Core0.OgForTemp.table_8_0`
`Core0.OgForTemp.table_9_0`
`Core0.OgForTempBad.Contracts.evidence_eq`
`Core0.OgForTempBad.Contracts.g_eq`
`Core0.OgForTempBad.Contracts.request_eq`
`Core0.OgForTempBad.Contracts.verdict_type`
`Core0.OgForTempBad.code_0`
`Core0.OgForTempBad.code_22`
`Core0.OgForTempBad.code_44`
`Core0.OgForTempBad.table_0_0`
`Core0.OgForTempBad.table_0_16`
`Core0.OgForTempBad.table_0_8`
`Core0.OgForTempBad.table_1_0`
`Core0.OgForTempBad.table_1_8`
`Core0.OgForTempBad.table_2_0`
`Core0.OgForTempBad.table_3_0`
`Core0.OgForTempBad.table_4_0`
`Core0.OgForTempBad.table_5_0`
`Core0.OgForTempBad.table_6_0`
`Core0.OgForTempBad.table_7_0`
`Core0.OgForeign.Contracts.evidence_eq`
`Core0.OgForeign.Contracts.g_eq`
`Core0.OgForeign.Contracts.request_eq`
`Core0.OgForeign.Contracts.verdict_type`
`Core0.OgForeign.code_0`
`Core0.OgForeign.code_22`
`Core0.OgForeign.code_44`
`Core0.OgForeign.frame_1`
`Core0.OgForeign.frame_1_0`
`Core0.OgForeign.frame_1_10`
`Core0.OgForeign.frame_1_15`
`Core0.OgForeign.frame_1_20`
`Core0.OgForeign.frame_1_25`
`Core0.OgForeign.frame_1_5`
`Core0.OgForeign.frame_2`
`Core0.OgForeign.frame_2_0`
`Core0.OgForeign.frame_2_10`
`Core0.OgForeign.frame_2_5`
`Core0.OgForeign.table_0_0`
`Core0.OgForeign.table_1_0`
`Core0.OgForeign.table_1_16`
`Core0.OgForeign.table_1_24`
`Core0.OgForeign.table_1_8`
`Core0.OgForeign.table_2_0`
`Core0.OgForeign.table_2_8`
`Core0.OgForeign.table_3_0`
`Core0.OgForeign.table_4_0`
`Core0.OgForeign.table_5_0`
`Core0.OgForeign.table_6_0`
`Core0.OgForeign.table_7_0`
`Core0.OgForeign.table_8_0`
`Core0.OgForeign.table_9_0`
`Core0.OgForeignBad.Contracts.evidence_eq`
`Core0.OgForeignBad.Contracts.g_eq`
`Core0.OgForeignBad.Contracts.request_eq`
`Core0.OgForeignBad.Contracts.verdict_type`
`Core0.OgForeignBad.code_0`
`Core0.OgForeignBad.code_22`
`Core0.OgForeignBad.table_0_0`
`Core0.OgForeignBad.table_0_16`
`Core0.OgForeignBad.table_0_8`
`Core0.OgForeignBad.table_1_0`
`Core0.OgForeignBad.table_2_0`
`Core0.OgForeignBad.table_3_0`
`Core0.OgForeignBad.table_4_0`
`Core0.OgFormatCallBad.Contracts.evidence_eq`
`Core0.OgFormatCallBad.Contracts.g_eq`
`Core0.OgFormatCallBad.Contracts.request_eq`
`Core0.OgFormatCallBad.Contracts.verdict_type`
`Core0.OgFormatCallBad.code_0`
`Core0.OgFormatCallBad.table_0_0`
`Core0.OgFormatCallBad.table_1_0`
`Core0.OgFormatCallBad.table_1_8`
`Core0.OgFormatCallBad.table_2_0`
`Core0.OgFormatCallBad.table_3_0`
`Core0.OgFormatHoldBad.Contracts.evidence_eq`
`Core0.OgFormatHoldBad.Contracts.g_eq`
`Core0.OgFormatHoldBad.Contracts.request_eq`
`Core0.OgFormatHoldBad.Contracts.verdict_type`
`Core0.OgFormatHoldBad.code_0`
`Core0.OgFormatHoldBad.code_22`
`Core0.OgFormatHoldBad.table_0_0`
`Core0.OgFormatHoldBad.table_1_0`
`Core0.OgFormatHoldBad.table_2_0`
`Core0.OgFormatHoldBad.table_2_8`
`Core0.OgFormatHoldBad.table_3_0`
`Core0.OgFormatHoldBad.table_4_0`
`Core0.OgFormatHoldBad.table_5_0`
`Core0.OgFormatHoldBad.table_6_0`
`Core0.OgFormatHoldBad.table_7_0`
`Core0.OgFormatTemp.Contracts.evidence_eq`
`Core0.OgFormatTemp.Contracts.g_eq`
`Core0.OgFormatTemp.Contracts.request_eq`
`Core0.OgFormatTemp.Contracts.verdict_type`
`Core0.OgFormatTemp.code_0`
`Core0.OgFormatTemp.code_22`
`Core0.OgFormatTemp.code_44`
`Core0.OgFormatTemp.frame_2`
`Core0.OgFormatTemp.frame_2_0`
`Core0.OgFormatTemp.frame_2_5`
`Core0.OgFormatTemp.frame_3`
`Core0.OgFormatTemp.frame_3_0`
`Core0.OgFormatTemp.frame_3_10`
`Core0.OgFormatTemp.frame_3_15`
`Core0.OgFormatTemp.frame_3_20`
`Core0.OgFormatTemp.frame_3_5`
`Core0.OgFormatTemp.table_0_0`
`Core0.OgFormatTemp.table_1_0`
`Core0.OgFormatTemp.table_2_0`
`Core0.OgFormatTemp.table_3_0`
`Core0.OgFormatTemp.table_3_16`
`Core0.OgFormatTemp.table_3_8`
`Core0.OgFormatTemp.table_4_0`
`Core0.OgFormatTemp.table_5_0`
`Core0.OgFormatTemp.table_6_0`
`Core0.OgFormatTemp.table_7_0`
`Core0.OgFormatTemp.table_8_0`
`Core0.OgFormatTemp.table_9_0`
`Core0.OgFormatTempBad.Contracts.evidence_eq`
`Core0.OgFormatTempBad.Contracts.g_eq`
`Core0.OgFormatTempBad.Contracts.request_eq`
`Core0.OgFormatTempBad.Contracts.verdict_type`
`Core0.OgFormatTempBad.code_0`
`Core0.OgFormatTempBad.code_22`
`Core0.OgFormatTempBad.table_0_0`
`Core0.OgFormatTempBad.table_1_0`
`Core0.OgFormatTempBad.table_2_0`
`Core0.OgFormatTempBad.table_2_8`
`Core0.OgFormatTempBad.table_3_0`
`Core0.OgFormatTempBad.table_4_0`
`Core0.OgFormatTempBad.table_5_0`
`Core0.OgFormatTempBad.table_6_0`
`Core0.OgFormatValue.Contracts.evidence_eq`
`Core0.OgFormatValue.Contracts.g_eq`
`Core0.OgFormatValue.Contracts.request_eq`
`Core0.OgFormatValue.Contracts.verdict_type`
`Core0.OgFormatValue.code_0`
`Core0.OgFormatValue.code_22`
`Core0.OgFormatValue.frame_1`
`Core0.OgFormatValue.frame_1_0`
`Core0.OgFormatValue.frame_1_10`
`Core0.OgFormatValue.frame_1_15`
`Core0.OgFormatValue.frame_1_20`
`Core0.OgFormatValue.frame_1_25`
`Core0.OgFormatValue.frame_1_5`
`Core0.OgFormatValue.table_0_0`
`Core0.OgFormatValue.table_1_0`
`Core0.OgFormatValue.table_1_16`
`Core0.OgFormatValue.table_1_24`
`Core0.OgFormatValue.table_1_8`
`Core0.OgFormatValue.table_2_0`
`Core0.OgFormatValue.table_3_0`
`Core0.OgFormatValue.table_4_0`
`Core0.OgFormatValue.table_5_0`
`Core0.OgFormatValue.table_6_0`
`Core0.OgFormatValueBad.Contracts.evidence_eq`
`Core0.OgFormatValueBad.Contracts.g_eq`
`Core0.OgFormatValueBad.Contracts.request_eq`
`Core0.OgFormatValueBad.Contracts.verdict_type`
`Core0.OgFormatValueBad.code_0`
`Core0.OgFormatValueBad.table_0_0`
`Core0.OgFormatValueBad.table_1_0`
`Core0.OgFrozenPush.Contracts.evidence_eq`
`Core0.OgFrozenPush.Contracts.g_eq`
`Core0.OgFrozenPush.Contracts.request_eq`
`Core0.OgFrozenPush.Contracts.verdict_type`
`Core0.OgFrozenPush.code_0`
`Core0.OgFrozenPush.code_22`
`Core0.OgFrozenPush.code_44`
`Core0.OgFrozenPush.code_66`
`Core0.OgFrozenPush.frame_0`
`Core0.OgFrozenPush.frame_0_0`
`Core0.OgFrozenPush.frame_0_10`
`Core0.OgFrozenPush.frame_0_15`
`Core0.OgFrozenPush.frame_0_5`
`Core0.OgFrozenPush.frame_1`
`Core0.OgFrozenPush.frame_1_0`
`Core0.OgFrozenPush.frame_1_10`
`Core0.OgFrozenPush.frame_1_15`
`Core0.OgFrozenPush.frame_1_5`
`Core0.OgFrozenPush.frame_2`
`Core0.OgFrozenPush.frame_2_0`
`Core0.OgFrozenPush.frame_2_5`
`Core0.OgFrozenPush.frame_3`
`Core0.OgFrozenPush.frame_3_0`
`Core0.OgFrozenPush.frame_3_5`
`Core0.OgFrozenPush.frame_4`
`Core0.OgFrozenPush.frame_4_0`
`Core0.OgFrozenPush.frame_4_10`
`Core0.OgFrozenPush.frame_4_15`
`Core0.OgFrozenPush.frame_4_5`
`Core0.OgFrozenPush.function_0`
`Core0.OgFrozenPush.function_1`
`Core0.OgFrozenPush.function_10`
`Core0.OgFrozenPush.function_2`
`Core0.OgFrozenPush.function_3`
`Core0.OgFrozenPush.function_4`
`Core0.OgFrozenPush.function_5`
`Core0.OgFrozenPush.function_6`
`Core0.OgFrozenPush.function_7`
`Core0.OgFrozenPush.function_8`
`Core0.OgFrozenPush.function_9`
`Core0.OgFrozenPush.table_0_0`
`Core0.OgFrozenPush.table_0_8`
`Core0.OgFrozenPush.table_10_0`
`Core0.OgFrozenPush.table_1_0`
`Core0.OgFrozenPush.table_1_8`
`Core0.OgFrozenPush.table_2_0`
`Core0.OgFrozenPush.table_2_8`
`Core0.OgFrozenPush.table_3_0`
`Core0.OgFrozenPush.table_3_8`
`Core0.OgFrozenPush.table_4_0`
`Core0.OgFrozenPush.table_4_16`
`Core0.OgFrozenPush.table_4_8`
`Core0.OgFrozenPush.table_5_0`
`Core0.OgFrozenPush.table_6_0`
`Core0.OgFrozenPush.table_7_0`
`Core0.OgFrozenPush.table_8_0`
`Core0.OgFrozenPush.table_9_0`
`Core0.OgFrozenPushBad.Contracts.evidence_eq`
`Core0.OgFrozenPushBad.Contracts.g_eq`
`Core0.OgFrozenPushBad.Contracts.request_eq`
`Core0.OgFrozenPushBad.Contracts.verdict_type`
`Core0.OgFrozenPushBad.code_0`
`Core0.OgFrozenPushBad.code_22`
`Core0.OgFrozenPushBad.table_0_0`
`Core0.OgFrozenPushBad.table_0_16`
`Core0.OgFrozenPushBad.table_0_8`
`Core0.OgFrozenPushBad.table_1_0`
`Core0.OgFrozenPushBad.table_2_0`
`Core0.OgFrozenPushBad.table_3_0`
`Core0.OgFrozenSlots.Contracts.evidence_eq`
`Core0.OgFrozenSlots.Contracts.g_eq`
`Core0.OgFrozenSlots.Contracts.request_eq`
`Core0.OgFrozenSlots.Contracts.verdict_type`
`Core0.OgFrozenSlots.code_0`
`Core0.OgFrozenSlots.code_22`
`Core0.OgFrozenSlots.frame_1`
`Core0.OgFrozenSlots.frame_1_0`
`Core0.OgFrozenSlots.frame_1_10`
`Core0.OgFrozenSlots.frame_1_15`
`Core0.OgFrozenSlots.frame_1_5`
`Core0.OgFrozenSlots.frame_2`
`Core0.OgFrozenSlots.frame_2_0`
`Core0.OgFrozenSlots.frame_2_10`
`Core0.OgFrozenSlots.frame_2_5`
`Core0.OgFrozenSlots.table_0_0`
`Core0.OgFrozenSlots.table_1_0`
`Core0.OgFrozenSlots.table_1_16`
`Core0.OgFrozenSlots.table_1_8`
`Core0.OgFrozenSlots.table_2_0`
`Core0.OgFrozenSlots.table_2_8`
`Core0.OgFrozenSlots.table_3_0`
`Core0.OgFrozenSlots.table_4_0`
`Core0.OgFrozenSlots.table_5_0`
`Core0.OgFrozenSlots.table_6_0`
`Core0.OgFrozenView.Contracts.evidence_eq`
`Core0.OgFrozenView.Contracts.g_eq`
`Core0.OgFrozenView.Contracts.request_eq`
`Core0.OgFrozenView.Contracts.verdict_type`
`Core0.OgFrozenView.code_0`
`Core0.OgFrozenView.code_22`
`Core0.OgFrozenView.frame_2`
`Core0.OgFrozenView.frame_2_0`
`Core0.OgFrozenView.frame_2_10`
`Core0.OgFrozenView.frame_2_15`
`Core0.OgFrozenView.frame_2_5`
`Core0.OgFrozenView.frame_3`
`Core0.OgFrozenView.frame_3_0`
`Core0.OgFrozenView.frame_3_10`
`Core0.OgFrozenView.frame_3_15`
`Core0.OgFrozenView.frame_3_5`
`Core0.OgFrozenView.table_0_0`
`Core0.OgFrozenView.table_1_0`
`Core0.OgFrozenView.table_2_0`
`Core0.OgFrozenView.table_2_16`
`Core0.OgFrozenView.table_2_8`
`Core0.OgFrozenView.table_3_0`
`Core0.OgFrozenView.table_3_8`
`Core0.OgFrozenView.table_4_0`
`Core0.OgFrozenView.table_5_0`
`Core0.OgFrozenView.table_6_0`
`Core0.OgGuard.Contracts.evidence_eq`
`Core0.OgGuard.Contracts.g_eq`
`Core0.OgGuard.Contracts.request_eq`
`Core0.OgGuard.Contracts.verdict_type`
`Core0.OgGuard.code_0`
`Core0.OgGuard.code_22`
`Core0.OgGuard.code_44`
`Core0.OgGuard.code_66`
`Core0.OgGuard.code_88`
`Core0.OgGuard.frame_0`
`Core0.OgGuard.frame_0_0`
`Core0.OgGuard.frame_0_10`
`Core0.OgGuard.frame_0_15`
`Core0.OgGuard.frame_0_20`
`Core0.OgGuard.frame_0_25`
`Core0.OgGuard.frame_0_30`
`Core0.OgGuard.frame_0_35`
`Core0.OgGuard.frame_0_40`
`Core0.OgGuard.frame_0_45`
`Core0.OgGuard.frame_0_5`
`Core0.OgGuard.frame_1`
`Core0.OgGuard.frame_1_0`
`Core0.OgGuard.frame_1_10`
`Core0.OgGuard.frame_1_15`
`Core0.OgGuard.frame_1_5`
`Core0.OgGuard.frame_2`
`Core0.OgGuard.frame_2_0`
`Core0.OgGuard.frame_2_10`
`Core0.OgGuard.frame_2_15`
`Core0.OgGuard.frame_2_20`
`Core0.OgGuard.frame_2_5`
`Core0.OgGuard.function_0`
`Core0.OgGuard.function_1`
`Core0.OgGuard.function_2`
`Core0.OgGuard.function_3`
`Core0.OgGuard.function_4`
`Core0.OgGuard.function_5`
`Core0.OgGuard.function_6`
`Core0.OgGuard.function_7`
`Core0.OgGuard.function_8`
`Core0.OgGuard.table_0_0`
`Core0.OgGuard.table_0_16`
`Core0.OgGuard.table_0_24`
`Core0.OgGuard.table_0_32`
`Core0.OgGuard.table_0_40`
`Core0.OgGuard.table_0_8`
`Core0.OgGuard.table_1_0`
`Core0.OgGuard.table_1_16`
`Core0.OgGuard.table_1_8`
`Core0.OgGuard.table_2_0`
`Core0.OgGuard.table_2_16`
`Core0.OgGuard.table_2_8`
`Core0.OgGuard.table_3_0`
`Core0.OgGuard.table_4_0`
`Core0.OgGuard.table_5_0`
`Core0.OgGuard.table_6_0`
`Core0.OgGuard.table_7_0`
`Core0.OgGuard.table_8_0`
`Core0.OgGuardBad.Contracts.evidence_eq`
`Core0.OgGuardBad.Contracts.g_eq`
`Core0.OgGuardBad.Contracts.request_eq`
`Core0.OgGuardBad.Contracts.verdict_type`
`Core0.OgGuardBad.code_0`
`Core0.OgGuardBad.code_22`
`Core0.OgGuardBad.code_44`
`Core0.OgGuardBad.table_0_0`
`Core0.OgGuardBad.table_1_0`
`Core0.OgGuardBad.table_1_16`
`Core0.OgGuardBad.table_1_8`
`Core0.OgGuardBad.table_2_0`
`Core0.OgGuardBad.table_3_0`
`Core0.OgGuardBad.table_4_0`
`Core0.OgGuardBad.table_5_0`
`Core0.OgGuardBad.table_6_0`
`Core0.OgGuardBad.table_7_0`
`Core0.OgGuardBad.table_8_0`
`Core0.OgGuardIndexBad.Contracts.evidence_eq`
`Core0.OgGuardIndexBad.Contracts.g_eq`
`Core0.OgGuardIndexBad.Contracts.request_eq`
`Core0.OgGuardIndexBad.Contracts.verdict_type`
`Core0.OgGuardIndexBad.code_0`
`Core0.OgGuardIndexBad.code_22`
`Core0.OgGuardIndexBad.table_0_0`
`Core0.OgGuardIndexBad.table_1_0`
`Core0.OgGuardIndexBad.table_1_8`
`Core0.OgGuardIndexBad.table_2_0`
`Core0.OgGuardIndexBad.table_3_0`
`Core0.OgGuardIndexBad.table_4_0`
`Core0.OgGuardIndexBad.table_5_0`
`Core0.OgGuardLiveBad.Contracts.evidence_eq`
`Core0.OgGuardLiveBad.Contracts.g_eq`
`Core0.OgGuardLiveBad.Contracts.request_eq`
`Core0.OgGuardLiveBad.Contracts.verdict_type`
`Core0.OgGuardLiveBad.code_0`
`Core0.OgGuardLiveBad.code_22`
`Core0.OgGuardLiveBad.code_44`
`Core0.OgGuardLiveBad.table_0_0`
`Core0.OgGuardLiveBad.table_0_8`
`Core0.OgGuardLiveBad.table_1_0`
`Core0.OgGuardLiveBad.table_1_16`
`Core0.OgGuardLiveBad.table_1_8`
`Core0.OgGuardLiveBad.table_2_0`
`Core0.OgGuardLiveBad.table_3_0`
`Core0.OgGuardLiveBad.table_4_0`
`Core0.OgGuardLiveBad.table_5_0`
`Core0.OgGuardLiveBad.table_6_0`
`Core0.OgGuardLiveBad.table_7_0`
`Core0.OgGuardLiveBad.table_8_0`
`Core0.OgGuardMoveBad.Contracts.evidence_eq`
`Core0.OgGuardMoveBad.Contracts.g_eq`
`Core0.OgGuardMoveBad.Contracts.request_eq`
`Core0.OgGuardMoveBad.Contracts.verdict_type`
`Core0.OgGuardMoveBad.code_0`
`Core0.OgGuardMoveBad.code_22`
`Core0.OgGuardMoveBad.table_0_0`
`Core0.OgGuardMoveBad.table_1_0`
`Core0.OgGuardMoveBad.table_1_8`
`Core0.OgGuardMoveBad.table_2_0`
`Core0.OgGuardMoveBad.table_3_0`
`Core0.OgGuardSelfBad.Contracts.evidence_eq`
`Core0.OgGuardSelfBad.Contracts.g_eq`
`Core0.OgGuardSelfBad.Contracts.request_eq`
`Core0.OgGuardSelfBad.Contracts.verdict_type`
`Core0.OgGuardSelfBad.code_0`
`Core0.OgGuardSelfBad.code_22`
`Core0.OgGuardSelfBad.table_0_0`
`Core0.OgGuardSelfBad.table_0_16`
`Core0.OgGuardSelfBad.table_0_8`
`Core0.OgGuardSelfBad.table_1_0`
`Core0.OgGuardSelfBad.table_2_0`
`Core0.OgGuardSelfBad.table_3_0`
`Core0.OgGuardSelfBad.table_4_0`
`Core0.OgGuardSelfBad.table_5_0`
`Core0.OgGuardSelfBad.table_6_0`
`Core0.OgGuardSelfBad.table_7_0`
`Core0.OgHeadLend.Contracts.evidence_eq`
`Core0.OgHeadLend.Contracts.g_eq`
`Core0.OgHeadLend.Contracts.request_eq`
`Core0.OgHeadLend.Contracts.verdict_type`
`Core0.OgHeadLend.code_0`
`Core0.OgHeadLend.code_22`
`Core0.OgHeadLend.code_44`
`Core0.OgHeadLend.frame_3`
`Core0.OgHeadLend.frame_3_0`
`Core0.OgHeadLend.frame_3_10`
`Core0.OgHeadLend.frame_3_15`
`Core0.OgHeadLend.frame_3_20`
`Core0.OgHeadLend.frame_3_25`
`Core0.OgHeadLend.frame_3_30`
`Core0.OgHeadLend.frame_3_35`
`Core0.OgHeadLend.frame_3_5`
`Core0.OgHeadLend.table_0_0`
`Core0.OgHeadLend.table_10_0`
`Core0.OgHeadLend.table_1_0`
`Core0.OgHeadLend.table_2_0`
`Core0.OgHeadLend.table_3_0`
`Core0.OgHeadLend.table_3_16`
`Core0.OgHeadLend.table_3_24`
`Core0.OgHeadLend.table_3_32`
`Core0.OgHeadLend.table_3_8`
`Core0.OgHeadLend.table_4_0`
`Core0.OgHeadLend.table_5_0`
`Core0.OgHeadLend.table_6_0`
`Core0.OgHeadLend.table_7_0`
`Core0.OgHeadLend.table_8_0`
`Core0.OgHeadLend.table_9_0`
`Core0.OgHeadLendBad.Contracts.evidence_eq`
`Core0.OgHeadLendBad.Contracts.g_eq`
`Core0.OgHeadLendBad.Contracts.request_eq`
`Core0.OgHeadLendBad.Contracts.verdict_type`
`Core0.OgHeadLendBad.code_0`
`Core0.OgHeadLendBad.code_22`
`Core0.OgHeadLendBad.code_44`
`Core0.OgHeadLendBad.table_0_0`
`Core0.OgHeadLendBad.table_10_0`
`Core0.OgHeadLendBad.table_11_0`
`Core0.OgHeadLendBad.table_1_0`
`Core0.OgHeadLendBad.table_2_0`
`Core0.OgHeadLendBad.table_3_0`
`Core0.OgHeadLendBad.table_4_0`
`Core0.OgHeadLendBad.table_4_8`
`Core0.OgHeadLendBad.table_5_0`
`Core0.OgHeadLendBad.table_6_0`
`Core0.OgHeadLendBad.table_7_0`
`Core0.OgHeadLendBad.table_8_0`
`Core0.OgHeadLendBad.table_9_0`
`Core0.OgHeldViaBad.Contracts.evidence_eq`
`Core0.OgHeldViaBad.Contracts.g_eq`
`Core0.OgHeldViaBad.Contracts.request_eq`
`Core0.OgHeldViaBad.Contracts.verdict_type`
`Core0.OgHeldViaBad.code_0`
`Core0.OgHeldViaBad.code_22`
`Core0.OgHeldViaBad.table_0_0`
`Core0.OgHeldViaBad.table_1_0`
`Core0.OgHeldViaBad.table_2_0`
`Core0.OgHeldViaBad.table_3_0`
`Core0.OgHeldViaBad.table_3_8`
`Core0.OgHeldViaBad.table_4_0`
`Core0.OgHeldViaBad.table_5_0`
`Core0.OgHeldViaBad.table_6_0`
`Core0.OgHoist.Contracts.evidence_eq`
`Core0.OgHoist.Contracts.g_eq`
`Core0.OgHoist.Contracts.request_eq`
`Core0.OgHoist.Contracts.verdict_type`
`Core0.OgHoist.code_0`
`Core0.OgHoist.code_22`
`Core0.OgHoist.code_44`
`Core0.OgHoist.code_66`
`Core0.OgHoist.frame_4`
`Core0.OgHoist.frame_4_0`
`Core0.OgHoist.frame_4_5`
`Core0.OgHoist.frame_5`
`Core0.OgHoist.frame_5_0`
`Core0.OgHoist.frame_5_10`
`Core0.OgHoist.frame_5_15`
`Core0.OgHoist.frame_5_20`
`Core0.OgHoist.frame_5_25`
`Core0.OgHoist.frame_5_30`
`Core0.OgHoist.frame_5_35`
`Core0.OgHoist.frame_5_5`
`Core0.OgHoist.table_0_0`
`Core0.OgHoist.table_10_0`
`Core0.OgHoist.table_11_0`
`Core0.OgHoist.table_1_0`
`Core0.OgHoist.table_2_0`
`Core0.OgHoist.table_3_0`
`Core0.OgHoist.table_4_0`
`Core0.OgHoist.table_5_0`
`Core0.OgHoist.table_5_16`
`Core0.OgHoist.table_5_24`
`Core0.OgHoist.table_5_32`
`Core0.OgHoist.table_5_8`
`Core0.OgHoist.table_6_0`
`Core0.OgHoist.table_7_0`
`Core0.OgHoist.table_8_0`
`Core0.OgHoist.table_9_0`
`Core0.OgHoistBad.Contracts.evidence_eq`
`Core0.OgHoistBad.Contracts.g_eq`
`Core0.OgHoistBad.Contracts.request_eq`
`Core0.OgHoistBad.Contracts.verdict_type`
`Core0.OgHoistBad.code_0`
`Core0.OgHoistBad.code_22`
`Core0.OgHoistBad.table_0_0`
`Core0.OgHoistBad.table_1_0`
`Core0.OgHoistBad.table_2_0`
`Core0.OgHoistBad.table_3_0`
`Core0.OgHoistBad.table_4_0`
`Core0.OgHoistBad.table_5_0`
`Core0.OgHoistBad.table_6_0`
`Core0.OgHoistBad.table_7_0`
`Core0.OgHoistBranch.Contracts.evidence_eq`
`Core0.OgHoistBranch.Contracts.g_eq`
`Core0.OgHoistBranch.Contracts.request_eq`
`Core0.OgHoistBranch.Contracts.verdict_type`
`Core0.OgHoistBranch.code_0`
`Core0.OgHoistBranch.code_110`
`Core0.OgHoistBranch.code_132`
`Core0.OgHoistBranch.code_154`
`Core0.OgHoistBranch.code_176`
`Core0.OgHoistBranch.code_198`
`Core0.OgHoistBranch.code_22`
`Core0.OgHoistBranch.code_44`
`Core0.OgHoistBranch.code_66`
`Core0.OgHoistBranch.code_88`
`Core0.OgHoistBranch.frame_0`
`Core0.OgHoistBranch.frame_0_0`
`Core0.OgHoistBranch.frame_0_10`
`Core0.OgHoistBranch.frame_0_5`
`Core0.OgHoistBranch.frame_1`
`Core0.OgHoistBranch.frame_11`
`Core0.OgHoistBranch.frame_11_0`
`Core0.OgHoistBranch.frame_11_10`
`Core0.OgHoistBranch.frame_11_15`
`Core0.OgHoistBranch.frame_11_20`
`Core0.OgHoistBranch.frame_11_25`
`Core0.OgHoistBranch.frame_11_5`
`Core0.OgHoistBranch.frame_12`
`Core0.OgHoistBranch.frame_12_0`
`Core0.OgHoistBranch.frame_12_10`
`Core0.OgHoistBranch.frame_12_5`
`Core0.OgHoistBranch.frame_13`
`Core0.OgHoistBranch.frame_13_0`
`Core0.OgHoistBranch.frame_13_10`
`Core0.OgHoistBranch.frame_13_15`
`Core0.OgHoistBranch.frame_13_20`
`Core0.OgHoistBranch.frame_13_25`
`Core0.OgHoistBranch.frame_13_5`
`Core0.OgHoistBranch.frame_1_0`
`Core0.OgHoistBranch.frame_1_10`
`Core0.OgHoistBranch.frame_1_5`
`Core0.OgHoistBranch.frame_5`
`Core0.OgHoistBranch.frame_5_0`
`Core0.OgHoistBranch.frame_5_10`
`Core0.OgHoistBranch.frame_5_15`
`Core0.OgHoistBranch.frame_5_20`
`Core0.OgHoistBranch.frame_5_5`
`Core0.OgHoistBranch.frame_6`
`Core0.OgHoistBranch.frame_6_0`
`Core0.OgHoistBranch.frame_6_10`
`Core0.OgHoistBranch.frame_6_15`
`Core0.OgHoistBranch.frame_6_5`
`Core0.OgHoistBranch.frame_7`
`Core0.OgHoistBranch.frame_7_0`
`Core0.OgHoistBranch.frame_7_10`
`Core0.OgHoistBranch.frame_7_15`
`Core0.OgHoistBranch.frame_7_20`
`Core0.OgHoistBranch.frame_7_5`
`Core0.OgHoistBranch.frame_8`
`Core0.OgHoistBranch.frame_8_0`
`Core0.OgHoistBranch.frame_8_10`
`Core0.OgHoistBranch.frame_8_15`
`Core0.OgHoistBranch.frame_8_5`
`Core0.OgHoistBranch.frame_9`
`Core0.OgHoistBranch.frame_9_0`
`Core0.OgHoistBranch.frame_9_10`
`Core0.OgHoistBranch.frame_9_15`
`Core0.OgHoistBranch.frame_9_5`
`Core0.OgHoistBranch.function_0`
`Core0.OgHoistBranch.function_1`
`Core0.OgHoistBranch.function_10`
`Core0.OgHoistBranch.function_11`
`Core0.OgHoistBranch.function_12`
`Core0.OgHoistBranch.function_13`
`Core0.OgHoistBranch.function_14`
`Core0.OgHoistBranch.function_15`
`Core0.OgHoistBranch.function_16`
`Core0.OgHoistBranch.function_17`
`Core0.OgHoistBranch.function_18`
`Core0.OgHoistBranch.function_19`
`Core0.OgHoistBranch.function_2`
`Core0.OgHoistBranch.function_3`
`Core0.OgHoistBranch.function_4`
`Core0.OgHoistBranch.function_5`
`Core0.OgHoistBranch.function_6`
`Core0.OgHoistBranch.function_7`
`Core0.OgHoistBranch.function_8`
`Core0.OgHoistBranch.function_9`
`Core0.OgHoistBranch.table_0_0`
`Core0.OgHoistBranch.table_0_8`
`Core0.OgHoistBranch.table_10_0`
`Core0.OgHoistBranch.table_11_0`
`Core0.OgHoistBranch.table_11_16`
`Core0.OgHoistBranch.table_11_24`
`Core0.OgHoistBranch.table_11_8`
`Core0.OgHoistBranch.table_12_0`
`Core0.OgHoistBranch.table_12_8`
`Core0.OgHoistBranch.table_13_0`
`Core0.OgHoistBranch.table_13_16`
`Core0.OgHoistBranch.table_13_24`
`Core0.OgHoistBranch.table_13_8`
`Core0.OgHoistBranch.table_14_0`
`Core0.OgHoistBranch.table_15_0`
`Core0.OgHoistBranch.table_16_0`
`Core0.OgHoistBranch.table_17_0`
`Core0.OgHoistBranch.table_18_0`
`Core0.OgHoistBranch.table_19_0`
`Core0.OgHoistBranch.table_1_0`
`Core0.OgHoistBranch.table_1_8`
`Core0.OgHoistBranch.table_2_0`
`Core0.OgHoistBranch.table_3_0`
`Core0.OgHoistBranch.table_4_0`
`Core0.OgHoistBranch.table_5_0`
`Core0.OgHoistBranch.table_5_16`
`Core0.OgHoistBranch.table_5_8`
`Core0.OgHoistBranch.table_6_0`
`Core0.OgHoistBranch.table_6_16`
`Core0.OgHoistBranch.table_6_8`
`Core0.OgHoistBranch.table_7_0`
`Core0.OgHoistBranch.table_7_16`
`Core0.OgHoistBranch.table_7_8`
`Core0.OgHoistBranch.table_8_0`
`Core0.OgHoistBranch.table_8_16`
`Core0.OgHoistBranch.table_8_8`
`Core0.OgHoistBranch.table_9_0`
`Core0.OgHoistBranch.table_9_16`
`Core0.OgHoistBranch.table_9_8`
`Core0.OgHoistBranchBad.Contracts.evidence_eq`
`Core0.OgHoistBranchBad.Contracts.g_eq`
`Core0.OgHoistBranchBad.Contracts.request_eq`
`Core0.OgHoistBranchBad.Contracts.verdict_type`
`Core0.OgHoistBranchBad.code_0`
`Core0.OgHoistBranchBad.code_22`
`Core0.OgHoistBranchBad.table_0_0`
`Core0.OgHoistBranchBad.table_1_0`
`Core0.OgHoistBranchBad.table_1_16`
`Core0.OgHoistBranchBad.table_1_24`
`Core0.OgHoistBranchBad.table_1_8`
`Core0.OgHoistBranchBad.table_2_0`
`Core0.OgHoistBranchBad.table_3_0`
`Core0.OgHoistBranchBad.table_4_0`
`Core0.OgHoistBranchBad.table_5_0`
`Core0.OgHoistBranchBad.table_6_0`
`Core0.OgHoistLogicBad.Contracts.evidence_eq`
`Core0.OgHoistLogicBad.Contracts.g_eq`
`Core0.OgHoistLogicBad.Contracts.request_eq`
`Core0.OgHoistLogicBad.Contracts.verdict_type`
`Core0.OgHoistLogicBad.code_0`
`Core0.OgHoistLogicBad.code_22`
`Core0.OgHoistLogicBad.table_0_0`
`Core0.OgHoistLogicBad.table_0_16`
`Core0.OgHoistLogicBad.table_0_24`
`Core0.OgHoistLogicBad.table_0_8`
`Core0.OgHoistLogicBad.table_1_0`
`Core0.OgHoistLogicBad.table_2_0`
`Core0.OgHoldParams.Contracts.evidence_eq`
`Core0.OgHoldParams.Contracts.g_eq`
`Core0.OgHoldParams.Contracts.request_eq`
`Core0.OgHoldParams.Contracts.verdict_type`
`Core0.OgHoldParams.code_0`
`Core0.OgHoldParams.code_22`
`Core0.OgHoldParams.code_44`
`Core0.OgHoldParams.code_66`
`Core0.OgHoldParams.frame_1`
`Core0.OgHoldParams.frame_1_0`
`Core0.OgHoldParams.frame_1_10`
`Core0.OgHoldParams.frame_1_5`
`Core0.OgHoldParams.frame_2`
`Core0.OgHoldParams.frame_2_0`
`Core0.OgHoldParams.frame_2_10`
`Core0.OgHoldParams.frame_2_15`
`Core0.OgHoldParams.frame_2_20`
`Core0.OgHoldParams.frame_2_25`
`Core0.OgHoldParams.frame_2_5`
`Core0.OgHoldParams.frame_5`
`Core0.OgHoldParams.frame_5_0`
`Core0.OgHoldParams.frame_5_5`
`Core0.OgHoldParams.frame_6`
`Core0.OgHoldParams.frame_6_0`
`Core0.OgHoldParams.frame_6_10`
`Core0.OgHoldParams.frame_6_5`
`Core0.OgHoldParams.function_0`
`Core0.OgHoldParams.function_1`
`Core0.OgHoldParams.function_10`
`Core0.OgHoldParams.function_11`
`Core0.OgHoldParams.function_12`
`Core0.OgHoldParams.function_2`
`Core0.OgHoldParams.function_3`
`Core0.OgHoldParams.function_4`
`Core0.OgHoldParams.function_5`
`Core0.OgHoldParams.function_6`
`Core0.OgHoldParams.function_7`
`Core0.OgHoldParams.function_8`
`Core0.OgHoldParams.function_9`
`Core0.OgHoldParams.table_0_0`
`Core0.OgHoldParams.table_10_0`
`Core0.OgHoldParams.table_11_0`
`Core0.OgHoldParams.table_12_0`
`Core0.OgHoldParams.table_1_0`
`Core0.OgHoldParams.table_1_8`
`Core0.OgHoldParams.table_2_0`
`Core0.OgHoldParams.table_2_16`
`Core0.OgHoldParams.table_2_24`
`Core0.OgHoldParams.table_2_8`
`Core0.OgHoldParams.table_3_0`
`Core0.OgHoldParams.table_4_0`
`Core0.OgHoldParams.table_5_0`
`Core0.OgHoldParams.table_5_8`
`Core0.OgHoldParams.table_6_0`
`Core0.OgHoldParams.table_6_8`
`Core0.OgHoldParams.table_7_0`
`Core0.OgHoldParams.table_8_0`
`Core0.OgHoldParams.table_9_0`
`Core0.OgHoldParamsBad.Contracts.evidence_eq`
`Core0.OgHoldParamsBad.Contracts.g_eq`
`Core0.OgHoldParamsBad.Contracts.request_eq`
`Core0.OgHoldParamsBad.Contracts.verdict_type`
`Core0.OgHoldParamsBad.code_0`
`Core0.OgHoldParamsBad.code_22`
`Core0.OgHoldParamsBad.table_0_0`
`Core0.OgHoldParamsBad.table_1_0`
`Core0.OgHoldParamsBad.table_2_0`
`Core0.OgHoldParamsBad.table_3_0`
`Core0.OgHoldParamsBad.table_4_0`
`Core0.OgHoldParamsBad.table_5_0`
`Core0.OgIfBranch.Contracts.evidence_eq`
`Core0.OgIfBranch.Contracts.g_eq`
`Core0.OgIfBranch.Contracts.request_eq`
`Core0.OgIfBranch.Contracts.verdict_type`
`Core0.OgIfBranch.code_0`
`Core0.OgIfBranch.code_22`
`Core0.OgIfBranch.code_44`
`Core0.OgIfBranch.code_66`
`Core0.OgIfBranch.code_88`
`Core0.OgIfBranch.frame_0`
`Core0.OgIfBranch.frame_0_0`
`Core0.OgIfBranch.frame_0_10`
`Core0.OgIfBranch.frame_0_5`
`Core0.OgIfBranch.frame_1`
`Core0.OgIfBranch.frame_1_0`
`Core0.OgIfBranch.frame_1_10`
`Core0.OgIfBranch.frame_1_15`
`Core0.OgIfBranch.frame_1_20`
`Core0.OgIfBranch.frame_1_25`
`Core0.OgIfBranch.frame_1_30`
`Core0.OgIfBranch.frame_1_35`
`Core0.OgIfBranch.frame_1_40`
`Core0.OgIfBranch.frame_1_45`
`Core0.OgIfBranch.frame_1_5`
`Core0.OgIfBranch.frame_1_50`
`Core0.OgIfBranch.frame_1_55`
`Core0.OgIfBranch.frame_2`
`Core0.OgIfBranch.frame_2_0`
`Core0.OgIfBranch.frame_2_10`
`Core0.OgIfBranch.frame_2_15`
`Core0.OgIfBranch.frame_2_5`
`Core0.OgIfBranch.function_0`
`Core0.OgIfBranch.function_1`
`Core0.OgIfBranch.function_2`
`Core0.OgIfBranch.function_3`
`Core0.OgIfBranch.function_4`
`Core0.OgIfBranch.function_5`
`Core0.OgIfBranch.function_6`
`Core0.OgIfBranch.function_7`
`Core0.OgIfBranch.function_8`
`Core0.OgIfBranch.table_0_0`
`Core0.OgIfBranch.table_0_8`
`Core0.OgIfBranch.table_1_0`
`Core0.OgIfBranch.table_1_16`
`Core0.OgIfBranch.table_1_24`
`Core0.OgIfBranch.table_1_32`
`Core0.OgIfBranch.table_1_40`
`Core0.OgIfBranch.table_1_48`
`Core0.OgIfBranch.table_1_8`
`Core0.OgIfBranch.table_2_0`
`Core0.OgIfBranch.table_2_16`
`Core0.OgIfBranch.table_2_8`
`Core0.OgIfBranch.table_3_0`
`Core0.OgIfBranch.table_4_0`
`Core0.OgIfBranch.table_5_0`
`Core0.OgIfBranch.table_6_0`
`Core0.OgIfBranch.table_7_0`
`Core0.OgIfBranch.table_8_0`
`Core0.OgIfBranchBad.Contracts.evidence_eq`
`Core0.OgIfBranchBad.Contracts.g_eq`
`Core0.OgIfBranchBad.Contracts.request_eq`
`Core0.OgIfBranchBad.Contracts.verdict_type`
`Core0.OgIfBranchBad.code_0`
`Core0.OgIfBranchBad.code_22`
`Core0.OgIfBranchBad.code_44`
`Core0.OgIfBranchBad.code_66`
`Core0.OgIfBranchBad.code_88`
`Core0.OgIfBranchBad.table_0_0`
`Core0.OgIfBranchBad.table_0_8`
`Core0.OgIfBranchBad.table_1_0`
`Core0.OgIfBranchBad.table_1_16`
`Core0.OgIfBranchBad.table_1_8`
`Core0.OgIfBranchBad.table_2_0`
`Core0.OgIfBranchBad.table_2_8`
`Core0.OgIfBranchBad.table_3_0`
`Core0.OgIfBranchBad.table_4_0`
`Core0.OgIfBranchBad.table_5_0`
`Core0.OgIfBranchBad.table_6_0`
`Core0.OgIfBranchBad.table_7_0`
`Core0.OgIfBranchBad.table_8_0`
`Core0.OgIfBranchBad.table_9_0`
`Core0.OgIfKeepBad.Contracts.evidence_eq`
`Core0.OgIfKeepBad.Contracts.g_eq`
`Core0.OgIfKeepBad.Contracts.request_eq`
`Core0.OgIfKeepBad.Contracts.verdict_type`
`Core0.OgIfKeepBad.code_0`
`Core0.OgIfKeepBad.code_22`
`Core0.OgIfKeepBad.code_44`
`Core0.OgIfKeepBad.code_66`
`Core0.OgIfKeepBad.table_0_0`
`Core0.OgIfKeepBad.table_0_8`
`Core0.OgIfKeepBad.table_1_0`
`Core0.OgIfKeepBad.table_1_16`
`Core0.OgIfKeepBad.table_1_24`
`Core0.OgIfKeepBad.table_1_8`
`Core0.OgIfKeepBad.table_2_0`
`Core0.OgIfKeepBad.table_2_8`
`Core0.OgIfKeepBad.table_3_0`
`Core0.OgIfKeepBad.table_4_0`
`Core0.OgIfKeepBad.table_5_0`
`Core0.OgIfKeepBad.table_6_0`
`Core0.OgIfKeepBad.table_7_0`
`Core0.OgInstance.Contracts.evidence_eq`
`Core0.OgInstance.Contracts.g_eq`
`Core0.OgInstance.Contracts.request_eq`
`Core0.OgInstance.Contracts.verdict_type`
`Core0.OgInstance.code_0`
`Core0.OgInstance.code_22`
`Core0.OgInstance.code_44`
`Core0.OgInstance.frame_0`
`Core0.OgInstance.frame_0_0`
`Core0.OgInstance.frame_0_10`
`Core0.OgInstance.frame_0_15`
`Core0.OgInstance.frame_0_20`
`Core0.OgInstance.frame_0_25`
`Core0.OgInstance.frame_0_5`
`Core0.OgInstance.frame_3`
`Core0.OgInstance.frame_3_0`
`Core0.OgInstance.frame_3_10`
`Core0.OgInstance.frame_3_5`
`Core0.OgInstance.table_0_0`
`Core0.OgInstance.table_0_16`
`Core0.OgInstance.table_0_24`
`Core0.OgInstance.table_0_8`
`Core0.OgInstance.table_1_0`
`Core0.OgInstance.table_2_0`
`Core0.OgInstance.table_3_0`
`Core0.OgInstance.table_3_8`
`Core0.OgInstance.table_4_0`
`Core0.OgInstance.table_5_0`
`Core0.OgInstance.table_6_0`
`Core0.OgInstance.table_7_0`
`Core0.OgInstance.table_8_0`
`Core0.OgInstanceBad.Contracts.evidence_eq`
`Core0.OgInstanceBad.Contracts.g_eq`
`Core0.OgInstanceBad.Contracts.request_eq`
`Core0.OgInstanceBad.Contracts.verdict_type`
`Core0.OgInstanceBad.code_0`
`Core0.OgInstanceBad.table_0_0`
`Core0.OgInstanceBad.table_1_0`
`Core0.OgInstanceBad.table_2_0`
`Core0.OgInstanceBad.table_3_0`
`Core0.OgIsChain.Contracts.evidence_eq`
`Core0.OgIsChain.Contracts.g_eq`
`Core0.OgIsChain.Contracts.request_eq`
`Core0.OgIsChain.Contracts.verdict_type`
`Core0.OgIsChain.code_0`
`Core0.OgIsChain.code_22`
`Core0.OgIsChain.code_44`
`Core0.OgIsChain.frame_1`
`Core0.OgIsChain.frame_1_0`
`Core0.OgIsChain.frame_1_10`
`Core0.OgIsChain.frame_1_15`
`Core0.OgIsChain.frame_1_20`
`Core0.OgIsChain.frame_1_25`
`Core0.OgIsChain.frame_1_30`
`Core0.OgIsChain.frame_1_35`
`Core0.OgIsChain.frame_1_40`
`Core0.OgIsChain.frame_1_5`
`Core0.OgIsChain.table_0_0`
`Core0.OgIsChain.table_1_0`
`Core0.OgIsChain.table_1_16`
`Core0.OgIsChain.table_1_24`
`Core0.OgIsChain.table_1_32`
`Core0.OgIsChain.table_1_40`
`Core0.OgIsChain.table_1_8`
`Core0.OgIsChain.table_2_0`
`Core0.OgIsChain.table_3_0`
`Core0.OgIsChain.table_4_0`
`Core0.OgIsChain.table_5_0`
`Core0.OgIsChainBad.Contracts.evidence_eq`
`Core0.OgIsChainBad.Contracts.g_eq`
`Core0.OgIsChainBad.Contracts.request_eq`
`Core0.OgIsChainBad.Contracts.verdict_type`
`Core0.OgIsChainBad.code_0`
`Core0.OgIsChainBad.code_22`
`Core0.OgIsChainBad.table_0_0`
`Core0.OgIsChainBad.table_1_0`
`Core0.OgIsChainBad.table_1_8`
`Core0.OgIsChainBad.table_2_0`
`Core0.OgIsChainBad.table_3_0`
`Core0.OgLiteralTemp.Contracts.evidence_eq`
`Core0.OgLiteralTemp.Contracts.g_eq`
`Core0.OgLiteralTemp.Contracts.request_eq`
`Core0.OgLiteralTemp.Contracts.verdict_type`
`Core0.OgLiteralTemp.code_0`
`Core0.OgLiteralTemp.code_22`
`Core0.OgLiteralTemp.code_44`
`Core0.OgLiteralTemp.frame_0`
`Core0.OgLiteralTemp.frame_0_0`
`Core0.OgLiteralTemp.frame_0_10`
`Core0.OgLiteralTemp.frame_0_5`
`Core0.OgLiteralTemp.frame_1`
`Core0.OgLiteralTemp.frame_1_0`
`Core0.OgLiteralTemp.frame_1_5`
`Core0.OgLiteralTemp.frame_2`
`Core0.OgLiteralTemp.frame_2_0`
`Core0.OgLiteralTemp.frame_2_10`
`Core0.OgLiteralTemp.frame_2_15`
`Core0.OgLiteralTemp.frame_2_20`
`Core0.OgLiteralTemp.frame_2_5`
`Core0.OgLiteralTemp.table_0_0`
`Core0.OgLiteralTemp.table_0_8`
`Core0.OgLiteralTemp.table_1_0`
`Core0.OgLiteralTemp.table_2_0`
`Core0.OgLiteralTemp.table_2_16`
`Core0.OgLiteralTemp.table_2_8`
`Core0.OgLiteralTemp.table_3_0`
`Core0.OgLiteralTemp.table_4_0`
`Core0.OgLiteralTemp.table_5_0`
`Core0.OgLiteralTemp.table_6_0`
`Core0.OgLiteralTemp.table_7_0`
`Core0.OgLiteralTemp.table_8_0`
`Core0.OgLiteralTempBad.Contracts.evidence_eq`
`Core0.OgLiteralTempBad.Contracts.g_eq`
`Core0.OgLiteralTempBad.Contracts.request_eq`
`Core0.OgLiteralTempBad.Contracts.verdict_type`
`Core0.OgLiteralTempBad.code_0`
`Core0.OgLiteralTempBad.table_0_0`
`Core0.OgLiteralTempBad.table_1_0`
`Core0.OgLiteralTempBad.table_2_0`
`Core0.OgLiteralTempBad.table_3_0`
`Core0.OgLiteralTempBad.table_4_0`
`Core0.OgLogic.Contracts.evidence_eq`
`Core0.OgLogic.Contracts.g_eq`
`Core0.OgLogic.Contracts.request_eq`
`Core0.OgLogic.Contracts.verdict_type`
`Core0.OgLogic.code_0`
`Core0.OgLogic.code_22`
`Core0.OgLogic.frame_2`
`Core0.OgLogic.frame_2_0`
`Core0.OgLogic.frame_2_10`
`Core0.OgLogic.frame_2_15`
`Core0.OgLogic.frame_2_5`
`Core0.OgLogic.table_0_0`
`Core0.OgLogic.table_1_0`
`Core0.OgLogic.table_2_0`
`Core0.OgLogic.table_2_16`
`Core0.OgLogic.table_2_8`
`Core0.OgLogic.table_3_0`
`Core0.OgLogic.table_4_0`
`Core0.OgLogic.table_5_0`
`Core0.OgLogic.table_6_0`
`Core0.OgLogicBad.Contracts.evidence_eq`
`Core0.OgLogicBad.Contracts.g_eq`
`Core0.OgLogicBad.Contracts.request_eq`
`Core0.OgLogicBad.Contracts.verdict_type`
`Core0.OgLogicBad.code_0`
`Core0.OgLogicBad.code_22`
`Core0.OgLogicBad.table_0_0`
`Core0.OgLogicBad.table_1_0`
`Core0.OgLogicBad.table_2_0`
`Core0.OgLogicBad.table_2_16`
`Core0.OgLogicBad.table_2_8`
`Core0.OgLogicBad.table_3_0`
`Core0.OgLogicBad.table_4_0`
`Core0.OgLogicBad.table_5_0`
`Core0.OgLogicBad.table_6_0`
`Core0.OgLogicCalls.Contracts.evidence_eq`
`Core0.OgLogicCalls.Contracts.g_eq`
`Core0.OgLogicCalls.Contracts.request_eq`
`Core0.OgLogicCalls.Contracts.verdict_type`
`Core0.OgLogicCalls.code_0`
`Core0.OgLogicCalls.code_22`
`Core0.OgLogicCalls.code_44`
`Core0.OgLogicCalls.frame_2`
`Core0.OgLogicCalls.frame_2_0`
`Core0.OgLogicCalls.frame_2_5`
`Core0.OgLogicCalls.frame_3`
`Core0.OgLogicCalls.frame_3_0`
`Core0.OgLogicCalls.frame_3_10`
`Core0.OgLogicCalls.frame_3_15`
`Core0.OgLogicCalls.frame_3_20`
`Core0.OgLogicCalls.frame_3_25`
`Core0.OgLogicCalls.frame_3_30`
`Core0.OgLogicCalls.frame_3_35`
`Core0.OgLogicCalls.frame_3_5`
`Core0.OgLogicCalls.table_0_0`
`Core0.OgLogicCalls.table_1_0`
`Core0.OgLogicCalls.table_2_0`
`Core0.OgLogicCalls.table_2_8`
`Core0.OgLogicCalls.table_3_0`
`Core0.OgLogicCalls.table_3_16`
`Core0.OgLogicCalls.table_3_24`
`Core0.OgLogicCalls.table_3_32`
`Core0.OgLogicCalls.table_3_8`
`Core0.OgLogicCalls.table_4_0`
`Core0.OgLogicCalls.table_5_0`
`Core0.OgLogicCalls.table_6_0`
`Core0.OgLoopBreak.Contracts.evidence_eq`
`Core0.OgLoopBreak.Contracts.g_eq`
`Core0.OgLoopBreak.Contracts.request_eq`
`Core0.OgLoopBreak.Contracts.verdict_type`
`Core0.OgLoopBreak.code_0`
`Core0.OgLoopBreak.code_22`
`Core0.OgLoopBreak.frame_0`
`Core0.OgLoopBreak.frame_0_0`
`Core0.OgLoopBreak.frame_0_10`
`Core0.OgLoopBreak.frame_0_15`
`Core0.OgLoopBreak.frame_0_20`
`Core0.OgLoopBreak.frame_0_5`
`Core0.OgLoopBreak.table_0_0`
`Core0.OgLoopBreak.table_0_16`
`Core0.OgLoopBreak.table_0_8`
`Core0.OgLoopBreak.table_1_0`
`Core0.OgLoopBreak.table_2_0`
`Core0.OgLoopBreak.table_3_0`
`Core0.OgLoopBreak.table_4_0`
`Core0.OgMatchMove.Contracts.evidence_eq`
`Core0.OgMatchMove.Contracts.g_eq`
`Core0.OgMatchMove.Contracts.request_eq`
`Core0.OgMatchMove.Contracts.verdict_type`
`Core0.OgMatchMove.code_0`
`Core0.OgMatchMove.code_22`
`Core0.OgMatchMove.code_44`
`Core0.OgMatchMove.code_66`
`Core0.OgMatchMove.frame_0`
`Core0.OgMatchMove.frame_0_0`
`Core0.OgMatchMove.frame_0_10`
`Core0.OgMatchMove.frame_0_5`
`Core0.OgMatchMove.frame_1`
`Core0.OgMatchMove.frame_1_0`
`Core0.OgMatchMove.frame_1_10`
`Core0.OgMatchMove.frame_1_15`
`Core0.OgMatchMove.frame_1_20`
`Core0.OgMatchMove.frame_1_5`
`Core0.OgMatchMove.frame_2`
`Core0.OgMatchMove.frame_2_0`
`Core0.OgMatchMove.frame_2_10`
`Core0.OgMatchMove.frame_2_15`
`Core0.OgMatchMove.frame_2_20`
`Core0.OgMatchMove.frame_2_25`
`Core0.OgMatchMove.frame_2_30`
`Core0.OgMatchMove.frame_2_35`
`Core0.OgMatchMove.frame_2_40`
`Core0.OgMatchMove.frame_2_45`
`Core0.OgMatchMove.frame_2_5`
`Core0.OgMatchMove.frame_2_50`
`Core0.OgMatchMove.frame_2_55`
`Core0.OgMatchMove.function_0`
`Core0.OgMatchMove.function_1`
`Core0.OgMatchMove.function_2`
`Core0.OgMatchMove.function_3`
`Core0.OgMatchMove.function_4`
`Core0.OgMatchMove.function_5`
`Core0.OgMatchMove.function_6`
`Core0.OgMatchMove.function_7`
`Core0.OgMatchMove.function_8`
`Core0.OgMatchMove.table_0_0`
`Core0.OgMatchMove.table_0_8`
`Core0.OgMatchMove.table_1_0`
`Core0.OgMatchMove.table_1_16`
`Core0.OgMatchMove.table_1_8`
`Core0.OgMatchMove.table_2_0`
`Core0.OgMatchMove.table_2_16`
`Core0.OgMatchMove.table_2_24`
`Core0.OgMatchMove.table_2_32`
`Core0.OgMatchMove.table_2_40`
`Core0.OgMatchMove.table_2_48`
`Core0.OgMatchMove.table_2_56`
`Core0.OgMatchMove.table_2_8`
`Core0.OgMatchMove.table_3_0`
`Core0.OgMatchMove.table_4_0`
`Core0.OgMatchMove.table_5_0`
`Core0.OgMatchMove.table_6_0`
`Core0.OgMatchMove.table_7_0`
`Core0.OgMatchMove.table_8_0`
`Core0.OgMatchText.Contracts.evidence_eq`
`Core0.OgMatchText.Contracts.g_eq`
`Core0.OgMatchText.Contracts.request_eq`
`Core0.OgMatchText.Contracts.verdict_type`
`Core0.OgMatchText.code_0`
`Core0.OgMatchText.code_22`
`Core0.OgMatchText.code_44`
`Core0.OgMatchText.code_66`
`Core0.OgMatchText.frame_0`
`Core0.OgMatchText.frame_0_0`
`Core0.OgMatchText.frame_0_10`
`Core0.OgMatchText.frame_0_5`
`Core0.OgMatchText.frame_1`
`Core0.OgMatchText.frame_1_0`
`Core0.OgMatchText.frame_1_10`
`Core0.OgMatchText.frame_1_5`
`Core0.OgMatchText.frame_2`
`Core0.OgMatchText.frame_2_0`
`Core0.OgMatchText.frame_2_10`
`Core0.OgMatchText.frame_2_5`
`Core0.OgMatchText.frame_3`
`Core0.OgMatchText.frame_3_0`
`Core0.OgMatchText.frame_3_10`
`Core0.OgMatchText.frame_3_15`
`Core0.OgMatchText.frame_3_20`
`Core0.OgMatchText.frame_3_25`
`Core0.OgMatchText.frame_3_5`
`Core0.OgMatchText.frame_4`
`Core0.OgMatchText.frame_4_0`
`Core0.OgMatchText.frame_4_10`
`Core0.OgMatchText.frame_4_5`
`Core0.OgMatchText.function_0`
`Core0.OgMatchText.function_1`
`Core0.OgMatchText.function_2`
`Core0.OgMatchText.function_3`
`Core0.OgMatchText.function_4`
`Core0.OgMatchText.function_5`
`Core0.OgMatchText.function_6`
`Core0.OgMatchText.function_7`
`Core0.OgMatchText.function_8`
`Core0.OgMatchText.table_0_0`
`Core0.OgMatchText.table_0_8`
`Core0.OgMatchText.table_1_0`
`Core0.OgMatchText.table_1_8`
`Core0.OgMatchText.table_2_0`
`Core0.OgMatchText.table_2_8`
`Core0.OgMatchText.table_3_0`
`Core0.OgMatchText.table_3_16`
`Core0.OgMatchText.table_3_24`
`Core0.OgMatchText.table_3_8`
`Core0.OgMatchText.table_4_0`
`Core0.OgMatchText.table_4_8`
`Core0.OgMatchText.table_5_0`
`Core0.OgMatchText.table_6_0`
`Core0.OgMatchText.table_7_0`
`Core0.OgMatchText.table_8_0`
`Core0.OgMatchTextBad.Contracts.evidence_eq`
`Core0.OgMatchTextBad.Contracts.g_eq`
`Core0.OgMatchTextBad.Contracts.request_eq`
`Core0.OgMatchTextBad.Contracts.verdict_type`
`Core0.OgMatchTextBad.code_0`
`Core0.OgMatchTextBad.code_22`
`Core0.OgMatchTextBad.table_0_0`
`Core0.OgMatchTextBad.table_1_0`
`Core0.OgMatchTextBad.table_2_0`
`Core0.OgMatchTextBad.table_3_0`
`Core0.OgMatchTextBad.table_4_0`
`Core0.OgMatchTextBad.table_5_0`
`Core0.OgMatchTextBad.table_6_0`
`Core0.OgMatchViewBad.Contracts.evidence_eq`
`Core0.OgMatchViewBad.Contracts.g_eq`
`Core0.OgMatchViewBad.Contracts.request_eq`
`Core0.OgMatchViewBad.Contracts.verdict_type`
`Core0.OgMatchViewBad.code_0`
`Core0.OgMatchViewBad.code_22`
`Core0.OgMatchViewBad.table_0_0`
`Core0.OgMatchViewBad.table_0_16`
`Core0.OgMatchViewBad.table_0_8`
`Core0.OgMatchViewBad.table_1_0`
`Core0.OgMatchViewBad.table_2_0`
`Core0.OgMethodView.Contracts.evidence_eq`
`Core0.OgMethodView.Contracts.g_eq`
`Core0.OgMethodView.Contracts.request_eq`
`Core0.OgMethodView.Contracts.verdict_type`
`Core0.OgMethodView.code_0`
`Core0.OgMethodView.table_0_0`
`Core0.OgMethodView.table_0_8`
`Core0.OgMethodView.table_1_0`
`Core0.OgNestedPat.Contracts.evidence_eq`
`Core0.OgNestedPat.Contracts.g_eq`
`Core0.OgNestedPat.Contracts.request_eq`
`Core0.OgNestedPat.Contracts.verdict_type`
`Core0.OgNestedPat.code_0`
`Core0.OgNestedPat.code_22`
`Core0.OgNestedPat.code_44`
`Core0.OgNestedPat.code_66`
`Core0.OgNestedPat.frame_0`
`Core0.OgNestedPat.frame_0_0`
`Core0.OgNestedPat.frame_0_10`
`Core0.OgNestedPat.frame_0_15`
`Core0.OgNestedPat.frame_0_20`
`Core0.OgNestedPat.frame_0_25`
`Core0.OgNestedPat.frame_0_30`
`Core0.OgNestedPat.frame_0_5`
`Core0.OgNestedPat.frame_1`
`Core0.OgNestedPat.frame_1_0`
`Core0.OgNestedPat.frame_1_10`
`Core0.OgNestedPat.frame_1_5`
`Core0.OgNestedPat.frame_2`
`Core0.OgNestedPat.frame_2_0`
`Core0.OgNestedPat.frame_2_5`
`Core0.OgNestedPat.frame_3`
`Core0.OgNestedPat.frame_3_0`
`Core0.OgNestedPat.frame_3_10`
`Core0.OgNestedPat.frame_3_15`
`Core0.OgNestedPat.frame_3_5`
`Core0.OgNestedPat.function_0`
`Core0.OgNestedPat.function_1`
`Core0.OgNestedPat.function_2`
`Core0.OgNestedPat.function_3`
`Core0.OgNestedPat.function_4`
`Core0.OgNestedPat.function_5`
`Core0.OgNestedPat.function_6`
`Core0.OgNestedPat.function_7`
`Core0.OgNestedPat.function_8`
`Core0.OgNestedPat.function_9`
`Core0.OgNestedPat.table_0_0`
`Core0.OgNestedPat.table_0_16`
`Core0.OgNestedPat.table_0_24`
`Core0.OgNestedPat.table_0_8`
`Core0.OgNestedPat.table_1_0`
`Core0.OgNestedPat.table_1_8`
`Core0.OgNestedPat.table_2_0`
`Core0.OgNestedPat.table_3_0`
`Core0.OgNestedPat.table_3_16`
`Core0.OgNestedPat.table_3_8`
`Core0.OgNestedPat.table_4_0`
`Core0.OgNestedPat.table_5_0`
`Core0.OgNestedPat.table_6_0`
`Core0.OgNestedPat.table_7_0`
`Core0.OgNestedPat.table_8_0`
`Core0.OgNestedPat.table_9_0`
`Core0.OgNestedPatBad.Contracts.evidence_eq`
`Core0.OgNestedPatBad.Contracts.g_eq`
`Core0.OgNestedPatBad.Contracts.request_eq`
`Core0.OgNestedPatBad.Contracts.verdict_type`
`Core0.OgNestedPatBad.code_0`
`Core0.OgNestedPatBad.code_22`
`Core0.OgNestedPatBad.table_0_0`
`Core0.OgNestedPatBad.table_0_16`
`Core0.OgNestedPatBad.table_0_8`
`Core0.OgNestedPatBad.table_1_0`
`Core0.OgNestedPatBad.table_2_0`
`Core0.OgNestedPatBad.table_3_0`
`Core0.OgNestedPatBad.table_4_0`
`Core0.OgNestedPatBad.table_5_0`
`Core0.OgNestedPatBad.table_6_0`
`Core0.OgNestedPatBad.table_7_0`
`Core0.OgNever.Contracts.evidence_eq`
`Core0.OgNever.Contracts.g_eq`
`Core0.OgNever.Contracts.request_eq`
`Core0.OgNever.Contracts.verdict_type`
`Core0.OgNever.code_0`
`Core0.OgNever.code_22`
`Core0.OgNever.frame_1`
`Core0.OgNever.frame_1_0`
`Core0.OgNever.frame_1_5`
`Core0.OgNever.frame_2`
`Core0.OgNever.frame_2_0`
`Core0.OgNever.frame_2_10`
`Core0.OgNever.frame_2_15`
`Core0.OgNever.frame_2_5`
`Core0.OgNever.frame_3`
`Core0.OgNever.frame_3_0`
`Core0.OgNever.frame_3_5`
`Core0.OgNever.table_0_0`
`Core0.OgNever.table_1_0`
`Core0.OgNever.table_1_8`
`Core0.OgNever.table_2_0`
`Core0.OgNever.table_2_16`
`Core0.OgNever.table_2_8`
`Core0.OgNever.table_3_0`
`Core0.OgNever.table_4_0`
`Core0.OgNeverBad.Contracts.evidence_eq`
`Core0.OgNeverBad.Contracts.g_eq`
`Core0.OgNeverBad.Contracts.request_eq`
`Core0.OgNeverBad.Contracts.verdict_type`
`Core0.OgNeverBad.code_0`
`Core0.OgNeverBad.code_22`
`Core0.OgNeverBad.table_0_0`
`Core0.OgNeverBad.table_1_0`
`Core0.OgNeverBad.table_1_8`
`Core0.OgNeverBad.table_2_0`
`Core0.OgNeverBad.table_3_0`
`Core0.OgNeverBad.table_4_0`
`Core0.OgOrCopy.Contracts.evidence_eq`
`Core0.OgOrCopy.Contracts.g_eq`
`Core0.OgOrCopy.Contracts.request_eq`
`Core0.OgOrCopy.Contracts.verdict_type`
`Core0.OgOrCopy.code_0`
`Core0.OgOrCopy.code_22`
`Core0.OgOrCopy.code_44`
`Core0.OgOrCopy.frame_0`
`Core0.OgOrCopy.frame_0_0`
`Core0.OgOrCopy.frame_0_10`
`Core0.OgOrCopy.frame_0_15`
`Core0.OgOrCopy.frame_0_20`
`Core0.OgOrCopy.frame_0_5`
`Core0.OgOrCopy.frame_1`
`Core0.OgOrCopy.frame_1_0`
`Core0.OgOrCopy.frame_1_5`
`Core0.OgOrCopy.frame_2`
`Core0.OgOrCopy.frame_2_0`
`Core0.OgOrCopy.frame_2_10`
`Core0.OgOrCopy.frame_2_15`
`Core0.OgOrCopy.frame_2_5`
`Core0.OgOrCopy.table_0_0`
`Core0.OgOrCopy.table_0_16`
`Core0.OgOrCopy.table_0_8`
`Core0.OgOrCopy.table_1_0`
`Core0.OgOrCopy.table_1_8`
`Core0.OgOrCopy.table_2_0`
`Core0.OgOrCopy.table_2_16`
`Core0.OgOrCopy.table_2_8`
`Core0.OgOrCopy.table_3_0`
`Core0.OgOrCopy.table_4_0`
`Core0.OgOrCopy.table_5_0`
`Core0.OgOrCopy.table_6_0`
`Core0.OgOrCopy.table_7_0`
`Core0.OgOrCopy.table_8_0`
`Core0.OgOrCopy.table_9_0`
`Core0.OgOrCopyBad.Contracts.evidence_eq`
`Core0.OgOrCopyBad.Contracts.g_eq`
`Core0.OgOrCopyBad.Contracts.request_eq`
`Core0.OgOrCopyBad.Contracts.verdict_type`
`Core0.OgOrCopyBad.code_0`
`Core0.OgOrCopyBad.code_22`
`Core0.OgOrCopyBad.table_0_0`
`Core0.OgOrCopyBad.table_1_0`
`Core0.OgOrPattern.Contracts.evidence_eq`
`Core0.OgOrPattern.Contracts.g_eq`
`Core0.OgOrPattern.Contracts.request_eq`
`Core0.OgOrPattern.Contracts.verdict_type`
`Core0.OgOrPattern.code_0`
`Core0.OgOrPattern.code_22`
`Core0.OgOrPattern.frame_0`
`Core0.OgOrPattern.frame_0_0`
`Core0.OgOrPattern.frame_0_5`
`Core0.OgOrPattern.frame_1`
`Core0.OgOrPattern.frame_1_0`
`Core0.OgOrPattern.frame_1_10`
`Core0.OgOrPattern.frame_1_5`
`Core0.OgOrPattern.frame_2`
`Core0.OgOrPattern.frame_2_0`
`Core0.OgOrPattern.frame_2_5`
`Core0.OgOrPattern.table_0_0`
`Core0.OgOrPattern.table_0_8`
`Core0.OgOrPattern.table_1_0`
`Core0.OgOrPattern.table_1_8`
`Core0.OgOrPattern.table_2_0`
`Core0.OgOrPattern.table_2_8`
`Core0.OgOrPattern.table_3_0`
`Core0.OgOrPattern.table_4_0`
`Core0.OgOrPattern.table_5_0`
`Core0.OgOrPatternBad.Contracts.evidence_eq`
`Core0.OgOrPatternBad.Contracts.g_eq`
`Core0.OgOrPatternBad.Contracts.request_eq`
`Core0.OgOrPatternBad.Contracts.verdict_type`
`Core0.OgOrPatternBad.code_0`
`Core0.OgOrPatternBad.code_22`
`Core0.OgOrPatternBad.table_0_0`
`Core0.OgOrPatternBad.table_1_0`
`Core0.OgOrPatternBad.table_1_16`
`Core0.OgOrPatternBad.table_1_24`
`Core0.OgOrPatternBad.table_1_8`
`Core0.OgOrPatternBad.table_2_0`
`Core0.OgOrPatternBad.table_3_0`
`Core0.OgOwnIndex.Contracts.evidence_eq`
`Core0.OgOwnIndex.Contracts.g_eq`
`Core0.OgOwnIndex.Contracts.request_eq`
`Core0.OgOwnIndex.Contracts.verdict_type`
`Core0.OgOwnIndex.code_0`
`Core0.OgOwnIndex.code_22`
`Core0.OgOwnIndex.frame_3`
`Core0.OgOwnIndex.frame_3_0`
`Core0.OgOwnIndex.frame_3_5`
`Core0.OgOwnIndex.table_0_0`
`Core0.OgOwnIndex.table_1_0`
`Core0.OgOwnIndex.table_2_0`
`Core0.OgOwnIndex.table_3_0`
`Core0.OgOwnIndex.table_3_8`
`Core0.OgOwnIndex.table_4_0`
`Core0.OgOwnIndex.table_5_0`
`Core0.OgOwnIndex.table_6_0`
`Core0.OgOwnIndex.table_7_0`
`Core0.OgOwnIndexBad.Contracts.evidence_eq`
`Core0.OgOwnIndexBad.Contracts.g_eq`
`Core0.OgOwnIndexBad.Contracts.request_eq`
`Core0.OgOwnIndexBad.Contracts.verdict_type`
`Core0.OgOwnIndexBad.code_0`
`Core0.OgOwnIndexBad.table_0_0`
`Core0.OgOwnIndexBad.table_0_8`
`Core0.OgOwnIndexBad.table_1_0`
`Core0.OgOwnIndexBad.table_2_0`
`Core0.OgOwnedFirst.Contracts.evidence_eq`
`Core0.OgOwnedFirst.Contracts.g_eq`
`Core0.OgOwnedFirst.Contracts.request_eq`
`Core0.OgOwnedFirst.Contracts.verdict_type`
`Core0.OgOwnedFirst.code_0`
`Core0.OgOwnedFirst.code_22`
`Core0.OgOwnedFirst.code_44`
`Core0.OgOwnedFirst.code_66`
`Core0.OgOwnedFirst.frame_5`
`Core0.OgOwnedFirst.frame_5_0`
`Core0.OgOwnedFirst.frame_5_10`
`Core0.OgOwnedFirst.frame_5_15`
`Core0.OgOwnedFirst.frame_5_20`
`Core0.OgOwnedFirst.frame_5_25`
`Core0.OgOwnedFirst.frame_5_30`
`Core0.OgOwnedFirst.frame_5_35`
`Core0.OgOwnedFirst.frame_5_40`
`Core0.OgOwnedFirst.frame_5_5`
`Core0.OgOwnedFirst.table_0_0`
`Core0.OgOwnedFirst.table_10_0`
`Core0.OgOwnedFirst.table_11_0`
`Core0.OgOwnedFirst.table_12_0`
`Core0.OgOwnedFirst.table_13_0`
`Core0.OgOwnedFirst.table_1_0`
`Core0.OgOwnedFirst.table_2_0`
`Core0.OgOwnedFirst.table_3_0`
`Core0.OgOwnedFirst.table_4_0`
`Core0.OgOwnedFirst.table_5_0`
`Core0.OgOwnedFirst.table_5_16`
`Core0.OgOwnedFirst.table_5_24`
`Core0.OgOwnedFirst.table_5_32`
`Core0.OgOwnedFirst.table_5_40`
`Core0.OgOwnedFirst.table_5_8`
`Core0.OgOwnedFirst.table_6_0`
`Core0.OgOwnedFirst.table_7_0`
`Core0.OgOwnedFirst.table_8_0`
`Core0.OgOwnedFirst.table_9_0`
`Core0.OgOwnedFirstBad.Contracts.evidence_eq`
`Core0.OgOwnedFirstBad.Contracts.g_eq`
`Core0.OgOwnedFirstBad.Contracts.request_eq`
`Core0.OgOwnedFirstBad.Contracts.verdict_type`
`Core0.OgOwnedFirstBad.code_0`
`Core0.OgOwnedFirstBad.code_22`
`Core0.OgOwnedFirstBad.table_0_0`
`Core0.OgOwnedFirstBad.table_1_0`
`Core0.OgOwnedFirstBad.table_2_0`
`Core0.OgOwnedFirstBad.table_2_16`
`Core0.OgOwnedFirstBad.table_2_8`
`Core0.OgOwnedFirstBad.table_3_0`
`Core0.OgOwnedFirstBad.table_4_0`
`Core0.OgOwnedFirstBad.table_5_0`
`Core0.OgOwnedFirstBad.table_6_0`
`Core0.OgOwnedFirstBad.table_7_0`
`Core0.OgOwnedFirstBad.table_8_0`
`Core0.OgOwnedFirstBad.table_9_0`
`Core0.OgOwnedSecondBad.Contracts.evidence_eq`
`Core0.OgOwnedSecondBad.Contracts.g_eq`
`Core0.OgOwnedSecondBad.Contracts.request_eq`
`Core0.OgOwnedSecondBad.Contracts.verdict_type`
`Core0.OgOwnedSecondBad.code_0`
`Core0.OgOwnedSecondBad.code_22`
`Core0.OgOwnedSecondBad.code_44`
`Core0.OgOwnedSecondBad.table_0_0`
`Core0.OgOwnedSecondBad.table_10_0`
`Core0.OgOwnedSecondBad.table_11_0`
`Core0.OgOwnedSecondBad.table_1_0`
`Core0.OgOwnedSecondBad.table_2_0`
`Core0.OgOwnedSecondBad.table_3_0`
`Core0.OgOwnedSecondBad.table_3_16`
`Core0.OgOwnedSecondBad.table_3_8`
`Core0.OgOwnedSecondBad.table_4_0`
`Core0.OgOwnedSecondBad.table_5_0`
`Core0.OgOwnedSecondBad.table_6_0`
`Core0.OgOwnedSecondBad.table_7_0`
`Core0.OgOwnedSecondBad.table_8_0`
`Core0.OgOwnedSecondBad.table_9_0`
`Core0.OgPairAlias.Contracts.evidence_eq`
`Core0.OgPairAlias.Contracts.g_eq`
`Core0.OgPairAlias.Contracts.request_eq`
`Core0.OgPairAlias.Contracts.verdict_type`
`Core0.OgPairAlias.code_0`
`Core0.OgPairAlias.frame_0`
`Core0.OgPairAlias.frame_0_0`
`Core0.OgPairAlias.frame_0_10`
`Core0.OgPairAlias.frame_0_15`
`Core0.OgPairAlias.frame_0_5`
`Core0.OgPairAlias.table_0_0`
`Core0.OgPairAlias.table_0_16`
`Core0.OgPairAlias.table_0_8`
`Core0.OgPairAlias.table_1_0`
`Core0.OgPairAlias.table_2_0`
`Core0.OgPairArgument.Contracts.evidence_eq`
`Core0.OgPairArgument.Contracts.g_eq`
`Core0.OgPairArgument.Contracts.request_eq`
`Core0.OgPairArgument.Contracts.verdict_type`
`Core0.OgPairArgument.code_0`
`Core0.OgPairArgument.frame_2`
`Core0.OgPairArgument.frame_2_0`
`Core0.OgPairArgument.frame_2_5`
`Core0.OgPairArgument.table_0_0`
`Core0.OgPairArgument.table_1_0`
`Core0.OgPairArgument.table_2_0`
`Core0.OgPairArgument.table_3_0`
`Core0.OgPairArgument.table_4_0`
`Core0.OgPairArgument.table_5_0`
`Core0.OgPairArgumentBad.Contracts.evidence_eq`
`Core0.OgPairArgumentBad.Contracts.g_eq`
`Core0.OgPairArgumentBad.Contracts.request_eq`
`Core0.OgPairArgumentBad.Contracts.verdict_type`
`Core0.OgPairArgumentBad.code_0`
`Core0.OgPairArgumentBad.code_22`
`Core0.OgPairArgumentBad.table_0_0`
`Core0.OgPairArgumentBad.table_1_0`
`Core0.OgPairArgumentBad.table_2_0`
`Core0.OgPairArgumentBad.table_3_0`
`Core0.OgPairArgumentBad.table_4_0`
`Core0.OgPairArgumentBad.table_5_0`
`Core0.OgPairArgumentClosure.Contracts.evidence_eq`
`Core0.OgPairArgumentClosure.Contracts.g_eq`
`Core0.OgPairArgumentClosure.Contracts.request_eq`
`Core0.OgPairArgumentClosure.Contracts.verdict_type`
`Core0.OgPairArgumentClosure.code_0`
`Core0.OgPairArgumentClosure.code_22`
`Core0.OgPairArgumentClosure.frame_0`
`Core0.OgPairArgumentClosure.frame_0_0`
`Core0.OgPairArgumentClosure.frame_0_10`
`Core0.OgPairArgumentClosure.frame_0_15`
`Core0.OgPairArgumentClosure.frame_0_20`
`Core0.OgPairArgumentClosure.frame_0_5`
`Core0.OgPairArgumentClosure.table_0_0`
`Core0.OgPairArgumentClosure.table_0_16`
`Core0.OgPairArgumentClosure.table_0_8`
`Core0.OgPairArgumentClosure.table_1_0`
`Core0.OgPairArgumentClosure.table_2_0`
`Core0.OgPairArgumentClosureBad.Contracts.evidence_eq`
`Core0.OgPairArgumentClosureBad.Contracts.g_eq`
`Core0.OgPairArgumentClosureBad.Contracts.request_eq`
`Core0.OgPairArgumentClosureBad.Contracts.verdict_type`
`Core0.OgPairArgumentClosureBad.code_0`
`Core0.OgPairArgumentClosureBad.table_0_0`
`Core0.OgPairArgumentClosureBad.table_1_0`
`Core0.OgPairArgumentClosureBad.table_2_0`
`Core0.OgPairArgumentTake.Contracts.evidence_eq`
`Core0.OgPairArgumentTake.Contracts.g_eq`
`Core0.OgPairArgumentTake.Contracts.request_eq`
`Core0.OgPairArgumentTake.Contracts.verdict_type`
`Core0.OgPairArgumentTake.code_0`
`Core0.OgPairArgumentTake.code_22`
`Core0.OgPairArgumentTake.frame_2`
`Core0.OgPairArgumentTake.frame_2_0`
`Core0.OgPairArgumentTake.frame_2_10`
`Core0.OgPairArgumentTake.frame_2_5`
`Core0.OgPairArgumentTake.table_0_0`
`Core0.OgPairArgumentTake.table_1_0`
`Core0.OgPairArgumentTake.table_2_0`
`Core0.OgPairArgumentTake.table_2_8`
`Core0.OgPairArgumentTake.table_3_0`
`Core0.OgPairArgumentTake.table_4_0`
`Core0.OgPairArgumentTake.table_5_0`
`Core0.OgPairArgumentTakeBad.Contracts.evidence_eq`
`Core0.OgPairArgumentTakeBad.Contracts.g_eq`
`Core0.OgPairArgumentTakeBad.Contracts.request_eq`
`Core0.OgPairArgumentTakeBad.Contracts.verdict_type`
`Core0.OgPairArgumentTakeBad.code_0`
`Core0.OgPairArgumentTakeBad.code_22`
`Core0.OgPairArgumentTakeBad.table_0_0`
`Core0.OgPairArgumentTakeBad.table_1_0`
`Core0.OgPairArgumentTakeBad.table_2_0`
`Core0.OgPairArgumentTakeBad.table_3_0`
`Core0.OgPairArgumentTakeBad.table_4_0`
`Core0.OgPairArgumentTakeBad.table_5_0`
`Core0.OgPairBackEdge.Contracts.evidence_eq`
`Core0.OgPairBackEdge.Contracts.g_eq`
`Core0.OgPairBackEdge.Contracts.request_eq`
`Core0.OgPairBackEdge.Contracts.verdict_type`
`Core0.OgPairBackEdge.code_0`
`Core0.OgPairBackEdge.code_22`
`Core0.OgPairBackEdge.frame_0`
`Core0.OgPairBackEdge.frame_0_0`
`Core0.OgPairBackEdge.frame_0_10`
`Core0.OgPairBackEdge.frame_0_15`
`Core0.OgPairBackEdge.frame_0_20`
`Core0.OgPairBackEdge.frame_0_5`
`Core0.OgPairBackEdge.table_0_0`
`Core0.OgPairBackEdge.table_0_16`
`Core0.OgPairBackEdge.table_0_8`
`Core0.OgPairBackEdge.table_1_0`
`Core0.OgPairBackEdge.table_2_0`
`Core0.OgPairBackEdge.table_3_0`
`Core0.OgPairBackEdge.table_4_0`
`Core0.OgPairBackEdgeBad.Contracts.evidence_eq`
`Core0.OgPairBackEdgeBad.Contracts.g_eq`
`Core0.OgPairBackEdgeBad.Contracts.request_eq`
`Core0.OgPairBackEdgeBad.Contracts.verdict_type`
`Core0.OgPairBackEdgeBad.code_0`
`Core0.OgPairBackEdgeBad.code_22`
`Core0.OgPairBackEdgeBad.table_0_0`
`Core0.OgPairBackEdgeBad.table_0_16`
`Core0.OgPairBackEdgeBad.table_0_8`
`Core0.OgPairBackEdgeBad.table_1_0`
`Core0.OgPairBackEdgeBad.table_2_0`
`Core0.OgPairBackEdgeBad.table_3_0`
`Core0.OgPairBackEdgeBad.table_4_0`
`Core0.OgPairBranchGap.Contracts.evidence_eq`
`Core0.OgPairBranchGap.Contracts.g_eq`
`Core0.OgPairBranchGap.Contracts.request_eq`
`Core0.OgPairBranchGap.Contracts.verdict_type`
`Core0.OgPairBranchGap.code_0`
`Core0.OgPairBranchGap.code_22`
`Core0.OgPairBranchGap.frame_0`
`Core0.OgPairBranchGap.frame_0_0`
`Core0.OgPairBranchGap.frame_0_10`
`Core0.OgPairBranchGap.frame_0_15`
`Core0.OgPairBranchGap.frame_0_5`
`Core0.OgPairBranchGap.table_0_0`
`Core0.OgPairBranchGap.table_0_16`
`Core0.OgPairBranchGap.table_0_8`
`Core0.OgPairBranchGap.table_1_0`
`Core0.OgPairBranchGap.table_2_0`
`Core0.OgPairBranchGap.table_3_0`
`Core0.OgPairBranchGapBad.Contracts.evidence_eq`
`Core0.OgPairBranchGapBad.Contracts.g_eq`
`Core0.OgPairBranchGapBad.Contracts.request_eq`
`Core0.OgPairBranchGapBad.Contracts.verdict_type`
`Core0.OgPairBranchGapBad.code_0`
`Core0.OgPairBranchGapBad.code_22`
`Core0.OgPairBranchGapBad.table_0_0`
`Core0.OgPairBranchGapBad.table_1_0`
`Core0.OgPairBranchGapBad.table_2_0`
`Core0.OgPairBranchGapBad.table_3_0`
`Core0.OgPairBreakValue.Contracts.evidence_eq`
`Core0.OgPairBreakValue.Contracts.g_eq`
`Core0.OgPairBreakValue.Contracts.request_eq`
`Core0.OgPairBreakValue.Contracts.verdict_type`
`Core0.OgPairBreakValue.code_0`
`Core0.OgPairBreakValue.frame_0`
`Core0.OgPairBreakValue.frame_0_0`
`Core0.OgPairBreakValue.frame_0_10`
`Core0.OgPairBreakValue.frame_0_5`
`Core0.OgPairBreakValue.table_0_0`
`Core0.OgPairBreakValue.table_0_8`
`Core0.OgPairBreakValue.table_1_0`
`Core0.OgPairBreakValue.table_2_0`
`Core0.OgPairBreakValue.table_3_0`
`Core0.OgPairBreakValueBad.Contracts.evidence_eq`
`Core0.OgPairBreakValueBad.Contracts.g_eq`
`Core0.OgPairBreakValueBad.Contracts.request_eq`
`Core0.OgPairBreakValueBad.Contracts.verdict_type`
`Core0.OgPairBreakValueBad.code_0`
`Core0.OgPairBreakValueBad.table_0_0`
`Core0.OgPairBreakValueBad.table_0_8`
`Core0.OgPairBreakValueBad.table_1_0`
`Core0.OgPairBreakValueBad.table_2_0`
`Core0.OgPairCapture.Contracts.evidence_eq`
`Core0.OgPairCapture.Contracts.g_eq`
`Core0.OgPairCapture.Contracts.request_eq`
`Core0.OgPairCapture.Contracts.verdict_type`
`Core0.OgPairCapture.code_0`
`Core0.OgPairCapture.frame_0`
`Core0.OgPairCapture.frame_0_0`
`Core0.OgPairCapture.frame_0_10`
`Core0.OgPairCapture.frame_0_5`
`Core0.OgPairCapture.table_0_0`
`Core0.OgPairCapture.table_0_8`
`Core0.OgPairCapture.table_1_0`
`Core0.OgPairCapture.table_2_0`
`Core0.OgPairCapture.table_3_0`
`Core0.OgPairCaptureBad.Contracts.evidence_eq`
`Core0.OgPairCaptureBad.Contracts.g_eq`
`Core0.OgPairCaptureBad.Contracts.request_eq`
`Core0.OgPairCaptureBad.Contracts.verdict_type`
`Core0.OgPairCaptureBad.code_0`
`Core0.OgPairCaptureBad.table_0_0`
`Core0.OgPairCaptureBad.table_1_0`
`Core0.OgPairCaptureBad.table_2_0`
`Core0.OgPairCaptureBad.table_3_0`
`Core0.OgPairCaptureView.Contracts.evidence_eq`
`Core0.OgPairCaptureView.Contracts.g_eq`
`Core0.OgPairCaptureView.Contracts.request_eq`
`Core0.OgPairCaptureView.Contracts.verdict_type`
`Core0.OgPairCaptureView.code_0`
`Core0.OgPairCaptureView.frame_0`
`Core0.OgPairCaptureView.frame_0_0`
`Core0.OgPairCaptureView.frame_0_10`
`Core0.OgPairCaptureView.frame_0_15`
`Core0.OgPairCaptureView.frame_0_5`
`Core0.OgPairCaptureView.table_0_0`
`Core0.OgPairCaptureView.table_0_16`
`Core0.OgPairCaptureView.table_0_8`
`Core0.OgPairCaptureView.table_1_0`
`Core0.OgPairCaptureView.table_2_0`
`Core0.OgPairCaptureViewBad.Contracts.evidence_eq`
`Core0.OgPairCaptureViewBad.Contracts.g_eq`
`Core0.OgPairCaptureViewBad.Contracts.request_eq`
`Core0.OgPairCaptureViewBad.Contracts.verdict_type`
`Core0.OgPairCaptureViewBad.code_0`
`Core0.OgPairCaptureViewBad.table_0_0`
`Core0.OgPairCaptureViewBad.table_1_0`
`Core0.OgPairCaptureViewBad.table_2_0`
`Core0.OgPairClosureGap.Contracts.evidence_eq`
`Core0.OgPairClosureGap.Contracts.g_eq`
`Core0.OgPairClosureGap.Contracts.request_eq`
`Core0.OgPairClosureGap.Contracts.verdict_type`
`Core0.OgPairClosureGap.code_0`
`Core0.OgPairClosureGap.frame_0`
`Core0.OgPairClosureGap.frame_0_0`
`Core0.OgPairClosureGap.frame_0_10`
`Core0.OgPairClosureGap.frame_0_5`
`Core0.OgPairClosureGap.table_0_0`
`Core0.OgPairClosureGap.table_0_8`
`Core0.OgPairClosureGap.table_1_0`
`Core0.OgPairClosureGap.table_2_0`
`Core0.OgPairClosureGapBad.Contracts.evidence_eq`
`Core0.OgPairClosureGapBad.Contracts.g_eq`
`Core0.OgPairClosureGapBad.Contracts.request_eq`
`Core0.OgPairClosureGapBad.Contracts.verdict_type`
`Core0.OgPairClosureGapBad.code_0`
`Core0.OgPairClosureGapBad.table_0_0`
`Core0.OgPairClosureGapBad.table_1_0`
`Core0.OgPairClosureGapBad.table_2_0`
`Core0.OgPairCopyPayload.Contracts.evidence_eq`
`Core0.OgPairCopyPayload.Contracts.g_eq`
`Core0.OgPairCopyPayload.Contracts.request_eq`
`Core0.OgPairCopyPayload.Contracts.verdict_type`
`Core0.OgPairCopyPayload.code_0`
`Core0.OgPairCopyPayload.frame_0`
`Core0.OgPairCopyPayload.frame_0_0`
`Core0.OgPairCopyPayload.frame_0_10`
`Core0.OgPairCopyPayload.frame_0_5`
`Core0.OgPairCopyPayload.table_0_0`
`Core0.OgPairCopyPayload.table_0_8`
`Core0.OgPairCopyPayload.table_1_0`
`Core0.OgPairDeferOrder.Emitted.Contracts.evidence_eq`
`Core0.OgPairDeferOrder.Emitted.Contracts.g_eq`
`Core0.OgPairDeferOrder.Emitted.Contracts.request_eq`
`Core0.OgPairDeferOrder.Emitted.Contracts.verdict_type`
`Core0.OgPairDeferOrder.Emitted.code_0`
`Core0.OgPairDeferOrder.Emitted.frame_0`
`Core0.OgPairDeferOrder.Emitted.frame_0_0`
`Core0.OgPairDeferOrder.Emitted.frame_0_5`
`Core0.OgPairDeferOrder.Emitted.table_0_0`
`Core0.OgPairDeferOrder.Emitted.table_0_8`
`Core0.OgPairDeferOrder.Emitted.table_1_0`
`Core0.OgPairDeferOrderBad.Emitted.Contracts.evidence_eq`
`Core0.OgPairDeferOrderBad.Emitted.Contracts.g_eq`
`Core0.OgPairDeferOrderBad.Emitted.Contracts.request_eq`
`Core0.OgPairDeferOrderBad.Emitted.Contracts.verdict_type`
`Core0.OgPairDeferOrderBad.Emitted.code_0`
`Core0.OgPairDeferOrderBad.Emitted.table_0_0`
`Core0.OgPairDeferOrderBad.Emitted.table_0_8`
`Core0.OgPairDeferOrderBad.Emitted.table_1_0`
`Core0.OgPairFields.Contracts.evidence_eq`
`Core0.OgPairFields.Contracts.g_eq`
`Core0.OgPairFields.Contracts.request_eq`
`Core0.OgPairFields.Contracts.verdict_type`
`Core0.OgPairFields.code_0`
`Core0.OgPairFields.frame_0`
`Core0.OgPairFields.frame_0_0`
`Core0.OgPairFields.frame_0_10`
`Core0.OgPairFields.frame_0_5`
`Core0.OgPairFields.table_0_0`
`Core0.OgPairFields.table_0_8`
`Core0.OgPairFields.table_1_0`
`Core0.OgPairFields.table_2_0`
`Core0.OgPairIndex.Contracts.evidence_eq`
`Core0.OgPairIndex.Contracts.g_eq`
`Core0.OgPairIndex.Contracts.request_eq`
`Core0.OgPairIndex.Contracts.verdict_type`
`Core0.OgPairIndex.code_0`
`Core0.OgPairIndex.frame_0`
`Core0.OgPairIndex.frame_0_0`
`Core0.OgPairIndex.frame_0_10`
`Core0.OgPairIndex.frame_0_5`
`Core0.OgPairIndex.table_0_0`
`Core0.OgPairIndex.table_0_8`
`Core0.OgPairIndex.table_1_0`
`Core0.OgPairIndex.table_2_0`
`Core0.OgPairIndexBad.Contracts.evidence_eq`
`Core0.OgPairIndexBad.Contracts.g_eq`
`Core0.OgPairIndexBad.Contracts.request_eq`
`Core0.OgPairIndexBad.Contracts.verdict_type`
`Core0.OgPairIndexBad.code_0`
`Core0.OgPairIndexBad.table_0_0`
`Core0.OgPairIndexBad.table_0_8`
`Core0.OgPairIndexBad.table_1_0`
`Core0.OgPairIndexBad.table_2_0`
`Core0.OgPairJoin.Contracts.evidence_eq`
`Core0.OgPairJoin.Contracts.g_eq`
`Core0.OgPairJoin.Contracts.request_eq`
`Core0.OgPairJoin.Contracts.verdict_type`
`Core0.OgPairJoin.code_0`
`Core0.OgPairJoin.code_22`
`Core0.OgPairJoin.frame_0`
`Core0.OgPairJoin.frame_0_0`
`Core0.OgPairJoin.frame_0_10`
`Core0.OgPairJoin.frame_0_15`
`Core0.OgPairJoin.frame_0_20`
`Core0.OgPairJoin.frame_0_5`
`Core0.OgPairJoin.frame_1`
`Core0.OgPairJoin.frame_1_0`
`Core0.OgPairJoin.frame_1_5`
`Core0.OgPairJoin.table_0_0`
`Core0.OgPairJoin.table_0_16`
`Core0.OgPairJoin.table_0_8`
`Core0.OgPairJoin.table_1_0`
`Core0.OgPairJoin.table_2_0`
`Core0.OgPairJoin.table_3_0`
`Core0.OgPairJoin.table_4_0`
`Core0.OgPairJoinBad.Contracts.evidence_eq`
`Core0.OgPairJoinBad.Contracts.g_eq`
`Core0.OgPairJoinBad.Contracts.request_eq`
`Core0.OgPairJoinBad.Contracts.verdict_type`
`Core0.OgPairJoinBad.code_0`
`Core0.OgPairJoinBad.code_22`
`Core0.OgPairJoinBad.table_0_0`
`Core0.OgPairJoinBad.table_0_16`
`Core0.OgPairJoinBad.table_0_8`
`Core0.OgPairJoinBad.table_1_0`
`Core0.OgPairJoinBad.table_2_0`
`Core0.OgPairJoinBad.table_3_0`
`Core0.OgPairJoinBad.table_4_0`
`Core0.OgPairMatchArm.Contracts.evidence_eq`
`Core0.OgPairMatchArm.Contracts.g_eq`
`Core0.OgPairMatchArm.Contracts.request_eq`
`Core0.OgPairMatchArm.Contracts.verdict_type`
`Core0.OgPairMatchArm.code_0`
`Core0.OgPairMatchArm.code_22`
`Core0.OgPairMatchArm.frame_0`
`Core0.OgPairMatchArm.frame_0_0`
`Core0.OgPairMatchArm.frame_0_10`
`Core0.OgPairMatchArm.frame_0_15`
`Core0.OgPairMatchArm.frame_0_20`
`Core0.OgPairMatchArm.frame_0_5`
`Core0.OgPairMatchArm.table_0_0`
`Core0.OgPairMatchArm.table_0_16`
`Core0.OgPairMatchArm.table_0_8`
`Core0.OgPairMatchArm.table_1_0`
`Core0.OgPairMatchArm.table_2_0`
`Core0.OgPairPattern.Contracts.evidence_eq`
`Core0.OgPairPattern.Contracts.g_eq`
`Core0.OgPairPattern.Contracts.request_eq`
`Core0.OgPairPattern.Contracts.verdict_type`
`Core0.OgPairPattern.code_0`
`Core0.OgPairPattern.code_22`
`Core0.OgPairPattern.frame_0`
`Core0.OgPairPattern.frame_0_0`
`Core0.OgPairPattern.frame_0_10`
`Core0.OgPairPattern.frame_0_15`
`Core0.OgPairPattern.frame_0_20`
`Core0.OgPairPattern.frame_0_5`
`Core0.OgPairPattern.table_0_0`
`Core0.OgPairPattern.table_0_16`
`Core0.OgPairPattern.table_0_8`
`Core0.OgPairPattern.table_1_0`
`Core0.OgPairPattern.table_2_0`
`Core0.OgPairReassign.Contracts.evidence_eq`
`Core0.OgPairReassign.Contracts.g_eq`
`Core0.OgPairReassign.Contracts.request_eq`
`Core0.OgPairReassign.Contracts.verdict_type`
`Core0.OgPairReassign.code_0`
`Core0.OgPairReassign.frame_0`
`Core0.OgPairReassign.frame_0_0`
`Core0.OgPairReassign.frame_0_10`
`Core0.OgPairReassign.frame_0_5`
`Core0.OgPairReassign.table_0_0`
`Core0.OgPairReassign.table_0_8`
`Core0.OgPairReassign.table_1_0`
`Core0.OgPairReassign.table_2_0`
`Core0.OgPairReceiver.Contracts.evidence_eq`
`Core0.OgPairReceiver.Contracts.g_eq`
`Core0.OgPairReceiver.Contracts.request_eq`
`Core0.OgPairReceiver.Contracts.verdict_type`
`Core0.OgPairReceiver.code_0`
`Core0.OgPairReceiver.frame_0`
`Core0.OgPairReceiver.frame_0_0`
`Core0.OgPairReceiver.frame_0_5`
`Core0.OgPairReceiver.table_0_0`
`Core0.OgPairReceiver.table_1_0`
`Core0.OgPairReceiver.table_2_0`
`Core0.OgPairReceiver.table_3_0`
`Core0.OgPairReturned.Contracts.evidence_eq`
`Core0.OgPairReturned.Contracts.g_eq`
`Core0.OgPairReturned.Contracts.request_eq`
`Core0.OgPairReturned.Contracts.verdict_type`
`Core0.OgPairReturned.code_0`
`Core0.OgPairReturned.frame_1`
`Core0.OgPairReturned.frame_1_0`
`Core0.OgPairReturned.frame_1_5`
`Core0.OgPairReturned.table_0_0`
`Core0.OgPairReturned.table_1_0`
`Core0.OgPairReturned.table_1_8`
`Core0.OgPairReturned.table_2_0`
`Core0.OgPairReturned.table_3_0`
`Core0.OgPairReturnedBad.Contracts.evidence_eq`
`Core0.OgPairReturnedBad.Contracts.g_eq`
`Core0.OgPairReturnedBad.Contracts.request_eq`
`Core0.OgPairReturnedBad.Contracts.verdict_type`
`Core0.OgPairReturnedBad.code_0`
`Core0.OgPairReturnedBad.table_0_0`
`Core0.OgPairReturnedBad.table_1_0`
`Core0.OgPairReturnedBad.table_1_8`
`Core0.OgPairReturnedBad.table_2_0`
`Core0.OgPairReturnedBad.table_3_0`
`Core0.OgPairSaved.Contracts.evidence_eq`
`Core0.OgPairSaved.Contracts.g_eq`
`Core0.OgPairSaved.Contracts.request_eq`
`Core0.OgPairSaved.Contracts.verdict_type`
`Core0.OgPairSaved.code_0`
`Core0.OgPairSaved.frame_0`
`Core0.OgPairSaved.frame_0_0`
`Core0.OgPairSaved.frame_0_10`
`Core0.OgPairSaved.frame_0_5`
`Core0.OgPairSaved.table_0_0`
`Core0.OgPairSaved.table_0_8`
`Core0.OgPairSaved.table_1_0`
`Core0.OgPairSaved.table_2_0`
`Core0.OgPairSaved.table_3_0`
`Core0.OgPairSavedBad.Contracts.evidence_eq`
`Core0.OgPairSavedBad.Contracts.g_eq`
`Core0.OgPairSavedBad.Contracts.request_eq`
`Core0.OgPairSavedBad.Contracts.verdict_type`
`Core0.OgPairSavedBad.code_0`
`Core0.OgPairSavedBad.table_0_0`
`Core0.OgPairSavedBad.table_0_8`
`Core0.OgPairSavedBad.table_1_0`
`Core0.OgPairSavedBad.table_2_0`
`Core0.OgPairStored.Contracts.evidence_eq`
`Core0.OgPairStored.Contracts.g_eq`
`Core0.OgPairStored.Contracts.request_eq`
`Core0.OgPairStored.Contracts.verdict_type`
`Core0.OgPairStored.code_0`
`Core0.OgPairStored.frame_0`
`Core0.OgPairStored.frame_0_0`
`Core0.OgPairStored.frame_0_10`
`Core0.OgPairStored.frame_0_5`
`Core0.OgPairStored.table_0_0`
`Core0.OgPairStored.table_0_8`
`Core0.OgPairStored.table_1_0`
`Core0.OgPairStored.table_2_0`
`Core0.OgPairStoredBad.Contracts.evidence_eq`
`Core0.OgPairStoredBad.Contracts.g_eq`
`Core0.OgPairStoredBad.Contracts.request_eq`
`Core0.OgPairStoredBad.Contracts.verdict_type`
`Core0.OgPairStoredBad.code_0`
`Core0.OgPairStoredBad.table_0_0`
`Core0.OgPairStoredBad.table_1_0`
`Core0.OgPairStoredBad.table_2_0`
`Core0.OgParamAlias.Contracts.evidence_eq`
`Core0.OgParamAlias.Contracts.g_eq`
`Core0.OgParamAlias.Contracts.request_eq`
`Core0.OgParamAlias.Contracts.verdict_type`
`Core0.OgParamAlias.code_0`
`Core0.OgParamAlias.code_22`
`Core0.OgParamAlias.code_44`
`Core0.OgParamAlias.frame_1`
`Core0.OgParamAlias.frame_1_0`
`Core0.OgParamAlias.frame_1_10`
`Core0.OgParamAlias.frame_1_15`
`Core0.OgParamAlias.frame_1_20`
`Core0.OgParamAlias.frame_1_25`
`Core0.OgParamAlias.frame_1_5`
`Core0.OgParamAlias.frame_2`
`Core0.OgParamAlias.frame_2_0`
`Core0.OgParamAlias.frame_2_10`
`Core0.OgParamAlias.frame_2_5`
`Core0.OgParamAlias.table_0_0`
`Core0.OgParamAlias.table_1_0`
`Core0.OgParamAlias.table_1_16`
`Core0.OgParamAlias.table_1_24`
`Core0.OgParamAlias.table_1_8`
`Core0.OgParamAlias.table_2_0`
`Core0.OgParamAlias.table_2_8`
`Core0.OgParamAlias.table_3_0`
`Core0.OgParamAlias.table_4_0`
`Core0.OgParamAlias.table_5_0`
`Core0.OgParamAlias.table_6_0`
`Core0.OgParamAlias.table_7_0`
`Core0.OgParamAlias.table_8_0`
`Core0.OgParamAlias.table_9_0`
`Core0.OgPrintHold.Contracts.evidence_eq`
`Core0.OgPrintHold.Contracts.g_eq`
`Core0.OgPrintHold.Contracts.request_eq`
`Core0.OgPrintHold.Contracts.verdict_type`
`Core0.OgPrintHold.code_0`
`Core0.OgPrintHold.code_22`
`Core0.OgPrintHold.code_44`
`Core0.OgPrintHold.code_66`
`Core0.OgPrintHold.frame_3`
`Core0.OgPrintHold.frame_3_0`
`Core0.OgPrintHold.frame_3_10`
`Core0.OgPrintHold.frame_3_5`
`Core0.OgPrintHold.frame_4`
`Core0.OgPrintHold.frame_4_0`
`Core0.OgPrintHold.frame_4_10`
`Core0.OgPrintHold.frame_4_15`
`Core0.OgPrintHold.frame_4_20`
`Core0.OgPrintHold.frame_4_25`
`Core0.OgPrintHold.frame_4_30`
`Core0.OgPrintHold.frame_4_35`
`Core0.OgPrintHold.frame_4_5`
`Core0.OgPrintHold.table_0_0`
`Core0.OgPrintHold.table_1_0`
`Core0.OgPrintHold.table_2_0`
`Core0.OgPrintHold.table_3_0`
`Core0.OgPrintHold.table_3_8`
`Core0.OgPrintHold.table_4_0`
`Core0.OgPrintHold.table_4_16`
`Core0.OgPrintHold.table_4_24`
`Core0.OgPrintHold.table_4_32`
`Core0.OgPrintHold.table_4_8`
`Core0.OgPrintHold.table_5_0`
`Core0.OgPrintHold.table_6_0`
`Core0.OgPrintHold.table_7_0`
`Core0.OgPrintHold.table_8_0`
`Core0.OgPrintHoldBad.Contracts.evidence_eq`
`Core0.OgPrintHoldBad.Contracts.g_eq`
`Core0.OgPrintHoldBad.Contracts.request_eq`
`Core0.OgPrintHoldBad.Contracts.verdict_type`
`Core0.OgPrintHoldBad.code_0`
`Core0.OgPrintHoldBad.table_0_0`
`Core0.OgPrintHoldBad.table_1_0`
`Core0.OgPrintHoldBad.table_2_0`
`Core0.OgPrintHoldBad.table_3_0`
`Core0.OgPrintHoldBad.table_4_0`
`Core0.OgPrintHoldBad.table_5_0`
`Core0.OgQuestion.Contracts.evidence_eq`
`Core0.OgQuestion.Contracts.g_eq`
`Core0.OgQuestion.Contracts.request_eq`
`Core0.OgQuestion.Contracts.verdict_type`
`Core0.OgQuestion.code_0`
`Core0.OgQuestion.code_22`
`Core0.OgQuestion.code_44`
`Core0.OgQuestion.code_66`
`Core0.OgQuestion.frame_0`
`Core0.OgQuestion.frame_0_0`
`Core0.OgQuestion.frame_0_10`
`Core0.OgQuestion.frame_0_5`
`Core0.OgQuestion.frame_1`
`Core0.OgQuestion.frame_1_0`
`Core0.OgQuestion.frame_1_10`
`Core0.OgQuestion.frame_1_15`
`Core0.OgQuestion.frame_1_20`
`Core0.OgQuestion.frame_1_25`
`Core0.OgQuestion.frame_1_30`
`Core0.OgQuestion.frame_1_35`
`Core0.OgQuestion.frame_1_5`
`Core0.OgQuestion.frame_2`
`Core0.OgQuestion.frame_2_0`
`Core0.OgQuestion.frame_2_10`
`Core0.OgQuestion.frame_2_15`
`Core0.OgQuestion.frame_2_5`
`Core0.OgQuestion.table_0_0`
`Core0.OgQuestion.table_0_8`
`Core0.OgQuestion.table_1_0`
`Core0.OgQuestion.table_1_16`
`Core0.OgQuestion.table_1_24`
`Core0.OgQuestion.table_1_32`
`Core0.OgQuestion.table_1_8`
`Core0.OgQuestion.table_2_0`
`Core0.OgQuestion.table_2_8`
`Core0.OgQuestion.table_3_0`
`Core0.OgQuestion.table_4_0`
`Core0.OgQuestion.table_5_0`
`Core0.OgQuestion.table_6_0`
`Core0.OgQuestion.table_7_0`
`Core0.OgQuestion.table_8_0`
`Core0.OgQuestionBad.Contracts.evidence_eq`
`Core0.OgQuestionBad.Contracts.g_eq`
`Core0.OgQuestionBad.Contracts.request_eq`
`Core0.OgQuestionBad.Contracts.verdict_type`
`Core0.OgQuestionBad.code_0`
`Core0.OgQuestionBad.code_22`
`Core0.OgQuestionBad.code_44`
`Core0.OgQuestionBad.table_0_0`
`Core0.OgQuestionBad.table_1_0`
`Core0.OgQuestionBad.table_1_8`
`Core0.OgQuestionBad.table_2_0`
`Core0.OgQuestionTwiceBad.Contracts.evidence_eq`
`Core0.OgQuestionTwiceBad.Contracts.g_eq`
`Core0.OgQuestionTwiceBad.Contracts.request_eq`
`Core0.OgQuestionTwiceBad.Contracts.verdict_type`
`Core0.OgQuestionTwiceBad.code_0`
`Core0.OgQuestionTwiceBad.code_22`
`Core0.OgQuestionTwiceBad.code_44`
`Core0.OgQuestionTwiceBad.code_66`
`Core0.OgQuestionTwiceBad.code_88`
`Core0.OgQuestionTwiceBad.table_0_0`
`Core0.OgQuestionTwiceBad.table_0_8`
`Core0.OgQuestionTwiceBad.table_1_0`
`Core0.OgQuestionTwiceBad.table_1_16`
`Core0.OgQuestionTwiceBad.table_1_24`
`Core0.OgQuestionTwiceBad.table_1_32`
`Core0.OgQuestionTwiceBad.table_1_8`
`Core0.OgQuestionTwiceBad.table_2_0`
`Core0.OgQuestionTwiceBad.table_2_8`
`Core0.OgQuestionTwiceBad.table_3_0`
`Core0.OgQuestionTwiceBad.table_4_0`
`Core0.OgQuestionTwiceBad.table_5_0`
`Core0.OgQuestionTwiceBad.table_6_0`
`Core0.OgQuestionTwiceBad.table_7_0`
`Core0.OgQuestionTwiceBad.table_8_0`
`Core0.OgReceiverLater.Contracts.evidence_eq`
`Core0.OgReceiverLater.Contracts.g_eq`
`Core0.OgReceiverLater.Contracts.request_eq`
`Core0.OgReceiverLater.Contracts.verdict_type`
`Core0.OgReceiverLater.code_0`
`Core0.OgReceiverLater.code_22`
`Core0.OgReceiverLater.frame_0`
`Core0.OgReceiverLater.frame_0_0`
`Core0.OgReceiverLater.frame_0_10`
`Core0.OgReceiverLater.frame_0_5`
`Core0.OgReceiverLater.frame_3`
`Core0.OgReceiverLater.frame_3_0`
`Core0.OgReceiverLater.frame_3_10`
`Core0.OgReceiverLater.frame_3_5`
`Core0.OgReceiverLater.table_0_0`
`Core0.OgReceiverLater.table_0_8`
`Core0.OgReceiverLater.table_1_0`
`Core0.OgReceiverLater.table_2_0`
`Core0.OgReceiverLater.table_3_0`
`Core0.OgReceiverLater.table_3_8`
`Core0.OgReceiverLater.table_4_0`
`Core0.OgReceiverLater.table_5_0`
`Core0.OgReceiverLater.table_6_0`
`Core0.OgReceiverLater.table_7_0`
`Core0.OgReceiverLater.table_8_0`
`Core0.OgReceiverLater.table_9_0`
`Core0.OgReceiverLaterBad.Contracts.evidence_eq`
`Core0.OgReceiverLaterBad.Contracts.g_eq`
`Core0.OgReceiverLaterBad.Contracts.request_eq`
`Core0.OgReceiverLaterBad.Contracts.verdict_type`
`Core0.OgReceiverLaterBad.code_0`
`Core0.OgReceiverLaterBad.code_22`
`Core0.OgReceiverLaterBad.code_44`
`Core0.OgReceiverLaterBad.table_0_0`
`Core0.OgReceiverLaterBad.table_0_8`
`Core0.OgReceiverLaterBad.table_10_0`
`Core0.OgReceiverLaterBad.table_1_0`
`Core0.OgReceiverLaterBad.table_2_0`
`Core0.OgReceiverLaterBad.table_3_0`
`Core0.OgReceiverLaterBad.table_4_0`
`Core0.OgReceiverLaterBad.table_4_8`
`Core0.OgReceiverLaterBad.table_5_0`
`Core0.OgReceiverLaterBad.table_6_0`
`Core0.OgReceiverLaterBad.table_7_0`
`Core0.OgReceiverLaterBad.table_8_0`
`Core0.OgReceiverLaterBad.table_9_0`
`Core0.OgReceiverRead.Contracts.evidence_eq`
`Core0.OgReceiverRead.Contracts.g_eq`
`Core0.OgReceiverRead.Contracts.request_eq`
`Core0.OgReceiverRead.Contracts.verdict_type`
`Core0.OgReceiverRead.code_0`
`Core0.OgReceiverRead.code_22`
`Core0.OgReceiverRead.frame_0`
`Core0.OgReceiverRead.frame_0_0`
`Core0.OgReceiverRead.frame_0_10`
`Core0.OgReceiverRead.frame_0_15`
`Core0.OgReceiverRead.frame_0_5`
`Core0.OgReceiverRead.frame_3`
`Core0.OgReceiverRead.frame_3_0`
`Core0.OgReceiverRead.frame_3_5`
`Core0.OgReceiverRead.table_0_0`
`Core0.OgReceiverRead.table_0_16`
`Core0.OgReceiverRead.table_0_8`
`Core0.OgReceiverRead.table_1_0`
`Core0.OgReceiverRead.table_2_0`
`Core0.OgReceiverRead.table_3_0`
`Core0.OgReceiverRead.table_4_0`
`Core0.OgReceiverRead.table_5_0`
`Core0.OgReceiverRead.table_6_0`
`Core0.OgReceiverRead.table_7_0`
`Core0.OgReceiverRead.table_8_0`
`Core0.OgReceiverRead.table_9_0`
`Core0.OgReceiverReadBad.Contracts.evidence_eq`
`Core0.OgReceiverReadBad.Contracts.g_eq`
`Core0.OgReceiverReadBad.Contracts.request_eq`
`Core0.OgReceiverReadBad.Contracts.verdict_type`
`Core0.OgReceiverReadBad.code_0`
`Core0.OgReceiverReadBad.code_22`
`Core0.OgReceiverReadBad.table_0_0`
`Core0.OgReceiverReadBad.table_0_8`
`Core0.OgReceiverReadBad.table_1_0`
`Core0.OgReceiverReadBad.table_2_0`
`Core0.OgReceiverReadBad.table_3_0`
`Core0.OgReceiverReadBad.table_4_0`
`Core0.OgReceiverReadBad.table_5_0`
`Core0.OgReceiverReadBad.table_6_0`
`Core0.OgReceiverReadBad.table_7_0`
`Core0.OgRecursiveList.Contracts.evidence_eq`
`Core0.OgRecursiveList.Contracts.g_eq`
`Core0.OgRecursiveList.Contracts.request_eq`
`Core0.OgRecursiveList.Contracts.verdict_type`
`Core0.OgRecursiveList.code_0`
`Core0.OgRecursiveList.table_0_0`
`Core0.OgRecursiveList.table_1_0`
`Core0.OgRecursiveList.table_2_0`
`Core0.OgRefEarlyBad.Contracts.evidence_eq`
`Core0.OgRefEarlyBad.Contracts.g_eq`
`Core0.OgRefEarlyBad.Contracts.request_eq`
`Core0.OgRefEarlyBad.Contracts.verdict_type`
`Core0.OgRefEarlyBad.code_0`
`Core0.OgRefEarlyBad.code_22`
`Core0.OgRefEarlyBad.code_44`
`Core0.OgRefEarlyBad.code_66`
`Core0.OgRefEarlyBad.table_0_0`
`Core0.OgRefEarlyBad.table_1_0`
`Core0.OgRefEarlyBad.table_1_16`
`Core0.OgRefEarlyBad.table_1_24`
`Core0.OgRefEarlyBad.table_1_32`
`Core0.OgRefEarlyBad.table_1_8`
`Core0.OgRefEarlyBad.table_2_0`
`Core0.OgRefEarlyBad.table_2_8`
`Core0.OgRefEarlyBad.table_3_0`
`Core0.OgRefEarlyBad.table_3_8`
`Core0.OgRefEarlyBad.table_4_0`
`Core0.OgRefLater.Contracts.evidence_eq`
`Core0.OgRefLater.Contracts.g_eq`
`Core0.OgRefLater.Contracts.request_eq`
`Core0.OgRefLater.Contracts.verdict_type`
`Core0.OgRefLater.code_0`
`Core0.OgRefLater.code_22`
`Core0.OgRefLater.frame_1`
`Core0.OgRefLater.frame_1_0`
`Core0.OgRefLater.frame_1_10`
`Core0.OgRefLater.frame_1_15`
`Core0.OgRefLater.frame_1_20`
`Core0.OgRefLater.frame_1_25`
`Core0.OgRefLater.frame_1_5`
`Core0.OgRefLater.frame_2`
`Core0.OgRefLater.frame_2_0`
`Core0.OgRefLater.frame_2_5`
`Core0.OgRefLater.table_0_0`
`Core0.OgRefLater.table_1_0`
`Core0.OgRefLater.table_1_16`
`Core0.OgRefLater.table_1_24`
`Core0.OgRefLater.table_1_8`
`Core0.OgRefLater.table_2_0`
`Core0.OgRefLater.table_3_0`
`Core0.OgRefLater.table_4_0`
`Core0.OgRefLater.table_5_0`
`Core0.OgRefLater.table_6_0`
`Core0.OgRefLater.table_7_0`
`Core0.OgRefLaterBad.Contracts.evidence_eq`
`Core0.OgRefLaterBad.Contracts.g_eq`
`Core0.OgRefLaterBad.Contracts.request_eq`
`Core0.OgRefLaterBad.Contracts.verdict_type`
`Core0.OgRefLaterBad.code_0`
`Core0.OgRefLaterBad.code_22`
`Core0.OgRefLaterBad.table_0_0`
`Core0.OgRefLaterBad.table_1_0`
`Core0.OgRefLaterBad.table_1_8`
`Core0.OgRefLaterBad.table_2_0`
`Core0.OgRefLaterBad.table_3_0`
`Core0.OgRefLaterBad.table_4_0`
`Core0.OgRefLaterBad.table_5_0`
`Core0.OgRefParam.Contracts.evidence_eq`
`Core0.OgRefParam.Contracts.g_eq`
`Core0.OgRefParam.Contracts.request_eq`
`Core0.OgRefParam.Contracts.verdict_type`
`Core0.OgRefParam.code_0`
`Core0.OgRefParam.code_22`
`Core0.OgRefParam.code_44`
`Core0.OgRefParam.code_66`
`Core0.OgRefParam.frame_2`
`Core0.OgRefParam.frame_2_0`
`Core0.OgRefParam.frame_2_10`
`Core0.OgRefParam.frame_2_5`
`Core0.OgRefParam.frame_3`
`Core0.OgRefParam.frame_3_0`
`Core0.OgRefParam.frame_3_10`
`Core0.OgRefParam.frame_3_15`
`Core0.OgRefParam.frame_3_20`
`Core0.OgRefParam.frame_3_5`
`Core0.OgRefParam.frame_4`
`Core0.OgRefParam.frame_4_0`
`Core0.OgRefParam.frame_4_10`
`Core0.OgRefParam.frame_4_15`
`Core0.OgRefParam.frame_4_5`
`Core0.OgRefParam.table_0_0`
`Core0.OgRefParam.table_10_0`
`Core0.OgRefParam.table_11_0`
`Core0.OgRefParam.table_12_0`
`Core0.OgRefParam.table_13_0`
`Core0.OgRefParam.table_14_0`
`Core0.OgRefParam.table_1_0`
`Core0.OgRefParam.table_2_0`
`Core0.OgRefParam.table_2_8`
`Core0.OgRefParam.table_3_0`
`Core0.OgRefParam.table_3_16`
`Core0.OgRefParam.table_3_8`
`Core0.OgRefParam.table_4_0`
`Core0.OgRefParam.table_4_16`
`Core0.OgRefParam.table_4_8`
`Core0.OgRefParam.table_5_0`
`Core0.OgRefParam.table_6_0`
`Core0.OgRefParam.table_7_0`
`Core0.OgRefParam.table_8_0`
`Core0.OgRefParam.table_9_0`
`Core0.OgRefParamBad.Contracts.evidence_eq`
`Core0.OgRefParamBad.Contracts.g_eq`
`Core0.OgRefParamBad.Contracts.request_eq`
`Core0.OgRefParamBad.Contracts.verdict_type`
`Core0.OgRefParamBad.code_0`
`Core0.OgRefParamBad.code_22`
`Core0.OgRefParamBad.table_0_0`
`Core0.OgRefParamBad.table_1_0`
`Core0.OgRefParamBad.table_2_0`
`Core0.OgRefParamBad.table_2_8`
`Core0.OgRefParamBad.table_3_0`
`Core0.OgRefParamBad.table_4_0`
`Core0.OgRefParamBad.table_5_0`
`Core0.OgRefParamBad.table_6_0`
`Core0.OgRefParamBad.table_7_0`
`Core0.OgRefWatch.Contracts.evidence_eq`
`Core0.OgRefWatch.Contracts.g_eq`
`Core0.OgRefWatch.Contracts.request_eq`
`Core0.OgRefWatch.Contracts.verdict_type`
`Core0.OgRefWatch.code_0`
`Core0.OgRefWatch.code_22`
`Core0.OgRefWatch.code_44`
`Core0.OgRefWatch.frame_1`
`Core0.OgRefWatch.frame_1_0`
`Core0.OgRefWatch.frame_1_10`
`Core0.OgRefWatch.frame_1_15`
`Core0.OgRefWatch.frame_1_20`
`Core0.OgRefWatch.frame_1_25`
`Core0.OgRefWatch.frame_1_30`
`Core0.OgRefWatch.frame_1_5`
`Core0.OgRefWatch.frame_2`
`Core0.OgRefWatch.frame_2_0`
`Core0.OgRefWatch.frame_2_10`
`Core0.OgRefWatch.frame_2_15`
`Core0.OgRefWatch.frame_2_5`
`Core0.OgRefWatch.table_0_0`
`Core0.OgRefWatch.table_1_0`
`Core0.OgRefWatch.table_1_16`
`Core0.OgRefWatch.table_1_24`
`Core0.OgRefWatch.table_1_8`
`Core0.OgRefWatch.table_2_0`
`Core0.OgRefWatch.table_2_16`
`Core0.OgRefWatch.table_2_8`
`Core0.OgRefWatch.table_3_0`
`Core0.OgRefWatch.table_4_0`
`Core0.OgRefWatch.table_5_0`
`Core0.OgRefWatch.table_6_0`
`Core0.OgRefWatch.table_7_0`
`Core0.OgRefWatchBad.Contracts.evidence_eq`
`Core0.OgRefWatchBad.Contracts.g_eq`
`Core0.OgRefWatchBad.Contracts.request_eq`
`Core0.OgRefWatchBad.Contracts.verdict_type`
`Core0.OgRefWatchBad.code_0`
`Core0.OgRefWatchBad.code_22`
`Core0.OgRefWatchBad.table_0_0`
`Core0.OgRefWatchBad.table_1_0`
`Core0.OgRefWatchBad.table_1_8`
`Core0.OgRefWatchBad.table_2_0`
`Core0.OgRefWatchBad.table_3_0`
`Core0.OgRefWideBad.Contracts.evidence_eq`
`Core0.OgRefWideBad.Contracts.g_eq`
`Core0.OgRefWideBad.Contracts.request_eq`
`Core0.OgRefWideBad.Contracts.verdict_type`
`Core0.OgRefWideBad.code_0`
`Core0.OgRefWideBad.table_0_0`
`Core0.OgRefWideBad.table_1_0`
`Core0.OgRefWideBad.table_1_8`
`Core0.OgRefWideBad.table_2_0`
`Core0.OgRejected.Contracts.alt_bind_type`
`Core0.OgRejected.Contracts.apart_view_type`
`Core0.OgRejected.Contracts.assign_built_type`
`Core0.OgRejected.Contracts.at_pc_eq`
`Core0.OgRejected.Contracts.binding_lend_type`
`Core0.OgRejected.Contracts.binding_loop_type`
`Core0.OgRejected.Contracts.binding_store_type`
`Core0.OgRejected.Contracts.binding_value_type`
`Core0.OgRejected.Contracts.box_contents_type`
`Core0.OgRejected.Contracts.box_field_type`
`Core0.OgRejected.Contracts.branch_live_type`
`Core0.OgRejected.Contracts.branch_moved_type`
`Core0.OgRejected.Contracts.branch_part_type`
`Core0.OgRejected.Contracts.branch_value_type`
`Core0.OgRejected.Contracts.built_lend_type`
`Core0.OgRejected.Contracts.built_take_method_type`
`Core0.OgRejected.Contracts.built_take_moved_type`
`Core0.OgRejected.Contracts.built_take_type`
`Core0.OgRejected.Contracts.builtin_temp_type`
`Core0.OgRejected.Contracts.call_view_hold_type`
`Core0.OgRejected.Contracts.call_view_type`
`Core0.OgRejected.Contracts.closure_field_type`
`Core0.OgRejected.Contracts.closure_loop_type`
`Core0.OgRejected.Contracts.computed_index_type`
`Core0.OgRejected.Contracts.continue_view_type`
`Core0.OgRejected.Contracts.copy_array_type`
`Core0.OgRejected.Contracts.copy_lend_type`
`Core0.OgRejected.Contracts.copy_parts_type`
`Core0.OgRejected.Contracts.copy_self_type`
`Core0.OgRejected.Contracts.copy_take_type`
`Core0.OgRejected.Contracts.copy_unit_type`
`Core0.OgRejected.Contracts.copy_units_type`
`Core0.OgRejected.Contracts.copy_view_type`
`Core0.OgRejected.Contracts.defer_write_type`
`Core0.OgRejected.Contracts.destructure_type`
`Core0.OgRejected.Contracts.element_arg_type`
`Core0.OgRejected.Contracts.element_bind_type`
`Core0.OgRejected.Contracts.element_builtin_type`
`Core0.OgRejected.Contracts.element_copy_type`
`Core0.OgRejected.Contracts.element_lend_type`
`Core0.OgRejected.Contracts.element_match_type`
`Core0.OgRejected.Contracts.element_store_type`
`Core0.OgRejected.Contracts.element_test_type`
`Core0.OgRejected.Contracts.element_write_type`
`Core0.OgRejected.Contracts.enum_view_type`
`Core0.OgRejected.Contracts.field_index_type`
`Core0.OgRejected.Contracts.for_each_mut_type`
`Core0.OgRejected.Contracts.for_mut_field_type`
`Core0.OgRejected.Contracts.for_mut_param_type`
`Core0.OgRejected.Contracts.for_temp_type`
`Core0.OgRejected.Contracts.foreign_pointer_type`
`Core0.OgRejected.Contracts.format_call_type`
`Core0.OgRejected.Contracts.format_hold_type`
`Core0.OgRejected.Contracts.format_temp_type`
`Core0.OgRejected.Contracts.format_value_type`
`Core0.OgRejected.Contracts.frozen_push_type`
`Core0.OgRejected.Contracts.guard_index_type`
`Core0.OgRejected.Contracts.guard_live_type`
`Core0.OgRejected.Contracts.guard_move_type`
`Core0.OgRejected.Contracts.guard_self_type`
`Core0.OgRejected.Contracts.guard_type`
`Core0.OgRejected.Contracts.head_lend_type`
`Core0.OgRejected.Contracts.held_via_type`
`Core0.OgRejected.Contracts.hoist_branch_type`
`Core0.OgRejected.Contracts.hoist_logic_type`
`Core0.OgRejected.Contracts.hoist_type`
`Core0.OgRejected.Contracts.hold_params_type`
`Core0.OgRejected.Contracts.if_branch_type`
`Core0.OgRejected.Contracts.if_keep_type`
`Core0.OgRejected.Contracts.instance_type`
`Core0.OgRejected.Contracts.is_chain_type`
`Core0.OgRejected.Contracts.literal_temp_type`
`Core0.OgRejected.Contracts.logic_type`
`Core0.OgRejected.Contracts.loop_moved_type`
`Core0.OgRejected.Contracts.match_text_type`
`Core0.OgRejected.Contracts.match_view_type`
`Core0.OgRejected.Contracts.method_view_type`
`Core0.OgRejected.Contracts.moved_type`
`Core0.OgRejected.Contracts.nested_pat_type`
`Core0.OgRejected.Contracts.never_call_type`
`Core0.OgRejected.Contracts.only_at2_eq`
`Core0.OgRejected.Contracts.only_at_eq`
`Core0.OgRejected.Contracts.or_copy_type`
`Core0.OgRejected.Contracts.or_pattern_type`
`Core0.OgRejected.Contracts.own_index_type`
`Core0.OgRejected.Contracts.owned_first_type`
`Core0.OgRejected.Contracts.owned_second_type`
`Core0.OgRejected.Contracts.pair_alias_type`
`Core0.OgRejected.Contracts.pair_argument_closure_type`
`Core0.OgRejected.Contracts.pair_argument_take_type`
`Core0.OgRejected.Contracts.pair_argument_type`
`Core0.OgRejected.Contracts.pair_back_edge_type`
`Core0.OgRejected.Contracts.pair_branch_gap_type`
`Core0.OgRejected.Contracts.pair_break_value_type`
`Core0.OgRejected.Contracts.pair_capture_type`
`Core0.OgRejected.Contracts.pair_capture_view_type`
`Core0.OgRejected.Contracts.pair_closure_gap_type`
`Core0.OgRejected.Contracts.pair_copy_payload_type`
`Core0.OgRejected.Contracts.pair_defer_order_type`
`Core0.OgRejected.Contracts.pair_fields_type`
`Core0.OgRejected.Contracts.pair_index_type`
`Core0.OgRejected.Contracts.pair_join_type`
`Core0.OgRejected.Contracts.pair_match_arm_type`
`Core0.OgRejected.Contracts.pair_pattern_type`
`Core0.OgRejected.Contracts.pair_reassign_type`
`Core0.OgRejected.Contracts.pair_returned_type`
`Core0.OgRejected.Contracts.pair_saved_type`
`Core0.OgRejected.Contracts.pair_stored_type`
`Core0.OgRejected.Contracts.print_hold_type`
`Core0.OgRejected.Contracts.question_twice_type`
`Core0.OgRejected.Contracts.question_type`
`Core0.OgRejected.Contracts.receiver_later_type`
`Core0.OgRejected.Contracts.receiver_read_type`
`Core0.OgRejected.Contracts.ref_early_type`
`Core0.OgRejected.Contracts.ref_later_type`
`Core0.OgRejected.Contracts.ref_param_type`
`Core0.OgRejected.Contracts.ref_watch_type`
`Core0.OgRejected.Contracts.ref_wide_type`
`Core0.OgRejected.Contracts.return_live_type`
`Core0.OgRejected.Contracts.settled_test_type`
`Core0.OgRejected.Contracts.slice_bounds_type`
`Core0.OgRejected.Contracts.static_text_type`
`Core0.OgRejected.Contracts.store_held_type`
`Core0.OgRejected.Contracts.str_name_type`
`Core0.OgRejected.Contracts.take_literal_type`
`Core0.OgRejected.Contracts.temp_is_type`
`Core0.OgRejected.Contracts.temp_scrutinee_capture_type`
`Core0.OgRejected.Contracts.temp_scrutinee_type`
`Core0.OgRejected.Contracts.text_builtin_type`
`Core0.OgRejected.Contracts.text_compare_type`
`Core0.OgRejected.Contracts.text_iter_type`
`Core0.OgRejected.Contracts.unused_binding_type`
`Core0.OgRejected.Contracts.unused_derived_type`
`Core0.OgRejected.Contracts.view_branch_type`
`Core0.OgRejected.Contracts.view_list_alias_type`
`Core0.OgRejected.Contracts.view_list_sort_type`
`Core0.OgRejected.Contracts.view_read_type`
`Core0.OgRejected.Contracts.view_return_type`
`Core0.OgRejected.Contracts.while_logic_type`
`Core0.OgRejected.clear_alt_bind`
`Core0.OgRejected.clear_alt_bind_0`
`Core0.OgRejected.clear_alt_bind_14`
`Core0.OgRejected.clear_alt_bind_21`
`Core0.OgRejected.clear_alt_bind_7`
`Core0.OgRejected.clear_apart_view`
`Core0.OgRejected.clear_apart_view_0`
`Core0.OgRejected.clear_apart_view_7`
`Core0.OgRejected.clear_assign_built`
`Core0.OgRejected.clear_assign_built_0`
`Core0.OgRejected.clear_assign_built_14`
`Core0.OgRejected.clear_assign_built_21`
`Core0.OgRejected.clear_assign_built_7`
`Core0.OgRejected.clear_binding_lend`
`Core0.OgRejected.clear_binding_lend_0`
`Core0.OgRejected.clear_binding_lend_7`
`Core0.OgRejected.clear_binding_loop`
`Core0.OgRejected.clear_binding_loop_0`
`Core0.OgRejected.clear_binding_loop_14`
`Core0.OgRejected.clear_binding_loop_7`
`Core0.OgRejected.clear_binding_store`
`Core0.OgRejected.clear_binding_store_0`
`Core0.OgRejected.clear_binding_store_7`
`Core0.OgRejected.clear_binding_value`
`Core0.OgRejected.clear_binding_value_0`
`Core0.OgRejected.clear_binding_value_14`
`Core0.OgRejected.clear_binding_value_7`
`Core0.OgRejected.clear_box_contents`
`Core0.OgRejected.clear_box_contents_0`
`Core0.OgRejected.clear_box_contents_14`
`Core0.OgRejected.clear_box_contents_21`
`Core0.OgRejected.clear_box_contents_7`
`Core0.OgRejected.clear_box_field`
`Core0.OgRejected.clear_box_field_0`
`Core0.OgRejected.clear_branch_live`
`Core0.OgRejected.clear_branch_live_0`
`Core0.OgRejected.clear_branch_live_14`
`Core0.OgRejected.clear_branch_live_7`
`Core0.OgRejected.clear_branch_moved`
`Core0.OgRejected.clear_branch_moved_0`
`Core0.OgRejected.clear_branch_moved_7`
`Core0.OgRejected.clear_branch_part`
`Core0.OgRejected.clear_branch_part_0`
`Core0.OgRejected.clear_branch_part_7`
`Core0.OgRejected.clear_branch_value`
`Core0.OgRejected.clear_branch_value_0`
`Core0.OgRejected.clear_branch_value_14`
`Core0.OgRejected.clear_branch_value_7`
`Core0.OgRejected.clear_built_lend`
`Core0.OgRejected.clear_built_lend_0`
`Core0.OgRejected.clear_built_lend_7`
`Core0.OgRejected.clear_built_take`
`Core0.OgRejected.clear_built_take_0`
`Core0.OgRejected.clear_built_take_7`
`Core0.OgRejected.clear_built_take_method`
`Core0.OgRejected.clear_built_take_method_0`
`Core0.OgRejected.clear_built_take_method_7`
`Core0.OgRejected.clear_built_take_moved`
`Core0.OgRejected.clear_built_take_moved_0`
`Core0.OgRejected.clear_built_take_moved_7`
`Core0.OgRejected.clear_builtin_temp`
`Core0.OgRejected.clear_builtin_temp_0`
`Core0.OgRejected.clear_builtin_temp_7`
`Core0.OgRejected.clear_call_view`
`Core0.OgRejected.clear_call_view_0`
`Core0.OgRejected.clear_call_view_14`
`Core0.OgRejected.clear_call_view_7`
`Core0.OgRejected.clear_call_view_hold`
`Core0.OgRejected.clear_call_view_hold_0`
`Core0.OgRejected.clear_call_view_hold_7`
`Core0.OgRejected.clear_closure_field`
`Core0.OgRejected.clear_closure_field_0`
`Core0.OgRejected.clear_closure_loop`
`Core0.OgRejected.clear_closure_loop_0`
`Core0.OgRejected.clear_closure_loop_14`
`Core0.OgRejected.clear_closure_loop_7`
`Core0.OgRejected.clear_computed_index`
`Core0.OgRejected.clear_computed_index_0`
`Core0.OgRejected.clear_computed_index_7`
`Core0.OgRejected.clear_continue_view`
`Core0.OgRejected.clear_continue_view_0`
`Core0.OgRejected.clear_continue_view_14`
`Core0.OgRejected.clear_continue_view_21`
`Core0.OgRejected.clear_continue_view_28`
`Core0.OgRejected.clear_continue_view_35`
`Core0.OgRejected.clear_continue_view_7`
`Core0.OgRejected.clear_copy_array`
`Core0.OgRejected.clear_copy_array_0`
`Core0.OgRejected.clear_copy_lend`
`Core0.OgRejected.clear_copy_lend_0`
`Core0.OgRejected.clear_copy_lend_7`
`Core0.OgRejected.clear_copy_parts`
`Core0.OgRejected.clear_copy_parts_0`
`Core0.OgRejected.clear_copy_self`
`Core0.OgRejected.clear_copy_self_0`
`Core0.OgRejected.clear_copy_take`
`Core0.OgRejected.clear_copy_take_0`
`Core0.OgRejected.clear_copy_take_7`
`Core0.OgRejected.clear_copy_unit`
`Core0.OgRejected.clear_copy_unit_0`
`Core0.OgRejected.clear_copy_unit_7`
`Core0.OgRejected.clear_copy_units`
`Core0.OgRejected.clear_copy_units_0`
`Core0.OgRejected.clear_copy_view`
`Core0.OgRejected.clear_copy_view_0`
`Core0.OgRejected.clear_defer_write`
`Core0.OgRejected.clear_defer_write_0`
`Core0.OgRejected.clear_defer_write_14`
`Core0.OgRejected.clear_defer_write_21`
`Core0.OgRejected.clear_defer_write_28`
`Core0.OgRejected.clear_defer_write_7`
`Core0.OgRejected.clear_destructure`
`Core0.OgRejected.clear_destructure_0`
`Core0.OgRejected.clear_destructure_7`
`Core0.OgRejected.clear_element_arg`
`Core0.OgRejected.clear_element_arg_0`
`Core0.OgRejected.clear_element_arg_7`
`Core0.OgRejected.clear_element_bind`
`Core0.OgRejected.clear_element_bind_0`
`Core0.OgRejected.clear_element_bind_7`
`Core0.OgRejected.clear_element_builtin`
`Core0.OgRejected.clear_element_builtin_0`
`Core0.OgRejected.clear_element_builtin_14`
`Core0.OgRejected.clear_element_builtin_21`
`Core0.OgRejected.clear_element_builtin_7`
`Core0.OgRejected.clear_element_copy`
`Core0.OgRejected.clear_element_copy_0`
`Core0.OgRejected.clear_element_copy_7`
`Core0.OgRejected.clear_element_lend`
`Core0.OgRejected.clear_element_lend_0`
`Core0.OgRejected.clear_element_lend_7`
`Core0.OgRejected.clear_element_match`
`Core0.OgRejected.clear_element_match_0`
`Core0.OgRejected.clear_element_match_7`
`Core0.OgRejected.clear_element_store`
`Core0.OgRejected.clear_element_store_0`
`Core0.OgRejected.clear_element_store_14`
`Core0.OgRejected.clear_element_store_7`
`Core0.OgRejected.clear_element_test`
`Core0.OgRejected.clear_element_test_0`
`Core0.OgRejected.clear_element_test_7`
`Core0.OgRejected.clear_element_write`
`Core0.OgRejected.clear_element_write_0`
`Core0.OgRejected.clear_element_write_14`
`Core0.OgRejected.clear_element_write_21`
`Core0.OgRejected.clear_element_write_28`
`Core0.OgRejected.clear_element_write_7`
`Core0.OgRejected.clear_enum_view`
`Core0.OgRejected.clear_enum_view_0`
`Core0.OgRejected.clear_enum_view_7`
`Core0.OgRejected.clear_field_index`
`Core0.OgRejected.clear_field_index_0`
`Core0.OgRejected.clear_field_index_7`
`Core0.OgRejected.clear_for_each_mut`
`Core0.OgRejected.clear_for_each_mut_0`
`Core0.OgRejected.clear_for_each_mut_14`
`Core0.OgRejected.clear_for_each_mut_21`
`Core0.OgRejected.clear_for_each_mut_28`
`Core0.OgRejected.clear_for_each_mut_7`
`Core0.OgRejected.clear_for_mut_field`
`Core0.OgRejected.clear_for_mut_field_0`
`Core0.OgRejected.clear_for_mut_field_14`
`Core0.OgRejected.clear_for_mut_field_7`
`Core0.OgRejected.clear_for_mut_param`
`Core0.OgRejected.clear_for_mut_param_0`
`Core0.OgRejected.clear_for_mut_param_14`
`Core0.OgRejected.clear_for_mut_param_21`
`Core0.OgRejected.clear_for_mut_param_7`
`Core0.OgRejected.clear_for_temp`
`Core0.OgRejected.clear_for_temp_0`
`Core0.OgRejected.clear_for_temp_7`
`Core0.OgRejected.clear_foreign_pointer`
`Core0.OgRejected.clear_foreign_pointer_0`
`Core0.OgRejected.clear_foreign_pointer_14`
`Core0.OgRejected.clear_foreign_pointer_7`
`Core0.OgRejected.clear_format_call`
`Core0.OgRejected.clear_format_call_0`
`Core0.OgRejected.clear_format_call_7`
`Core0.OgRejected.clear_format_hold`
`Core0.OgRejected.clear_format_hold_0`
`Core0.OgRejected.clear_format_hold_7`
`Core0.OgRejected.clear_format_temp`
`Core0.OgRejected.clear_format_temp_0`
`Core0.OgRejected.clear_format_temp_7`
`Core0.OgRejected.clear_format_value`
`Core0.OgRejected.clear_format_value_0`
`Core0.OgRejected.clear_frozen_push`
`Core0.OgRejected.clear_frozen_push_0`
`Core0.OgRejected.clear_frozen_push_14`
`Core0.OgRejected.clear_frozen_push_7`
`Core0.OgRejected.clear_guard`
`Core0.OgRejected.clear_guard_0`
`Core0.OgRejected.clear_guard_14`
`Core0.OgRejected.clear_guard_21`
`Core0.OgRejected.clear_guard_7`
`Core0.OgRejected.clear_guard_index`
`Core0.OgRejected.clear_guard_index_0`
`Core0.OgRejected.clear_guard_index_7`
`Core0.OgRejected.clear_guard_live`
`Core0.OgRejected.clear_guard_live_0`
`Core0.OgRejected.clear_guard_live_14`
`Core0.OgRejected.clear_guard_live_7`
`Core0.OgRejected.clear_guard_move`
`Core0.OgRejected.clear_guard_move_0`
`Core0.OgRejected.clear_guard_move_7`
`Core0.OgRejected.clear_guard_self`
`Core0.OgRejected.clear_guard_self_0`
`Core0.OgRejected.clear_guard_self_14`
`Core0.OgRejected.clear_guard_self_7`
`Core0.OgRejected.clear_head_lend`
`Core0.OgRejected.clear_head_lend_0`
`Core0.OgRejected.clear_head_lend_7`
`Core0.OgRejected.clear_held_via`
`Core0.OgRejected.clear_held_via_0`
`Core0.OgRejected.clear_hoist`
`Core0.OgRejected.clear_hoist_0`
`Core0.OgRejected.clear_hoist_7`
`Core0.OgRejected.clear_hoist_branch`
`Core0.OgRejected.clear_hoist_branch_0`
`Core0.OgRejected.clear_hoist_branch_14`
`Core0.OgRejected.clear_hoist_branch_21`
`Core0.OgRejected.clear_hoist_branch_7`
`Core0.OgRejected.clear_hoist_logic`
`Core0.OgRejected.clear_hoist_logic_0`
`Core0.OgRejected.clear_hoist_logic_14`
`Core0.OgRejected.clear_hoist_logic_21`
`Core0.OgRejected.clear_hoist_logic_7`
`Core0.OgRejected.clear_hold_params`
`Core0.OgRejected.clear_hold_params_0`
`Core0.OgRejected.clear_if_branch`
`Core0.OgRejected.clear_if_branch_0`
`Core0.OgRejected.clear_if_branch_14`
`Core0.OgRejected.clear_if_branch_7`
`Core0.OgRejected.clear_if_keep`
`Core0.OgRejected.clear_if_keep_0`
`Core0.OgRejected.clear_if_keep_14`
`Core0.OgRejected.clear_if_keep_21`
`Core0.OgRejected.clear_if_keep_28`
`Core0.OgRejected.clear_if_keep_7`
`Core0.OgRejected.clear_instance`
`Core0.OgRejected.clear_instance_0`
`Core0.OgRejected.clear_is_chain`
`Core0.OgRejected.clear_is_chain_0`
`Core0.OgRejected.clear_is_chain_7`
`Core0.OgRejected.clear_literal_temp`
`Core0.OgRejected.clear_literal_temp_0`
`Core0.OgRejected.clear_literal_temp_7`
`Core0.OgRejected.clear_logic`
`Core0.OgRejected.clear_logic_0`
`Core0.OgRejected.clear_logic_14`
`Core0.OgRejected.clear_logic_7`
`Core0.OgRejected.clear_loop_moved`
`Core0.OgRejected.clear_loop_moved_0`
`Core0.OgRejected.clear_loop_moved_14`
`Core0.OgRejected.clear_loop_moved_7`
`Core0.OgRejected.clear_match_text`
`Core0.OgRejected.clear_match_text_0`
`Core0.OgRejected.clear_match_text_7`
`Core0.OgRejected.clear_match_view`
`Core0.OgRejected.clear_match_view_0`
`Core0.OgRejected.clear_match_view_14`
`Core0.OgRejected.clear_match_view_7`
`Core0.OgRejected.clear_method_view`
`Core0.OgRejected.clear_method_view_0`
`Core0.OgRejected.clear_moved`
`Core0.OgRejected.clear_moved_0`
`Core0.OgRejected.clear_nested_pat`
`Core0.OgRejected.clear_nested_pat_0`
`Core0.OgRejected.clear_nested_pat_14`
`Core0.OgRejected.clear_nested_pat_21`
`Core0.OgRejected.clear_nested_pat_7`
`Core0.OgRejected.clear_never_call`
`Core0.OgRejected.clear_never_call_0`
`Core0.OgRejected.clear_never_call_7`
`Core0.OgRejected.clear_or_copy`
`Core0.OgRejected.clear_or_copy_0`
`Core0.OgRejected.clear_or_pattern`
`Core0.OgRejected.clear_or_pattern_0`
`Core0.OgRejected.clear_or_pattern_14`
`Core0.OgRejected.clear_or_pattern_21`
`Core0.OgRejected.clear_or_pattern_28`
`Core0.OgRejected.clear_or_pattern_7`
`Core0.OgRejected.clear_own_index`
`Core0.OgRejected.clear_own_index_0`
`Core0.OgRejected.clear_own_index_7`
`Core0.OgRejected.clear_owned_first`
`Core0.OgRejected.clear_owned_first_0`
`Core0.OgRejected.clear_owned_first_14`
`Core0.OgRejected.clear_owned_first_7`
`Core0.OgRejected.clear_owned_second`
`Core0.OgRejected.clear_owned_second_0`
`Core0.OgRejected.clear_owned_second_14`
`Core0.OgRejected.clear_owned_second_7`
`Core0.OgRejected.clear_pair_alias`
`Core0.OgRejected.clear_pair_alias_0`
`Core0.OgRejected.clear_pair_alias_7`
`Core0.OgRejected.clear_pair_argument`
`Core0.OgRejected.clear_pair_argument_0`
`Core0.OgRejected.clear_pair_argument_closure`
`Core0.OgRejected.clear_pair_argument_closure_0`
`Core0.OgRejected.clear_pair_argument_take`
`Core0.OgRejected.clear_pair_argument_take_0`
`Core0.OgRejected.clear_pair_back_edge`
`Core0.OgRejected.clear_pair_back_edge_0`
`Core0.OgRejected.clear_pair_back_edge_14`
`Core0.OgRejected.clear_pair_back_edge_7`
`Core0.OgRejected.clear_pair_branch_gap`
`Core0.OgRejected.clear_pair_branch_gap_0`
`Core0.OgRejected.clear_pair_break_value`
`Core0.OgRejected.clear_pair_break_value_0`
`Core0.OgRejected.clear_pair_break_value_7`
`Core0.OgRejected.clear_pair_capture`
`Core0.OgRejected.clear_pair_capture_0`
`Core0.OgRejected.clear_pair_capture_view`
`Core0.OgRejected.clear_pair_capture_view_0`
`Core0.OgRejected.clear_pair_closure_gap`
`Core0.OgRejected.clear_pair_closure_gap_0`
`Core0.OgRejected.clear_pair_copy_payload`
`Core0.OgRejected.clear_pair_copy_payload_0`
`Core0.OgRejected.clear_pair_copy_payload_7`
`Core0.OgRejected.clear_pair_defer_order`
`Core0.OgRejected.clear_pair_defer_order_0`
`Core0.OgRejected.clear_pair_defer_order_7`
`Core0.OgRejected.clear_pair_fields`
`Core0.OgRejected.clear_pair_fields_0`
`Core0.OgRejected.clear_pair_fields_7`
`Core0.OgRejected.clear_pair_index`
`Core0.OgRejected.clear_pair_index_0`
`Core0.OgRejected.clear_pair_index_7`
`Core0.OgRejected.clear_pair_join`
`Core0.OgRejected.clear_pair_join_0`
`Core0.OgRejected.clear_pair_join_14`
`Core0.OgRejected.clear_pair_join_7`
`Core0.OgRejected.clear_pair_match_arm`
`Core0.OgRejected.clear_pair_match_arm_0`
`Core0.OgRejected.clear_pair_match_arm_14`
`Core0.OgRejected.clear_pair_match_arm_7`
`Core0.OgRejected.clear_pair_pattern`
`Core0.OgRejected.clear_pair_pattern_0`
`Core0.OgRejected.clear_pair_pattern_14`
`Core0.OgRejected.clear_pair_pattern_7`
`Core0.OgRejected.clear_pair_reassign`
`Core0.OgRejected.clear_pair_reassign_0`
`Core0.OgRejected.clear_pair_reassign_7`
`Core0.OgRejected.clear_pair_returned`
`Core0.OgRejected.clear_pair_returned_0`
`Core0.OgRejected.clear_pair_saved`
`Core0.OgRejected.clear_pair_saved_0`
`Core0.OgRejected.clear_pair_saved_7`
`Core0.OgRejected.clear_pair_stored`
`Core0.OgRejected.clear_pair_stored_0`
`Core0.OgRejected.clear_pair_stored_7`
`Core0.OgRejected.clear_print_hold`
`Core0.OgRejected.clear_print_hold_0`
`Core0.OgRejected.clear_question`
`Core0.OgRejected.clear_question_0`
`Core0.OgRejected.clear_question_twice`
`Core0.OgRejected.clear_question_twice_0`
`Core0.OgRejected.clear_question_twice_14`
`Core0.OgRejected.clear_question_twice_21`
`Core0.OgRejected.clear_question_twice_28`
`Core0.OgRejected.clear_question_twice_35`
`Core0.OgRejected.clear_question_twice_7`
`Core0.OgRejected.clear_receiver_later`
`Core0.OgRejected.clear_receiver_later_0`
`Core0.OgRejected.clear_receiver_later_7`
`Core0.OgRejected.clear_receiver_read`
`Core0.OgRejected.clear_receiver_read_0`
`Core0.OgRejected.clear_receiver_read_7`
`Core0.OgRejected.clear_ref_early`
`Core0.OgRejected.clear_ref_early_0`
`Core0.OgRejected.clear_ref_early_14`
`Core0.OgRejected.clear_ref_early_7`
`Core0.OgRejected.clear_ref_later`
`Core0.OgRejected.clear_ref_later_0`
`Core0.OgRejected.clear_ref_later_7`
`Core0.OgRejected.clear_ref_param`
`Core0.OgRejected.clear_ref_param_0`
`Core0.OgRejected.clear_ref_param_7`
`Core0.OgRejected.clear_ref_watch`
`Core0.OgRejected.clear_ref_watch_0`
`Core0.OgRejected.clear_ref_watch_7`
`Core0.OgRejected.clear_ref_wide`
`Core0.OgRejected.clear_ref_wide_0`
`Core0.OgRejected.clear_ref_wide_7`
`Core0.OgRejected.clear_return_live`
`Core0.OgRejected.clear_return_live_0`
`Core0.OgRejected.clear_return_live_7`
`Core0.OgRejected.clear_settled_test`
`Core0.OgRejected.clear_settled_test_0`
`Core0.OgRejected.clear_slice_bounds`
`Core0.OgRejected.clear_slice_bounds_0`
`Core0.OgRejected.clear_slice_bounds_14`
`Core0.OgRejected.clear_slice_bounds_7`
`Core0.OgRejected.clear_static_text`
`Core0.OgRejected.clear_static_text_0`
`Core0.OgRejected.clear_static_text_7`
`Core0.OgRejected.clear_store_held`
`Core0.OgRejected.clear_store_held_0`
`Core0.OgRejected.clear_store_held_14`
`Core0.OgRejected.clear_store_held_7`
`Core0.OgRejected.clear_str_name`
`Core0.OgRejected.clear_str_name_0`
`Core0.OgRejected.clear_take_literal`
`Core0.OgRejected.clear_take_literal_0`
`Core0.OgRejected.clear_temp_is`
`Core0.OgRejected.clear_temp_is_0`
`Core0.OgRejected.clear_temp_is_7`
`Core0.OgRejected.clear_temp_scrutinee`
`Core0.OgRejected.clear_temp_scrutinee_0`
`Core0.OgRejected.clear_temp_scrutinee_7`
`Core0.OgRejected.clear_temp_scrutinee_capture`
`Core0.OgRejected.clear_temp_scrutinee_capture_0`
`Core0.OgRejected.clear_temp_scrutinee_capture_14`
`Core0.OgRejected.clear_temp_scrutinee_capture_7`
`Core0.OgRejected.clear_text_builtin`
`Core0.OgRejected.clear_text_builtin_0`
`Core0.OgRejected.clear_text_compare`
`Core0.OgRejected.clear_text_compare_0`
`Core0.OgRejected.clear_text_iter`
`Core0.OgRejected.clear_text_iter_0`
`Core0.OgRejected.clear_text_iter_14`
`Core0.OgRejected.clear_text_iter_21`
`Core0.OgRejected.clear_text_iter_7`
`Core0.OgRejected.clear_unused_binding`
`Core0.OgRejected.clear_unused_binding_0`
`Core0.OgRejected.clear_unused_binding_14`
`Core0.OgRejected.clear_unused_binding_21`
`Core0.OgRejected.clear_unused_binding_7`
`Core0.OgRejected.clear_unused_derived`
`Core0.OgRejected.clear_unused_derived_0`
`Core0.OgRejected.clear_unused_derived_14`
`Core0.OgRejected.clear_unused_derived_21`
`Core0.OgRejected.clear_unused_derived_28`
`Core0.OgRejected.clear_unused_derived_35`
`Core0.OgRejected.clear_unused_derived_42`
`Core0.OgRejected.clear_unused_derived_7`
`Core0.OgRejected.clear_view_branch`
`Core0.OgRejected.clear_view_branch_0`
`Core0.OgRejected.clear_view_list_alias`
`Core0.OgRejected.clear_view_list_alias_0`
`Core0.OgRejected.clear_view_list_alias_7`
`Core0.OgRejected.clear_view_list_sort`
`Core0.OgRejected.clear_view_list_sort_0`
`Core0.OgRejected.clear_view_list_sort_7`
`Core0.OgRejected.clear_view_read`
`Core0.OgRejected.clear_view_read_0`
`Core0.OgRejected.clear_view_read_7`
`Core0.OgRejected.clear_view_return`
`Core0.OgRejected.clear_view_return_0`
`Core0.OgRejected.clear_view_return_7`
`Core0.OgRejected.clear_while_logic`
`Core0.OgRejected.clear_while_logic_0`
`Core0.OgRejected.clear_while_logic_14`
`Core0.OgRejected.clear_while_logic_21`
`Core0.OgRejected.clear_while_logic_7`
`Core0.OgRejected.outside`
`Core0.OgReturnAfter.Contracts.evidence_eq`
`Core0.OgReturnAfter.Contracts.g_eq`
`Core0.OgReturnAfter.Contracts.request_eq`
`Core0.OgReturnAfter.Contracts.verdict_type`
`Core0.OgReturnAfter.code_0`
`Core0.OgReturnAfter.code_22`
`Core0.OgReturnAfter.frame_2`
`Core0.OgReturnAfter.frame_2_0`
`Core0.OgReturnAfter.frame_2_10`
`Core0.OgReturnAfter.frame_2_15`
`Core0.OgReturnAfter.frame_2_5`
`Core0.OgReturnAfter.table_0_0`
`Core0.OgReturnAfter.table_1_0`
`Core0.OgReturnAfter.table_2_0`
`Core0.OgReturnAfter.table_2_8`
`Core0.OgReturnAfter.table_3_0`
`Core0.OgReturnAfter.table_4_0`
`Core0.OgReturnAfter.table_5_0`
`Core0.OgReturnAfter.table_6_0`
`Core0.OgReturnAfter.table_7_0`
`Core0.OgReturnLive.Contracts.evidence_eq`
`Core0.OgReturnLive.Contracts.g_eq`
`Core0.OgReturnLive.Contracts.request_eq`
`Core0.OgReturnLive.Contracts.verdict_type`
`Core0.OgReturnLive.code_0`
`Core0.OgReturnLive.code_22`
`Core0.OgReturnLive.table_0_0`
`Core0.OgReturnLive.table_1_0`
`Core0.OgReturnLive.table_2_0`
`Core0.OgReturnLive.table_2_8`
`Core0.OgReturnLive.table_3_0`
`Core0.OgReturnLive.table_4_0`
`Core0.OgReturnLive.table_5_0`
`Core0.OgReturnLive.table_6_0`
`Core0.OgReturnLive.table_7_0`
`Core0.OgReturnNames.Contracts.evidence_eq`
`Core0.OgReturnNames.Contracts.g_eq`
`Core0.OgReturnNames.Contracts.request_eq`
`Core0.OgReturnNames.Contracts.verdict_type`
`Core0.OgReturnNames.code_0`
`Core0.OgReturnNames.code_22`
`Core0.OgReturnNames.frame_1`
`Core0.OgReturnNames.frame_1_0`
`Core0.OgReturnNames.frame_1_10`
`Core0.OgReturnNames.frame_1_15`
`Core0.OgReturnNames.frame_1_5`
`Core0.OgReturnNames.table_0_0`
`Core0.OgReturnNames.table_1_0`
`Core0.OgReturnNames.table_1_16`
`Core0.OgReturnNames.table_1_8`
`Core0.OgReturnNames.table_2_0`
`Core0.OgReturnNames.table_3_0`
`Core0.OgReturnNames.table_4_0`
`Core0.OgReturnNames.table_5_0`
`Core0.OgReturnNames.table_6_0`
`Core0.OgRows.Frame`
`Core0.OgRows.advance`
`Core0.OgRows.both`
`Core0.OgRows.check`
`Core0.OgRows.cut`
`Core0.OgRows.frame`
`Core0.OgRows.joined`
`Core0.OgRows.left`
`Core0.OgRows.miss`
`Core0.OgRows.nextFrame`
`Core0.OgRows.right`
`Core0.OgRows.rows`
`Core0.OgRows.segment`
`Core0.OgRows.valid`
`Core0.OgRuns.Contracts.sample1_runs_type`
`Core0.OgSample1.Contracts.evidence_eq`
`Core0.OgSample1.Contracts.g_eq`
`Core0.OgSample1.Contracts.request_eq`
`Core0.OgSample1.Contracts.verdict_type`
`Core0.OgSample1.frame_5`
`Core0.OgSample1.frame_5_0`
`Core0.OgSample1.frame_5_10`
`Core0.OgSample1.frame_5_15`
`Core0.OgSample1.frame_5_20`
`Core0.OgSample1.frame_5_5`
`Core0.OgSettledTest.Contracts.evidence_eq`
`Core0.OgSettledTest.Contracts.g_eq`
`Core0.OgSettledTest.Contracts.request_eq`
`Core0.OgSettledTest.Contracts.verdict_type`
`Core0.OgSettledTest.code_0`
`Core0.OgSettledTest.code_22`
`Core0.OgSettledTest.code_44`
`Core0.OgSettledTest.code_66`
`Core0.OgSettledTest.code_88`
`Core0.OgSettledTest.frame_3`
`Core0.OgSettledTest.frame_3_0`
`Core0.OgSettledTest.frame_3_10`
`Core0.OgSettledTest.frame_3_15`
`Core0.OgSettledTest.frame_3_5`
`Core0.OgSettledTest.frame_5`
`Core0.OgSettledTest.frame_5_0`
`Core0.OgSettledTest.frame_5_10`
`Core0.OgSettledTest.frame_5_15`
`Core0.OgSettledTest.frame_5_20`
`Core0.OgSettledTest.frame_5_5`
`Core0.OgSettledTest.frame_6`
`Core0.OgSettledTest.frame_6_0`
`Core0.OgSettledTest.frame_6_10`
`Core0.OgSettledTest.frame_6_15`
`Core0.OgSettledTest.frame_6_5`
`Core0.OgSettledTest.frame_7`
`Core0.OgSettledTest.frame_7_0`
`Core0.OgSettledTest.frame_7_10`
`Core0.OgSettledTest.frame_7_5`
`Core0.OgSettledTest.function_0`
`Core0.OgSettledTest.function_1`
`Core0.OgSettledTest.function_10`
`Core0.OgSettledTest.function_11`
`Core0.OgSettledTest.function_12`
`Core0.OgSettledTest.function_13`
`Core0.OgSettledTest.function_14`
`Core0.OgSettledTest.function_2`
`Core0.OgSettledTest.function_3`
`Core0.OgSettledTest.function_4`
`Core0.OgSettledTest.function_5`
`Core0.OgSettledTest.function_6`
`Core0.OgSettledTest.function_7`
`Core0.OgSettledTest.function_8`
`Core0.OgSettledTest.function_9`
`Core0.OgSettledTest.table_0_0`
`Core0.OgSettledTest.table_10_0`
`Core0.OgSettledTest.table_11_0`
`Core0.OgSettledTest.table_12_0`
`Core0.OgSettledTest.table_13_0`
`Core0.OgSettledTest.table_14_0`
`Core0.OgSettledTest.table_1_0`
`Core0.OgSettledTest.table_2_0`
`Core0.OgSettledTest.table_3_0`
`Core0.OgSettledTest.table_3_16`
`Core0.OgSettledTest.table_3_8`
`Core0.OgSettledTest.table_4_0`
`Core0.OgSettledTest.table_5_0`
`Core0.OgSettledTest.table_5_16`
`Core0.OgSettledTest.table_5_8`
`Core0.OgSettledTest.table_6_0`
`Core0.OgSettledTest.table_6_16`
`Core0.OgSettledTest.table_6_8`
`Core0.OgSettledTest.table_7_0`
`Core0.OgSettledTest.table_7_8`
`Core0.OgSettledTest.table_8_0`
`Core0.OgSettledTest.table_9_0`
`Core0.OgSettledTestBad.Contracts.evidence_eq`
`Core0.OgSettledTestBad.Contracts.g_eq`
`Core0.OgSettledTestBad.Contracts.request_eq`
`Core0.OgSettledTestBad.Contracts.verdict_type`
`Core0.OgSettledTestBad.code_0`
`Core0.OgSettledTestBad.code_22`
`Core0.OgSettledTestBad.table_0_0`
`Core0.OgSettledTestBad.table_1_0`
`Core0.OgSettledTestBad.table_2_0`
`Core0.OgSettledTestBad.table_3_0`
`Core0.OgSettledTestBad.table_4_0`
`Core0.OgSettledTestBad.table_5_0`
`Core0.OgSettledTestBad.table_6_0`
`Core0.OgSettledTestBad.table_7_0`
`Core0.OgSettledTestBad.table_8_0`
`Core0.OgSliceBounds.Contracts.evidence_eq`
`Core0.OgSliceBounds.Contracts.g_eq`
`Core0.OgSliceBounds.Contracts.request_eq`
`Core0.OgSliceBounds.Contracts.verdict_type`
`Core0.OgSliceBounds.code_0`
`Core0.OgSliceBounds.code_22`
`Core0.OgSliceBounds.code_44`
`Core0.OgSliceBounds.code_66`
`Core0.OgSliceBounds.frame_0`
`Core0.OgSliceBounds.frame_0_0`
`Core0.OgSliceBounds.frame_0_10`
`Core0.OgSliceBounds.frame_0_5`
`Core0.OgSliceBounds.frame_1`
`Core0.OgSliceBounds.frame_1_0`
`Core0.OgSliceBounds.frame_1_10`
`Core0.OgSliceBounds.frame_1_5`
`Core0.OgSliceBounds.frame_3`
`Core0.OgSliceBounds.frame_3_0`
`Core0.OgSliceBounds.frame_3_5`
`Core0.OgSliceBounds.frame_4`
`Core0.OgSliceBounds.frame_4_0`
`Core0.OgSliceBounds.frame_4_10`
`Core0.OgSliceBounds.frame_4_15`
`Core0.OgSliceBounds.frame_4_20`
`Core0.OgSliceBounds.frame_4_25`
`Core0.OgSliceBounds.frame_4_5`
`Core0.OgSliceBounds.table_0_0`
`Core0.OgSliceBounds.table_0_8`
`Core0.OgSliceBounds.table_10_0`
`Core0.OgSliceBounds.table_1_0`
`Core0.OgSliceBounds.table_1_8`
`Core0.OgSliceBounds.table_2_0`
`Core0.OgSliceBounds.table_3_0`
`Core0.OgSliceBounds.table_4_0`
`Core0.OgSliceBounds.table_4_16`
`Core0.OgSliceBounds.table_4_24`
`Core0.OgSliceBounds.table_4_8`
`Core0.OgSliceBounds.table_5_0`
`Core0.OgSliceBounds.table_6_0`
`Core0.OgSliceBounds.table_7_0`
`Core0.OgSliceBounds.table_8_0`
`Core0.OgSliceBounds.table_9_0`
`Core0.OgSliceBoundsBad.Contracts.evidence_eq`
`Core0.OgSliceBoundsBad.Contracts.g_eq`
`Core0.OgSliceBoundsBad.Contracts.request_eq`
`Core0.OgSliceBoundsBad.Contracts.verdict_type`
`Core0.OgSliceBoundsBad.code_0`
`Core0.OgSliceBoundsBad.code_22`
`Core0.OgSliceBoundsBad.code_44`
`Core0.OgSliceBoundsBad.table_0_0`
`Core0.OgSliceBoundsBad.table_0_8`
`Core0.OgSliceBoundsBad.table_1_0`
`Core0.OgSliceBoundsBad.table_1_8`
`Core0.OgSliceBoundsBad.table_2_0`
`Core0.OgSliceBoundsBad.table_3_0`
`Core0.OgSliceBoundsBad.table_4_0`
`Core0.OgSliceBoundsBad.table_5_0`
`Core0.OgSliceBoundsBad.table_6_0`
`Core0.OgSliceParam.Contracts.evidence_eq`
`Core0.OgSliceParam.Contracts.g_eq`
`Core0.OgSliceParam.Contracts.request_eq`
`Core0.OgSliceParam.Contracts.verdict_type`
`Core0.OgSliceParam.code_0`
`Core0.OgSliceParam.code_22`
`Core0.OgSliceParam.frame_0`
`Core0.OgSliceParam.frame_0_0`
`Core0.OgSliceParam.frame_0_10`
`Core0.OgSliceParam.frame_0_15`
`Core0.OgSliceParam.frame_0_5`
`Core0.OgSliceParam.frame_1`
`Core0.OgSliceParam.frame_1_0`
`Core0.OgSliceParam.frame_1_10`
`Core0.OgSliceParam.frame_1_5`
`Core0.OgSliceParam.table_0_0`
`Core0.OgSliceParam.table_0_16`
`Core0.OgSliceParam.table_0_8`
`Core0.OgSliceParam.table_1_0`
`Core0.OgSliceParam.table_1_8`
`Core0.OgSliceParam.table_2_0`
`Core0.OgSliceParam.table_3_0`
`Core0.OgSliceParam.table_4_0`
`Core0.OgSliceParam.table_5_0`
`Core0.OgSliceParam.table_6_0`
`Core0.OgSliceParam.table_7_0`
`Core0.OgSpec.descriptor`
`Core0.OgSpec.expected`
`Core0.OgStaticText.Contracts.evidence_eq`
`Core0.OgStaticText.Contracts.g_eq`
`Core0.OgStaticText.Contracts.request_eq`
`Core0.OgStaticText.Contracts.verdict_type`
`Core0.OgStaticText.code_0`
`Core0.OgStaticText.code_22`
`Core0.OgStaticText.code_44`
`Core0.OgStaticText.code_66`
`Core0.OgStaticText.code_88`
`Core0.OgStaticText.frame_1`
`Core0.OgStaticText.frame_1_0`
`Core0.OgStaticText.frame_1_10`
`Core0.OgStaticText.frame_1_15`
`Core0.OgStaticText.frame_1_5`
`Core0.OgStaticText.frame_3`
`Core0.OgStaticText.frame_3_0`
`Core0.OgStaticText.frame_3_10`
`Core0.OgStaticText.frame_3_5`
`Core0.OgStaticText.frame_4`
`Core0.OgStaticText.frame_4_0`
`Core0.OgStaticText.frame_4_10`
`Core0.OgStaticText.frame_4_15`
`Core0.OgStaticText.frame_4_20`
`Core0.OgStaticText.frame_4_25`
`Core0.OgStaticText.frame_4_30`
`Core0.OgStaticText.frame_4_35`
`Core0.OgStaticText.frame_4_40`
`Core0.OgStaticText.frame_4_45`
`Core0.OgStaticText.frame_4_5`
`Core0.OgStaticText.frame_4_50`
`Core0.OgStaticText.function_0`
`Core0.OgStaticText.function_1`
`Core0.OgStaticText.function_2`
`Core0.OgStaticText.function_3`
`Core0.OgStaticText.function_4`
`Core0.OgStaticText.function_5`
`Core0.OgStaticText.function_6`
`Core0.OgStaticText.function_7`
`Core0.OgStaticText.function_8`
`Core0.OgStaticText.function_9`
`Core0.OgStaticText.table_0_0`
`Core0.OgStaticText.table_1_0`
`Core0.OgStaticText.table_1_16`
`Core0.OgStaticText.table_1_8`
`Core0.OgStaticText.table_2_0`
`Core0.OgStaticText.table_3_0`
`Core0.OgStaticText.table_3_8`
`Core0.OgStaticText.table_4_0`
`Core0.OgStaticText.table_4_16`
`Core0.OgStaticText.table_4_24`
`Core0.OgStaticText.table_4_32`
`Core0.OgStaticText.table_4_40`
`Core0.OgStaticText.table_4_48`
`Core0.OgStaticText.table_4_8`
`Core0.OgStaticText.table_5_0`
`Core0.OgStaticText.table_6_0`
`Core0.OgStaticText.table_7_0`
`Core0.OgStaticText.table_8_0`
`Core0.OgStaticText.table_9_0`
`Core0.OgStaticTextBad.Contracts.evidence_eq`
`Core0.OgStaticTextBad.Contracts.g_eq`
`Core0.OgStaticTextBad.Contracts.request_eq`
`Core0.OgStaticTextBad.Contracts.verdict_type`
`Core0.OgStaticTextBad.code_0`
`Core0.OgStaticTextBad.code_22`
`Core0.OgStaticTextBad.table_0_0`
`Core0.OgStaticTextBad.table_1_0`
`Core0.OgStaticTextBad.table_1_8`
`Core0.OgStaticTextBad.table_2_0`
`Core0.OgStaticTextBad.table_3_0`
`Core0.OgStaticTextBad.table_4_0`
`Core0.OgStoreHeld.Contracts.evidence_eq`
`Core0.OgStoreHeld.Contracts.g_eq`
`Core0.OgStoreHeld.Contracts.request_eq`
`Core0.OgStoreHeld.Contracts.verdict_type`
`Core0.OgStoreHeld.code_0`
`Core0.OgStoreHeld.code_22`
`Core0.OgStoreHeld.code_44`
`Core0.OgStoreHeld.code_66`
`Core0.OgStoreHeld.frame_1`
`Core0.OgStoreHeld.frame_1_0`
`Core0.OgStoreHeld.frame_1_10`
`Core0.OgStoreHeld.frame_1_15`
`Core0.OgStoreHeld.frame_1_5`
`Core0.OgStoreHeld.frame_2`
`Core0.OgStoreHeld.frame_2_0`
`Core0.OgStoreHeld.frame_2_10`
`Core0.OgStoreHeld.frame_2_5`
`Core0.OgStoreHeld.frame_3`
`Core0.OgStoreHeld.frame_3_0`
`Core0.OgStoreHeld.frame_3_10`
`Core0.OgStoreHeld.frame_3_15`
`Core0.OgStoreHeld.frame_3_20`
`Core0.OgStoreHeld.frame_3_25`
`Core0.OgStoreHeld.frame_3_5`
`Core0.OgStoreHeld.table_0_0`
`Core0.OgStoreHeld.table_1_0`
`Core0.OgStoreHeld.table_1_16`
`Core0.OgStoreHeld.table_1_8`
`Core0.OgStoreHeld.table_2_0`
`Core0.OgStoreHeld.table_2_8`
`Core0.OgStoreHeld.table_3_0`
`Core0.OgStoreHeld.table_3_16`
`Core0.OgStoreHeld.table_3_24`
`Core0.OgStoreHeld.table_3_8`
`Core0.OgStoreHeld.table_4_0`
`Core0.OgStoreHeld.table_5_0`
`Core0.OgStoreHeld.table_6_0`
`Core0.OgStoreHeld.table_7_0`
`Core0.OgStoreHeldBad.Contracts.evidence_eq`
`Core0.OgStoreHeldBad.Contracts.g_eq`
`Core0.OgStoreHeldBad.Contracts.request_eq`
`Core0.OgStoreHeldBad.Contracts.verdict_type`
`Core0.OgStoreHeldBad.code_0`
`Core0.OgStoreHeldBad.code_22`
`Core0.OgStoreHeldBad.table_0_0`
`Core0.OgStoreHeldBad.table_1_0`
`Core0.OgStoreHeldBad.table_2_0`
`Core0.OgStoreHeldBad.table_2_16`
`Core0.OgStoreHeldBad.table_2_8`
`Core0.OgStoreHeldBad.table_3_0`
`Core0.OgStoreHeldBad.table_4_0`
`Core0.OgStoreHeldBad.table_5_0`
`Core0.OgStoreHeldBad.table_6_0`
`Core0.OgStoreHeldBad.table_7_0`
`Core0.OgStrName.Contracts.evidence_eq`
`Core0.OgStrName.Contracts.g_eq`
`Core0.OgStrName.Contracts.request_eq`
`Core0.OgStrName.Contracts.verdict_type`
`Core0.OgStrName.code_0`
`Core0.OgStrName.table_0_0`
`Core0.OgStrName.table_1_0`
`Core0.OgStrName.table_2_0`
`Core0.OgStrName.table_3_0`
`Core0.OgStrName.table_4_0`
`Core0.OgStrParam.Contracts.evidence_eq`
`Core0.OgStrParam.Contracts.g_eq`
`Core0.OgStrParam.Contracts.request_eq`
`Core0.OgStrParam.Contracts.verdict_type`
`Core0.OgStrParam.code_0`
`Core0.OgStrParam.code_22`
`Core0.OgStrParam.frame_0`
`Core0.OgStrParam.frame_0_0`
`Core0.OgStrParam.frame_0_5`
`Core0.OgStrParam.frame_1`
`Core0.OgStrParam.frame_1_0`
`Core0.OgStrParam.frame_1_10`
`Core0.OgStrParam.frame_1_15`
`Core0.OgStrParam.frame_1_20`
`Core0.OgStrParam.frame_1_5`
`Core0.OgStrParam.table_0_0`
`Core0.OgStrParam.table_1_0`
`Core0.OgStrParam.table_1_16`
`Core0.OgStrParam.table_1_24`
`Core0.OgStrParam.table_1_8`
`Core0.OgStrParam.table_2_0`
`Core0.OgStrParam.table_3_0`
`Core0.OgStrParam.table_4_0`
`Core0.OgStrParam.table_5_0`
`Core0.OgStrParam.table_6_0`
`Core0.OgStrResult.Contracts.evidence_eq`
`Core0.OgStrResult.Contracts.g_eq`
`Core0.OgStrResult.Contracts.request_eq`
`Core0.OgStrResult.Contracts.verdict_type`
`Core0.OgStrResult.code_0`
`Core0.OgStrResult.frame_1`
`Core0.OgStrResult.frame_1_0`
`Core0.OgStrResult.frame_1_10`
`Core0.OgStrResult.frame_1_5`
`Core0.OgStrResult.table_0_0`
`Core0.OgStrResult.table_1_0`
`Core0.OgStrResult.table_1_8`
`Core0.OgStrResult.table_2_0`
`Core0.OgStrResult.table_3_0`
`Core0.OgTakeLiteral.Contracts.evidence_eq`
`Core0.OgTakeLiteral.Contracts.g_eq`
`Core0.OgTakeLiteral.Contracts.request_eq`
`Core0.OgTakeLiteral.Contracts.verdict_type`
`Core0.OgTakeLiteral.code_0`
`Core0.OgTakeLiteral.code_22`
`Core0.OgTakeLiteral.code_44`
`Core0.OgTakeLiteral.code_66`
`Core0.OgTakeLiteral.frame_0`
`Core0.OgTakeLiteral.frame_0_0`
`Core0.OgTakeLiteral.frame_0_10`
`Core0.OgTakeLiteral.frame_0_15`
`Core0.OgTakeLiteral.frame_0_20`
`Core0.OgTakeLiteral.frame_0_25`
`Core0.OgTakeLiteral.frame_0_5`
`Core0.OgTakeLiteral.frame_1`
`Core0.OgTakeLiteral.frame_1_0`
`Core0.OgTakeLiteral.frame_1_5`
`Core0.OgTakeLiteral.frame_2`
`Core0.OgTakeLiteral.frame_2_0`
`Core0.OgTakeLiteral.frame_2_10`
`Core0.OgTakeLiteral.frame_2_5`
`Core0.OgTakeLiteral.frame_3`
`Core0.OgTakeLiteral.frame_3_0`
`Core0.OgTakeLiteral.frame_3_5`
`Core0.OgTakeLiteral.table_0_0`
`Core0.OgTakeLiteral.table_0_16`
`Core0.OgTakeLiteral.table_0_24`
`Core0.OgTakeLiteral.table_0_8`
`Core0.OgTakeLiteral.table_10_0`
`Core0.OgTakeLiteral.table_11_0`
`Core0.OgTakeLiteral.table_12_0`
`Core0.OgTakeLiteral.table_1_0`
`Core0.OgTakeLiteral.table_1_8`
`Core0.OgTakeLiteral.table_2_0`
`Core0.OgTakeLiteral.table_2_8`
`Core0.OgTakeLiteral.table_3_0`
`Core0.OgTakeLiteral.table_4_0`
`Core0.OgTakeLiteral.table_5_0`
`Core0.OgTakeLiteral.table_6_0`
`Core0.OgTakeLiteral.table_7_0`
`Core0.OgTakeLiteral.table_8_0`
`Core0.OgTakeLiteral.table_9_0`
`Core0.OgTakeLiteralBad.Contracts.evidence_eq`
`Core0.OgTakeLiteralBad.Contracts.g_eq`
`Core0.OgTakeLiteralBad.Contracts.request_eq`
`Core0.OgTakeLiteralBad.Contracts.verdict_type`
`Core0.OgTakeLiteralBad.code_0`
`Core0.OgTakeLiteralBad.table_0_0`
`Core0.OgTakeLiteralBad.table_1_0`
`Core0.OgTakeLiteralBad.table_2_0`
`Core0.OgTakeLiteralBad.table_3_0`
`Core0.OgTakeLiteralBad.table_4_0`
`Core0.OgTakeLiteralBad.table_5_0`
`Core0.OgTakeLiteralBad.table_6_0`
`Core0.OgTakeLiteralBad.table_7_0`
`Core0.OgTempIs.Contracts.evidence_eq`
`Core0.OgTempIs.Contracts.g_eq`
`Core0.OgTempIs.Contracts.request_eq`
`Core0.OgTempIs.Contracts.verdict_type`
`Core0.OgTempIs.code_0`
`Core0.OgTempIs.code_22`
`Core0.OgTempIs.code_44`
`Core0.OgTempIs.code_66`
`Core0.OgTempIs.frame_0`
`Core0.OgTempIs.frame_0_0`
`Core0.OgTempIs.frame_0_10`
`Core0.OgTempIs.frame_0_15`
`Core0.OgTempIs.frame_0_20`
`Core0.OgTempIs.frame_0_5`
`Core0.OgTempIs.frame_1`
`Core0.OgTempIs.frame_1_0`
`Core0.OgTempIs.frame_1_5`
`Core0.OgTempIs.frame_3`
`Core0.OgTempIs.frame_3_0`
`Core0.OgTempIs.frame_3_5`
`Core0.OgTempIs.frame_4`
`Core0.OgTempIs.frame_4_0`
`Core0.OgTempIs.frame_4_10`
`Core0.OgTempIs.frame_4_15`
`Core0.OgTempIs.frame_4_20`
`Core0.OgTempIs.frame_4_5`
`Core0.OgTempIs.function_0`
`Core0.OgTempIs.function_1`
`Core0.OgTempIs.function_10`
`Core0.OgTempIs.function_11`
`Core0.OgTempIs.function_12`
`Core0.OgTempIs.function_2`
`Core0.OgTempIs.function_3`
`Core0.OgTempIs.function_4`
`Core0.OgTempIs.function_5`
`Core0.OgTempIs.function_6`
`Core0.OgTempIs.function_7`
`Core0.OgTempIs.function_8`
`Core0.OgTempIs.function_9`
`Core0.OgTempIs.table_0_0`
`Core0.OgTempIs.table_0_16`
`Core0.OgTempIs.table_0_8`
`Core0.OgTempIs.table_10_0`
`Core0.OgTempIs.table_11_0`
`Core0.OgTempIs.table_12_0`
`Core0.OgTempIs.table_1_0`
`Core0.OgTempIs.table_1_8`
`Core0.OgTempIs.table_2_0`
`Core0.OgTempIs.table_3_0`
`Core0.OgTempIs.table_3_8`
`Core0.OgTempIs.table_4_0`
`Core0.OgTempIs.table_4_16`
`Core0.OgTempIs.table_4_8`
`Core0.OgTempIs.table_5_0`
`Core0.OgTempIs.table_6_0`
`Core0.OgTempIs.table_7_0`
`Core0.OgTempIs.table_8_0`
`Core0.OgTempIs.table_9_0`
`Core0.OgTempIsBad.Contracts.evidence_eq`
`Core0.OgTempIsBad.Contracts.g_eq`
`Core0.OgTempIsBad.Contracts.request_eq`
`Core0.OgTempIsBad.Contracts.verdict_type`
`Core0.OgTempIsBad.code_0`
`Core0.OgTempIsBad.code_22`
`Core0.OgTempIsBad.table_0_0`
`Core0.OgTempIsBad.table_1_0`
`Core0.OgTempIsBad.table_1_8`
`Core0.OgTempIsBad.table_2_0`
`Core0.OgTempIsBad.table_3_0`
`Core0.OgTempIsBad.table_4_0`
`Core0.OgTempIsBad.table_5_0`
`Core0.OgTempScrutinee.Contracts.evidence_eq`
`Core0.OgTempScrutinee.Contracts.g_eq`
`Core0.OgTempScrutinee.Contracts.request_eq`
`Core0.OgTempScrutinee.Contracts.verdict_type`
`Core0.OgTempScrutinee.code_0`
`Core0.OgTempScrutinee.code_22`
`Core0.OgTempScrutinee.code_44`
`Core0.OgTempScrutinee.frame_0`
`Core0.OgTempScrutinee.frame_0_0`
`Core0.OgTempScrutinee.frame_0_10`
`Core0.OgTempScrutinee.frame_0_5`
`Core0.OgTempScrutinee.frame_1`
`Core0.OgTempScrutinee.frame_1_0`
`Core0.OgTempScrutinee.frame_1_10`
`Core0.OgTempScrutinee.frame_1_15`
`Core0.OgTempScrutinee.frame_1_5`
`Core0.OgTempScrutinee.frame_2`
`Core0.OgTempScrutinee.frame_2_0`
`Core0.OgTempScrutinee.frame_2_10`
`Core0.OgTempScrutinee.frame_2_15`
`Core0.OgTempScrutinee.frame_2_20`
`Core0.OgTempScrutinee.frame_2_25`
`Core0.OgTempScrutinee.frame_2_5`
`Core0.OgTempScrutinee.table_0_0`
`Core0.OgTempScrutinee.table_0_8`
`Core0.OgTempScrutinee.table_1_0`
`Core0.OgTempScrutinee.table_1_16`
`Core0.OgTempScrutinee.table_1_8`
`Core0.OgTempScrutinee.table_2_0`
`Core0.OgTempScrutinee.table_2_16`
`Core0.OgTempScrutinee.table_2_24`
`Core0.OgTempScrutinee.table_2_8`
`Core0.OgTempScrutinee.table_3_0`
`Core0.OgTempScrutinee.table_4_0`
`Core0.OgTempScrutinee.table_5_0`
`Core0.OgTempScrutinee.table_6_0`
`Core0.OgTempScrutineeBad.Contracts.evidence_eq`
`Core0.OgTempScrutineeBad.Contracts.g_eq`
`Core0.OgTempScrutineeBad.Contracts.request_eq`
`Core0.OgTempScrutineeBad.Contracts.verdict_type`
`Core0.OgTempScrutineeBad.code_0`
`Core0.OgTempScrutineeBad.code_22`
`Core0.OgTempScrutineeBad.table_0_0`
`Core0.OgTempScrutineeBad.table_1_0`
`Core0.OgTempScrutineeBad.table_2_0`
`Core0.OgTempScrutineeBad.table_3_0`
`Core0.OgTempScrutineeBad.table_4_0`
`Core0.OgTempScrutineeBad.table_5_0`
`Core0.OgTempScrutineeBad.table_6_0`
`Core0.OgTempScrutineeBad.table_7_0`
`Core0.OgTempScrutineeCapture.Contracts.evidence_eq`
`Core0.OgTempScrutineeCapture.Contracts.g_eq`
`Core0.OgTempScrutineeCapture.Contracts.request_eq`
`Core0.OgTempScrutineeCapture.Contracts.verdict_type`
`Core0.OgTempScrutineeCapture.code_0`
`Core0.OgTempScrutineeCapture.code_22`
`Core0.OgTempScrutineeCapture.table_0_0`
`Core0.OgTempScrutineeCapture.table_0_16`
`Core0.OgTempScrutineeCapture.table_0_8`
`Core0.OgTempScrutineeCapture.table_1_0`
`Core0.OgTempScrutineeCapture.table_2_0`
`Core0.OgTempScrutineeCapture.table_3_0`
`Core0.OgTempScrutineeCapture.table_4_0`
`Core0.OgTextBuiltin.Contracts.evidence_eq`
`Core0.OgTextBuiltin.Contracts.g_eq`
`Core0.OgTextBuiltin.Contracts.request_eq`
`Core0.OgTextBuiltin.Contracts.verdict_type`
`Core0.OgTextBuiltin.code_0`
`Core0.OgTextBuiltin.code_22`
`Core0.OgTextBuiltin.code_44`
`Core0.OgTextBuiltin.frame_0`
`Core0.OgTextBuiltin.frame_0_0`
`Core0.OgTextBuiltin.frame_0_10`
`Core0.OgTextBuiltin.frame_0_5`
`Core0.OgTextBuiltin.frame_1`
`Core0.OgTextBuiltin.frame_1_0`
`Core0.OgTextBuiltin.frame_1_5`
`Core0.OgTextBuiltin.frame_2`
`Core0.OgTextBuiltin.frame_2_0`
`Core0.OgTextBuiltin.frame_2_10`
`Core0.OgTextBuiltin.frame_2_15`
`Core0.OgTextBuiltin.frame_2_5`
`Core0.OgTextBuiltin.frame_3`
`Core0.OgTextBuiltin.frame_3_0`
`Core0.OgTextBuiltin.frame_3_10`
`Core0.OgTextBuiltin.frame_3_15`
`Core0.OgTextBuiltin.frame_3_5`
`Core0.OgTextBuiltin.table_0_0`
`Core0.OgTextBuiltin.table_0_8`
`Core0.OgTextBuiltin.table_10_0`
`Core0.OgTextBuiltin.table_1_0`
`Core0.OgTextBuiltin.table_1_8`
`Core0.OgTextBuiltin.table_2_0`
`Core0.OgTextBuiltin.table_2_16`
`Core0.OgTextBuiltin.table_2_8`
`Core0.OgTextBuiltin.table_3_0`
`Core0.OgTextBuiltin.table_3_8`
`Core0.OgTextBuiltin.table_4_0`
`Core0.OgTextBuiltin.table_5_0`
`Core0.OgTextBuiltin.table_6_0`
`Core0.OgTextBuiltin.table_7_0`
`Core0.OgTextBuiltin.table_8_0`
`Core0.OgTextBuiltin.table_9_0`
`Core0.OgTextBuiltinBad.Contracts.evidence_eq`
`Core0.OgTextBuiltinBad.Contracts.g_eq`
`Core0.OgTextBuiltinBad.Contracts.request_eq`
`Core0.OgTextBuiltinBad.Contracts.verdict_type`
`Core0.OgTextBuiltinBad.code_0`
`Core0.OgTextBuiltinBad.table_0_0`
`Core0.OgTextBuiltinBad.table_1_0`
`Core0.OgTextBuiltinBad.table_2_0`
`Core0.OgTextBuiltinBad.table_3_0`
`Core0.OgTextBuiltinBad.table_4_0`
`Core0.OgTextCompare.Contracts.evidence_eq`
`Core0.OgTextCompare.Contracts.g_eq`
`Core0.OgTextCompare.Contracts.request_eq`
`Core0.OgTextCompare.Contracts.verdict_type`
`Core0.OgTextCompare.code_0`
`Core0.OgTextCompare.code_22`
`Core0.OgTextCompare.code_44`
`Core0.OgTextCompare.code_66`
`Core0.OgTextCompare.frame_0`
`Core0.OgTextCompare.frame_0_0`
`Core0.OgTextCompare.frame_0_10`
`Core0.OgTextCompare.frame_0_5`
`Core0.OgTextCompare.frame_3`
`Core0.OgTextCompare.frame_3_0`
`Core0.OgTextCompare.frame_3_10`
`Core0.OgTextCompare.frame_3_15`
`Core0.OgTextCompare.frame_3_5`
`Core0.OgTextCompare.frame_4`
`Core0.OgTextCompare.frame_4_0`
`Core0.OgTextCompare.frame_4_10`
`Core0.OgTextCompare.frame_4_15`
`Core0.OgTextCompare.frame_4_20`
`Core0.OgTextCompare.frame_4_25`
`Core0.OgTextCompare.frame_4_5`
`Core0.OgTextCompare.table_0_0`
`Core0.OgTextCompare.table_0_8`
`Core0.OgTextCompare.table_1_0`
`Core0.OgTextCompare.table_2_0`
`Core0.OgTextCompare.table_3_0`
`Core0.OgTextCompare.table_3_8`
`Core0.OgTextCompare.table_4_0`
`Core0.OgTextCompare.table_4_16`
`Core0.OgTextCompare.table_4_24`
`Core0.OgTextCompare.table_4_8`
`Core0.OgTextCompare.table_5_0`
`Core0.OgTextCompare.table_6_0`
`Core0.OgTextCompare.table_7_0`
`Core0.OgTextCompare.table_8_0`
`Core0.OgTextCompare.table_9_0`
`Core0.OgTextCompareBad.Contracts.evidence_eq`
`Core0.OgTextCompareBad.Contracts.g_eq`
`Core0.OgTextCompareBad.Contracts.request_eq`
`Core0.OgTextCompareBad.Contracts.verdict_type`
`Core0.OgTextCompareBad.code_0`
`Core0.OgTextCompareBad.table_0_0`
`Core0.OgTextCompareBad.table_1_0`
`Core0.OgTextCompareBad.table_2_0`
`Core0.OgTextCompareBad.table_3_0`
`Core0.OgTextIter.Contracts.evidence_eq`
`Core0.OgTextIter.Contracts.g_eq`
`Core0.OgTextIter.Contracts.request_eq`
`Core0.OgTextIter.Contracts.verdict_type`
`Core0.OgTextIter.code_0`
`Core0.OgTextIter.code_22`
`Core0.OgTextIter.code_44`
`Core0.OgTextIter.code_66`
`Core0.OgTextIter.frame_1`
`Core0.OgTextIter.frame_1_0`
`Core0.OgTextIter.frame_1_10`
`Core0.OgTextIter.frame_1_15`
`Core0.OgTextIter.frame_1_20`
`Core0.OgTextIter.frame_1_25`
`Core0.OgTextIter.frame_1_30`
`Core0.OgTextIter.frame_1_35`
`Core0.OgTextIter.frame_1_5`
`Core0.OgTextIter.frame_2`
`Core0.OgTextIter.frame_2_0`
`Core0.OgTextIter.frame_2_10`
`Core0.OgTextIter.frame_2_15`
`Core0.OgTextIter.frame_2_20`
`Core0.OgTextIter.frame_2_25`
`Core0.OgTextIter.frame_2_30`
`Core0.OgTextIter.frame_2_35`
`Core0.OgTextIter.frame_2_40`
`Core0.OgTextIter.frame_2_45`
`Core0.OgTextIter.frame_2_5`
`Core0.OgTextIter.function_0`
`Core0.OgTextIter.function_1`
`Core0.OgTextIter.function_2`
`Core0.OgTextIter.function_3`
`Core0.OgTextIter.function_4`
`Core0.OgTextIter.function_5`
`Core0.OgTextIter.table_0_0`
`Core0.OgTextIter.table_1_0`
`Core0.OgTextIter.table_1_16`
`Core0.OgTextIter.table_1_24`
`Core0.OgTextIter.table_1_32`
`Core0.OgTextIter.table_1_8`
`Core0.OgTextIter.table_2_0`
`Core0.OgTextIter.table_2_16`
`Core0.OgTextIter.table_2_24`
`Core0.OgTextIter.table_2_32`
`Core0.OgTextIter.table_2_40`
`Core0.OgTextIter.table_2_48`
`Core0.OgTextIter.table_2_8`
`Core0.OgTextIter.table_3_0`
`Core0.OgTextIter.table_4_0`
`Core0.OgTextIter.table_5_0`
`Core0.OgTextIterBad.Contracts.evidence_eq`
`Core0.OgTextIterBad.Contracts.g_eq`
`Core0.OgTextIterBad.Contracts.request_eq`
`Core0.OgTextIterBad.Contracts.verdict_type`
`Core0.OgTextIterBad.code_0`
`Core0.OgTextIterBad.code_22`
`Core0.OgTextIterBad.table_0_0`
`Core0.OgTextIterBad.table_0_16`
`Core0.OgTextIterBad.table_0_8`
`Core0.OgTextIterBad.table_1_0`
`Core0.OgTextIterBad.table_2_0`
`Core0.OgTextIterBad.table_3_0`
`Core0.OgTextIterBad.table_4_0`
`Core0.OgUnusedBinding.Contracts.evidence_eq`
`Core0.OgUnusedBinding.Contracts.g_eq`
`Core0.OgUnusedBinding.Contracts.request_eq`
`Core0.OgUnusedBinding.Contracts.verdict_type`
`Core0.OgUnusedBinding.code_0`
`Core0.OgUnusedBinding.code_110`
`Core0.OgUnusedBinding.code_22`
`Core0.OgUnusedBinding.code_44`
`Core0.OgUnusedBinding.code_66`
`Core0.OgUnusedBinding.code_88`
`Core0.OgUnusedBinding.frame_2`
`Core0.OgUnusedBinding.frame_2_0`
`Core0.OgUnusedBinding.frame_2_10`
`Core0.OgUnusedBinding.frame_2_15`
`Core0.OgUnusedBinding.frame_2_20`
`Core0.OgUnusedBinding.frame_2_25`
`Core0.OgUnusedBinding.frame_2_30`
`Core0.OgUnusedBinding.frame_2_35`
`Core0.OgUnusedBinding.frame_2_40`
`Core0.OgUnusedBinding.frame_2_45`
`Core0.OgUnusedBinding.frame_2_5`
`Core0.OgUnusedBinding.frame_3`
`Core0.OgUnusedBinding.frame_3_0`
`Core0.OgUnusedBinding.frame_3_10`
`Core0.OgUnusedBinding.frame_3_15`
`Core0.OgUnusedBinding.frame_3_20`
`Core0.OgUnusedBinding.frame_3_25`
`Core0.OgUnusedBinding.frame_3_30`
`Core0.OgUnusedBinding.frame_3_35`
`Core0.OgUnusedBinding.frame_3_40`
`Core0.OgUnusedBinding.frame_3_45`
`Core0.OgUnusedBinding.frame_3_5`
`Core0.OgUnusedBinding.frame_3_50`
`Core0.OgUnusedBinding.frame_3_55`
`Core0.OgUnusedBinding.frame_3_60`
`Core0.OgUnusedBinding.function_0`
`Core0.OgUnusedBinding.function_1`
`Core0.OgUnusedBinding.function_10`
`Core0.OgUnusedBinding.function_2`
`Core0.OgUnusedBinding.function_3`
`Core0.OgUnusedBinding.function_4`
`Core0.OgUnusedBinding.function_5`
`Core0.OgUnusedBinding.function_6`
`Core0.OgUnusedBinding.function_7`
`Core0.OgUnusedBinding.function_8`
`Core0.OgUnusedBinding.function_9`
`Core0.OgUnusedBinding.table_0_0`
`Core0.OgUnusedBinding.table_10_0`
`Core0.OgUnusedBinding.table_1_0`
`Core0.OgUnusedBinding.table_2_0`
`Core0.OgUnusedBinding.table_2_16`
`Core0.OgUnusedBinding.table_2_24`
`Core0.OgUnusedBinding.table_2_32`
`Core0.OgUnusedBinding.table_2_40`
`Core0.OgUnusedBinding.table_2_8`
`Core0.OgUnusedBinding.table_3_0`
`Core0.OgUnusedBinding.table_3_16`
`Core0.OgUnusedBinding.table_3_24`
`Core0.OgUnusedBinding.table_3_32`
`Core0.OgUnusedBinding.table_3_40`
`Core0.OgUnusedBinding.table_3_48`
`Core0.OgUnusedBinding.table_3_56`
`Core0.OgUnusedBinding.table_3_8`
`Core0.OgUnusedBinding.table_4_0`
`Core0.OgUnusedBinding.table_5_0`
`Core0.OgUnusedBinding.table_6_0`
`Core0.OgUnusedBinding.table_7_0`
`Core0.OgUnusedBinding.table_8_0`
`Core0.OgUnusedBinding.table_9_0`
`Core0.OgUnusedBindingBad.Contracts.evidence_eq`
`Core0.OgUnusedBindingBad.Contracts.g_eq`
`Core0.OgUnusedBindingBad.Contracts.request_eq`
`Core0.OgUnusedBindingBad.Contracts.verdict_type`
`Core0.OgUnusedBindingBad.code_0`
`Core0.OgUnusedBindingBad.code_22`
`Core0.OgUnusedBindingBad.table_0_0`
`Core0.OgUnusedBindingBad.table_1_0`
`Core0.OgUnusedBindingBad.table_1_16`
`Core0.OgUnusedBindingBad.table_1_8`
`Core0.OgUnusedBindingBad.table_2_0`
`Core0.OgUnusedBindingBad.table_3_0`
`Core0.OgUnusedBindingBad.table_4_0`
`Core0.OgUnusedBindingBad.table_5_0`
`Core0.OgUnusedDerivedBad.Contracts.evidence_eq`
`Core0.OgUnusedDerivedBad.Contracts.g_eq`
`Core0.OgUnusedDerivedBad.Contracts.request_eq`
`Core0.OgUnusedDerivedBad.Contracts.verdict_type`
`Core0.OgUnusedDerivedBad.code_0`
`Core0.OgUnusedDerivedBad.code_22`
`Core0.OgUnusedDerivedBad.code_44`
`Core0.OgUnusedDerivedBad.table_0_0`
`Core0.OgUnusedDerivedBad.table_0_16`
`Core0.OgUnusedDerivedBad.table_0_24`
`Core0.OgUnusedDerivedBad.table_0_32`
`Core0.OgUnusedDerivedBad.table_0_40`
`Core0.OgUnusedDerivedBad.table_0_8`
`Core0.OgUnusedDerivedBad.table_1_0`
`Core0.OgUnusedDerivedBad.table_2_0`
`Core0.OgUnusedDerivedBad.table_3_0`
`Core0.OgViewBranch.Contracts.evidence_eq`
`Core0.OgViewBranch.Contracts.g_eq`
`Core0.OgViewBranch.Contracts.request_eq`
`Core0.OgViewBranch.Contracts.verdict_type`
`Core0.OgViewBranch.code_0`
`Core0.OgViewBranch.code_22`
`Core0.OgViewBranch.frame_0`
`Core0.OgViewBranch.frame_0_0`
`Core0.OgViewBranch.frame_0_5`
`Core0.OgViewBranch.frame_1`
`Core0.OgViewBranch.frame_1_0`
`Core0.OgViewBranch.frame_1_5`
`Core0.OgViewBranch.frame_2`
`Core0.OgViewBranch.frame_2_0`
`Core0.OgViewBranch.frame_2_10`
`Core0.OgViewBranch.frame_2_15`
`Core0.OgViewBranch.frame_2_20`
`Core0.OgViewBranch.frame_2_5`
`Core0.OgViewBranch.table_0_0`
`Core0.OgViewBranch.table_0_8`
`Core0.OgViewBranch.table_1_0`
`Core0.OgViewBranch.table_1_8`
`Core0.OgViewBranch.table_2_0`
`Core0.OgViewBranch.table_2_16`
`Core0.OgViewBranch.table_2_8`
`Core0.OgViewBranch.table_3_0`
`Core0.OgViewBranch.table_4_0`
`Core0.OgViewBranch.table_5_0`
`Core0.OgViewBranch.table_6_0`
`Core0.OgViewBranchBad.Contracts.evidence_eq`
`Core0.OgViewBranchBad.Contracts.g_eq`
`Core0.OgViewBranchBad.Contracts.request_eq`
`Core0.OgViewBranchBad.Contracts.verdict_type`
`Core0.OgViewBranchBad.code_0`
`Core0.OgViewBranchBad.table_0_0`
`Core0.OgViewBranchBad.table_1_0`
`Core0.OgViewBranchBad.table_1_8`
`Core0.OgViewBranchBad.table_2_0`
`Core0.OgViewBranchBad.table_3_0`
`Core0.OgViewField.Contracts.evidence_eq`
`Core0.OgViewField.Contracts.g_eq`
`Core0.OgViewField.Contracts.request_eq`
`Core0.OgViewField.Contracts.verdict_type`
`Core0.OgViewField.code_0`
`Core0.OgViewField.frame_1`
`Core0.OgViewField.frame_1_0`
`Core0.OgViewField.frame_1_10`
`Core0.OgViewField.frame_1_15`
`Core0.OgViewField.frame_1_5`
`Core0.OgViewField.table_0_0`
`Core0.OgViewField.table_1_0`
`Core0.OgViewField.table_1_16`
`Core0.OgViewField.table_1_8`
`Core0.OgViewListAlias.Contracts.evidence_eq`
`Core0.OgViewListAlias.Contracts.g_eq`
`Core0.OgViewListAlias.Contracts.request_eq`
`Core0.OgViewListAlias.Contracts.verdict_type`
`Core0.OgViewListAlias.code_0`
`Core0.OgViewListAlias.table_0_0`
`Core0.OgViewListAlias.table_0_8`
`Core0.OgViewListAlias.table_1_0`
`Core0.OgViewListAlias.table_2_0`
`Core0.OgViewListSort.Contracts.evidence_eq`
`Core0.OgViewListSort.Contracts.g_eq`
`Core0.OgViewListSort.Contracts.request_eq`
`Core0.OgViewListSort.Contracts.verdict_type`
`Core0.OgViewListSort.code_0`
`Core0.OgViewListSort.table_0_0`
`Core0.OgViewListSort.table_0_8`
`Core0.OgViewListSort.table_1_0`
`Core0.OgViewListSort.table_2_0`
`Core0.OgViewRead.Contracts.evidence_eq`
`Core0.OgViewRead.Contracts.g_eq`
`Core0.OgViewRead.Contracts.request_eq`
`Core0.OgViewRead.Contracts.verdict_type`
`Core0.OgViewRead.code_0`
`Core0.OgViewRead.code_22`
`Core0.OgViewRead.code_44`
`Core0.OgViewRead.code_66`
`Core0.OgViewRead.frame_1`
`Core0.OgViewRead.frame_1_0`
`Core0.OgViewRead.frame_1_10`
`Core0.OgViewRead.frame_1_5`
`Core0.OgViewRead.frame_2`
`Core0.OgViewRead.frame_2_0`
`Core0.OgViewRead.frame_2_10`
`Core0.OgViewRead.frame_2_5`
`Core0.OgViewRead.frame_3`
`Core0.OgViewRead.frame_3_0`
`Core0.OgViewRead.frame_3_10`
`Core0.OgViewRead.frame_3_15`
`Core0.OgViewRead.frame_3_20`
`Core0.OgViewRead.frame_3_25`
`Core0.OgViewRead.frame_3_30`
`Core0.OgViewRead.frame_3_35`
`Core0.OgViewRead.frame_3_5`
`Core0.OgViewRead.function_0`
`Core0.OgViewRead.function_1`
`Core0.OgViewRead.function_10`
`Core0.OgViewRead.function_11`
`Core0.OgViewRead.function_12`
`Core0.OgViewRead.function_2`
`Core0.OgViewRead.function_3`
`Core0.OgViewRead.function_4`
`Core0.OgViewRead.function_5`
`Core0.OgViewRead.function_6`
`Core0.OgViewRead.function_7`
`Core0.OgViewRead.function_8`
`Core0.OgViewRead.function_9`
`Core0.OgViewRead.table_0_0`
`Core0.OgViewRead.table_10_0`
`Core0.OgViewRead.table_11_0`
`Core0.OgViewRead.table_12_0`
`Core0.OgViewRead.table_1_0`
`Core0.OgViewRead.table_1_8`
`Core0.OgViewRead.table_2_0`
`Core0.OgViewRead.table_2_8`
`Core0.OgViewRead.table_3_0`
`Core0.OgViewRead.table_3_16`
`Core0.OgViewRead.table_3_24`
`Core0.OgViewRead.table_3_32`
`Core0.OgViewRead.table_3_8`
`Core0.OgViewRead.table_4_0`
`Core0.OgViewRead.table_5_0`
`Core0.OgViewRead.table_6_0`
`Core0.OgViewRead.table_7_0`
`Core0.OgViewRead.table_8_0`
`Core0.OgViewRead.table_9_0`
`Core0.OgViewReadBad.Contracts.evidence_eq`
`Core0.OgViewReadBad.Contracts.g_eq`
`Core0.OgViewReadBad.Contracts.request_eq`
`Core0.OgViewReadBad.Contracts.verdict_type`
`Core0.OgViewReadBad.code_0`
`Core0.OgViewReadBad.code_22`
`Core0.OgViewReadBad.table_0_0`
`Core0.OgViewReadBad.table_1_0`
`Core0.OgViewReadBad.table_1_8`
`Core0.OgViewReadBad.table_2_0`
`Core0.OgViewReadBad.table_3_0`
`Core0.OgViewReadBad.table_4_0`
`Core0.OgViewReadBad.table_5_0`
`Core0.OgViewReadBad.table_6_0`
`Core0.OgViewReadBad.table_7_0`
`Core0.OgViewReturnBad.Contracts.evidence_eq`
`Core0.OgViewReturnBad.Contracts.g_eq`
`Core0.OgViewReturnBad.Contracts.request_eq`
`Core0.OgViewReturnBad.Contracts.verdict_type`
`Core0.OgViewReturnBad.code_0`
`Core0.OgViewReturnBad.code_22`
`Core0.OgViewReturnBad.table_0_0`
`Core0.OgViewReturnBad.table_1_0`
`Core0.OgViewReturnBad.table_2_0`
`Core0.OgViewReturnBad.table_2_8`
`Core0.OgViewReturnBad.table_3_0`
`Core0.OgViewReturnBad.table_4_0`
`Core0.OgViewReturnBad.table_5_0`
`Core0.OgViewReturnBad.table_6_0`
`Core0.OgViewReturnBad.table_7_0`
`Core0.OgViewReturnBad.table_8_0`
`Core0.OgViewReturnBad.table_9_0`
`Core0.OgWhileLogic.Contracts.evidence_eq`
`Core0.OgWhileLogic.Contracts.g_eq`
`Core0.OgWhileLogic.Contracts.request_eq`
`Core0.OgWhileLogic.Contracts.verdict_type`
`Core0.OgWhileLogic.code_0`
`Core0.OgWhileLogic.code_22`
`Core0.OgWhileLogic.code_44`
`Core0.OgWhileLogic.code_66`
`Core0.OgWhileLogic.code_88`
`Core0.OgWhileLogic.frame_1`
`Core0.OgWhileLogic.frame_1_0`
`Core0.OgWhileLogic.frame_1_10`
`Core0.OgWhileLogic.frame_1_15`
`Core0.OgWhileLogic.frame_1_5`
`Core0.OgWhileLogic.frame_2`
`Core0.OgWhileLogic.frame_2_0`
`Core0.OgWhileLogic.frame_2_10`
`Core0.OgWhileLogic.frame_2_15`
`Core0.OgWhileLogic.frame_2_5`
`Core0.OgWhileLogic.frame_3`
`Core0.OgWhileLogic.frame_3_0`
`Core0.OgWhileLogic.frame_3_10`
`Core0.OgWhileLogic.frame_3_15`
`Core0.OgWhileLogic.frame_3_20`
`Core0.OgWhileLogic.frame_3_25`
`Core0.OgWhileLogic.frame_3_5`
`Core0.OgWhileLogic.frame_4`
`Core0.OgWhileLogic.frame_4_0`
`Core0.OgWhileLogic.frame_4_10`
`Core0.OgWhileLogic.frame_4_15`
`Core0.OgWhileLogic.frame_4_5`
`Core0.OgWhileLogic.function_0`
`Core0.OgWhileLogic.function_1`
`Core0.OgWhileLogic.function_10`
`Core0.OgWhileLogic.function_11`
`Core0.OgWhileLogic.function_2`
`Core0.OgWhileLogic.function_3`
`Core0.OgWhileLogic.function_4`
`Core0.OgWhileLogic.function_5`
`Core0.OgWhileLogic.function_6`
`Core0.OgWhileLogic.function_7`
`Core0.OgWhileLogic.function_8`
`Core0.OgWhileLogic.function_9`
`Core0.OgWhileLogic.table_0_0`
`Core0.OgWhileLogic.table_10_0`
`Core0.OgWhileLogic.table_11_0`
`Core0.OgWhileLogic.table_1_0`
`Core0.OgWhileLogic.table_1_16`
`Core0.OgWhileLogic.table_1_8`
`Core0.OgWhileLogic.table_2_0`
`Core0.OgWhileLogic.table_2_16`
`Core0.OgWhileLogic.table_2_8`
`Core0.OgWhileLogic.table_3_0`
`Core0.OgWhileLogic.table_3_16`
`Core0.OgWhileLogic.table_3_24`
`Core0.OgWhileLogic.table_3_8`
`Core0.OgWhileLogic.table_4_0`
`Core0.OgWhileLogic.table_4_16`
`Core0.OgWhileLogic.table_4_8`
`Core0.OgWhileLogic.table_5_0`
`Core0.OgWhileLogic.table_6_0`
`Core0.OgWhileLogic.table_7_0`
`Core0.OgWhileLogic.table_8_0`
`Core0.OgWhileLogic.table_9_0`
`Core0.OgWhileLogicBad.Contracts.evidence_eq`
`Core0.OgWhileLogicBad.Contracts.g_eq`
`Core0.OgWhileLogicBad.Contracts.request_eq`
`Core0.OgWhileLogicBad.Contracts.verdict_type`
`Core0.OgWhileLogicBad.code_0`
`Core0.OgWhileLogicBad.code_22`
`Core0.OgWhileLogicBad.table_0_0`
`Core0.OgWhileLogicBad.table_0_16`
`Core0.OgWhileLogicBad.table_0_24`
`Core0.OgWhileLogicBad.table_0_8`
`Core0.OgWhileLogicBad.table_1_0`
`Core0.OgWhileLogicBad.table_2_0`
`Core0.OgWhileLogicBad.table_3_0`
`Core0.OgWhileLogicBad.table_4_0`
`Core0.OgWhileLogicBad.table_5_0`
`Core0.OgWhileLogicBad.table_6_0`

## Declaration map

### `Core0.OgAltBind` (10)

```text
Core0.OgAltBind.g -> Core0.OgAltBind.g
Core0.OgAltBind.ifc -> Core0.OgAltBind.ifc
Core0.OgAltBind.own -> Core0.OgAltBind.own
Core0.OgAltBind.ph -> Core0.OgAltBind.ph
Core0.OgAltBind.evidence -> Core0.OgAltBind.evidence
Core0.OgAltBind.main_rows -> Core0.OgAltBind.main_rows
Core0.OgAltBind.start -> Core0.OgAltBind.start
Core0.OgAltBind.result -> Core0.OgAltBind.result
Core0.OgAltBind.after -> Core0.OgAltBind.after
Core0.OgAltBind.verdict -> Core0.OgAltBind.verdict
```

### `Core0.OgAltBindBad` (10)

```text
Core0.OgAltBindBad.g -> Core0.OgAltBindBad.g
Core0.OgAltBindBad.ifc -> Core0.OgAltBindBad.ifc
Core0.OgAltBindBad.own -> Core0.OgAltBindBad.own
Core0.OgAltBindBad.ph -> Core0.OgAltBindBad.ph
Core0.OgAltBindBad.evidence -> Core0.OgAltBindBad.evidence
Core0.OgAltBindBad.main_rows -> Core0.OgAltBindBad.main_rows
Core0.OgAltBindBad.start -> Core0.OgAltBindBad.start
Core0.OgAltBindBad.result -> Core0.OgAltBindBad.result
Core0.OgAltBindBad.after -> Core0.OgAltBindBad.after
Core0.OgAltBindBad.verdict -> Core0.OgAltBindBad.verdict
```

### `Core0.OgApartView` (10)

```text
Core0.OgApartView.g -> Core0.OgApartView.g
Core0.OgApartView.ifc -> Core0.OgApartView.ifc
Core0.OgApartView.own -> Core0.OgApartView.own
Core0.OgApartView.ph -> Core0.OgApartView.ph
Core0.OgApartView.evidence -> Core0.OgApartView.evidence
Core0.OgApartView.main_rows -> Core0.OgApartView.main_rows
Core0.OgApartView.start -> Core0.OgApartView.start
Core0.OgApartView.result -> Core0.OgApartView.result
Core0.OgApartView.after -> Core0.OgApartView.after
Core0.OgApartView.verdict -> Core0.OgApartView.verdict
```

### `Core0.OgApartViewBad` (10)

```text
Core0.OgApartViewBad.g -> Core0.OgApartViewBad.g
Core0.OgApartViewBad.ifc -> Core0.OgApartViewBad.ifc
Core0.OgApartViewBad.own -> Core0.OgApartViewBad.own
Core0.OgApartViewBad.ph -> Core0.OgApartViewBad.ph
Core0.OgApartViewBad.evidence -> Core0.OgApartViewBad.evidence
Core0.OgApartViewBad.main_rows -> Core0.OgApartViewBad.main_rows
Core0.OgApartViewBad.start -> Core0.OgApartViewBad.start
Core0.OgApartViewBad.result -> Core0.OgApartViewBad.result
Core0.OgApartViewBad.after -> Core0.OgApartViewBad.after
Core0.OgApartViewBad.verdict -> Core0.OgApartViewBad.verdict
```

### `Core0.OgAssignBuilt` (10)

```text
Core0.OgAssignBuilt.g -> Core0.OgAssignBuilt.g
Core0.OgAssignBuilt.ifc -> Core0.OgAssignBuilt.ifc
Core0.OgAssignBuilt.own -> Core0.OgAssignBuilt.own
Core0.OgAssignBuilt.ph -> Core0.OgAssignBuilt.ph
Core0.OgAssignBuilt.evidence -> Core0.OgAssignBuilt.evidence
Core0.OgAssignBuilt.main_rows -> Core0.OgAssignBuilt.main_rows
Core0.OgAssignBuilt.start -> Core0.OgAssignBuilt.start
Core0.OgAssignBuilt.result -> Core0.OgAssignBuilt.result
Core0.OgAssignBuilt.after -> Core0.OgAssignBuilt.after
Core0.OgAssignBuilt.verdict -> Core0.OgAssignBuilt.verdict
```

### `Core0.OgAssignBuiltBad` (10)

```text
Core0.OgAssignBuiltBad.g -> Core0.OgAssignBuiltBad.g
Core0.OgAssignBuiltBad.ifc -> Core0.OgAssignBuiltBad.ifc
Core0.OgAssignBuiltBad.own -> Core0.OgAssignBuiltBad.own
Core0.OgAssignBuiltBad.ph -> Core0.OgAssignBuiltBad.ph
Core0.OgAssignBuiltBad.evidence -> Core0.OgAssignBuiltBad.evidence
Core0.OgAssignBuiltBad.main_rows -> Core0.OgAssignBuiltBad.main_rows
Core0.OgAssignBuiltBad.start -> Core0.OgAssignBuiltBad.start
Core0.OgAssignBuiltBad.result -> Core0.OgAssignBuiltBad.result
Core0.OgAssignBuiltBad.after -> Core0.OgAssignBuiltBad.after
Core0.OgAssignBuiltBad.verdict -> Core0.OgAssignBuiltBad.verdict
```

### `Core0.OgBindingLend` (10)

```text
Core0.OgBindingLend.g -> Core0.OgBindingLend.g
Core0.OgBindingLend.ifc -> Core0.OgBindingLend.ifc
Core0.OgBindingLend.own -> Core0.OgBindingLend.own
Core0.OgBindingLend.ph -> Core0.OgBindingLend.ph
Core0.OgBindingLend.evidence -> Core0.OgBindingLend.evidence
Core0.OgBindingLend.main_rows -> Core0.OgBindingLend.main_rows
Core0.OgBindingLend.start -> Core0.OgBindingLend.start
Core0.OgBindingLend.result -> Core0.OgBindingLend.result
Core0.OgBindingLend.after -> Core0.OgBindingLend.after
Core0.OgBindingLend.verdict -> Core0.OgBindingLend.verdict
```

### `Core0.OgBindingLendBad` (10)

```text
Core0.OgBindingLendBad.g -> Core0.OgBindingLendBad.g
Core0.OgBindingLendBad.ifc -> Core0.OgBindingLendBad.ifc
Core0.OgBindingLendBad.own -> Core0.OgBindingLendBad.own
Core0.OgBindingLendBad.ph -> Core0.OgBindingLendBad.ph
Core0.OgBindingLendBad.evidence -> Core0.OgBindingLendBad.evidence
Core0.OgBindingLendBad.main_rows -> Core0.OgBindingLendBad.main_rows
Core0.OgBindingLendBad.start -> Core0.OgBindingLendBad.start
Core0.OgBindingLendBad.result -> Core0.OgBindingLendBad.result
Core0.OgBindingLendBad.after -> Core0.OgBindingLendBad.after
Core0.OgBindingLendBad.verdict -> Core0.OgBindingLendBad.verdict
```

### `Core0.OgBindingLoopBad` (10)

```text
Core0.OgBindingLoopBad.g -> Core0.OgBindingLoopBad.g
Core0.OgBindingLoopBad.ifc -> Core0.OgBindingLoopBad.ifc
Core0.OgBindingLoopBad.own -> Core0.OgBindingLoopBad.own
Core0.OgBindingLoopBad.ph -> Core0.OgBindingLoopBad.ph
Core0.OgBindingLoopBad.evidence -> Core0.OgBindingLoopBad.evidence
Core0.OgBindingLoopBad.main_rows -> Core0.OgBindingLoopBad.main_rows
Core0.OgBindingLoopBad.start -> Core0.OgBindingLoopBad.start
Core0.OgBindingLoopBad.result -> Core0.OgBindingLoopBad.result
Core0.OgBindingLoopBad.after -> Core0.OgBindingLoopBad.after
Core0.OgBindingLoopBad.verdict -> Core0.OgBindingLoopBad.verdict
```

### `Core0.OgBindingStoreBad` (10)

```text
Core0.OgBindingStoreBad.g -> Core0.OgBindingStoreBad.g
Core0.OgBindingStoreBad.ifc -> Core0.OgBindingStoreBad.ifc
Core0.OgBindingStoreBad.own -> Core0.OgBindingStoreBad.own
Core0.OgBindingStoreBad.ph -> Core0.OgBindingStoreBad.ph
Core0.OgBindingStoreBad.evidence -> Core0.OgBindingStoreBad.evidence
Core0.OgBindingStoreBad.main_rows -> Core0.OgBindingStoreBad.main_rows
Core0.OgBindingStoreBad.start -> Core0.OgBindingStoreBad.start
Core0.OgBindingStoreBad.result -> Core0.OgBindingStoreBad.result
Core0.OgBindingStoreBad.after -> Core0.OgBindingStoreBad.after
Core0.OgBindingStoreBad.verdict -> Core0.OgBindingStoreBad.verdict
```

### `Core0.OgBindingValue` (10)

```text
Core0.OgBindingValue.g -> Core0.OgBindingValue.g
Core0.OgBindingValue.ifc -> Core0.OgBindingValue.ifc
Core0.OgBindingValue.own -> Core0.OgBindingValue.own
Core0.OgBindingValue.ph -> Core0.OgBindingValue.ph
Core0.OgBindingValue.evidence -> Core0.OgBindingValue.evidence
Core0.OgBindingValue.main_rows -> Core0.OgBindingValue.main_rows
Core0.OgBindingValue.start -> Core0.OgBindingValue.start
Core0.OgBindingValue.result -> Core0.OgBindingValue.result
Core0.OgBindingValue.after -> Core0.OgBindingValue.after
Core0.OgBindingValue.verdict -> Core0.OgBindingValue.verdict
```

### `Core0.OgBindingValueBad` (10)

```text
Core0.OgBindingValueBad.g -> Core0.OgBindingValueBad.g
Core0.OgBindingValueBad.ifc -> Core0.OgBindingValueBad.ifc
Core0.OgBindingValueBad.own -> Core0.OgBindingValueBad.own
Core0.OgBindingValueBad.ph -> Core0.OgBindingValueBad.ph
Core0.OgBindingValueBad.evidence -> Core0.OgBindingValueBad.evidence
Core0.OgBindingValueBad.main_rows -> Core0.OgBindingValueBad.main_rows
Core0.OgBindingValueBad.start -> Core0.OgBindingValueBad.start
Core0.OgBindingValueBad.result -> Core0.OgBindingValueBad.result
Core0.OgBindingValueBad.after -> Core0.OgBindingValueBad.after
Core0.OgBindingValueBad.verdict -> Core0.OgBindingValueBad.verdict
```

### `Core0.OgBoxContents` (10)

```text
Core0.OgBoxContents.g -> Core0.OgBoxContents.g
Core0.OgBoxContents.ifc -> Core0.OgBoxContents.ifc
Core0.OgBoxContents.own -> Core0.OgBoxContents.own
Core0.OgBoxContents.ph -> Core0.OgBoxContents.ph
Core0.OgBoxContents.evidence -> Core0.OgBoxContents.evidence
Core0.OgBoxContents.main_rows -> Core0.OgBoxContents.main_rows
Core0.OgBoxContents.start -> Core0.OgBoxContents.start
Core0.OgBoxContents.result -> Core0.OgBoxContents.result
Core0.OgBoxContents.after -> Core0.OgBoxContents.after
Core0.OgBoxContents.verdict -> Core0.OgBoxContents.verdict
```

### `Core0.OgBoxContentsBad` (10)

```text
Core0.OgBoxContentsBad.g -> Core0.OgBoxContentsBad.g
Core0.OgBoxContentsBad.ifc -> Core0.OgBoxContentsBad.ifc
Core0.OgBoxContentsBad.own -> Core0.OgBoxContentsBad.own
Core0.OgBoxContentsBad.ph -> Core0.OgBoxContentsBad.ph
Core0.OgBoxContentsBad.evidence -> Core0.OgBoxContentsBad.evidence
Core0.OgBoxContentsBad.main_rows -> Core0.OgBoxContentsBad.main_rows
Core0.OgBoxContentsBad.start -> Core0.OgBoxContentsBad.start
Core0.OgBoxContentsBad.result -> Core0.OgBoxContentsBad.result
Core0.OgBoxContentsBad.after -> Core0.OgBoxContentsBad.after
Core0.OgBoxContentsBad.verdict -> Core0.OgBoxContentsBad.verdict
```

### `Core0.OgBoxField` (10)

```text
Core0.OgBoxField.g -> Core0.OgBoxField.g
Core0.OgBoxField.ifc -> Core0.OgBoxField.ifc
Core0.OgBoxField.own -> Core0.OgBoxField.own
Core0.OgBoxField.ph -> Core0.OgBoxField.ph
Core0.OgBoxField.evidence -> Core0.OgBoxField.evidence
Core0.OgBoxField.main_rows -> Core0.OgBoxField.main_rows
Core0.OgBoxField.start -> Core0.OgBoxField.start
Core0.OgBoxField.result -> Core0.OgBoxField.result
Core0.OgBoxField.after -> Core0.OgBoxField.after
Core0.OgBoxField.verdict -> Core0.OgBoxField.verdict
```

### `Core0.OgBranchLiveBad` (10)

```text
Core0.OgBranchLiveBad.g -> Core0.OgBranchLiveBad.g
Core0.OgBranchLiveBad.ifc -> Core0.OgBranchLiveBad.ifc
Core0.OgBranchLiveBad.own -> Core0.OgBranchLiveBad.own
Core0.OgBranchLiveBad.ph -> Core0.OgBranchLiveBad.ph
Core0.OgBranchLiveBad.evidence -> Core0.OgBranchLiveBad.evidence
Core0.OgBranchLiveBad.main_rows -> Core0.OgBranchLiveBad.main_rows
Core0.OgBranchLiveBad.start -> Core0.OgBranchLiveBad.start
Core0.OgBranchLiveBad.result -> Core0.OgBranchLiveBad.result
Core0.OgBranchLiveBad.after -> Core0.OgBranchLiveBad.after
Core0.OgBranchLiveBad.verdict -> Core0.OgBranchLiveBad.verdict
```

### `Core0.OgBranchPart` (10)

```text
Core0.OgBranchPart.g -> Core0.OgBranchPart.g
Core0.OgBranchPart.ifc -> Core0.OgBranchPart.ifc
Core0.OgBranchPart.own -> Core0.OgBranchPart.own
Core0.OgBranchPart.ph -> Core0.OgBranchPart.ph
Core0.OgBranchPart.evidence -> Core0.OgBranchPart.evidence
Core0.OgBranchPart.main_rows -> Core0.OgBranchPart.main_rows
Core0.OgBranchPart.start -> Core0.OgBranchPart.start
Core0.OgBranchPart.result -> Core0.OgBranchPart.result
Core0.OgBranchPart.after -> Core0.OgBranchPart.after
Core0.OgBranchPart.verdict -> Core0.OgBranchPart.verdict
```

### `Core0.OgBranchPartBad` (10)

```text
Core0.OgBranchPartBad.g -> Core0.OgBranchPartBad.g
Core0.OgBranchPartBad.ifc -> Core0.OgBranchPartBad.ifc
Core0.OgBranchPartBad.own -> Core0.OgBranchPartBad.own
Core0.OgBranchPartBad.ph -> Core0.OgBranchPartBad.ph
Core0.OgBranchPartBad.evidence -> Core0.OgBranchPartBad.evidence
Core0.OgBranchPartBad.main_rows -> Core0.OgBranchPartBad.main_rows
Core0.OgBranchPartBad.start -> Core0.OgBranchPartBad.start
Core0.OgBranchPartBad.result -> Core0.OgBranchPartBad.result
Core0.OgBranchPartBad.after -> Core0.OgBranchPartBad.after
Core0.OgBranchPartBad.verdict -> Core0.OgBranchPartBad.verdict
```

### `Core0.OgBranchValue` (10)

```text
Core0.OgBranchValue.g -> Core0.OgBranchValue.g
Core0.OgBranchValue.ifc -> Core0.OgBranchValue.ifc
Core0.OgBranchValue.own -> Core0.OgBranchValue.own
Core0.OgBranchValue.ph -> Core0.OgBranchValue.ph
Core0.OgBranchValue.evidence -> Core0.OgBranchValue.evidence
Core0.OgBranchValue.main_rows -> Core0.OgBranchValue.main_rows
Core0.OgBranchValue.start -> Core0.OgBranchValue.start
Core0.OgBranchValue.result -> Core0.OgBranchValue.result
Core0.OgBranchValue.after -> Core0.OgBranchValue.after
Core0.OgBranchValue.verdict -> Core0.OgBranchValue.verdict
```

### `Core0.OgBranchValueBad` (10)

```text
Core0.OgBranchValueBad.g -> Core0.OgBranchValueBad.g
Core0.OgBranchValueBad.ifc -> Core0.OgBranchValueBad.ifc
Core0.OgBranchValueBad.own -> Core0.OgBranchValueBad.own
Core0.OgBranchValueBad.ph -> Core0.OgBranchValueBad.ph
Core0.OgBranchValueBad.evidence -> Core0.OgBranchValueBad.evidence
Core0.OgBranchValueBad.main_rows -> Core0.OgBranchValueBad.main_rows
Core0.OgBranchValueBad.start -> Core0.OgBranchValueBad.start
Core0.OgBranchValueBad.result -> Core0.OgBranchValueBad.result
Core0.OgBranchValueBad.after -> Core0.OgBranchValueBad.after
Core0.OgBranchValueBad.verdict -> Core0.OgBranchValueBad.verdict
```

### `Core0.OgBuiltLend` (10)

```text
Core0.OgBuiltLend.g -> Core0.OgBuiltLend.g
Core0.OgBuiltLend.ifc -> Core0.OgBuiltLend.ifc
Core0.OgBuiltLend.own -> Core0.OgBuiltLend.own
Core0.OgBuiltLend.ph -> Core0.OgBuiltLend.ph
Core0.OgBuiltLend.evidence -> Core0.OgBuiltLend.evidence
Core0.OgBuiltLend.main_rows -> Core0.OgBuiltLend.main_rows
Core0.OgBuiltLend.start -> Core0.OgBuiltLend.start
Core0.OgBuiltLend.result -> Core0.OgBuiltLend.result
Core0.OgBuiltLend.after -> Core0.OgBuiltLend.after
Core0.OgBuiltLend.verdict -> Core0.OgBuiltLend.verdict
```

### `Core0.OgBuiltLendBad` (10)

```text
Core0.OgBuiltLendBad.g -> Core0.OgBuiltLendBad.g
Core0.OgBuiltLendBad.ifc -> Core0.OgBuiltLendBad.ifc
Core0.OgBuiltLendBad.own -> Core0.OgBuiltLendBad.own
Core0.OgBuiltLendBad.ph -> Core0.OgBuiltLendBad.ph
Core0.OgBuiltLendBad.evidence -> Core0.OgBuiltLendBad.evidence
Core0.OgBuiltLendBad.main_rows -> Core0.OgBuiltLendBad.main_rows
Core0.OgBuiltLendBad.start -> Core0.OgBuiltLendBad.start
Core0.OgBuiltLendBad.result -> Core0.OgBuiltLendBad.result
Core0.OgBuiltLendBad.after -> Core0.OgBuiltLendBad.after
Core0.OgBuiltLendBad.verdict -> Core0.OgBuiltLendBad.verdict
```

### `Core0.OgBuiltTake` (10)

```text
Core0.OgBuiltTake.g -> Core0.OgBuiltTake.g
Core0.OgBuiltTake.ifc -> Core0.OgBuiltTake.ifc
Core0.OgBuiltTake.own -> Core0.OgBuiltTake.own
Core0.OgBuiltTake.ph -> Core0.OgBuiltTake.ph
Core0.OgBuiltTake.evidence -> Core0.OgBuiltTake.evidence
Core0.OgBuiltTake.main_rows -> Core0.OgBuiltTake.main_rows
Core0.OgBuiltTake.start -> Core0.OgBuiltTake.start
Core0.OgBuiltTake.result -> Core0.OgBuiltTake.result
Core0.OgBuiltTake.after -> Core0.OgBuiltTake.after
Core0.OgBuiltTake.verdict -> Core0.OgBuiltTake.verdict
```

### `Core0.OgBuiltTakeBad` (10)

```text
Core0.OgBuiltTakeBad.g -> Core0.OgBuiltTakeBad.g
Core0.OgBuiltTakeBad.ifc -> Core0.OgBuiltTakeBad.ifc
Core0.OgBuiltTakeBad.own -> Core0.OgBuiltTakeBad.own
Core0.OgBuiltTakeBad.ph -> Core0.OgBuiltTakeBad.ph
Core0.OgBuiltTakeBad.evidence -> Core0.OgBuiltTakeBad.evidence
Core0.OgBuiltTakeBad.main_rows -> Core0.OgBuiltTakeBad.main_rows
Core0.OgBuiltTakeBad.start -> Core0.OgBuiltTakeBad.start
Core0.OgBuiltTakeBad.result -> Core0.OgBuiltTakeBad.result
Core0.OgBuiltTakeBad.after -> Core0.OgBuiltTakeBad.after
Core0.OgBuiltTakeBad.verdict -> Core0.OgBuiltTakeBad.verdict
```

### `Core0.OgBuiltTakeMethod` (10)

```text
Core0.OgBuiltTakeMethod.g -> Core0.OgBuiltTakeMethod.g
Core0.OgBuiltTakeMethod.ifc -> Core0.OgBuiltTakeMethod.ifc
Core0.OgBuiltTakeMethod.own -> Core0.OgBuiltTakeMethod.own
Core0.OgBuiltTakeMethod.ph -> Core0.OgBuiltTakeMethod.ph
Core0.OgBuiltTakeMethod.evidence -> Core0.OgBuiltTakeMethod.evidence
Core0.OgBuiltTakeMethod.main_rows -> Core0.OgBuiltTakeMethod.main_rows
Core0.OgBuiltTakeMethod.start -> Core0.OgBuiltTakeMethod.start
Core0.OgBuiltTakeMethod.result -> Core0.OgBuiltTakeMethod.result
Core0.OgBuiltTakeMethod.after -> Core0.OgBuiltTakeMethod.after
Core0.OgBuiltTakeMethod.verdict -> Core0.OgBuiltTakeMethod.verdict
```

### `Core0.OgBuiltTakeMethodBad` (10)

```text
Core0.OgBuiltTakeMethodBad.g -> Core0.OgBuiltTakeMethodBad.g
Core0.OgBuiltTakeMethodBad.ifc -> Core0.OgBuiltTakeMethodBad.ifc
Core0.OgBuiltTakeMethodBad.own -> Core0.OgBuiltTakeMethodBad.own
Core0.OgBuiltTakeMethodBad.ph -> Core0.OgBuiltTakeMethodBad.ph
Core0.OgBuiltTakeMethodBad.evidence -> Core0.OgBuiltTakeMethodBad.evidence
Core0.OgBuiltTakeMethodBad.main_rows -> Core0.OgBuiltTakeMethodBad.main_rows
Core0.OgBuiltTakeMethodBad.start -> Core0.OgBuiltTakeMethodBad.start
Core0.OgBuiltTakeMethodBad.result -> Core0.OgBuiltTakeMethodBad.result
Core0.OgBuiltTakeMethodBad.after -> Core0.OgBuiltTakeMethodBad.after
Core0.OgBuiltTakeMethodBad.verdict -> Core0.OgBuiltTakeMethodBad.verdict
```

### `Core0.OgBuiltTakeMoved` (10)

```text
Core0.OgBuiltTakeMoved.g -> Core0.OgBuiltTakeMoved.g
Core0.OgBuiltTakeMoved.ifc -> Core0.OgBuiltTakeMoved.ifc
Core0.OgBuiltTakeMoved.own -> Core0.OgBuiltTakeMoved.own
Core0.OgBuiltTakeMoved.ph -> Core0.OgBuiltTakeMoved.ph
Core0.OgBuiltTakeMoved.evidence -> Core0.OgBuiltTakeMoved.evidence
Core0.OgBuiltTakeMoved.main_rows -> Core0.OgBuiltTakeMoved.main_rows
Core0.OgBuiltTakeMoved.start -> Core0.OgBuiltTakeMoved.start
Core0.OgBuiltTakeMoved.result -> Core0.OgBuiltTakeMoved.result
Core0.OgBuiltTakeMoved.after -> Core0.OgBuiltTakeMoved.after
Core0.OgBuiltTakeMoved.verdict -> Core0.OgBuiltTakeMoved.verdict
```

### `Core0.OgBuiltinTemp` (10)

```text
Core0.OgBuiltinTemp.g -> Core0.OgBuiltinTemp.g
Core0.OgBuiltinTemp.ifc -> Core0.OgBuiltinTemp.ifc
Core0.OgBuiltinTemp.own -> Core0.OgBuiltinTemp.own
Core0.OgBuiltinTemp.ph -> Core0.OgBuiltinTemp.ph
Core0.OgBuiltinTemp.evidence -> Core0.OgBuiltinTemp.evidence
Core0.OgBuiltinTemp.main_rows -> Core0.OgBuiltinTemp.main_rows
Core0.OgBuiltinTemp.start -> Core0.OgBuiltinTemp.start
Core0.OgBuiltinTemp.result -> Core0.OgBuiltinTemp.result
Core0.OgBuiltinTemp.after -> Core0.OgBuiltinTemp.after
Core0.OgBuiltinTemp.verdict -> Core0.OgBuiltinTemp.verdict
```

### `Core0.OgBuiltinTempBad` (10)

```text
Core0.OgBuiltinTempBad.g -> Core0.OgBuiltinTempBad.g
Core0.OgBuiltinTempBad.ifc -> Core0.OgBuiltinTempBad.ifc
Core0.OgBuiltinTempBad.own -> Core0.OgBuiltinTempBad.own
Core0.OgBuiltinTempBad.ph -> Core0.OgBuiltinTempBad.ph
Core0.OgBuiltinTempBad.evidence -> Core0.OgBuiltinTempBad.evidence
Core0.OgBuiltinTempBad.main_rows -> Core0.OgBuiltinTempBad.main_rows
Core0.OgBuiltinTempBad.start -> Core0.OgBuiltinTempBad.start
Core0.OgBuiltinTempBad.result -> Core0.OgBuiltinTempBad.result
Core0.OgBuiltinTempBad.after -> Core0.OgBuiltinTempBad.after
Core0.OgBuiltinTempBad.verdict -> Core0.OgBuiltinTempBad.verdict
```

### `Core0.OgCallView` (10)

```text
Core0.OgCallView.g -> Core0.OgCallView.g
Core0.OgCallView.ifc -> Core0.OgCallView.ifc
Core0.OgCallView.own -> Core0.OgCallView.own
Core0.OgCallView.ph -> Core0.OgCallView.ph
Core0.OgCallView.evidence -> Core0.OgCallView.evidence
Core0.OgCallView.main_rows -> Core0.OgCallView.main_rows
Core0.OgCallView.start -> Core0.OgCallView.start
Core0.OgCallView.result -> Core0.OgCallView.result
Core0.OgCallView.after -> Core0.OgCallView.after
Core0.OgCallView.verdict -> Core0.OgCallView.verdict
```

### `Core0.OgCallViewBad` (10)

```text
Core0.OgCallViewBad.g -> Core0.OgCallViewBad.g
Core0.OgCallViewBad.ifc -> Core0.OgCallViewBad.ifc
Core0.OgCallViewBad.own -> Core0.OgCallViewBad.own
Core0.OgCallViewBad.ph -> Core0.OgCallViewBad.ph
Core0.OgCallViewBad.evidence -> Core0.OgCallViewBad.evidence
Core0.OgCallViewBad.main_rows -> Core0.OgCallViewBad.main_rows
Core0.OgCallViewBad.start -> Core0.OgCallViewBad.start
Core0.OgCallViewBad.result -> Core0.OgCallViewBad.result
Core0.OgCallViewBad.after -> Core0.OgCallViewBad.after
Core0.OgCallViewBad.verdict -> Core0.OgCallViewBad.verdict
```

### `Core0.OgCallViewHoldBad` (10)

```text
Core0.OgCallViewHoldBad.g -> Core0.OgCallViewHoldBad.g
Core0.OgCallViewHoldBad.ifc -> Core0.OgCallViewHoldBad.ifc
Core0.OgCallViewHoldBad.own -> Core0.OgCallViewHoldBad.own
Core0.OgCallViewHoldBad.ph -> Core0.OgCallViewHoldBad.ph
Core0.OgCallViewHoldBad.evidence -> Core0.OgCallViewHoldBad.evidence
Core0.OgCallViewHoldBad.main_rows -> Core0.OgCallViewHoldBad.main_rows
Core0.OgCallViewHoldBad.start -> Core0.OgCallViewHoldBad.start
Core0.OgCallViewHoldBad.result -> Core0.OgCallViewHoldBad.result
Core0.OgCallViewHoldBad.after -> Core0.OgCallViewHoldBad.after
Core0.OgCallViewHoldBad.verdict -> Core0.OgCallViewHoldBad.verdict
```

### `Core0.OgCallViewTwo` (10)

```text
Core0.OgCallViewTwo.g -> Core0.OgCallViewTwo.g
Core0.OgCallViewTwo.ifc -> Core0.OgCallViewTwo.ifc
Core0.OgCallViewTwo.own -> Core0.OgCallViewTwo.own
Core0.OgCallViewTwo.ph -> Core0.OgCallViewTwo.ph
Core0.OgCallViewTwo.evidence -> Core0.OgCallViewTwo.evidence
Core0.OgCallViewTwo.main_rows -> Core0.OgCallViewTwo.main_rows
Core0.OgCallViewTwo.start -> Core0.OgCallViewTwo.start
Core0.OgCallViewTwo.result -> Core0.OgCallViewTwo.result
Core0.OgCallViewTwo.after -> Core0.OgCallViewTwo.after
Core0.OgCallViewTwo.verdict -> Core0.OgCallViewTwo.verdict
```

### `Core0.OgClosureField` (10)

```text
Core0.OgClosureField.g -> Core0.OgClosureField.g
Core0.OgClosureField.ifc -> Core0.OgClosureField.ifc
Core0.OgClosureField.own -> Core0.OgClosureField.own
Core0.OgClosureField.ph -> Core0.OgClosureField.ph
Core0.OgClosureField.evidence -> Core0.OgClosureField.evidence
Core0.OgClosureField.main_rows -> Core0.OgClosureField.main_rows
Core0.OgClosureField.start -> Core0.OgClosureField.start
Core0.OgClosureField.result -> Core0.OgClosureField.result
Core0.OgClosureField.after -> Core0.OgClosureField.after
Core0.OgClosureField.verdict -> Core0.OgClosureField.verdict
```

### `Core0.OgClosureLoop` (10)

```text
Core0.OgClosureLoop.g -> Core0.OgClosureLoop.g
Core0.OgClosureLoop.ifc -> Core0.OgClosureLoop.ifc
Core0.OgClosureLoop.own -> Core0.OgClosureLoop.own
Core0.OgClosureLoop.ph -> Core0.OgClosureLoop.ph
Core0.OgClosureLoop.evidence -> Core0.OgClosureLoop.evidence
Core0.OgClosureLoop.main_rows -> Core0.OgClosureLoop.main_rows
Core0.OgClosureLoop.start -> Core0.OgClosureLoop.start
Core0.OgClosureLoop.result -> Core0.OgClosureLoop.result
Core0.OgClosureLoop.after -> Core0.OgClosureLoop.after
Core0.OgClosureLoop.verdict -> Core0.OgClosureLoop.verdict
```

### `Core0.OgClosureLoopBad` (10)

```text
Core0.OgClosureLoopBad.g -> Core0.OgClosureLoopBad.Emitted.g
Core0.OgClosureLoopBad.ifc -> Core0.OgClosureLoopBad.Emitted.ifc
Core0.OgClosureLoopBad.own -> Core0.OgClosureLoopBad.Emitted.own
Core0.OgClosureLoopBad.ph -> Core0.OgClosureLoopBad.Emitted.ph
Core0.OgClosureLoopBad.evidence -> Core0.OgClosureLoopBad.Emitted.evidence
Core0.OgClosureLoopBad.main_rows -> Core0.OgClosureLoopBad.Emitted.main_rows
Core0.OgClosureLoopBad.start -> Core0.OgClosureLoopBad.Emitted.start
Core0.OgClosureLoopBad.result -> Core0.OgClosureLoopBad.Emitted.result
Core0.OgClosureLoopBad.after -> Core0.OgClosureLoopBad.Emitted.after
Core0.OgClosureLoopBad.verdict -> Core0.OgClosureLoopBad.Emitted.verdict
```

### `Core0.OgComputedIndex` (10)

```text
Core0.OgComputedIndex.g -> Core0.OgComputedIndex.g
Core0.OgComputedIndex.ifc -> Core0.OgComputedIndex.ifc
Core0.OgComputedIndex.own -> Core0.OgComputedIndex.own
Core0.OgComputedIndex.ph -> Core0.OgComputedIndex.ph
Core0.OgComputedIndex.evidence -> Core0.OgComputedIndex.evidence
Core0.OgComputedIndex.main_rows -> Core0.OgComputedIndex.main_rows
Core0.OgComputedIndex.start -> Core0.OgComputedIndex.start
Core0.OgComputedIndex.result -> Core0.OgComputedIndex.result
Core0.OgComputedIndex.after -> Core0.OgComputedIndex.after
Core0.OgComputedIndex.verdict -> Core0.OgComputedIndex.verdict
```

### `Core0.OgComputedIndexBad` (10)

```text
Core0.OgComputedIndexBad.g -> Core0.OgComputedIndexBad.g
Core0.OgComputedIndexBad.ifc -> Core0.OgComputedIndexBad.ifc
Core0.OgComputedIndexBad.own -> Core0.OgComputedIndexBad.own
Core0.OgComputedIndexBad.ph -> Core0.OgComputedIndexBad.ph
Core0.OgComputedIndexBad.evidence -> Core0.OgComputedIndexBad.evidence
Core0.OgComputedIndexBad.main_rows -> Core0.OgComputedIndexBad.main_rows
Core0.OgComputedIndexBad.start -> Core0.OgComputedIndexBad.start
Core0.OgComputedIndexBad.result -> Core0.OgComputedIndexBad.result
Core0.OgComputedIndexBad.after -> Core0.OgComputedIndexBad.after
Core0.OgComputedIndexBad.verdict -> Core0.OgComputedIndexBad.verdict
```

### `Core0.OgContinue` (10)

```text
Core0.OgContinue.g -> Core0.OgContinue.g
Core0.OgContinue.ifc -> Core0.OgContinue.ifc
Core0.OgContinue.own -> Core0.OgContinue.own
Core0.OgContinue.ph -> Core0.OgContinue.ph
Core0.OgContinue.evidence -> Core0.OgContinue.evidence
Core0.OgContinue.main_rows -> Core0.OgContinue.main_rows
Core0.OgContinue.start -> Core0.OgContinue.start
Core0.OgContinue.result -> Core0.OgContinue.result
Core0.OgContinue.after -> Core0.OgContinue.after
Core0.OgContinue.verdict -> Core0.OgContinue.verdict
```

### `Core0.OgContinueBad` (10)

```text
Core0.OgContinueBad.g -> Core0.OgContinueBad.g
Core0.OgContinueBad.ifc -> Core0.OgContinueBad.ifc
Core0.OgContinueBad.own -> Core0.OgContinueBad.own
Core0.OgContinueBad.ph -> Core0.OgContinueBad.ph
Core0.OgContinueBad.evidence -> Core0.OgContinueBad.evidence
Core0.OgContinueBad.main_rows -> Core0.OgContinueBad.main_rows
Core0.OgContinueBad.start -> Core0.OgContinueBad.start
Core0.OgContinueBad.result -> Core0.OgContinueBad.result
Core0.OgContinueBad.after -> Core0.OgContinueBad.after
Core0.OgContinueBad.verdict -> Core0.OgContinueBad.verdict
```

### `Core0.OgCopyArrayBad` (10)

```text
Core0.OgCopyArrayBad.g -> Core0.OgCopyArrayBad.g
Core0.OgCopyArrayBad.ifc -> Core0.OgCopyArrayBad.ifc
Core0.OgCopyArrayBad.own -> Core0.OgCopyArrayBad.own
Core0.OgCopyArrayBad.ph -> Core0.OgCopyArrayBad.ph
Core0.OgCopyArrayBad.evidence -> Core0.OgCopyArrayBad.evidence
Core0.OgCopyArrayBad.main_rows -> Core0.OgCopyArrayBad.main_rows
Core0.OgCopyArrayBad.start -> Core0.OgCopyArrayBad.start
Core0.OgCopyArrayBad.result -> Core0.OgCopyArrayBad.result
Core0.OgCopyArrayBad.after -> Core0.OgCopyArrayBad.after
Core0.OgCopyArrayBad.verdict -> Core0.OgCopyArrayBad.verdict
```

### `Core0.OgCopyLend` (10)

```text
Core0.OgCopyLend.g -> Core0.OgCopyLend.g
Core0.OgCopyLend.ifc -> Core0.OgCopyLend.ifc
Core0.OgCopyLend.own -> Core0.OgCopyLend.own
Core0.OgCopyLend.ph -> Core0.OgCopyLend.ph
Core0.OgCopyLend.evidence -> Core0.OgCopyLend.evidence
Core0.OgCopyLend.main_rows -> Core0.OgCopyLend.main_rows
Core0.OgCopyLend.start -> Core0.OgCopyLend.start
Core0.OgCopyLend.result -> Core0.OgCopyLend.result
Core0.OgCopyLend.after -> Core0.OgCopyLend.after
Core0.OgCopyLend.verdict -> Core0.OgCopyLend.verdict
```

### `Core0.OgCopyLendBad` (10)

```text
Core0.OgCopyLendBad.g -> Core0.OgCopyLendBad.g
Core0.OgCopyLendBad.ifc -> Core0.OgCopyLendBad.ifc
Core0.OgCopyLendBad.own -> Core0.OgCopyLendBad.own
Core0.OgCopyLendBad.ph -> Core0.OgCopyLendBad.ph
Core0.OgCopyLendBad.evidence -> Core0.OgCopyLendBad.evidence
Core0.OgCopyLendBad.main_rows -> Core0.OgCopyLendBad.main_rows
Core0.OgCopyLendBad.start -> Core0.OgCopyLendBad.start
Core0.OgCopyLendBad.result -> Core0.OgCopyLendBad.result
Core0.OgCopyLendBad.after -> Core0.OgCopyLendBad.after
Core0.OgCopyLendBad.verdict -> Core0.OgCopyLendBad.verdict
```

### `Core0.OgCopyParts` (10)

```text
Core0.OgCopyParts.g -> Core0.OgCopyParts.g
Core0.OgCopyParts.ifc -> Core0.OgCopyParts.ifc
Core0.OgCopyParts.own -> Core0.OgCopyParts.own
Core0.OgCopyParts.ph -> Core0.OgCopyParts.ph
Core0.OgCopyParts.evidence -> Core0.OgCopyParts.evidence
Core0.OgCopyParts.main_rows -> Core0.OgCopyParts.main_rows
Core0.OgCopyParts.start -> Core0.OgCopyParts.start
Core0.OgCopyParts.result -> Core0.OgCopyParts.result
Core0.OgCopyParts.after -> Core0.OgCopyParts.after
Core0.OgCopyParts.verdict -> Core0.OgCopyParts.verdict
```

### `Core0.OgCopyPartsBad` (10)

```text
Core0.OgCopyPartsBad.g -> Core0.OgCopyPartsBad.g
Core0.OgCopyPartsBad.ifc -> Core0.OgCopyPartsBad.ifc
Core0.OgCopyPartsBad.own -> Core0.OgCopyPartsBad.own
Core0.OgCopyPartsBad.ph -> Core0.OgCopyPartsBad.ph
Core0.OgCopyPartsBad.evidence -> Core0.OgCopyPartsBad.evidence
Core0.OgCopyPartsBad.main_rows -> Core0.OgCopyPartsBad.main_rows
Core0.OgCopyPartsBad.start -> Core0.OgCopyPartsBad.start
Core0.OgCopyPartsBad.result -> Core0.OgCopyPartsBad.result
Core0.OgCopyPartsBad.after -> Core0.OgCopyPartsBad.after
Core0.OgCopyPartsBad.verdict -> Core0.OgCopyPartsBad.verdict
```

### `Core0.OgCopySelf` (10)

```text
Core0.OgCopySelf.g -> Core0.OgCopySelf.g
Core0.OgCopySelf.ifc -> Core0.OgCopySelf.ifc
Core0.OgCopySelf.own -> Core0.OgCopySelf.own
Core0.OgCopySelf.ph -> Core0.OgCopySelf.ph
Core0.OgCopySelf.evidence -> Core0.OgCopySelf.evidence
Core0.OgCopySelf.main_rows -> Core0.OgCopySelf.main_rows
Core0.OgCopySelf.start -> Core0.OgCopySelf.start
Core0.OgCopySelf.result -> Core0.OgCopySelf.result
Core0.OgCopySelf.after -> Core0.OgCopySelf.after
Core0.OgCopySelf.verdict -> Core0.OgCopySelf.verdict
```

### `Core0.OgCopyTake` (10)

```text
Core0.OgCopyTake.g -> Core0.OgCopyTake.g
Core0.OgCopyTake.ifc -> Core0.OgCopyTake.ifc
Core0.OgCopyTake.own -> Core0.OgCopyTake.own
Core0.OgCopyTake.ph -> Core0.OgCopyTake.ph
Core0.OgCopyTake.evidence -> Core0.OgCopyTake.evidence
Core0.OgCopyTake.main_rows -> Core0.OgCopyTake.main_rows
Core0.OgCopyTake.start -> Core0.OgCopyTake.start
Core0.OgCopyTake.result -> Core0.OgCopyTake.result
Core0.OgCopyTake.after -> Core0.OgCopyTake.after
Core0.OgCopyTake.verdict -> Core0.OgCopyTake.verdict
```

### `Core0.OgCopyTakeBad` (10)

```text
Core0.OgCopyTakeBad.g -> Core0.OgCopyTakeBad.g
Core0.OgCopyTakeBad.ifc -> Core0.OgCopyTakeBad.ifc
Core0.OgCopyTakeBad.own -> Core0.OgCopyTakeBad.own
Core0.OgCopyTakeBad.ph -> Core0.OgCopyTakeBad.ph
Core0.OgCopyTakeBad.evidence -> Core0.OgCopyTakeBad.evidence
Core0.OgCopyTakeBad.main_rows -> Core0.OgCopyTakeBad.main_rows
Core0.OgCopyTakeBad.start -> Core0.OgCopyTakeBad.start
Core0.OgCopyTakeBad.result -> Core0.OgCopyTakeBad.result
Core0.OgCopyTakeBad.after -> Core0.OgCopyTakeBad.after
Core0.OgCopyTakeBad.verdict -> Core0.OgCopyTakeBad.verdict
```

### `Core0.OgCopyUnitBad` (10)

```text
Core0.OgCopyUnitBad.g -> Core0.OgCopyUnitBad.g
Core0.OgCopyUnitBad.ifc -> Core0.OgCopyUnitBad.ifc
Core0.OgCopyUnitBad.own -> Core0.OgCopyUnitBad.own
Core0.OgCopyUnitBad.ph -> Core0.OgCopyUnitBad.ph
Core0.OgCopyUnitBad.evidence -> Core0.OgCopyUnitBad.evidence
Core0.OgCopyUnitBad.main_rows -> Core0.OgCopyUnitBad.main_rows
Core0.OgCopyUnitBad.start -> Core0.OgCopyUnitBad.start
Core0.OgCopyUnitBad.result -> Core0.OgCopyUnitBad.result
Core0.OgCopyUnitBad.after -> Core0.OgCopyUnitBad.after
Core0.OgCopyUnitBad.verdict -> Core0.OgCopyUnitBad.verdict
```

### `Core0.OgCopyUnits` (10)

```text
Core0.OgCopyUnits.g -> Core0.OgCopyUnits.g
Core0.OgCopyUnits.ifc -> Core0.OgCopyUnits.ifc
Core0.OgCopyUnits.own -> Core0.OgCopyUnits.own
Core0.OgCopyUnits.ph -> Core0.OgCopyUnits.ph
Core0.OgCopyUnits.evidence -> Core0.OgCopyUnits.evidence
Core0.OgCopyUnits.main_rows -> Core0.OgCopyUnits.main_rows
Core0.OgCopyUnits.start -> Core0.OgCopyUnits.start
Core0.OgCopyUnits.result -> Core0.OgCopyUnits.result
Core0.OgCopyUnits.after -> Core0.OgCopyUnits.after
Core0.OgCopyUnits.verdict -> Core0.OgCopyUnits.verdict
```

### `Core0.OgCopyViewBad` (10)

```text
Core0.OgCopyViewBad.g -> Core0.OgCopyViewBad.g
Core0.OgCopyViewBad.ifc -> Core0.OgCopyViewBad.ifc
Core0.OgCopyViewBad.own -> Core0.OgCopyViewBad.own
Core0.OgCopyViewBad.ph -> Core0.OgCopyViewBad.ph
Core0.OgCopyViewBad.evidence -> Core0.OgCopyViewBad.evidence
Core0.OgCopyViewBad.main_rows -> Core0.OgCopyViewBad.main_rows
Core0.OgCopyViewBad.start -> Core0.OgCopyViewBad.start
Core0.OgCopyViewBad.result -> Core0.OgCopyViewBad.result
Core0.OgCopyViewBad.after -> Core0.OgCopyViewBad.after
Core0.OgCopyViewBad.verdict -> Core0.OgCopyViewBad.verdict
```

### `Core0.OgDeferWriteBad` (10)

```text
Core0.OgDeferWriteBad.g -> Core0.OgDeferWriteBad.g
Core0.OgDeferWriteBad.ifc -> Core0.OgDeferWriteBad.ifc
Core0.OgDeferWriteBad.own -> Core0.OgDeferWriteBad.own
Core0.OgDeferWriteBad.ph -> Core0.OgDeferWriteBad.ph
Core0.OgDeferWriteBad.evidence -> Core0.OgDeferWriteBad.evidence
Core0.OgDeferWriteBad.main_rows -> Core0.OgDeferWriteBad.main_rows
Core0.OgDeferWriteBad.start -> Core0.OgDeferWriteBad.start
Core0.OgDeferWriteBad.result -> Core0.OgDeferWriteBad.result
Core0.OgDeferWriteBad.after -> Core0.OgDeferWriteBad.after
Core0.OgDeferWriteBad.verdict -> Core0.OgDeferWriteBad.verdict
```

### `Core0.OgDestructure` (10)

```text
Core0.OgDestructure.g -> Core0.OgDestructure.g
Core0.OgDestructure.ifc -> Core0.OgDestructure.ifc
Core0.OgDestructure.own -> Core0.OgDestructure.own
Core0.OgDestructure.ph -> Core0.OgDestructure.ph
Core0.OgDestructure.evidence -> Core0.OgDestructure.evidence
Core0.OgDestructure.main_rows -> Core0.OgDestructure.main_rows
Core0.OgDestructure.start -> Core0.OgDestructure.start
Core0.OgDestructure.result -> Core0.OgDestructure.result
Core0.OgDestructure.after -> Core0.OgDestructure.after
Core0.OgDestructure.verdict -> Core0.OgDestructure.verdict
```

### `Core0.OgDestructureBad` (10)

```text
Core0.OgDestructureBad.g -> Core0.OgDestructureBad.g
Core0.OgDestructureBad.ifc -> Core0.OgDestructureBad.ifc
Core0.OgDestructureBad.own -> Core0.OgDestructureBad.own
Core0.OgDestructureBad.ph -> Core0.OgDestructureBad.ph
Core0.OgDestructureBad.evidence -> Core0.OgDestructureBad.evidence
Core0.OgDestructureBad.main_rows -> Core0.OgDestructureBad.main_rows
Core0.OgDestructureBad.start -> Core0.OgDestructureBad.start
Core0.OgDestructureBad.result -> Core0.OgDestructureBad.result
Core0.OgDestructureBad.after -> Core0.OgDestructureBad.after
Core0.OgDestructureBad.verdict -> Core0.OgDestructureBad.verdict
```

### `Core0.OgElementArg` (10)

```text
Core0.OgElementArg.g -> Core0.OgElementArg.g
Core0.OgElementArg.ifc -> Core0.OgElementArg.ifc
Core0.OgElementArg.own -> Core0.OgElementArg.own
Core0.OgElementArg.ph -> Core0.OgElementArg.ph
Core0.OgElementArg.evidence -> Core0.OgElementArg.evidence
Core0.OgElementArg.main_rows -> Core0.OgElementArg.main_rows
Core0.OgElementArg.start -> Core0.OgElementArg.start
Core0.OgElementArg.result -> Core0.OgElementArg.result
Core0.OgElementArg.after -> Core0.OgElementArg.after
Core0.OgElementArg.verdict -> Core0.OgElementArg.verdict
```

### `Core0.OgElementArgBad` (10)

```text
Core0.OgElementArgBad.g -> Core0.OgElementArgBad.g
Core0.OgElementArgBad.ifc -> Core0.OgElementArgBad.ifc
Core0.OgElementArgBad.own -> Core0.OgElementArgBad.own
Core0.OgElementArgBad.ph -> Core0.OgElementArgBad.ph
Core0.OgElementArgBad.evidence -> Core0.OgElementArgBad.evidence
Core0.OgElementArgBad.main_rows -> Core0.OgElementArgBad.main_rows
Core0.OgElementArgBad.start -> Core0.OgElementArgBad.start
Core0.OgElementArgBad.result -> Core0.OgElementArgBad.result
Core0.OgElementArgBad.after -> Core0.OgElementArgBad.after
Core0.OgElementArgBad.verdict -> Core0.OgElementArgBad.verdict
```

### `Core0.OgElementBind` (10)

```text
Core0.OgElementBind.g -> Core0.OgElementBind.g
Core0.OgElementBind.ifc -> Core0.OgElementBind.ifc
Core0.OgElementBind.own -> Core0.OgElementBind.own
Core0.OgElementBind.ph -> Core0.OgElementBind.ph
Core0.OgElementBind.evidence -> Core0.OgElementBind.evidence
Core0.OgElementBind.main_rows -> Core0.OgElementBind.main_rows
Core0.OgElementBind.start -> Core0.OgElementBind.start
Core0.OgElementBind.result -> Core0.OgElementBind.result
Core0.OgElementBind.after -> Core0.OgElementBind.after
Core0.OgElementBind.verdict -> Core0.OgElementBind.verdict
```

### `Core0.OgElementBindBad` (10)

```text
Core0.OgElementBindBad.g -> Core0.OgElementBindBad.g
Core0.OgElementBindBad.ifc -> Core0.OgElementBindBad.ifc
Core0.OgElementBindBad.own -> Core0.OgElementBindBad.own
Core0.OgElementBindBad.ph -> Core0.OgElementBindBad.ph
Core0.OgElementBindBad.evidence -> Core0.OgElementBindBad.evidence
Core0.OgElementBindBad.main_rows -> Core0.OgElementBindBad.main_rows
Core0.OgElementBindBad.start -> Core0.OgElementBindBad.start
Core0.OgElementBindBad.result -> Core0.OgElementBindBad.result
Core0.OgElementBindBad.after -> Core0.OgElementBindBad.after
Core0.OgElementBindBad.verdict -> Core0.OgElementBindBad.verdict
```

### `Core0.OgElementBuiltin` (10)

```text
Core0.OgElementBuiltin.g -> Core0.OgElementBuiltin.g
Core0.OgElementBuiltin.ifc -> Core0.OgElementBuiltin.ifc
Core0.OgElementBuiltin.own -> Core0.OgElementBuiltin.own
Core0.OgElementBuiltin.ph -> Core0.OgElementBuiltin.ph
Core0.OgElementBuiltin.evidence -> Core0.OgElementBuiltin.evidence
Core0.OgElementBuiltin.main_rows -> Core0.OgElementBuiltin.main_rows
Core0.OgElementBuiltin.start -> Core0.OgElementBuiltin.start
Core0.OgElementBuiltin.result -> Core0.OgElementBuiltin.result
Core0.OgElementBuiltin.after -> Core0.OgElementBuiltin.after
Core0.OgElementBuiltin.verdict -> Core0.OgElementBuiltin.verdict
```

### `Core0.OgElementBuiltinBad` (10)

```text
Core0.OgElementBuiltinBad.g -> Core0.OgElementBuiltinBad.g
Core0.OgElementBuiltinBad.ifc -> Core0.OgElementBuiltinBad.ifc
Core0.OgElementBuiltinBad.own -> Core0.OgElementBuiltinBad.own
Core0.OgElementBuiltinBad.ph -> Core0.OgElementBuiltinBad.ph
Core0.OgElementBuiltinBad.evidence -> Core0.OgElementBuiltinBad.evidence
Core0.OgElementBuiltinBad.main_rows -> Core0.OgElementBuiltinBad.main_rows
Core0.OgElementBuiltinBad.start -> Core0.OgElementBuiltinBad.start
Core0.OgElementBuiltinBad.result -> Core0.OgElementBuiltinBad.result
Core0.OgElementBuiltinBad.after -> Core0.OgElementBuiltinBad.after
Core0.OgElementBuiltinBad.verdict -> Core0.OgElementBuiltinBad.verdict
```

### `Core0.OgElementLend` (10)

```text
Core0.OgElementLend.g -> Core0.OgElementLend.g
Core0.OgElementLend.ifc -> Core0.OgElementLend.ifc
Core0.OgElementLend.own -> Core0.OgElementLend.own
Core0.OgElementLend.ph -> Core0.OgElementLend.ph
Core0.OgElementLend.evidence -> Core0.OgElementLend.evidence
Core0.OgElementLend.main_rows -> Core0.OgElementLend.main_rows
Core0.OgElementLend.start -> Core0.OgElementLend.start
Core0.OgElementLend.result -> Core0.OgElementLend.result
Core0.OgElementLend.after -> Core0.OgElementLend.after
Core0.OgElementLend.verdict -> Core0.OgElementLend.verdict
```

### `Core0.OgElementLendBad` (10)

```text
Core0.OgElementLendBad.g -> Core0.OgElementLendBad.g
Core0.OgElementLendBad.ifc -> Core0.OgElementLendBad.ifc
Core0.OgElementLendBad.own -> Core0.OgElementLendBad.own
Core0.OgElementLendBad.ph -> Core0.OgElementLendBad.ph
Core0.OgElementLendBad.evidence -> Core0.OgElementLendBad.evidence
Core0.OgElementLendBad.main_rows -> Core0.OgElementLendBad.main_rows
Core0.OgElementLendBad.start -> Core0.OgElementLendBad.start
Core0.OgElementLendBad.result -> Core0.OgElementLendBad.result
Core0.OgElementLendBad.after -> Core0.OgElementLendBad.after
Core0.OgElementLendBad.verdict -> Core0.OgElementLendBad.verdict
```

### `Core0.OgElementMatch` (10)

```text
Core0.OgElementMatch.g -> Core0.OgElementMatch.g
Core0.OgElementMatch.ifc -> Core0.OgElementMatch.ifc
Core0.OgElementMatch.own -> Core0.OgElementMatch.own
Core0.OgElementMatch.ph -> Core0.OgElementMatch.ph
Core0.OgElementMatch.evidence -> Core0.OgElementMatch.evidence
Core0.OgElementMatch.main_rows -> Core0.OgElementMatch.main_rows
Core0.OgElementMatch.start -> Core0.OgElementMatch.start
Core0.OgElementMatch.result -> Core0.OgElementMatch.result
Core0.OgElementMatch.after -> Core0.OgElementMatch.after
Core0.OgElementMatch.verdict -> Core0.OgElementMatch.verdict
```

### `Core0.OgElementMatchBad` (10)

```text
Core0.OgElementMatchBad.g -> Core0.OgElementMatchBad.g
Core0.OgElementMatchBad.ifc -> Core0.OgElementMatchBad.ifc
Core0.OgElementMatchBad.own -> Core0.OgElementMatchBad.own
Core0.OgElementMatchBad.ph -> Core0.OgElementMatchBad.ph
Core0.OgElementMatchBad.evidence -> Core0.OgElementMatchBad.evidence
Core0.OgElementMatchBad.main_rows -> Core0.OgElementMatchBad.main_rows
Core0.OgElementMatchBad.start -> Core0.OgElementMatchBad.start
Core0.OgElementMatchBad.result -> Core0.OgElementMatchBad.result
Core0.OgElementMatchBad.after -> Core0.OgElementMatchBad.after
Core0.OgElementMatchBad.verdict -> Core0.OgElementMatchBad.verdict
```

### `Core0.OgElementRead` (10)

```text
Core0.OgElementRead.g -> Core0.OgElementRead.g
Core0.OgElementRead.ifc -> Core0.OgElementRead.ifc
Core0.OgElementRead.own -> Core0.OgElementRead.own
Core0.OgElementRead.ph -> Core0.OgElementRead.ph
Core0.OgElementRead.evidence -> Core0.OgElementRead.evidence
Core0.OgElementRead.main_rows -> Core0.OgElementRead.main_rows
Core0.OgElementRead.start -> Core0.OgElementRead.start
Core0.OgElementRead.result -> Core0.OgElementRead.result
Core0.OgElementRead.after -> Core0.OgElementRead.after
Core0.OgElementRead.verdict -> Core0.OgElementRead.verdict
```

### `Core0.OgElementReadBad` (10)

```text
Core0.OgElementReadBad.g -> Core0.OgElementReadBad.g
Core0.OgElementReadBad.ifc -> Core0.OgElementReadBad.ifc
Core0.OgElementReadBad.own -> Core0.OgElementReadBad.own
Core0.OgElementReadBad.ph -> Core0.OgElementReadBad.ph
Core0.OgElementReadBad.evidence -> Core0.OgElementReadBad.evidence
Core0.OgElementReadBad.main_rows -> Core0.OgElementReadBad.main_rows
Core0.OgElementReadBad.start -> Core0.OgElementReadBad.start
Core0.OgElementReadBad.result -> Core0.OgElementReadBad.result
Core0.OgElementReadBad.after -> Core0.OgElementReadBad.after
Core0.OgElementReadBad.verdict -> Core0.OgElementReadBad.verdict
```

### `Core0.OgElementStore` (10)

```text
Core0.OgElementStore.g -> Core0.OgElementStore.g
Core0.OgElementStore.ifc -> Core0.OgElementStore.ifc
Core0.OgElementStore.own -> Core0.OgElementStore.own
Core0.OgElementStore.ph -> Core0.OgElementStore.ph
Core0.OgElementStore.evidence -> Core0.OgElementStore.evidence
Core0.OgElementStore.main_rows -> Core0.OgElementStore.main_rows
Core0.OgElementStore.start -> Core0.OgElementStore.start
Core0.OgElementStore.result -> Core0.OgElementStore.result
Core0.OgElementStore.after -> Core0.OgElementStore.after
Core0.OgElementStore.verdict -> Core0.OgElementStore.verdict
```

### `Core0.OgElementStoreBad` (10)

```text
Core0.OgElementStoreBad.g -> Core0.OgElementStoreBad.g
Core0.OgElementStoreBad.ifc -> Core0.OgElementStoreBad.ifc
Core0.OgElementStoreBad.own -> Core0.OgElementStoreBad.own
Core0.OgElementStoreBad.ph -> Core0.OgElementStoreBad.ph
Core0.OgElementStoreBad.evidence -> Core0.OgElementStoreBad.evidence
Core0.OgElementStoreBad.main_rows -> Core0.OgElementStoreBad.main_rows
Core0.OgElementStoreBad.start -> Core0.OgElementStoreBad.start
Core0.OgElementStoreBad.result -> Core0.OgElementStoreBad.result
Core0.OgElementStoreBad.after -> Core0.OgElementStoreBad.after
Core0.OgElementStoreBad.verdict -> Core0.OgElementStoreBad.verdict
```

### `Core0.OgElementWriteBad` (10)

```text
Core0.OgElementWriteBad.g -> Core0.OgElementWriteBad.g
Core0.OgElementWriteBad.ifc -> Core0.OgElementWriteBad.ifc
Core0.OgElementWriteBad.own -> Core0.OgElementWriteBad.own
Core0.OgElementWriteBad.ph -> Core0.OgElementWriteBad.ph
Core0.OgElementWriteBad.evidence -> Core0.OgElementWriteBad.evidence
Core0.OgElementWriteBad.main_rows -> Core0.OgElementWriteBad.main_rows
Core0.OgElementWriteBad.start -> Core0.OgElementWriteBad.start
Core0.OgElementWriteBad.result -> Core0.OgElementWriteBad.result
Core0.OgElementWriteBad.after -> Core0.OgElementWriteBad.after
Core0.OgElementWriteBad.verdict -> Core0.OgElementWriteBad.verdict
```

### `Core0.OgEnumCopy` (10)

```text
Core0.OgEnumCopy.g -> Core0.OgEnumCopy.g
Core0.OgEnumCopy.ifc -> Core0.OgEnumCopy.ifc
Core0.OgEnumCopy.own -> Core0.OgEnumCopy.own
Core0.OgEnumCopy.ph -> Core0.OgEnumCopy.ph
Core0.OgEnumCopy.evidence -> Core0.OgEnumCopy.evidence
Core0.OgEnumCopy.main_rows -> Core0.OgEnumCopy.main_rows
Core0.OgEnumCopy.start -> Core0.OgEnumCopy.start
Core0.OgEnumCopy.result -> Core0.OgEnumCopy.result
Core0.OgEnumCopy.after -> Core0.OgEnumCopy.after
Core0.OgEnumCopy.verdict -> Core0.OgEnumCopy.verdict
```

### `Core0.OgEnumView` (10)

```text
Core0.OgEnumView.g -> Core0.OgEnumView.g
Core0.OgEnumView.ifc -> Core0.OgEnumView.ifc
Core0.OgEnumView.own -> Core0.OgEnumView.own
Core0.OgEnumView.ph -> Core0.OgEnumView.ph
Core0.OgEnumView.evidence -> Core0.OgEnumView.evidence
Core0.OgEnumView.main_rows -> Core0.OgEnumView.main_rows
Core0.OgEnumView.start -> Core0.OgEnumView.start
Core0.OgEnumView.result -> Core0.OgEnumView.result
Core0.OgEnumView.after -> Core0.OgEnumView.after
Core0.OgEnumView.verdict -> Core0.OgEnumView.verdict
```

### `Core0.OgFieldIndex` (10)

```text
Core0.OgFieldIndex.g -> Core0.OgFieldIndex.g
Core0.OgFieldIndex.ifc -> Core0.OgFieldIndex.ifc
Core0.OgFieldIndex.own -> Core0.OgFieldIndex.own
Core0.OgFieldIndex.ph -> Core0.OgFieldIndex.ph
Core0.OgFieldIndex.evidence -> Core0.OgFieldIndex.evidence
Core0.OgFieldIndex.main_rows -> Core0.OgFieldIndex.main_rows
Core0.OgFieldIndex.start -> Core0.OgFieldIndex.start
Core0.OgFieldIndex.result -> Core0.OgFieldIndex.result
Core0.OgFieldIndex.after -> Core0.OgFieldIndex.after
Core0.OgFieldIndex.verdict -> Core0.OgFieldIndex.verdict
```

### `Core0.OgFieldIndexBad` (10)

```text
Core0.OgFieldIndexBad.g -> Core0.OgFieldIndexBad.g
Core0.OgFieldIndexBad.ifc -> Core0.OgFieldIndexBad.ifc
Core0.OgFieldIndexBad.own -> Core0.OgFieldIndexBad.own
Core0.OgFieldIndexBad.ph -> Core0.OgFieldIndexBad.ph
Core0.OgFieldIndexBad.evidence -> Core0.OgFieldIndexBad.evidence
Core0.OgFieldIndexBad.main_rows -> Core0.OgFieldIndexBad.main_rows
Core0.OgFieldIndexBad.start -> Core0.OgFieldIndexBad.start
Core0.OgFieldIndexBad.result -> Core0.OgFieldIndexBad.result
Core0.OgFieldIndexBad.after -> Core0.OgFieldIndexBad.after
Core0.OgFieldIndexBad.verdict -> Core0.OgFieldIndexBad.verdict
```

### `Core0.OgFlow` (10)

```text
Core0.OgFlow.g -> Core0.OgFlow.g
Core0.OgFlow.ifc -> Core0.OgFlow.ifc
Core0.OgFlow.own -> Core0.OgFlow.own
Core0.OgFlow.ph -> Core0.OgFlow.ph
Core0.OgFlow.evidence -> Core0.OgFlow.evidence
Core0.OgFlow.main_rows -> Core0.OgFlow.main_rows
Core0.OgFlow.start -> Core0.OgFlow.start
Core0.OgFlow.result -> Core0.OgFlow.result
Core0.OgFlow.after -> Core0.OgFlow.after
Core0.OgFlow.verdict -> Core0.OgFlow.verdict
```

### `Core0.OgForEach` (10)

```text
Core0.OgForEach.g -> Core0.OgForEach.g
Core0.OgForEach.ifc -> Core0.OgForEach.ifc
Core0.OgForEach.own -> Core0.OgForEach.own
Core0.OgForEach.ph -> Core0.OgForEach.ph
Core0.OgForEach.evidence -> Core0.OgForEach.evidence
Core0.OgForEach.main_rows -> Core0.OgForEach.main_rows
Core0.OgForEach.start -> Core0.OgForEach.start
Core0.OgForEach.result -> Core0.OgForEach.result
Core0.OgForEach.after -> Core0.OgForEach.after
Core0.OgForEach.verdict -> Core0.OgForEach.verdict
```

### `Core0.OgForEachMut` (10)

```text
Core0.OgForEachMut.g -> Core0.OgForEachMut.g
Core0.OgForEachMut.ifc -> Core0.OgForEachMut.ifc
Core0.OgForEachMut.own -> Core0.OgForEachMut.own
Core0.OgForEachMut.ph -> Core0.OgForEachMut.ph
Core0.OgForEachMut.evidence -> Core0.OgForEachMut.evidence
Core0.OgForEachMut.main_rows -> Core0.OgForEachMut.main_rows
Core0.OgForEachMut.start -> Core0.OgForEachMut.start
Core0.OgForEachMut.result -> Core0.OgForEachMut.result
Core0.OgForEachMut.after -> Core0.OgForEachMut.after
Core0.OgForEachMut.verdict -> Core0.OgForEachMut.verdict
```

### `Core0.OgForEachShared` (10)

```text
Core0.OgForEachShared.g -> Core0.OgForEachShared.g
Core0.OgForEachShared.ifc -> Core0.OgForEachShared.ifc
Core0.OgForEachShared.own -> Core0.OgForEachShared.own
Core0.OgForEachShared.ph -> Core0.OgForEachShared.ph
Core0.OgForEachShared.evidence -> Core0.OgForEachShared.evidence
Core0.OgForEachShared.main_rows -> Core0.OgForEachShared.main_rows
Core0.OgForEachShared.start -> Core0.OgForEachShared.start
Core0.OgForEachShared.result -> Core0.OgForEachShared.result
Core0.OgForEachShared.after -> Core0.OgForEachShared.after
Core0.OgForEachShared.verdict -> Core0.OgForEachShared.verdict
```

### `Core0.OgForMutFieldBad` (10)

```text
Core0.OgForMutFieldBad.g -> Core0.OgForMutFieldBad.g
Core0.OgForMutFieldBad.ifc -> Core0.OgForMutFieldBad.ifc
Core0.OgForMutFieldBad.own -> Core0.OgForMutFieldBad.own
Core0.OgForMutFieldBad.ph -> Core0.OgForMutFieldBad.ph
Core0.OgForMutFieldBad.evidence -> Core0.OgForMutFieldBad.evidence
Core0.OgForMutFieldBad.main_rows -> Core0.OgForMutFieldBad.main_rows
Core0.OgForMutFieldBad.start -> Core0.OgForMutFieldBad.start
Core0.OgForMutFieldBad.result -> Core0.OgForMutFieldBad.result
Core0.OgForMutFieldBad.after -> Core0.OgForMutFieldBad.after
Core0.OgForMutFieldBad.verdict -> Core0.OgForMutFieldBad.verdict
```

### `Core0.OgForMutParam` (10)

```text
Core0.OgForMutParam.g -> Core0.OgForMutParam.g
Core0.OgForMutParam.ifc -> Core0.OgForMutParam.ifc
Core0.OgForMutParam.own -> Core0.OgForMutParam.own
Core0.OgForMutParam.ph -> Core0.OgForMutParam.ph
Core0.OgForMutParam.evidence -> Core0.OgForMutParam.evidence
Core0.OgForMutParam.main_rows -> Core0.OgForMutParam.main_rows
Core0.OgForMutParam.start -> Core0.OgForMutParam.start
Core0.OgForMutParam.result -> Core0.OgForMutParam.result
Core0.OgForMutParam.after -> Core0.OgForMutParam.after
Core0.OgForMutParam.verdict -> Core0.OgForMutParam.verdict
```

### `Core0.OgForMutParamBad` (10)

```text
Core0.OgForMutParamBad.g -> Core0.OgForMutParamBad.g
Core0.OgForMutParamBad.ifc -> Core0.OgForMutParamBad.ifc
Core0.OgForMutParamBad.own -> Core0.OgForMutParamBad.own
Core0.OgForMutParamBad.ph -> Core0.OgForMutParamBad.ph
Core0.OgForMutParamBad.evidence -> Core0.OgForMutParamBad.evidence
Core0.OgForMutParamBad.main_rows -> Core0.OgForMutParamBad.main_rows
Core0.OgForMutParamBad.start -> Core0.OgForMutParamBad.start
Core0.OgForMutParamBad.result -> Core0.OgForMutParamBad.result
Core0.OgForMutParamBad.after -> Core0.OgForMutParamBad.after
Core0.OgForMutParamBad.verdict -> Core0.OgForMutParamBad.verdict
```

### `Core0.OgForTemp` (10)

```text
Core0.OgForTemp.g -> Core0.OgForTemp.g
Core0.OgForTemp.ifc -> Core0.OgForTemp.ifc
Core0.OgForTemp.own -> Core0.OgForTemp.own
Core0.OgForTemp.ph -> Core0.OgForTemp.ph
Core0.OgForTemp.evidence -> Core0.OgForTemp.evidence
Core0.OgForTemp.main_rows -> Core0.OgForTemp.main_rows
Core0.OgForTemp.start -> Core0.OgForTemp.start
Core0.OgForTemp.result -> Core0.OgForTemp.result
Core0.OgForTemp.after -> Core0.OgForTemp.after
Core0.OgForTemp.verdict -> Core0.OgForTemp.verdict
```

### `Core0.OgForTempBad` (10)

```text
Core0.OgForTempBad.g -> Core0.OgForTempBad.g
Core0.OgForTempBad.ifc -> Core0.OgForTempBad.ifc
Core0.OgForTempBad.own -> Core0.OgForTempBad.own
Core0.OgForTempBad.ph -> Core0.OgForTempBad.ph
Core0.OgForTempBad.evidence -> Core0.OgForTempBad.evidence
Core0.OgForTempBad.main_rows -> Core0.OgForTempBad.main_rows
Core0.OgForTempBad.start -> Core0.OgForTempBad.start
Core0.OgForTempBad.result -> Core0.OgForTempBad.result
Core0.OgForTempBad.after -> Core0.OgForTempBad.after
Core0.OgForTempBad.verdict -> Core0.OgForTempBad.verdict
```

### `Core0.OgForeign` (10)

```text
Core0.OgForeign.g -> Core0.OgForeign.g
Core0.OgForeign.ifc -> Core0.OgForeign.ifc
Core0.OgForeign.own -> Core0.OgForeign.own
Core0.OgForeign.ph -> Core0.OgForeign.ph
Core0.OgForeign.evidence -> Core0.OgForeign.evidence
Core0.OgForeign.main_rows -> Core0.OgForeign.main_rows
Core0.OgForeign.start -> Core0.OgForeign.start
Core0.OgForeign.result -> Core0.OgForeign.result
Core0.OgForeign.after -> Core0.OgForeign.after
Core0.OgForeign.verdict -> Core0.OgForeign.verdict
```

### `Core0.OgForeignBad` (10)

```text
Core0.OgForeignBad.g -> Core0.OgForeignBad.g
Core0.OgForeignBad.ifc -> Core0.OgForeignBad.ifc
Core0.OgForeignBad.own -> Core0.OgForeignBad.own
Core0.OgForeignBad.ph -> Core0.OgForeignBad.ph
Core0.OgForeignBad.evidence -> Core0.OgForeignBad.evidence
Core0.OgForeignBad.main_rows -> Core0.OgForeignBad.main_rows
Core0.OgForeignBad.start -> Core0.OgForeignBad.start
Core0.OgForeignBad.result -> Core0.OgForeignBad.result
Core0.OgForeignBad.after -> Core0.OgForeignBad.after
Core0.OgForeignBad.verdict -> Core0.OgForeignBad.verdict
```

### `Core0.OgFormatCallBad` (10)

```text
Core0.OgFormatCallBad.g -> Core0.OgFormatCallBad.g
Core0.OgFormatCallBad.ifc -> Core0.OgFormatCallBad.ifc
Core0.OgFormatCallBad.own -> Core0.OgFormatCallBad.own
Core0.OgFormatCallBad.ph -> Core0.OgFormatCallBad.ph
Core0.OgFormatCallBad.evidence -> Core0.OgFormatCallBad.evidence
Core0.OgFormatCallBad.main_rows -> Core0.OgFormatCallBad.main_rows
Core0.OgFormatCallBad.start -> Core0.OgFormatCallBad.start
Core0.OgFormatCallBad.result -> Core0.OgFormatCallBad.result
Core0.OgFormatCallBad.after -> Core0.OgFormatCallBad.after
Core0.OgFormatCallBad.verdict -> Core0.OgFormatCallBad.verdict
```

### `Core0.OgFormatHoldBad` (10)

```text
Core0.OgFormatHoldBad.g -> Core0.OgFormatHoldBad.g
Core0.OgFormatHoldBad.ifc -> Core0.OgFormatHoldBad.ifc
Core0.OgFormatHoldBad.own -> Core0.OgFormatHoldBad.own
Core0.OgFormatHoldBad.ph -> Core0.OgFormatHoldBad.ph
Core0.OgFormatHoldBad.evidence -> Core0.OgFormatHoldBad.evidence
Core0.OgFormatHoldBad.main_rows -> Core0.OgFormatHoldBad.main_rows
Core0.OgFormatHoldBad.start -> Core0.OgFormatHoldBad.start
Core0.OgFormatHoldBad.result -> Core0.OgFormatHoldBad.result
Core0.OgFormatHoldBad.after -> Core0.OgFormatHoldBad.after
Core0.OgFormatHoldBad.verdict -> Core0.OgFormatHoldBad.verdict
```

### `Core0.OgFormatTemp` (10)

```text
Core0.OgFormatTemp.g -> Core0.OgFormatTemp.g
Core0.OgFormatTemp.ifc -> Core0.OgFormatTemp.ifc
Core0.OgFormatTemp.own -> Core0.OgFormatTemp.own
Core0.OgFormatTemp.ph -> Core0.OgFormatTemp.ph
Core0.OgFormatTemp.evidence -> Core0.OgFormatTemp.evidence
Core0.OgFormatTemp.main_rows -> Core0.OgFormatTemp.main_rows
Core0.OgFormatTemp.start -> Core0.OgFormatTemp.start
Core0.OgFormatTemp.result -> Core0.OgFormatTemp.result
Core0.OgFormatTemp.after -> Core0.OgFormatTemp.after
Core0.OgFormatTemp.verdict -> Core0.OgFormatTemp.verdict
```

### `Core0.OgFormatTempBad` (10)

```text
Core0.OgFormatTempBad.g -> Core0.OgFormatTempBad.g
Core0.OgFormatTempBad.ifc -> Core0.OgFormatTempBad.ifc
Core0.OgFormatTempBad.own -> Core0.OgFormatTempBad.own
Core0.OgFormatTempBad.ph -> Core0.OgFormatTempBad.ph
Core0.OgFormatTempBad.evidence -> Core0.OgFormatTempBad.evidence
Core0.OgFormatTempBad.main_rows -> Core0.OgFormatTempBad.main_rows
Core0.OgFormatTempBad.start -> Core0.OgFormatTempBad.start
Core0.OgFormatTempBad.result -> Core0.OgFormatTempBad.result
Core0.OgFormatTempBad.after -> Core0.OgFormatTempBad.after
Core0.OgFormatTempBad.verdict -> Core0.OgFormatTempBad.verdict
```

### `Core0.OgFormatValue` (10)

```text
Core0.OgFormatValue.g -> Core0.OgFormatValue.g
Core0.OgFormatValue.ifc -> Core0.OgFormatValue.ifc
Core0.OgFormatValue.own -> Core0.OgFormatValue.own
Core0.OgFormatValue.ph -> Core0.OgFormatValue.ph
Core0.OgFormatValue.evidence -> Core0.OgFormatValue.evidence
Core0.OgFormatValue.main_rows -> Core0.OgFormatValue.main_rows
Core0.OgFormatValue.start -> Core0.OgFormatValue.start
Core0.OgFormatValue.result -> Core0.OgFormatValue.result
Core0.OgFormatValue.after -> Core0.OgFormatValue.after
Core0.OgFormatValue.verdict -> Core0.OgFormatValue.verdict
```

### `Core0.OgFormatValueBad` (10)

```text
Core0.OgFormatValueBad.g -> Core0.OgFormatValueBad.g
Core0.OgFormatValueBad.ifc -> Core0.OgFormatValueBad.ifc
Core0.OgFormatValueBad.own -> Core0.OgFormatValueBad.own
Core0.OgFormatValueBad.ph -> Core0.OgFormatValueBad.ph
Core0.OgFormatValueBad.evidence -> Core0.OgFormatValueBad.evidence
Core0.OgFormatValueBad.main_rows -> Core0.OgFormatValueBad.main_rows
Core0.OgFormatValueBad.start -> Core0.OgFormatValueBad.start
Core0.OgFormatValueBad.result -> Core0.OgFormatValueBad.result
Core0.OgFormatValueBad.after -> Core0.OgFormatValueBad.after
Core0.OgFormatValueBad.verdict -> Core0.OgFormatValueBad.verdict
```

### `Core0.OgFrozenPush` (10)

```text
Core0.OgFrozenPush.g -> Core0.OgFrozenPush.g
Core0.OgFrozenPush.ifc -> Core0.OgFrozenPush.ifc
Core0.OgFrozenPush.own -> Core0.OgFrozenPush.own
Core0.OgFrozenPush.ph -> Core0.OgFrozenPush.ph
Core0.OgFrozenPush.evidence -> Core0.OgFrozenPush.evidence
Core0.OgFrozenPush.main_rows -> Core0.OgFrozenPush.main_rows
Core0.OgFrozenPush.start -> Core0.OgFrozenPush.start
Core0.OgFrozenPush.result -> Core0.OgFrozenPush.result
Core0.OgFrozenPush.after -> Core0.OgFrozenPush.after
Core0.OgFrozenPush.verdict -> Core0.OgFrozenPush.verdict
```

### `Core0.OgFrozenPushBad` (10)

```text
Core0.OgFrozenPushBad.g -> Core0.OgFrozenPushBad.g
Core0.OgFrozenPushBad.ifc -> Core0.OgFrozenPushBad.ifc
Core0.OgFrozenPushBad.own -> Core0.OgFrozenPushBad.own
Core0.OgFrozenPushBad.ph -> Core0.OgFrozenPushBad.ph
Core0.OgFrozenPushBad.evidence -> Core0.OgFrozenPushBad.evidence
Core0.OgFrozenPushBad.main_rows -> Core0.OgFrozenPushBad.main_rows
Core0.OgFrozenPushBad.start -> Core0.OgFrozenPushBad.start
Core0.OgFrozenPushBad.result -> Core0.OgFrozenPushBad.result
Core0.OgFrozenPushBad.after -> Core0.OgFrozenPushBad.after
Core0.OgFrozenPushBad.verdict -> Core0.OgFrozenPushBad.verdict
```

### `Core0.OgFrozenSlots` (10)

```text
Core0.OgFrozenSlots.g -> Core0.OgFrozenSlots.g
Core0.OgFrozenSlots.ifc -> Core0.OgFrozenSlots.ifc
Core0.OgFrozenSlots.own -> Core0.OgFrozenSlots.own
Core0.OgFrozenSlots.ph -> Core0.OgFrozenSlots.ph
Core0.OgFrozenSlots.evidence -> Core0.OgFrozenSlots.evidence
Core0.OgFrozenSlots.main_rows -> Core0.OgFrozenSlots.main_rows
Core0.OgFrozenSlots.start -> Core0.OgFrozenSlots.start
Core0.OgFrozenSlots.result -> Core0.OgFrozenSlots.result
Core0.OgFrozenSlots.after -> Core0.OgFrozenSlots.after
Core0.OgFrozenSlots.verdict -> Core0.OgFrozenSlots.verdict
```

### `Core0.OgFrozenView` (10)

```text
Core0.OgFrozenView.g -> Core0.OgFrozenView.g
Core0.OgFrozenView.ifc -> Core0.OgFrozenView.ifc
Core0.OgFrozenView.own -> Core0.OgFrozenView.own
Core0.OgFrozenView.ph -> Core0.OgFrozenView.ph
Core0.OgFrozenView.evidence -> Core0.OgFrozenView.evidence
Core0.OgFrozenView.main_rows -> Core0.OgFrozenView.main_rows
Core0.OgFrozenView.start -> Core0.OgFrozenView.start
Core0.OgFrozenView.result -> Core0.OgFrozenView.result
Core0.OgFrozenView.after -> Core0.OgFrozenView.after
Core0.OgFrozenView.verdict -> Core0.OgFrozenView.verdict
```

### `Core0.OgGuard` (10)

```text
Core0.OgGuard.g -> Core0.OgGuard.g
Core0.OgGuard.ifc -> Core0.OgGuard.ifc
Core0.OgGuard.own -> Core0.OgGuard.own
Core0.OgGuard.ph -> Core0.OgGuard.ph
Core0.OgGuard.evidence -> Core0.OgGuard.evidence
Core0.OgGuard.main_rows -> Core0.OgGuard.main_rows
Core0.OgGuard.start -> Core0.OgGuard.start
Core0.OgGuard.result -> Core0.OgGuard.result
Core0.OgGuard.after -> Core0.OgGuard.after
Core0.OgGuard.verdict -> Core0.OgGuard.verdict
```

### `Core0.OgGuardBad` (10)

```text
Core0.OgGuardBad.g -> Core0.OgGuardBad.g
Core0.OgGuardBad.ifc -> Core0.OgGuardBad.ifc
Core0.OgGuardBad.own -> Core0.OgGuardBad.own
Core0.OgGuardBad.ph -> Core0.OgGuardBad.ph
Core0.OgGuardBad.evidence -> Core0.OgGuardBad.evidence
Core0.OgGuardBad.main_rows -> Core0.OgGuardBad.main_rows
Core0.OgGuardBad.start -> Core0.OgGuardBad.start
Core0.OgGuardBad.result -> Core0.OgGuardBad.result
Core0.OgGuardBad.after -> Core0.OgGuardBad.after
Core0.OgGuardBad.verdict -> Core0.OgGuardBad.verdict
```

### `Core0.OgGuardIndexBad` (10)

```text
Core0.OgGuardIndexBad.g -> Core0.OgGuardIndexBad.g
Core0.OgGuardIndexBad.ifc -> Core0.OgGuardIndexBad.ifc
Core0.OgGuardIndexBad.own -> Core0.OgGuardIndexBad.own
Core0.OgGuardIndexBad.ph -> Core0.OgGuardIndexBad.ph
Core0.OgGuardIndexBad.evidence -> Core0.OgGuardIndexBad.evidence
Core0.OgGuardIndexBad.main_rows -> Core0.OgGuardIndexBad.main_rows
Core0.OgGuardIndexBad.start -> Core0.OgGuardIndexBad.start
Core0.OgGuardIndexBad.result -> Core0.OgGuardIndexBad.result
Core0.OgGuardIndexBad.after -> Core0.OgGuardIndexBad.after
Core0.OgGuardIndexBad.verdict -> Core0.OgGuardIndexBad.verdict
```

### `Core0.OgGuardLiveBad` (10)

```text
Core0.OgGuardLiveBad.g -> Core0.OgGuardLiveBad.g
Core0.OgGuardLiveBad.ifc -> Core0.OgGuardLiveBad.ifc
Core0.OgGuardLiveBad.own -> Core0.OgGuardLiveBad.own
Core0.OgGuardLiveBad.ph -> Core0.OgGuardLiveBad.ph
Core0.OgGuardLiveBad.evidence -> Core0.OgGuardLiveBad.evidence
Core0.OgGuardLiveBad.main_rows -> Core0.OgGuardLiveBad.main_rows
Core0.OgGuardLiveBad.start -> Core0.OgGuardLiveBad.start
Core0.OgGuardLiveBad.result -> Core0.OgGuardLiveBad.result
Core0.OgGuardLiveBad.after -> Core0.OgGuardLiveBad.after
Core0.OgGuardLiveBad.verdict -> Core0.OgGuardLiveBad.verdict
```

### `Core0.OgGuardMoveBad` (10)

```text
Core0.OgGuardMoveBad.g -> Core0.OgGuardMoveBad.g
Core0.OgGuardMoveBad.ifc -> Core0.OgGuardMoveBad.ifc
Core0.OgGuardMoveBad.own -> Core0.OgGuardMoveBad.own
Core0.OgGuardMoveBad.ph -> Core0.OgGuardMoveBad.ph
Core0.OgGuardMoveBad.evidence -> Core0.OgGuardMoveBad.evidence
Core0.OgGuardMoveBad.main_rows -> Core0.OgGuardMoveBad.main_rows
Core0.OgGuardMoveBad.start -> Core0.OgGuardMoveBad.start
Core0.OgGuardMoveBad.result -> Core0.OgGuardMoveBad.result
Core0.OgGuardMoveBad.after -> Core0.OgGuardMoveBad.after
Core0.OgGuardMoveBad.verdict -> Core0.OgGuardMoveBad.verdict
```

### `Core0.OgGuardSelfBad` (10)

```text
Core0.OgGuardSelfBad.g -> Core0.OgGuardSelfBad.g
Core0.OgGuardSelfBad.ifc -> Core0.OgGuardSelfBad.ifc
Core0.OgGuardSelfBad.own -> Core0.OgGuardSelfBad.own
Core0.OgGuardSelfBad.ph -> Core0.OgGuardSelfBad.ph
Core0.OgGuardSelfBad.evidence -> Core0.OgGuardSelfBad.evidence
Core0.OgGuardSelfBad.main_rows -> Core0.OgGuardSelfBad.main_rows
Core0.OgGuardSelfBad.start -> Core0.OgGuardSelfBad.start
Core0.OgGuardSelfBad.result -> Core0.OgGuardSelfBad.result
Core0.OgGuardSelfBad.after -> Core0.OgGuardSelfBad.after
Core0.OgGuardSelfBad.verdict -> Core0.OgGuardSelfBad.verdict
```

### `Core0.OgHeadLend` (10)

```text
Core0.OgHeadLend.g -> Core0.OgHeadLend.g
Core0.OgHeadLend.ifc -> Core0.OgHeadLend.ifc
Core0.OgHeadLend.own -> Core0.OgHeadLend.own
Core0.OgHeadLend.ph -> Core0.OgHeadLend.ph
Core0.OgHeadLend.evidence -> Core0.OgHeadLend.evidence
Core0.OgHeadLend.main_rows -> Core0.OgHeadLend.main_rows
Core0.OgHeadLend.start -> Core0.OgHeadLend.start
Core0.OgHeadLend.result -> Core0.OgHeadLend.result
Core0.OgHeadLend.after -> Core0.OgHeadLend.after
Core0.OgHeadLend.verdict -> Core0.OgHeadLend.verdict
```

### `Core0.OgHeadLendBad` (10)

```text
Core0.OgHeadLendBad.g -> Core0.OgHeadLendBad.g
Core0.OgHeadLendBad.ifc -> Core0.OgHeadLendBad.ifc
Core0.OgHeadLendBad.own -> Core0.OgHeadLendBad.own
Core0.OgHeadLendBad.ph -> Core0.OgHeadLendBad.ph
Core0.OgHeadLendBad.evidence -> Core0.OgHeadLendBad.evidence
Core0.OgHeadLendBad.main_rows -> Core0.OgHeadLendBad.main_rows
Core0.OgHeadLendBad.start -> Core0.OgHeadLendBad.start
Core0.OgHeadLendBad.result -> Core0.OgHeadLendBad.result
Core0.OgHeadLendBad.after -> Core0.OgHeadLendBad.after
Core0.OgHeadLendBad.verdict -> Core0.OgHeadLendBad.verdict
```

### `Core0.OgHeldViaBad` (10)

```text
Core0.OgHeldViaBad.g -> Core0.OgHeldViaBad.g
Core0.OgHeldViaBad.ifc -> Core0.OgHeldViaBad.ifc
Core0.OgHeldViaBad.own -> Core0.OgHeldViaBad.own
Core0.OgHeldViaBad.ph -> Core0.OgHeldViaBad.ph
Core0.OgHeldViaBad.evidence -> Core0.OgHeldViaBad.evidence
Core0.OgHeldViaBad.main_rows -> Core0.OgHeldViaBad.main_rows
Core0.OgHeldViaBad.start -> Core0.OgHeldViaBad.start
Core0.OgHeldViaBad.result -> Core0.OgHeldViaBad.result
Core0.OgHeldViaBad.after -> Core0.OgHeldViaBad.after
Core0.OgHeldViaBad.verdict -> Core0.OgHeldViaBad.verdict
```

### `Core0.OgHoist` (10)

```text
Core0.OgHoist.g -> Core0.OgHoist.g
Core0.OgHoist.ifc -> Core0.OgHoist.ifc
Core0.OgHoist.own -> Core0.OgHoist.own
Core0.OgHoist.ph -> Core0.OgHoist.ph
Core0.OgHoist.evidence -> Core0.OgHoist.evidence
Core0.OgHoist.main_rows -> Core0.OgHoist.main_rows
Core0.OgHoist.start -> Core0.OgHoist.start
Core0.OgHoist.result -> Core0.OgHoist.result
Core0.OgHoist.after -> Core0.OgHoist.after
Core0.OgHoist.verdict -> Core0.OgHoist.verdict
```

### `Core0.OgHoistBad` (10)

```text
Core0.OgHoistBad.g -> Core0.OgHoistBad.g
Core0.OgHoistBad.ifc -> Core0.OgHoistBad.ifc
Core0.OgHoistBad.own -> Core0.OgHoistBad.own
Core0.OgHoistBad.ph -> Core0.OgHoistBad.ph
Core0.OgHoistBad.evidence -> Core0.OgHoistBad.evidence
Core0.OgHoistBad.main_rows -> Core0.OgHoistBad.main_rows
Core0.OgHoistBad.start -> Core0.OgHoistBad.start
Core0.OgHoistBad.result -> Core0.OgHoistBad.result
Core0.OgHoistBad.after -> Core0.OgHoistBad.after
Core0.OgHoistBad.verdict -> Core0.OgHoistBad.verdict
```

### `Core0.OgHoistBranch` (10)

```text
Core0.OgHoistBranch.g -> Core0.OgHoistBranch.g
Core0.OgHoistBranch.ifc -> Core0.OgHoistBranch.ifc
Core0.OgHoistBranch.own -> Core0.OgHoistBranch.own
Core0.OgHoistBranch.ph -> Core0.OgHoistBranch.ph
Core0.OgHoistBranch.evidence -> Core0.OgHoistBranch.evidence
Core0.OgHoistBranch.main_rows -> Core0.OgHoistBranch.main_rows
Core0.OgHoistBranch.start -> Core0.OgHoistBranch.start
Core0.OgHoistBranch.result -> Core0.OgHoistBranch.result
Core0.OgHoistBranch.after -> Core0.OgHoistBranch.after
Core0.OgHoistBranch.verdict -> Core0.OgHoistBranch.verdict
```

### `Core0.OgHoistBranchBad` (10)

```text
Core0.OgHoistBranchBad.g -> Core0.OgHoistBranchBad.g
Core0.OgHoistBranchBad.ifc -> Core0.OgHoistBranchBad.ifc
Core0.OgHoistBranchBad.own -> Core0.OgHoistBranchBad.own
Core0.OgHoistBranchBad.ph -> Core0.OgHoistBranchBad.ph
Core0.OgHoistBranchBad.evidence -> Core0.OgHoistBranchBad.evidence
Core0.OgHoistBranchBad.main_rows -> Core0.OgHoistBranchBad.main_rows
Core0.OgHoistBranchBad.start -> Core0.OgHoistBranchBad.start
Core0.OgHoistBranchBad.result -> Core0.OgHoistBranchBad.result
Core0.OgHoistBranchBad.after -> Core0.OgHoistBranchBad.after
Core0.OgHoistBranchBad.verdict -> Core0.OgHoistBranchBad.verdict
```

### `Core0.OgHoistLogicBad` (10)

```text
Core0.OgHoistLogicBad.g -> Core0.OgHoistLogicBad.g
Core0.OgHoistLogicBad.ifc -> Core0.OgHoistLogicBad.ifc
Core0.OgHoistLogicBad.own -> Core0.OgHoistLogicBad.own
Core0.OgHoistLogicBad.ph -> Core0.OgHoistLogicBad.ph
Core0.OgHoistLogicBad.evidence -> Core0.OgHoistLogicBad.evidence
Core0.OgHoistLogicBad.main_rows -> Core0.OgHoistLogicBad.main_rows
Core0.OgHoistLogicBad.start -> Core0.OgHoistLogicBad.start
Core0.OgHoistLogicBad.result -> Core0.OgHoistLogicBad.result
Core0.OgHoistLogicBad.after -> Core0.OgHoistLogicBad.after
Core0.OgHoistLogicBad.verdict -> Core0.OgHoistLogicBad.verdict
```

### `Core0.OgHoldParams` (10)

```text
Core0.OgHoldParams.g -> Core0.OgHoldParams.g
Core0.OgHoldParams.ifc -> Core0.OgHoldParams.ifc
Core0.OgHoldParams.own -> Core0.OgHoldParams.own
Core0.OgHoldParams.ph -> Core0.OgHoldParams.ph
Core0.OgHoldParams.evidence -> Core0.OgHoldParams.evidence
Core0.OgHoldParams.main_rows -> Core0.OgHoldParams.main_rows
Core0.OgHoldParams.start -> Core0.OgHoldParams.start
Core0.OgHoldParams.result -> Core0.OgHoldParams.result
Core0.OgHoldParams.after -> Core0.OgHoldParams.after
Core0.OgHoldParams.verdict -> Core0.OgHoldParams.verdict
```

### `Core0.OgHoldParamsBad` (10)

```text
Core0.OgHoldParamsBad.g -> Core0.OgHoldParamsBad.g
Core0.OgHoldParamsBad.ifc -> Core0.OgHoldParamsBad.ifc
Core0.OgHoldParamsBad.own -> Core0.OgHoldParamsBad.own
Core0.OgHoldParamsBad.ph -> Core0.OgHoldParamsBad.ph
Core0.OgHoldParamsBad.evidence -> Core0.OgHoldParamsBad.evidence
Core0.OgHoldParamsBad.main_rows -> Core0.OgHoldParamsBad.main_rows
Core0.OgHoldParamsBad.start -> Core0.OgHoldParamsBad.start
Core0.OgHoldParamsBad.result -> Core0.OgHoldParamsBad.result
Core0.OgHoldParamsBad.after -> Core0.OgHoldParamsBad.after
Core0.OgHoldParamsBad.verdict -> Core0.OgHoldParamsBad.verdict
```

### `Core0.OgIfBranch` (10)

```text
Core0.OgIfBranch.g -> Core0.OgIfBranch.g
Core0.OgIfBranch.ifc -> Core0.OgIfBranch.ifc
Core0.OgIfBranch.own -> Core0.OgIfBranch.own
Core0.OgIfBranch.ph -> Core0.OgIfBranch.ph
Core0.OgIfBranch.evidence -> Core0.OgIfBranch.evidence
Core0.OgIfBranch.main_rows -> Core0.OgIfBranch.main_rows
Core0.OgIfBranch.start -> Core0.OgIfBranch.start
Core0.OgIfBranch.result -> Core0.OgIfBranch.result
Core0.OgIfBranch.after -> Core0.OgIfBranch.after
Core0.OgIfBranch.verdict -> Core0.OgIfBranch.verdict
```

### `Core0.OgIfBranchBad` (10)

```text
Core0.OgIfBranchBad.g -> Core0.OgIfBranchBad.g
Core0.OgIfBranchBad.ifc -> Core0.OgIfBranchBad.ifc
Core0.OgIfBranchBad.own -> Core0.OgIfBranchBad.own
Core0.OgIfBranchBad.ph -> Core0.OgIfBranchBad.ph
Core0.OgIfBranchBad.evidence -> Core0.OgIfBranchBad.evidence
Core0.OgIfBranchBad.main_rows -> Core0.OgIfBranchBad.main_rows
Core0.OgIfBranchBad.start -> Core0.OgIfBranchBad.start
Core0.OgIfBranchBad.result -> Core0.OgIfBranchBad.result
Core0.OgIfBranchBad.after -> Core0.OgIfBranchBad.after
Core0.OgIfBranchBad.verdict -> Core0.OgIfBranchBad.verdict
```

### `Core0.OgIfKeepBad` (10)

```text
Core0.OgIfKeepBad.g -> Core0.OgIfKeepBad.g
Core0.OgIfKeepBad.ifc -> Core0.OgIfKeepBad.ifc
Core0.OgIfKeepBad.own -> Core0.OgIfKeepBad.own
Core0.OgIfKeepBad.ph -> Core0.OgIfKeepBad.ph
Core0.OgIfKeepBad.evidence -> Core0.OgIfKeepBad.evidence
Core0.OgIfKeepBad.main_rows -> Core0.OgIfKeepBad.main_rows
Core0.OgIfKeepBad.start -> Core0.OgIfKeepBad.start
Core0.OgIfKeepBad.result -> Core0.OgIfKeepBad.result
Core0.OgIfKeepBad.after -> Core0.OgIfKeepBad.after
Core0.OgIfKeepBad.verdict -> Core0.OgIfKeepBad.verdict
```

### `Core0.OgInstance` (10)

```text
Core0.OgInstance.g -> Core0.OgInstance.g
Core0.OgInstance.ifc -> Core0.OgInstance.ifc
Core0.OgInstance.own -> Core0.OgInstance.own
Core0.OgInstance.ph -> Core0.OgInstance.ph
Core0.OgInstance.evidence -> Core0.OgInstance.evidence
Core0.OgInstance.main_rows -> Core0.OgInstance.main_rows
Core0.OgInstance.start -> Core0.OgInstance.start
Core0.OgInstance.result -> Core0.OgInstance.result
Core0.OgInstance.after -> Core0.OgInstance.after
Core0.OgInstance.verdict -> Core0.OgInstance.verdict
```

### `Core0.OgInstanceBad` (10)

```text
Core0.OgInstanceBad.g -> Core0.OgInstanceBad.g
Core0.OgInstanceBad.ifc -> Core0.OgInstanceBad.ifc
Core0.OgInstanceBad.own -> Core0.OgInstanceBad.own
Core0.OgInstanceBad.ph -> Core0.OgInstanceBad.ph
Core0.OgInstanceBad.evidence -> Core0.OgInstanceBad.evidence
Core0.OgInstanceBad.main_rows -> Core0.OgInstanceBad.main_rows
Core0.OgInstanceBad.start -> Core0.OgInstanceBad.start
Core0.OgInstanceBad.result -> Core0.OgInstanceBad.result
Core0.OgInstanceBad.after -> Core0.OgInstanceBad.after
Core0.OgInstanceBad.verdict -> Core0.OgInstanceBad.verdict
```

### `Core0.OgIsChain` (10)

```text
Core0.OgIsChain.g -> Core0.OgIsChain.g
Core0.OgIsChain.ifc -> Core0.OgIsChain.ifc
Core0.OgIsChain.own -> Core0.OgIsChain.own
Core0.OgIsChain.ph -> Core0.OgIsChain.ph
Core0.OgIsChain.evidence -> Core0.OgIsChain.evidence
Core0.OgIsChain.main_rows -> Core0.OgIsChain.main_rows
Core0.OgIsChain.start -> Core0.OgIsChain.start
Core0.OgIsChain.result -> Core0.OgIsChain.result
Core0.OgIsChain.after -> Core0.OgIsChain.after
Core0.OgIsChain.verdict -> Core0.OgIsChain.verdict
```

### `Core0.OgIsChainBad` (10)

```text
Core0.OgIsChainBad.g -> Core0.OgIsChainBad.g
Core0.OgIsChainBad.ifc -> Core0.OgIsChainBad.ifc
Core0.OgIsChainBad.own -> Core0.OgIsChainBad.own
Core0.OgIsChainBad.ph -> Core0.OgIsChainBad.ph
Core0.OgIsChainBad.evidence -> Core0.OgIsChainBad.evidence
Core0.OgIsChainBad.main_rows -> Core0.OgIsChainBad.main_rows
Core0.OgIsChainBad.start -> Core0.OgIsChainBad.start
Core0.OgIsChainBad.result -> Core0.OgIsChainBad.result
Core0.OgIsChainBad.after -> Core0.OgIsChainBad.after
Core0.OgIsChainBad.verdict -> Core0.OgIsChainBad.verdict
```

### `Core0.OgLiteralTemp` (10)

```text
Core0.OgLiteralTemp.g -> Core0.OgLiteralTemp.g
Core0.OgLiteralTemp.ifc -> Core0.OgLiteralTemp.ifc
Core0.OgLiteralTemp.own -> Core0.OgLiteralTemp.own
Core0.OgLiteralTemp.ph -> Core0.OgLiteralTemp.ph
Core0.OgLiteralTemp.evidence -> Core0.OgLiteralTemp.evidence
Core0.OgLiteralTemp.main_rows -> Core0.OgLiteralTemp.main_rows
Core0.OgLiteralTemp.start -> Core0.OgLiteralTemp.start
Core0.OgLiteralTemp.result -> Core0.OgLiteralTemp.result
Core0.OgLiteralTemp.after -> Core0.OgLiteralTemp.after
Core0.OgLiteralTemp.verdict -> Core0.OgLiteralTemp.verdict
```

### `Core0.OgLiteralTempBad` (10)

```text
Core0.OgLiteralTempBad.g -> Core0.OgLiteralTempBad.g
Core0.OgLiteralTempBad.ifc -> Core0.OgLiteralTempBad.ifc
Core0.OgLiteralTempBad.own -> Core0.OgLiteralTempBad.own
Core0.OgLiteralTempBad.ph -> Core0.OgLiteralTempBad.ph
Core0.OgLiteralTempBad.evidence -> Core0.OgLiteralTempBad.evidence
Core0.OgLiteralTempBad.main_rows -> Core0.OgLiteralTempBad.main_rows
Core0.OgLiteralTempBad.start -> Core0.OgLiteralTempBad.start
Core0.OgLiteralTempBad.result -> Core0.OgLiteralTempBad.result
Core0.OgLiteralTempBad.after -> Core0.OgLiteralTempBad.after
Core0.OgLiteralTempBad.verdict -> Core0.OgLiteralTempBad.verdict
```

### `Core0.OgLogic` (10)

```text
Core0.OgLogic.g -> Core0.OgLogic.g
Core0.OgLogic.ifc -> Core0.OgLogic.ifc
Core0.OgLogic.own -> Core0.OgLogic.own
Core0.OgLogic.ph -> Core0.OgLogic.ph
Core0.OgLogic.evidence -> Core0.OgLogic.evidence
Core0.OgLogic.main_rows -> Core0.OgLogic.main_rows
Core0.OgLogic.start -> Core0.OgLogic.start
Core0.OgLogic.result -> Core0.OgLogic.result
Core0.OgLogic.after -> Core0.OgLogic.after
Core0.OgLogic.verdict -> Core0.OgLogic.verdict
```

### `Core0.OgLogicBad` (10)

```text
Core0.OgLogicBad.g -> Core0.OgLogicBad.g
Core0.OgLogicBad.ifc -> Core0.OgLogicBad.ifc
Core0.OgLogicBad.own -> Core0.OgLogicBad.own
Core0.OgLogicBad.ph -> Core0.OgLogicBad.ph
Core0.OgLogicBad.evidence -> Core0.OgLogicBad.evidence
Core0.OgLogicBad.main_rows -> Core0.OgLogicBad.main_rows
Core0.OgLogicBad.start -> Core0.OgLogicBad.start
Core0.OgLogicBad.result -> Core0.OgLogicBad.result
Core0.OgLogicBad.after -> Core0.OgLogicBad.after
Core0.OgLogicBad.verdict -> Core0.OgLogicBad.verdict
```

### `Core0.OgLogicCalls` (10)

```text
Core0.OgLogicCalls.g -> Core0.OgLogicCalls.g
Core0.OgLogicCalls.ifc -> Core0.OgLogicCalls.ifc
Core0.OgLogicCalls.own -> Core0.OgLogicCalls.own
Core0.OgLogicCalls.ph -> Core0.OgLogicCalls.ph
Core0.OgLogicCalls.evidence -> Core0.OgLogicCalls.evidence
Core0.OgLogicCalls.main_rows -> Core0.OgLogicCalls.main_rows
Core0.OgLogicCalls.start -> Core0.OgLogicCalls.start
Core0.OgLogicCalls.result -> Core0.OgLogicCalls.result
Core0.OgLogicCalls.after -> Core0.OgLogicCalls.after
Core0.OgLogicCalls.verdict -> Core0.OgLogicCalls.verdict
```

### `Core0.OgLoopBreak` (10)

```text
Core0.OgLoopBreak.g -> Core0.OgLoopBreak.g
Core0.OgLoopBreak.ifc -> Core0.OgLoopBreak.ifc
Core0.OgLoopBreak.own -> Core0.OgLoopBreak.own
Core0.OgLoopBreak.ph -> Core0.OgLoopBreak.ph
Core0.OgLoopBreak.evidence -> Core0.OgLoopBreak.evidence
Core0.OgLoopBreak.main_rows -> Core0.OgLoopBreak.main_rows
Core0.OgLoopBreak.start -> Core0.OgLoopBreak.start
Core0.OgLoopBreak.result -> Core0.OgLoopBreak.result
Core0.OgLoopBreak.after -> Core0.OgLoopBreak.after
Core0.OgLoopBreak.verdict -> Core0.OgLoopBreak.verdict
```

### `Core0.OgMatchMove` (10)

```text
Core0.OgMatchMove.g -> Core0.OgMatchMove.g
Core0.OgMatchMove.ifc -> Core0.OgMatchMove.ifc
Core0.OgMatchMove.own -> Core0.OgMatchMove.own
Core0.OgMatchMove.ph -> Core0.OgMatchMove.ph
Core0.OgMatchMove.evidence -> Core0.OgMatchMove.evidence
Core0.OgMatchMove.main_rows -> Core0.OgMatchMove.main_rows
Core0.OgMatchMove.start -> Core0.OgMatchMove.start
Core0.OgMatchMove.result -> Core0.OgMatchMove.result
Core0.OgMatchMove.after -> Core0.OgMatchMove.after
Core0.OgMatchMove.verdict -> Core0.OgMatchMove.verdict
```

### `Core0.OgMatchText` (10)

```text
Core0.OgMatchText.g -> Core0.OgMatchText.g
Core0.OgMatchText.ifc -> Core0.OgMatchText.ifc
Core0.OgMatchText.own -> Core0.OgMatchText.own
Core0.OgMatchText.ph -> Core0.OgMatchText.ph
Core0.OgMatchText.evidence -> Core0.OgMatchText.evidence
Core0.OgMatchText.main_rows -> Core0.OgMatchText.main_rows
Core0.OgMatchText.start -> Core0.OgMatchText.start
Core0.OgMatchText.result -> Core0.OgMatchText.result
Core0.OgMatchText.after -> Core0.OgMatchText.after
Core0.OgMatchText.verdict -> Core0.OgMatchText.verdict
```

### `Core0.OgMatchTextBad` (10)

```text
Core0.OgMatchTextBad.g -> Core0.OgMatchTextBad.g
Core0.OgMatchTextBad.ifc -> Core0.OgMatchTextBad.ifc
Core0.OgMatchTextBad.own -> Core0.OgMatchTextBad.own
Core0.OgMatchTextBad.ph -> Core0.OgMatchTextBad.ph
Core0.OgMatchTextBad.evidence -> Core0.OgMatchTextBad.evidence
Core0.OgMatchTextBad.main_rows -> Core0.OgMatchTextBad.main_rows
Core0.OgMatchTextBad.start -> Core0.OgMatchTextBad.start
Core0.OgMatchTextBad.result -> Core0.OgMatchTextBad.result
Core0.OgMatchTextBad.after -> Core0.OgMatchTextBad.after
Core0.OgMatchTextBad.verdict -> Core0.OgMatchTextBad.verdict
```

### `Core0.OgMatchViewBad` (10)

```text
Core0.OgMatchViewBad.g -> Core0.OgMatchViewBad.g
Core0.OgMatchViewBad.ifc -> Core0.OgMatchViewBad.ifc
Core0.OgMatchViewBad.own -> Core0.OgMatchViewBad.own
Core0.OgMatchViewBad.ph -> Core0.OgMatchViewBad.ph
Core0.OgMatchViewBad.evidence -> Core0.OgMatchViewBad.evidence
Core0.OgMatchViewBad.main_rows -> Core0.OgMatchViewBad.main_rows
Core0.OgMatchViewBad.start -> Core0.OgMatchViewBad.start
Core0.OgMatchViewBad.result -> Core0.OgMatchViewBad.result
Core0.OgMatchViewBad.after -> Core0.OgMatchViewBad.after
Core0.OgMatchViewBad.verdict -> Core0.OgMatchViewBad.verdict
```

### `Core0.OgMethodView` (10)

```text
Core0.OgMethodView.g -> Core0.OgMethodView.g
Core0.OgMethodView.ifc -> Core0.OgMethodView.ifc
Core0.OgMethodView.own -> Core0.OgMethodView.own
Core0.OgMethodView.ph -> Core0.OgMethodView.ph
Core0.OgMethodView.evidence -> Core0.OgMethodView.evidence
Core0.OgMethodView.main_rows -> Core0.OgMethodView.main_rows
Core0.OgMethodView.start -> Core0.OgMethodView.start
Core0.OgMethodView.result -> Core0.OgMethodView.result
Core0.OgMethodView.after -> Core0.OgMethodView.after
Core0.OgMethodView.verdict -> Core0.OgMethodView.verdict
```

### `Core0.OgNestedPat` (10)

```text
Core0.OgNestedPat.g -> Core0.OgNestedPat.g
Core0.OgNestedPat.ifc -> Core0.OgNestedPat.ifc
Core0.OgNestedPat.own -> Core0.OgNestedPat.own
Core0.OgNestedPat.ph -> Core0.OgNestedPat.ph
Core0.OgNestedPat.evidence -> Core0.OgNestedPat.evidence
Core0.OgNestedPat.main_rows -> Core0.OgNestedPat.main_rows
Core0.OgNestedPat.start -> Core0.OgNestedPat.start
Core0.OgNestedPat.result -> Core0.OgNestedPat.result
Core0.OgNestedPat.after -> Core0.OgNestedPat.after
Core0.OgNestedPat.verdict -> Core0.OgNestedPat.verdict
```

### `Core0.OgNestedPatBad` (10)

```text
Core0.OgNestedPatBad.g -> Core0.OgNestedPatBad.g
Core0.OgNestedPatBad.ifc -> Core0.OgNestedPatBad.ifc
Core0.OgNestedPatBad.own -> Core0.OgNestedPatBad.own
Core0.OgNestedPatBad.ph -> Core0.OgNestedPatBad.ph
Core0.OgNestedPatBad.evidence -> Core0.OgNestedPatBad.evidence
Core0.OgNestedPatBad.main_rows -> Core0.OgNestedPatBad.main_rows
Core0.OgNestedPatBad.start -> Core0.OgNestedPatBad.start
Core0.OgNestedPatBad.result -> Core0.OgNestedPatBad.result
Core0.OgNestedPatBad.after -> Core0.OgNestedPatBad.after
Core0.OgNestedPatBad.verdict -> Core0.OgNestedPatBad.verdict
```

### `Core0.OgNever` (10)

```text
Core0.OgNever.g -> Core0.OgNever.g
Core0.OgNever.ifc -> Core0.OgNever.ifc
Core0.OgNever.own -> Core0.OgNever.own
Core0.OgNever.ph -> Core0.OgNever.ph
Core0.OgNever.evidence -> Core0.OgNever.evidence
Core0.OgNever.main_rows -> Core0.OgNever.main_rows
Core0.OgNever.start -> Core0.OgNever.start
Core0.OgNever.result -> Core0.OgNever.result
Core0.OgNever.after -> Core0.OgNever.after
Core0.OgNever.verdict -> Core0.OgNever.verdict
```

### `Core0.OgNeverBad` (10)

```text
Core0.OgNeverBad.g -> Core0.OgNeverBad.g
Core0.OgNeverBad.ifc -> Core0.OgNeverBad.ifc
Core0.OgNeverBad.own -> Core0.OgNeverBad.own
Core0.OgNeverBad.ph -> Core0.OgNeverBad.ph
Core0.OgNeverBad.evidence -> Core0.OgNeverBad.evidence
Core0.OgNeverBad.main_rows -> Core0.OgNeverBad.main_rows
Core0.OgNeverBad.start -> Core0.OgNeverBad.start
Core0.OgNeverBad.result -> Core0.OgNeverBad.result
Core0.OgNeverBad.after -> Core0.OgNeverBad.after
Core0.OgNeverBad.verdict -> Core0.OgNeverBad.verdict
```

### `Core0.OgOrCopy` (10)

```text
Core0.OgOrCopy.g -> Core0.OgOrCopy.g
Core0.OgOrCopy.ifc -> Core0.OgOrCopy.ifc
Core0.OgOrCopy.own -> Core0.OgOrCopy.own
Core0.OgOrCopy.ph -> Core0.OgOrCopy.ph
Core0.OgOrCopy.evidence -> Core0.OgOrCopy.evidence
Core0.OgOrCopy.main_rows -> Core0.OgOrCopy.main_rows
Core0.OgOrCopy.start -> Core0.OgOrCopy.start
Core0.OgOrCopy.result -> Core0.OgOrCopy.result
Core0.OgOrCopy.after -> Core0.OgOrCopy.after
Core0.OgOrCopy.verdict -> Core0.OgOrCopy.verdict
```

### `Core0.OgOrCopyBad` (10)

```text
Core0.OgOrCopyBad.g -> Core0.OgOrCopyBad.g
Core0.OgOrCopyBad.ifc -> Core0.OgOrCopyBad.ifc
Core0.OgOrCopyBad.own -> Core0.OgOrCopyBad.own
Core0.OgOrCopyBad.ph -> Core0.OgOrCopyBad.ph
Core0.OgOrCopyBad.evidence -> Core0.OgOrCopyBad.evidence
Core0.OgOrCopyBad.main_rows -> Core0.OgOrCopyBad.main_rows
Core0.OgOrCopyBad.start -> Core0.OgOrCopyBad.start
Core0.OgOrCopyBad.result -> Core0.OgOrCopyBad.result
Core0.OgOrCopyBad.after -> Core0.OgOrCopyBad.after
Core0.OgOrCopyBad.verdict -> Core0.OgOrCopyBad.verdict
```

### `Core0.OgOrPattern` (10)

```text
Core0.OgOrPattern.g -> Core0.OgOrPattern.g
Core0.OgOrPattern.ifc -> Core0.OgOrPattern.ifc
Core0.OgOrPattern.own -> Core0.OgOrPattern.own
Core0.OgOrPattern.ph -> Core0.OgOrPattern.ph
Core0.OgOrPattern.evidence -> Core0.OgOrPattern.evidence
Core0.OgOrPattern.main_rows -> Core0.OgOrPattern.main_rows
Core0.OgOrPattern.start -> Core0.OgOrPattern.start
Core0.OgOrPattern.result -> Core0.OgOrPattern.result
Core0.OgOrPattern.after -> Core0.OgOrPattern.after
Core0.OgOrPattern.verdict -> Core0.OgOrPattern.verdict
```

### `Core0.OgOrPatternBad` (10)

```text
Core0.OgOrPatternBad.g -> Core0.OgOrPatternBad.g
Core0.OgOrPatternBad.ifc -> Core0.OgOrPatternBad.ifc
Core0.OgOrPatternBad.own -> Core0.OgOrPatternBad.own
Core0.OgOrPatternBad.ph -> Core0.OgOrPatternBad.ph
Core0.OgOrPatternBad.evidence -> Core0.OgOrPatternBad.evidence
Core0.OgOrPatternBad.main_rows -> Core0.OgOrPatternBad.main_rows
Core0.OgOrPatternBad.start -> Core0.OgOrPatternBad.start
Core0.OgOrPatternBad.result -> Core0.OgOrPatternBad.result
Core0.OgOrPatternBad.after -> Core0.OgOrPatternBad.after
Core0.OgOrPatternBad.verdict -> Core0.OgOrPatternBad.verdict
```

### `Core0.OgOwnIndex` (10)

```text
Core0.OgOwnIndex.g -> Core0.OgOwnIndex.g
Core0.OgOwnIndex.ifc -> Core0.OgOwnIndex.ifc
Core0.OgOwnIndex.own -> Core0.OgOwnIndex.own
Core0.OgOwnIndex.ph -> Core0.OgOwnIndex.ph
Core0.OgOwnIndex.evidence -> Core0.OgOwnIndex.evidence
Core0.OgOwnIndex.main_rows -> Core0.OgOwnIndex.main_rows
Core0.OgOwnIndex.start -> Core0.OgOwnIndex.start
Core0.OgOwnIndex.result -> Core0.OgOwnIndex.result
Core0.OgOwnIndex.after -> Core0.OgOwnIndex.after
Core0.OgOwnIndex.verdict -> Core0.OgOwnIndex.verdict
```

### `Core0.OgOwnIndexBad` (10)

```text
Core0.OgOwnIndexBad.g -> Core0.OgOwnIndexBad.g
Core0.OgOwnIndexBad.ifc -> Core0.OgOwnIndexBad.ifc
Core0.OgOwnIndexBad.own -> Core0.OgOwnIndexBad.own
Core0.OgOwnIndexBad.ph -> Core0.OgOwnIndexBad.ph
Core0.OgOwnIndexBad.evidence -> Core0.OgOwnIndexBad.evidence
Core0.OgOwnIndexBad.main_rows -> Core0.OgOwnIndexBad.main_rows
Core0.OgOwnIndexBad.start -> Core0.OgOwnIndexBad.start
Core0.OgOwnIndexBad.result -> Core0.OgOwnIndexBad.result
Core0.OgOwnIndexBad.after -> Core0.OgOwnIndexBad.after
Core0.OgOwnIndexBad.verdict -> Core0.OgOwnIndexBad.verdict
```

### `Core0.OgOwnedFirst` (10)

```text
Core0.OgOwnedFirst.g -> Core0.OgOwnedFirst.g
Core0.OgOwnedFirst.ifc -> Core0.OgOwnedFirst.ifc
Core0.OgOwnedFirst.own -> Core0.OgOwnedFirst.own
Core0.OgOwnedFirst.ph -> Core0.OgOwnedFirst.ph
Core0.OgOwnedFirst.evidence -> Core0.OgOwnedFirst.evidence
Core0.OgOwnedFirst.main_rows -> Core0.OgOwnedFirst.main_rows
Core0.OgOwnedFirst.start -> Core0.OgOwnedFirst.start
Core0.OgOwnedFirst.result -> Core0.OgOwnedFirst.result
Core0.OgOwnedFirst.after -> Core0.OgOwnedFirst.after
Core0.OgOwnedFirst.verdict -> Core0.OgOwnedFirst.verdict
```

### `Core0.OgOwnedFirstBad` (10)

```text
Core0.OgOwnedFirstBad.g -> Core0.OgOwnedFirstBad.g
Core0.OgOwnedFirstBad.ifc -> Core0.OgOwnedFirstBad.ifc
Core0.OgOwnedFirstBad.own -> Core0.OgOwnedFirstBad.own
Core0.OgOwnedFirstBad.ph -> Core0.OgOwnedFirstBad.ph
Core0.OgOwnedFirstBad.evidence -> Core0.OgOwnedFirstBad.evidence
Core0.OgOwnedFirstBad.main_rows -> Core0.OgOwnedFirstBad.main_rows
Core0.OgOwnedFirstBad.start -> Core0.OgOwnedFirstBad.start
Core0.OgOwnedFirstBad.result -> Core0.OgOwnedFirstBad.result
Core0.OgOwnedFirstBad.after -> Core0.OgOwnedFirstBad.after
Core0.OgOwnedFirstBad.verdict -> Core0.OgOwnedFirstBad.verdict
```

### `Core0.OgOwnedSecondBad` (10)

```text
Core0.OgOwnedSecondBad.g -> Core0.OgOwnedSecondBad.g
Core0.OgOwnedSecondBad.ifc -> Core0.OgOwnedSecondBad.ifc
Core0.OgOwnedSecondBad.own -> Core0.OgOwnedSecondBad.own
Core0.OgOwnedSecondBad.ph -> Core0.OgOwnedSecondBad.ph
Core0.OgOwnedSecondBad.evidence -> Core0.OgOwnedSecondBad.evidence
Core0.OgOwnedSecondBad.main_rows -> Core0.OgOwnedSecondBad.main_rows
Core0.OgOwnedSecondBad.start -> Core0.OgOwnedSecondBad.start
Core0.OgOwnedSecondBad.result -> Core0.OgOwnedSecondBad.result
Core0.OgOwnedSecondBad.after -> Core0.OgOwnedSecondBad.after
Core0.OgOwnedSecondBad.verdict -> Core0.OgOwnedSecondBad.verdict
```

### `Core0.OgPairAlias` (10)

```text
Core0.OgPairAlias.g -> Core0.OgPairAlias.g
Core0.OgPairAlias.ifc -> Core0.OgPairAlias.ifc
Core0.OgPairAlias.own -> Core0.OgPairAlias.own
Core0.OgPairAlias.ph -> Core0.OgPairAlias.ph
Core0.OgPairAlias.evidence -> Core0.OgPairAlias.evidence
Core0.OgPairAlias.main_rows -> Core0.OgPairAlias.main_rows
Core0.OgPairAlias.start -> Core0.OgPairAlias.start
Core0.OgPairAlias.result -> Core0.OgPairAlias.result
Core0.OgPairAlias.after -> Core0.OgPairAlias.after
Core0.OgPairAlias.verdict -> Core0.OgPairAlias.verdict
```

### `Core0.OgPairArgument` (10)

```text
Core0.OgPairArgument.g -> Core0.OgPairArgument.g
Core0.OgPairArgument.ifc -> Core0.OgPairArgument.ifc
Core0.OgPairArgument.own -> Core0.OgPairArgument.own
Core0.OgPairArgument.ph -> Core0.OgPairArgument.ph
Core0.OgPairArgument.evidence -> Core0.OgPairArgument.evidence
Core0.OgPairArgument.main_rows -> Core0.OgPairArgument.main_rows
Core0.OgPairArgument.start -> Core0.OgPairArgument.start
Core0.OgPairArgument.result -> Core0.OgPairArgument.result
Core0.OgPairArgument.after -> Core0.OgPairArgument.after
Core0.OgPairArgument.verdict -> Core0.OgPairArgument.verdict
```

### `Core0.OgPairArgumentBad` (10)

```text
Core0.OgPairArgumentBad.g -> Core0.OgPairArgumentBad.g
Core0.OgPairArgumentBad.ifc -> Core0.OgPairArgumentBad.ifc
Core0.OgPairArgumentBad.own -> Core0.OgPairArgumentBad.own
Core0.OgPairArgumentBad.ph -> Core0.OgPairArgumentBad.ph
Core0.OgPairArgumentBad.evidence -> Core0.OgPairArgumentBad.evidence
Core0.OgPairArgumentBad.main_rows -> Core0.OgPairArgumentBad.main_rows
Core0.OgPairArgumentBad.start -> Core0.OgPairArgumentBad.start
Core0.OgPairArgumentBad.result -> Core0.OgPairArgumentBad.result
Core0.OgPairArgumentBad.after -> Core0.OgPairArgumentBad.after
Core0.OgPairArgumentBad.verdict -> Core0.OgPairArgumentBad.verdict
```

### `Core0.OgPairArgumentClosure` (10)

```text
Core0.OgPairArgumentClosure.g -> Core0.OgPairArgumentClosure.g
Core0.OgPairArgumentClosure.ifc -> Core0.OgPairArgumentClosure.ifc
Core0.OgPairArgumentClosure.own -> Core0.OgPairArgumentClosure.own
Core0.OgPairArgumentClosure.ph -> Core0.OgPairArgumentClosure.ph
Core0.OgPairArgumentClosure.evidence -> Core0.OgPairArgumentClosure.evidence
Core0.OgPairArgumentClosure.main_rows -> Core0.OgPairArgumentClosure.main_rows
Core0.OgPairArgumentClosure.start -> Core0.OgPairArgumentClosure.start
Core0.OgPairArgumentClosure.result -> Core0.OgPairArgumentClosure.result
Core0.OgPairArgumentClosure.after -> Core0.OgPairArgumentClosure.after
Core0.OgPairArgumentClosure.verdict -> Core0.OgPairArgumentClosure.verdict
```

### `Core0.OgPairArgumentClosureBad` (10)

```text
Core0.OgPairArgumentClosureBad.g -> Core0.OgPairArgumentClosureBad.g
Core0.OgPairArgumentClosureBad.ifc -> Core0.OgPairArgumentClosureBad.ifc
Core0.OgPairArgumentClosureBad.own -> Core0.OgPairArgumentClosureBad.own
Core0.OgPairArgumentClosureBad.ph -> Core0.OgPairArgumentClosureBad.ph
Core0.OgPairArgumentClosureBad.evidence -> Core0.OgPairArgumentClosureBad.evidence
Core0.OgPairArgumentClosureBad.main_rows -> Core0.OgPairArgumentClosureBad.main_rows
Core0.OgPairArgumentClosureBad.start -> Core0.OgPairArgumentClosureBad.start
Core0.OgPairArgumentClosureBad.result -> Core0.OgPairArgumentClosureBad.result
Core0.OgPairArgumentClosureBad.after -> Core0.OgPairArgumentClosureBad.after
Core0.OgPairArgumentClosureBad.verdict -> Core0.OgPairArgumentClosureBad.verdict
```

### `Core0.OgPairArgumentTake` (10)

```text
Core0.OgPairArgumentTake.g -> Core0.OgPairArgumentTake.g
Core0.OgPairArgumentTake.ifc -> Core0.OgPairArgumentTake.ifc
Core0.OgPairArgumentTake.own -> Core0.OgPairArgumentTake.own
Core0.OgPairArgumentTake.ph -> Core0.OgPairArgumentTake.ph
Core0.OgPairArgumentTake.evidence -> Core0.OgPairArgumentTake.evidence
Core0.OgPairArgumentTake.main_rows -> Core0.OgPairArgumentTake.main_rows
Core0.OgPairArgumentTake.start -> Core0.OgPairArgumentTake.start
Core0.OgPairArgumentTake.result -> Core0.OgPairArgumentTake.result
Core0.OgPairArgumentTake.after -> Core0.OgPairArgumentTake.after
Core0.OgPairArgumentTake.verdict -> Core0.OgPairArgumentTake.verdict
```

### `Core0.OgPairArgumentTakeBad` (10)

```text
Core0.OgPairArgumentTakeBad.g -> Core0.OgPairArgumentTakeBad.g
Core0.OgPairArgumentTakeBad.ifc -> Core0.OgPairArgumentTakeBad.ifc
Core0.OgPairArgumentTakeBad.own -> Core0.OgPairArgumentTakeBad.own
Core0.OgPairArgumentTakeBad.ph -> Core0.OgPairArgumentTakeBad.ph
Core0.OgPairArgumentTakeBad.evidence -> Core0.OgPairArgumentTakeBad.evidence
Core0.OgPairArgumentTakeBad.main_rows -> Core0.OgPairArgumentTakeBad.main_rows
Core0.OgPairArgumentTakeBad.start -> Core0.OgPairArgumentTakeBad.start
Core0.OgPairArgumentTakeBad.result -> Core0.OgPairArgumentTakeBad.result
Core0.OgPairArgumentTakeBad.after -> Core0.OgPairArgumentTakeBad.after
Core0.OgPairArgumentTakeBad.verdict -> Core0.OgPairArgumentTakeBad.verdict
```

### `Core0.OgPairBackEdge` (10)

```text
Core0.OgPairBackEdge.g -> Core0.OgPairBackEdge.g
Core0.OgPairBackEdge.ifc -> Core0.OgPairBackEdge.ifc
Core0.OgPairBackEdge.own -> Core0.OgPairBackEdge.own
Core0.OgPairBackEdge.ph -> Core0.OgPairBackEdge.ph
Core0.OgPairBackEdge.evidence -> Core0.OgPairBackEdge.evidence
Core0.OgPairBackEdge.main_rows -> Core0.OgPairBackEdge.main_rows
Core0.OgPairBackEdge.start -> Core0.OgPairBackEdge.start
Core0.OgPairBackEdge.result -> Core0.OgPairBackEdge.result
Core0.OgPairBackEdge.after -> Core0.OgPairBackEdge.after
Core0.OgPairBackEdge.verdict -> Core0.OgPairBackEdge.verdict
```

### `Core0.OgPairBackEdgeBad` (10)

```text
Core0.OgPairBackEdgeBad.g -> Core0.OgPairBackEdgeBad.g
Core0.OgPairBackEdgeBad.ifc -> Core0.OgPairBackEdgeBad.ifc
Core0.OgPairBackEdgeBad.own -> Core0.OgPairBackEdgeBad.own
Core0.OgPairBackEdgeBad.ph -> Core0.OgPairBackEdgeBad.ph
Core0.OgPairBackEdgeBad.evidence -> Core0.OgPairBackEdgeBad.evidence
Core0.OgPairBackEdgeBad.main_rows -> Core0.OgPairBackEdgeBad.main_rows
Core0.OgPairBackEdgeBad.start -> Core0.OgPairBackEdgeBad.start
Core0.OgPairBackEdgeBad.result -> Core0.OgPairBackEdgeBad.result
Core0.OgPairBackEdgeBad.after -> Core0.OgPairBackEdgeBad.after
Core0.OgPairBackEdgeBad.verdict -> Core0.OgPairBackEdgeBad.verdict
```

### `Core0.OgPairBranchGap` (10)

```text
Core0.OgPairBranchGap.g -> Core0.OgPairBranchGap.g
Core0.OgPairBranchGap.ifc -> Core0.OgPairBranchGap.ifc
Core0.OgPairBranchGap.own -> Core0.OgPairBranchGap.own
Core0.OgPairBranchGap.ph -> Core0.OgPairBranchGap.ph
Core0.OgPairBranchGap.evidence -> Core0.OgPairBranchGap.evidence
Core0.OgPairBranchGap.main_rows -> Core0.OgPairBranchGap.main_rows
Core0.OgPairBranchGap.start -> Core0.OgPairBranchGap.start
Core0.OgPairBranchGap.result -> Core0.OgPairBranchGap.result
Core0.OgPairBranchGap.after -> Core0.OgPairBranchGap.after
Core0.OgPairBranchGap.verdict -> Core0.OgPairBranchGap.verdict
```

### `Core0.OgPairBranchGapBad` (10)

```text
Core0.OgPairBranchGapBad.g -> Core0.OgPairBranchGapBad.g
Core0.OgPairBranchGapBad.ifc -> Core0.OgPairBranchGapBad.ifc
Core0.OgPairBranchGapBad.own -> Core0.OgPairBranchGapBad.own
Core0.OgPairBranchGapBad.ph -> Core0.OgPairBranchGapBad.ph
Core0.OgPairBranchGapBad.evidence -> Core0.OgPairBranchGapBad.evidence
Core0.OgPairBranchGapBad.main_rows -> Core0.OgPairBranchGapBad.main_rows
Core0.OgPairBranchGapBad.start -> Core0.OgPairBranchGapBad.start
Core0.OgPairBranchGapBad.result -> Core0.OgPairBranchGapBad.result
Core0.OgPairBranchGapBad.after -> Core0.OgPairBranchGapBad.after
Core0.OgPairBranchGapBad.verdict -> Core0.OgPairBranchGapBad.verdict
```

### `Core0.OgPairBreakValue` (10)

```text
Core0.OgPairBreakValue.g -> Core0.OgPairBreakValue.g
Core0.OgPairBreakValue.ifc -> Core0.OgPairBreakValue.ifc
Core0.OgPairBreakValue.own -> Core0.OgPairBreakValue.own
Core0.OgPairBreakValue.ph -> Core0.OgPairBreakValue.ph
Core0.OgPairBreakValue.evidence -> Core0.OgPairBreakValue.evidence
Core0.OgPairBreakValue.main_rows -> Core0.OgPairBreakValue.main_rows
Core0.OgPairBreakValue.start -> Core0.OgPairBreakValue.start
Core0.OgPairBreakValue.result -> Core0.OgPairBreakValue.result
Core0.OgPairBreakValue.after -> Core0.OgPairBreakValue.after
Core0.OgPairBreakValue.verdict -> Core0.OgPairBreakValue.verdict
```

### `Core0.OgPairBreakValueBad` (10)

```text
Core0.OgPairBreakValueBad.g -> Core0.OgPairBreakValueBad.g
Core0.OgPairBreakValueBad.ifc -> Core0.OgPairBreakValueBad.ifc
Core0.OgPairBreakValueBad.own -> Core0.OgPairBreakValueBad.own
Core0.OgPairBreakValueBad.ph -> Core0.OgPairBreakValueBad.ph
Core0.OgPairBreakValueBad.evidence -> Core0.OgPairBreakValueBad.evidence
Core0.OgPairBreakValueBad.main_rows -> Core0.OgPairBreakValueBad.main_rows
Core0.OgPairBreakValueBad.start -> Core0.OgPairBreakValueBad.start
Core0.OgPairBreakValueBad.result -> Core0.OgPairBreakValueBad.result
Core0.OgPairBreakValueBad.after -> Core0.OgPairBreakValueBad.after
Core0.OgPairBreakValueBad.verdict -> Core0.OgPairBreakValueBad.verdict
```

### `Core0.OgPairCapture` (10)

```text
Core0.OgPairCapture.g -> Core0.OgPairCapture.g
Core0.OgPairCapture.ifc -> Core0.OgPairCapture.ifc
Core0.OgPairCapture.own -> Core0.OgPairCapture.own
Core0.OgPairCapture.ph -> Core0.OgPairCapture.ph
Core0.OgPairCapture.evidence -> Core0.OgPairCapture.evidence
Core0.OgPairCapture.main_rows -> Core0.OgPairCapture.main_rows
Core0.OgPairCapture.start -> Core0.OgPairCapture.start
Core0.OgPairCapture.result -> Core0.OgPairCapture.result
Core0.OgPairCapture.after -> Core0.OgPairCapture.after
Core0.OgPairCapture.verdict -> Core0.OgPairCapture.verdict
```

### `Core0.OgPairCaptureBad` (10)

```text
Core0.OgPairCaptureBad.g -> Core0.OgPairCaptureBad.g
Core0.OgPairCaptureBad.ifc -> Core0.OgPairCaptureBad.ifc
Core0.OgPairCaptureBad.own -> Core0.OgPairCaptureBad.own
Core0.OgPairCaptureBad.ph -> Core0.OgPairCaptureBad.ph
Core0.OgPairCaptureBad.evidence -> Core0.OgPairCaptureBad.evidence
Core0.OgPairCaptureBad.main_rows -> Core0.OgPairCaptureBad.main_rows
Core0.OgPairCaptureBad.start -> Core0.OgPairCaptureBad.start
Core0.OgPairCaptureBad.result -> Core0.OgPairCaptureBad.result
Core0.OgPairCaptureBad.after -> Core0.OgPairCaptureBad.after
Core0.OgPairCaptureBad.verdict -> Core0.OgPairCaptureBad.verdict
```

### `Core0.OgPairCaptureView` (10)

```text
Core0.OgPairCaptureView.g -> Core0.OgPairCaptureView.g
Core0.OgPairCaptureView.ifc -> Core0.OgPairCaptureView.ifc
Core0.OgPairCaptureView.own -> Core0.OgPairCaptureView.own
Core0.OgPairCaptureView.ph -> Core0.OgPairCaptureView.ph
Core0.OgPairCaptureView.evidence -> Core0.OgPairCaptureView.evidence
Core0.OgPairCaptureView.main_rows -> Core0.OgPairCaptureView.main_rows
Core0.OgPairCaptureView.start -> Core0.OgPairCaptureView.start
Core0.OgPairCaptureView.result -> Core0.OgPairCaptureView.result
Core0.OgPairCaptureView.after -> Core0.OgPairCaptureView.after
Core0.OgPairCaptureView.verdict -> Core0.OgPairCaptureView.verdict
```

### `Core0.OgPairCaptureViewBad` (10)

```text
Core0.OgPairCaptureViewBad.g -> Core0.OgPairCaptureViewBad.g
Core0.OgPairCaptureViewBad.ifc -> Core0.OgPairCaptureViewBad.ifc
Core0.OgPairCaptureViewBad.own -> Core0.OgPairCaptureViewBad.own
Core0.OgPairCaptureViewBad.ph -> Core0.OgPairCaptureViewBad.ph
Core0.OgPairCaptureViewBad.evidence -> Core0.OgPairCaptureViewBad.evidence
Core0.OgPairCaptureViewBad.main_rows -> Core0.OgPairCaptureViewBad.main_rows
Core0.OgPairCaptureViewBad.start -> Core0.OgPairCaptureViewBad.start
Core0.OgPairCaptureViewBad.result -> Core0.OgPairCaptureViewBad.result
Core0.OgPairCaptureViewBad.after -> Core0.OgPairCaptureViewBad.after
Core0.OgPairCaptureViewBad.verdict -> Core0.OgPairCaptureViewBad.verdict
```

### `Core0.OgPairClosureGap` (10)

```text
Core0.OgPairClosureGap.g -> Core0.OgPairClosureGap.g
Core0.OgPairClosureGap.ifc -> Core0.OgPairClosureGap.ifc
Core0.OgPairClosureGap.own -> Core0.OgPairClosureGap.own
Core0.OgPairClosureGap.ph -> Core0.OgPairClosureGap.ph
Core0.OgPairClosureGap.evidence -> Core0.OgPairClosureGap.evidence
Core0.OgPairClosureGap.main_rows -> Core0.OgPairClosureGap.main_rows
Core0.OgPairClosureGap.start -> Core0.OgPairClosureGap.start
Core0.OgPairClosureGap.result -> Core0.OgPairClosureGap.result
Core0.OgPairClosureGap.after -> Core0.OgPairClosureGap.after
Core0.OgPairClosureGap.verdict -> Core0.OgPairClosureGap.verdict
```

### `Core0.OgPairClosureGapBad` (10)

```text
Core0.OgPairClosureGapBad.g -> Core0.OgPairClosureGapBad.g
Core0.OgPairClosureGapBad.ifc -> Core0.OgPairClosureGapBad.ifc
Core0.OgPairClosureGapBad.own -> Core0.OgPairClosureGapBad.own
Core0.OgPairClosureGapBad.ph -> Core0.OgPairClosureGapBad.ph
Core0.OgPairClosureGapBad.evidence -> Core0.OgPairClosureGapBad.evidence
Core0.OgPairClosureGapBad.main_rows -> Core0.OgPairClosureGapBad.main_rows
Core0.OgPairClosureGapBad.start -> Core0.OgPairClosureGapBad.start
Core0.OgPairClosureGapBad.result -> Core0.OgPairClosureGapBad.result
Core0.OgPairClosureGapBad.after -> Core0.OgPairClosureGapBad.after
Core0.OgPairClosureGapBad.verdict -> Core0.OgPairClosureGapBad.verdict
```

### `Core0.OgPairCopyPayload` (10)

```text
Core0.OgPairCopyPayload.g -> Core0.OgPairCopyPayload.g
Core0.OgPairCopyPayload.ifc -> Core0.OgPairCopyPayload.ifc
Core0.OgPairCopyPayload.own -> Core0.OgPairCopyPayload.own
Core0.OgPairCopyPayload.ph -> Core0.OgPairCopyPayload.ph
Core0.OgPairCopyPayload.evidence -> Core0.OgPairCopyPayload.evidence
Core0.OgPairCopyPayload.main_rows -> Core0.OgPairCopyPayload.main_rows
Core0.OgPairCopyPayload.start -> Core0.OgPairCopyPayload.start
Core0.OgPairCopyPayload.result -> Core0.OgPairCopyPayload.result
Core0.OgPairCopyPayload.after -> Core0.OgPairCopyPayload.after
Core0.OgPairCopyPayload.verdict -> Core0.OgPairCopyPayload.verdict
```

### `Core0.OgPairDeferOrder` (10)

```text
Core0.OgPairDeferOrder.g -> Core0.OgPairDeferOrder.Emitted.g
Core0.OgPairDeferOrder.ifc -> Core0.OgPairDeferOrder.Emitted.ifc
Core0.OgPairDeferOrder.own -> Core0.OgPairDeferOrder.Emitted.own
Core0.OgPairDeferOrder.ph -> Core0.OgPairDeferOrder.Emitted.ph
Core0.OgPairDeferOrder.evidence -> Core0.OgPairDeferOrder.Emitted.evidence
Core0.OgPairDeferOrder.main_rows -> Core0.OgPairDeferOrder.Emitted.main_rows
Core0.OgPairDeferOrder.start -> Core0.OgPairDeferOrder.Emitted.start
Core0.OgPairDeferOrder.result -> Core0.OgPairDeferOrder.Emitted.result
Core0.OgPairDeferOrder.after -> Core0.OgPairDeferOrder.Emitted.after
Core0.OgPairDeferOrder.verdict -> Core0.OgPairDeferOrder.Emitted.verdict
```

### `Core0.OgPairDeferOrderBad` (10)

```text
Core0.OgPairDeferOrderBad.g -> Core0.OgPairDeferOrderBad.Emitted.g
Core0.OgPairDeferOrderBad.ifc -> Core0.OgPairDeferOrderBad.Emitted.ifc
Core0.OgPairDeferOrderBad.own -> Core0.OgPairDeferOrderBad.Emitted.own
Core0.OgPairDeferOrderBad.ph -> Core0.OgPairDeferOrderBad.Emitted.ph
Core0.OgPairDeferOrderBad.evidence -> Core0.OgPairDeferOrderBad.Emitted.evidence
Core0.OgPairDeferOrderBad.main_rows -> Core0.OgPairDeferOrderBad.Emitted.main_rows
Core0.OgPairDeferOrderBad.start -> Core0.OgPairDeferOrderBad.Emitted.start
Core0.OgPairDeferOrderBad.result -> Core0.OgPairDeferOrderBad.Emitted.result
Core0.OgPairDeferOrderBad.after -> Core0.OgPairDeferOrderBad.Emitted.after
Core0.OgPairDeferOrderBad.verdict -> Core0.OgPairDeferOrderBad.Emitted.verdict
```

### `Core0.OgPairFields` (10)

```text
Core0.OgPairFields.g -> Core0.OgPairFields.g
Core0.OgPairFields.ifc -> Core0.OgPairFields.ifc
Core0.OgPairFields.own -> Core0.OgPairFields.own
Core0.OgPairFields.ph -> Core0.OgPairFields.ph
Core0.OgPairFields.evidence -> Core0.OgPairFields.evidence
Core0.OgPairFields.main_rows -> Core0.OgPairFields.main_rows
Core0.OgPairFields.start -> Core0.OgPairFields.start
Core0.OgPairFields.result -> Core0.OgPairFields.result
Core0.OgPairFields.after -> Core0.OgPairFields.after
Core0.OgPairFields.verdict -> Core0.OgPairFields.verdict
```

### `Core0.OgPairIndex` (10)

```text
Core0.OgPairIndex.g -> Core0.OgPairIndex.g
Core0.OgPairIndex.ifc -> Core0.OgPairIndex.ifc
Core0.OgPairIndex.own -> Core0.OgPairIndex.own
Core0.OgPairIndex.ph -> Core0.OgPairIndex.ph
Core0.OgPairIndex.evidence -> Core0.OgPairIndex.evidence
Core0.OgPairIndex.main_rows -> Core0.OgPairIndex.main_rows
Core0.OgPairIndex.start -> Core0.OgPairIndex.start
Core0.OgPairIndex.result -> Core0.OgPairIndex.result
Core0.OgPairIndex.after -> Core0.OgPairIndex.after
Core0.OgPairIndex.verdict -> Core0.OgPairIndex.verdict
```

### `Core0.OgPairIndexBad` (10)

```text
Core0.OgPairIndexBad.g -> Core0.OgPairIndexBad.g
Core0.OgPairIndexBad.ifc -> Core0.OgPairIndexBad.ifc
Core0.OgPairIndexBad.own -> Core0.OgPairIndexBad.own
Core0.OgPairIndexBad.ph -> Core0.OgPairIndexBad.ph
Core0.OgPairIndexBad.evidence -> Core0.OgPairIndexBad.evidence
Core0.OgPairIndexBad.main_rows -> Core0.OgPairIndexBad.main_rows
Core0.OgPairIndexBad.start -> Core0.OgPairIndexBad.start
Core0.OgPairIndexBad.result -> Core0.OgPairIndexBad.result
Core0.OgPairIndexBad.after -> Core0.OgPairIndexBad.after
Core0.OgPairIndexBad.verdict -> Core0.OgPairIndexBad.verdict
```

### `Core0.OgPairJoin` (10)

```text
Core0.OgPairJoin.g -> Core0.OgPairJoin.g
Core0.OgPairJoin.ifc -> Core0.OgPairJoin.ifc
Core0.OgPairJoin.own -> Core0.OgPairJoin.own
Core0.OgPairJoin.ph -> Core0.OgPairJoin.ph
Core0.OgPairJoin.evidence -> Core0.OgPairJoin.evidence
Core0.OgPairJoin.main_rows -> Core0.OgPairJoin.main_rows
Core0.OgPairJoin.start -> Core0.OgPairJoin.start
Core0.OgPairJoin.result -> Core0.OgPairJoin.result
Core0.OgPairJoin.after -> Core0.OgPairJoin.after
Core0.OgPairJoin.verdict -> Core0.OgPairJoin.verdict
```

### `Core0.OgPairJoinBad` (10)

```text
Core0.OgPairJoinBad.g -> Core0.OgPairJoinBad.g
Core0.OgPairJoinBad.ifc -> Core0.OgPairJoinBad.ifc
Core0.OgPairJoinBad.own -> Core0.OgPairJoinBad.own
Core0.OgPairJoinBad.ph -> Core0.OgPairJoinBad.ph
Core0.OgPairJoinBad.evidence -> Core0.OgPairJoinBad.evidence
Core0.OgPairJoinBad.main_rows -> Core0.OgPairJoinBad.main_rows
Core0.OgPairJoinBad.start -> Core0.OgPairJoinBad.start
Core0.OgPairJoinBad.result -> Core0.OgPairJoinBad.result
Core0.OgPairJoinBad.after -> Core0.OgPairJoinBad.after
Core0.OgPairJoinBad.verdict -> Core0.OgPairJoinBad.verdict
```

### `Core0.OgPairMatchArm` (10)

```text
Core0.OgPairMatchArm.g -> Core0.OgPairMatchArm.g
Core0.OgPairMatchArm.ifc -> Core0.OgPairMatchArm.ifc
Core0.OgPairMatchArm.own -> Core0.OgPairMatchArm.own
Core0.OgPairMatchArm.ph -> Core0.OgPairMatchArm.ph
Core0.OgPairMatchArm.evidence -> Core0.OgPairMatchArm.evidence
Core0.OgPairMatchArm.main_rows -> Core0.OgPairMatchArm.main_rows
Core0.OgPairMatchArm.start -> Core0.OgPairMatchArm.start
Core0.OgPairMatchArm.result -> Core0.OgPairMatchArm.result
Core0.OgPairMatchArm.after -> Core0.OgPairMatchArm.after
Core0.OgPairMatchArm.verdict -> Core0.OgPairMatchArm.verdict
```

### `Core0.OgPairPattern` (10)

```text
Core0.OgPairPattern.g -> Core0.OgPairPattern.g
Core0.OgPairPattern.ifc -> Core0.OgPairPattern.ifc
Core0.OgPairPattern.own -> Core0.OgPairPattern.own
Core0.OgPairPattern.ph -> Core0.OgPairPattern.ph
Core0.OgPairPattern.evidence -> Core0.OgPairPattern.evidence
Core0.OgPairPattern.main_rows -> Core0.OgPairPattern.main_rows
Core0.OgPairPattern.start -> Core0.OgPairPattern.start
Core0.OgPairPattern.result -> Core0.OgPairPattern.result
Core0.OgPairPattern.after -> Core0.OgPairPattern.after
Core0.OgPairPattern.verdict -> Core0.OgPairPattern.verdict
```

### `Core0.OgPairReassign` (10)

```text
Core0.OgPairReassign.g -> Core0.OgPairReassign.g
Core0.OgPairReassign.ifc -> Core0.OgPairReassign.ifc
Core0.OgPairReassign.own -> Core0.OgPairReassign.own
Core0.OgPairReassign.ph -> Core0.OgPairReassign.ph
Core0.OgPairReassign.evidence -> Core0.OgPairReassign.evidence
Core0.OgPairReassign.main_rows -> Core0.OgPairReassign.main_rows
Core0.OgPairReassign.start -> Core0.OgPairReassign.start
Core0.OgPairReassign.result -> Core0.OgPairReassign.result
Core0.OgPairReassign.after -> Core0.OgPairReassign.after
Core0.OgPairReassign.verdict -> Core0.OgPairReassign.verdict
```

### `Core0.OgPairReceiver` (10)

```text
Core0.OgPairReceiver.g -> Core0.OgPairReceiver.g
Core0.OgPairReceiver.ifc -> Core0.OgPairReceiver.ifc
Core0.OgPairReceiver.own -> Core0.OgPairReceiver.own
Core0.OgPairReceiver.ph -> Core0.OgPairReceiver.ph
Core0.OgPairReceiver.evidence -> Core0.OgPairReceiver.evidence
Core0.OgPairReceiver.main_rows -> Core0.OgPairReceiver.main_rows
Core0.OgPairReceiver.start -> Core0.OgPairReceiver.start
Core0.OgPairReceiver.result -> Core0.OgPairReceiver.result
Core0.OgPairReceiver.after -> Core0.OgPairReceiver.after
Core0.OgPairReceiver.verdict -> Core0.OgPairReceiver.verdict
```

### `Core0.OgPairReturned` (10)

```text
Core0.OgPairReturned.g -> Core0.OgPairReturned.g
Core0.OgPairReturned.ifc -> Core0.OgPairReturned.ifc
Core0.OgPairReturned.own -> Core0.OgPairReturned.own
Core0.OgPairReturned.ph -> Core0.OgPairReturned.ph
Core0.OgPairReturned.evidence -> Core0.OgPairReturned.evidence
Core0.OgPairReturned.main_rows -> Core0.OgPairReturned.main_rows
Core0.OgPairReturned.start -> Core0.OgPairReturned.start
Core0.OgPairReturned.result -> Core0.OgPairReturned.result
Core0.OgPairReturned.after -> Core0.OgPairReturned.after
Core0.OgPairReturned.verdict -> Core0.OgPairReturned.verdict
```

### `Core0.OgPairReturnedBad` (10)

```text
Core0.OgPairReturnedBad.g -> Core0.OgPairReturnedBad.g
Core0.OgPairReturnedBad.ifc -> Core0.OgPairReturnedBad.ifc
Core0.OgPairReturnedBad.own -> Core0.OgPairReturnedBad.own
Core0.OgPairReturnedBad.ph -> Core0.OgPairReturnedBad.ph
Core0.OgPairReturnedBad.evidence -> Core0.OgPairReturnedBad.evidence
Core0.OgPairReturnedBad.main_rows -> Core0.OgPairReturnedBad.main_rows
Core0.OgPairReturnedBad.start -> Core0.OgPairReturnedBad.start
Core0.OgPairReturnedBad.result -> Core0.OgPairReturnedBad.result
Core0.OgPairReturnedBad.after -> Core0.OgPairReturnedBad.after
Core0.OgPairReturnedBad.verdict -> Core0.OgPairReturnedBad.verdict
```

### `Core0.OgPairSaved` (10)

```text
Core0.OgPairSaved.g -> Core0.OgPairSaved.g
Core0.OgPairSaved.ifc -> Core0.OgPairSaved.ifc
Core0.OgPairSaved.own -> Core0.OgPairSaved.own
Core0.OgPairSaved.ph -> Core0.OgPairSaved.ph
Core0.OgPairSaved.evidence -> Core0.OgPairSaved.evidence
Core0.OgPairSaved.main_rows -> Core0.OgPairSaved.main_rows
Core0.OgPairSaved.start -> Core0.OgPairSaved.start
Core0.OgPairSaved.result -> Core0.OgPairSaved.result
Core0.OgPairSaved.after -> Core0.OgPairSaved.after
Core0.OgPairSaved.verdict -> Core0.OgPairSaved.verdict
```

### `Core0.OgPairSavedBad` (10)

```text
Core0.OgPairSavedBad.g -> Core0.OgPairSavedBad.g
Core0.OgPairSavedBad.ifc -> Core0.OgPairSavedBad.ifc
Core0.OgPairSavedBad.own -> Core0.OgPairSavedBad.own
Core0.OgPairSavedBad.ph -> Core0.OgPairSavedBad.ph
Core0.OgPairSavedBad.evidence -> Core0.OgPairSavedBad.evidence
Core0.OgPairSavedBad.main_rows -> Core0.OgPairSavedBad.main_rows
Core0.OgPairSavedBad.start -> Core0.OgPairSavedBad.start
Core0.OgPairSavedBad.result -> Core0.OgPairSavedBad.result
Core0.OgPairSavedBad.after -> Core0.OgPairSavedBad.after
Core0.OgPairSavedBad.verdict -> Core0.OgPairSavedBad.verdict
```

### `Core0.OgPairStored` (10)

```text
Core0.OgPairStored.g -> Core0.OgPairStored.g
Core0.OgPairStored.ifc -> Core0.OgPairStored.ifc
Core0.OgPairStored.own -> Core0.OgPairStored.own
Core0.OgPairStored.ph -> Core0.OgPairStored.ph
Core0.OgPairStored.evidence -> Core0.OgPairStored.evidence
Core0.OgPairStored.main_rows -> Core0.OgPairStored.main_rows
Core0.OgPairStored.start -> Core0.OgPairStored.start
Core0.OgPairStored.result -> Core0.OgPairStored.result
Core0.OgPairStored.after -> Core0.OgPairStored.after
Core0.OgPairStored.verdict -> Core0.OgPairStored.verdict
```

### `Core0.OgPairStoredBad` (10)

```text
Core0.OgPairStoredBad.g -> Core0.OgPairStoredBad.g
Core0.OgPairStoredBad.ifc -> Core0.OgPairStoredBad.ifc
Core0.OgPairStoredBad.own -> Core0.OgPairStoredBad.own
Core0.OgPairStoredBad.ph -> Core0.OgPairStoredBad.ph
Core0.OgPairStoredBad.evidence -> Core0.OgPairStoredBad.evidence
Core0.OgPairStoredBad.main_rows -> Core0.OgPairStoredBad.main_rows
Core0.OgPairStoredBad.start -> Core0.OgPairStoredBad.start
Core0.OgPairStoredBad.result -> Core0.OgPairStoredBad.result
Core0.OgPairStoredBad.after -> Core0.OgPairStoredBad.after
Core0.OgPairStoredBad.verdict -> Core0.OgPairStoredBad.verdict
```

### `Core0.OgParamAlias` (10)

```text
Core0.OgParamAlias.g -> Core0.OgParamAlias.g
Core0.OgParamAlias.ifc -> Core0.OgParamAlias.ifc
Core0.OgParamAlias.own -> Core0.OgParamAlias.own
Core0.OgParamAlias.ph -> Core0.OgParamAlias.ph
Core0.OgParamAlias.evidence -> Core0.OgParamAlias.evidence
Core0.OgParamAlias.main_rows -> Core0.OgParamAlias.main_rows
Core0.OgParamAlias.start -> Core0.OgParamAlias.start
Core0.OgParamAlias.result -> Core0.OgParamAlias.result
Core0.OgParamAlias.after -> Core0.OgParamAlias.after
Core0.OgParamAlias.verdict -> Core0.OgParamAlias.verdict
```

### `Core0.OgPrintHold` (10)

```text
Core0.OgPrintHold.g -> Core0.OgPrintHold.g
Core0.OgPrintHold.ifc -> Core0.OgPrintHold.ifc
Core0.OgPrintHold.own -> Core0.OgPrintHold.own
Core0.OgPrintHold.ph -> Core0.OgPrintHold.ph
Core0.OgPrintHold.evidence -> Core0.OgPrintHold.evidence
Core0.OgPrintHold.main_rows -> Core0.OgPrintHold.main_rows
Core0.OgPrintHold.start -> Core0.OgPrintHold.start
Core0.OgPrintHold.result -> Core0.OgPrintHold.result
Core0.OgPrintHold.after -> Core0.OgPrintHold.after
Core0.OgPrintHold.verdict -> Core0.OgPrintHold.verdict
```

### `Core0.OgPrintHoldBad` (10)

```text
Core0.OgPrintHoldBad.g -> Core0.OgPrintHoldBad.g
Core0.OgPrintHoldBad.ifc -> Core0.OgPrintHoldBad.ifc
Core0.OgPrintHoldBad.own -> Core0.OgPrintHoldBad.own
Core0.OgPrintHoldBad.ph -> Core0.OgPrintHoldBad.ph
Core0.OgPrintHoldBad.evidence -> Core0.OgPrintHoldBad.evidence
Core0.OgPrintHoldBad.main_rows -> Core0.OgPrintHoldBad.main_rows
Core0.OgPrintHoldBad.start -> Core0.OgPrintHoldBad.start
Core0.OgPrintHoldBad.result -> Core0.OgPrintHoldBad.result
Core0.OgPrintHoldBad.after -> Core0.OgPrintHoldBad.after
Core0.OgPrintHoldBad.verdict -> Core0.OgPrintHoldBad.verdict
```

### `Core0.OgQuestion` (10)

```text
Core0.OgQuestion.g -> Core0.OgQuestion.g
Core0.OgQuestion.ifc -> Core0.OgQuestion.ifc
Core0.OgQuestion.own -> Core0.OgQuestion.own
Core0.OgQuestion.ph -> Core0.OgQuestion.ph
Core0.OgQuestion.evidence -> Core0.OgQuestion.evidence
Core0.OgQuestion.main_rows -> Core0.OgQuestion.main_rows
Core0.OgQuestion.start -> Core0.OgQuestion.start
Core0.OgQuestion.result -> Core0.OgQuestion.result
Core0.OgQuestion.after -> Core0.OgQuestion.after
Core0.OgQuestion.verdict -> Core0.OgQuestion.verdict
```

### `Core0.OgQuestionBad` (10)

```text
Core0.OgQuestionBad.g -> Core0.OgQuestionBad.g
Core0.OgQuestionBad.ifc -> Core0.OgQuestionBad.ifc
Core0.OgQuestionBad.own -> Core0.OgQuestionBad.own
Core0.OgQuestionBad.ph -> Core0.OgQuestionBad.ph
Core0.OgQuestionBad.evidence -> Core0.OgQuestionBad.evidence
Core0.OgQuestionBad.main_rows -> Core0.OgQuestionBad.main_rows
Core0.OgQuestionBad.start -> Core0.OgQuestionBad.start
Core0.OgQuestionBad.result -> Core0.OgQuestionBad.result
Core0.OgQuestionBad.after -> Core0.OgQuestionBad.after
Core0.OgQuestionBad.verdict -> Core0.OgQuestionBad.verdict
```

### `Core0.OgQuestionTwiceBad` (10)

```text
Core0.OgQuestionTwiceBad.g -> Core0.OgQuestionTwiceBad.g
Core0.OgQuestionTwiceBad.ifc -> Core0.OgQuestionTwiceBad.ifc
Core0.OgQuestionTwiceBad.own -> Core0.OgQuestionTwiceBad.own
Core0.OgQuestionTwiceBad.ph -> Core0.OgQuestionTwiceBad.ph
Core0.OgQuestionTwiceBad.evidence -> Core0.OgQuestionTwiceBad.evidence
Core0.OgQuestionTwiceBad.main_rows -> Core0.OgQuestionTwiceBad.main_rows
Core0.OgQuestionTwiceBad.start -> Core0.OgQuestionTwiceBad.start
Core0.OgQuestionTwiceBad.result -> Core0.OgQuestionTwiceBad.result
Core0.OgQuestionTwiceBad.after -> Core0.OgQuestionTwiceBad.after
Core0.OgQuestionTwiceBad.verdict -> Core0.OgQuestionTwiceBad.verdict
```

### `Core0.OgReceiverLater` (10)

```text
Core0.OgReceiverLater.g -> Core0.OgReceiverLater.g
Core0.OgReceiverLater.ifc -> Core0.OgReceiverLater.ifc
Core0.OgReceiverLater.own -> Core0.OgReceiverLater.own
Core0.OgReceiverLater.ph -> Core0.OgReceiverLater.ph
Core0.OgReceiverLater.evidence -> Core0.OgReceiverLater.evidence
Core0.OgReceiverLater.main_rows -> Core0.OgReceiverLater.main_rows
Core0.OgReceiverLater.start -> Core0.OgReceiverLater.start
Core0.OgReceiverLater.result -> Core0.OgReceiverLater.result
Core0.OgReceiverLater.after -> Core0.OgReceiverLater.after
Core0.OgReceiverLater.verdict -> Core0.OgReceiverLater.verdict
```

### `Core0.OgReceiverLaterBad` (10)

```text
Core0.OgReceiverLaterBad.g -> Core0.OgReceiverLaterBad.g
Core0.OgReceiverLaterBad.ifc -> Core0.OgReceiverLaterBad.ifc
Core0.OgReceiverLaterBad.own -> Core0.OgReceiverLaterBad.own
Core0.OgReceiverLaterBad.ph -> Core0.OgReceiverLaterBad.ph
Core0.OgReceiverLaterBad.evidence -> Core0.OgReceiverLaterBad.evidence
Core0.OgReceiverLaterBad.main_rows -> Core0.OgReceiverLaterBad.main_rows
Core0.OgReceiverLaterBad.start -> Core0.OgReceiverLaterBad.start
Core0.OgReceiverLaterBad.result -> Core0.OgReceiverLaterBad.result
Core0.OgReceiverLaterBad.after -> Core0.OgReceiverLaterBad.after
Core0.OgReceiverLaterBad.verdict -> Core0.OgReceiverLaterBad.verdict
```

### `Core0.OgReceiverRead` (10)

```text
Core0.OgReceiverRead.g -> Core0.OgReceiverRead.g
Core0.OgReceiverRead.ifc -> Core0.OgReceiverRead.ifc
Core0.OgReceiverRead.own -> Core0.OgReceiverRead.own
Core0.OgReceiverRead.ph -> Core0.OgReceiverRead.ph
Core0.OgReceiverRead.evidence -> Core0.OgReceiverRead.evidence
Core0.OgReceiverRead.main_rows -> Core0.OgReceiverRead.main_rows
Core0.OgReceiverRead.start -> Core0.OgReceiverRead.start
Core0.OgReceiverRead.result -> Core0.OgReceiverRead.result
Core0.OgReceiverRead.after -> Core0.OgReceiverRead.after
Core0.OgReceiverRead.verdict -> Core0.OgReceiverRead.verdict
```

### `Core0.OgReceiverReadBad` (10)

```text
Core0.OgReceiverReadBad.g -> Core0.OgReceiverReadBad.g
Core0.OgReceiverReadBad.ifc -> Core0.OgReceiverReadBad.ifc
Core0.OgReceiverReadBad.own -> Core0.OgReceiverReadBad.own
Core0.OgReceiverReadBad.ph -> Core0.OgReceiverReadBad.ph
Core0.OgReceiverReadBad.evidence -> Core0.OgReceiverReadBad.evidence
Core0.OgReceiverReadBad.main_rows -> Core0.OgReceiverReadBad.main_rows
Core0.OgReceiverReadBad.start -> Core0.OgReceiverReadBad.start
Core0.OgReceiverReadBad.result -> Core0.OgReceiverReadBad.result
Core0.OgReceiverReadBad.after -> Core0.OgReceiverReadBad.after
Core0.OgReceiverReadBad.verdict -> Core0.OgReceiverReadBad.verdict
```

### `Core0.OgRecursiveList` (10)

```text
Core0.OgRecursiveList.g -> Core0.OgRecursiveList.g
Core0.OgRecursiveList.ifc -> Core0.OgRecursiveList.ifc
Core0.OgRecursiveList.own -> Core0.OgRecursiveList.own
Core0.OgRecursiveList.ph -> Core0.OgRecursiveList.ph
Core0.OgRecursiveList.evidence -> Core0.OgRecursiveList.evidence
Core0.OgRecursiveList.main_rows -> Core0.OgRecursiveList.main_rows
Core0.OgRecursiveList.start -> Core0.OgRecursiveList.start
Core0.OgRecursiveList.result -> Core0.OgRecursiveList.result
Core0.OgRecursiveList.after -> Core0.OgRecursiveList.after
Core0.OgRecursiveList.verdict -> Core0.OgRecursiveList.verdict
```

### `Core0.OgRefEarlyBad` (10)

```text
Core0.OgRefEarlyBad.g -> Core0.OgRefEarlyBad.g
Core0.OgRefEarlyBad.ifc -> Core0.OgRefEarlyBad.ifc
Core0.OgRefEarlyBad.own -> Core0.OgRefEarlyBad.own
Core0.OgRefEarlyBad.ph -> Core0.OgRefEarlyBad.ph
Core0.OgRefEarlyBad.evidence -> Core0.OgRefEarlyBad.evidence
Core0.OgRefEarlyBad.main_rows -> Core0.OgRefEarlyBad.main_rows
Core0.OgRefEarlyBad.start -> Core0.OgRefEarlyBad.start
Core0.OgRefEarlyBad.result -> Core0.OgRefEarlyBad.result
Core0.OgRefEarlyBad.after -> Core0.OgRefEarlyBad.after
Core0.OgRefEarlyBad.verdict -> Core0.OgRefEarlyBad.verdict
```

### `Core0.OgRefLater` (10)

```text
Core0.OgRefLater.g -> Core0.OgRefLater.g
Core0.OgRefLater.ifc -> Core0.OgRefLater.ifc
Core0.OgRefLater.own -> Core0.OgRefLater.own
Core0.OgRefLater.ph -> Core0.OgRefLater.ph
Core0.OgRefLater.evidence -> Core0.OgRefLater.evidence
Core0.OgRefLater.main_rows -> Core0.OgRefLater.main_rows
Core0.OgRefLater.start -> Core0.OgRefLater.start
Core0.OgRefLater.result -> Core0.OgRefLater.result
Core0.OgRefLater.after -> Core0.OgRefLater.after
Core0.OgRefLater.verdict -> Core0.OgRefLater.verdict
```

### `Core0.OgRefLaterBad` (10)

```text
Core0.OgRefLaterBad.g -> Core0.OgRefLaterBad.g
Core0.OgRefLaterBad.ifc -> Core0.OgRefLaterBad.ifc
Core0.OgRefLaterBad.own -> Core0.OgRefLaterBad.own
Core0.OgRefLaterBad.ph -> Core0.OgRefLaterBad.ph
Core0.OgRefLaterBad.evidence -> Core0.OgRefLaterBad.evidence
Core0.OgRefLaterBad.main_rows -> Core0.OgRefLaterBad.main_rows
Core0.OgRefLaterBad.start -> Core0.OgRefLaterBad.start
Core0.OgRefLaterBad.result -> Core0.OgRefLaterBad.result
Core0.OgRefLaterBad.after -> Core0.OgRefLaterBad.after
Core0.OgRefLaterBad.verdict -> Core0.OgRefLaterBad.verdict
```

### `Core0.OgRefParam` (10)

```text
Core0.OgRefParam.g -> Core0.OgRefParam.g
Core0.OgRefParam.ifc -> Core0.OgRefParam.ifc
Core0.OgRefParam.own -> Core0.OgRefParam.own
Core0.OgRefParam.ph -> Core0.OgRefParam.ph
Core0.OgRefParam.evidence -> Core0.OgRefParam.evidence
Core0.OgRefParam.main_rows -> Core0.OgRefParam.main_rows
Core0.OgRefParam.start -> Core0.OgRefParam.start
Core0.OgRefParam.result -> Core0.OgRefParam.result
Core0.OgRefParam.after -> Core0.OgRefParam.after
Core0.OgRefParam.verdict -> Core0.OgRefParam.verdict
```

### `Core0.OgRefParamBad` (10)

```text
Core0.OgRefParamBad.g -> Core0.OgRefParamBad.g
Core0.OgRefParamBad.ifc -> Core0.OgRefParamBad.ifc
Core0.OgRefParamBad.own -> Core0.OgRefParamBad.own
Core0.OgRefParamBad.ph -> Core0.OgRefParamBad.ph
Core0.OgRefParamBad.evidence -> Core0.OgRefParamBad.evidence
Core0.OgRefParamBad.main_rows -> Core0.OgRefParamBad.main_rows
Core0.OgRefParamBad.start -> Core0.OgRefParamBad.start
Core0.OgRefParamBad.result -> Core0.OgRefParamBad.result
Core0.OgRefParamBad.after -> Core0.OgRefParamBad.after
Core0.OgRefParamBad.verdict -> Core0.OgRefParamBad.verdict
```

### `Core0.OgRefWatch` (10)

```text
Core0.OgRefWatch.g -> Core0.OgRefWatch.g
Core0.OgRefWatch.ifc -> Core0.OgRefWatch.ifc
Core0.OgRefWatch.own -> Core0.OgRefWatch.own
Core0.OgRefWatch.ph -> Core0.OgRefWatch.ph
Core0.OgRefWatch.evidence -> Core0.OgRefWatch.evidence
Core0.OgRefWatch.main_rows -> Core0.OgRefWatch.main_rows
Core0.OgRefWatch.start -> Core0.OgRefWatch.start
Core0.OgRefWatch.result -> Core0.OgRefWatch.result
Core0.OgRefWatch.after -> Core0.OgRefWatch.after
Core0.OgRefWatch.verdict -> Core0.OgRefWatch.verdict
```

### `Core0.OgRefWatchBad` (10)

```text
Core0.OgRefWatchBad.g -> Core0.OgRefWatchBad.g
Core0.OgRefWatchBad.ifc -> Core0.OgRefWatchBad.ifc
Core0.OgRefWatchBad.own -> Core0.OgRefWatchBad.own
Core0.OgRefWatchBad.ph -> Core0.OgRefWatchBad.ph
Core0.OgRefWatchBad.evidence -> Core0.OgRefWatchBad.evidence
Core0.OgRefWatchBad.main_rows -> Core0.OgRefWatchBad.main_rows
Core0.OgRefWatchBad.start -> Core0.OgRefWatchBad.start
Core0.OgRefWatchBad.result -> Core0.OgRefWatchBad.result
Core0.OgRefWatchBad.after -> Core0.OgRefWatchBad.after
Core0.OgRefWatchBad.verdict -> Core0.OgRefWatchBad.verdict
```

### `Core0.OgRefWideBad` (10)

```text
Core0.OgRefWideBad.g -> Core0.OgRefWideBad.g
Core0.OgRefWideBad.ifc -> Core0.OgRefWideBad.ifc
Core0.OgRefWideBad.own -> Core0.OgRefWideBad.own
Core0.OgRefWideBad.ph -> Core0.OgRefWideBad.ph
Core0.OgRefWideBad.evidence -> Core0.OgRefWideBad.evidence
Core0.OgRefWideBad.main_rows -> Core0.OgRefWideBad.main_rows
Core0.OgRefWideBad.start -> Core0.OgRefWideBad.start
Core0.OgRefWideBad.result -> Core0.OgRefWideBad.result
Core0.OgRefWideBad.after -> Core0.OgRefWideBad.after
Core0.OgRefWideBad.verdict -> Core0.OgRefWideBad.verdict
```

### `Core0.OgRejected` (139)

```text
Core0.OgRejected.at_pc -> Core0.OgRejected.at_pc
Core0.OgRejected.only_at -> Core0.OgRejected.only_at
Core0.OgRejected.only_at2 -> Core0.OgRejected.only_at2
Core0.OgRejected.moved -> Core0.OgRejected.moved
Core0.OgRejected.branch_moved -> Core0.OgRejected.branch_moved
Core0.OgRejected.loop_moved -> Core0.OgRejected.loop_moved
Core0.OgRejected.pair_reassign -> Core0.OgRejected.pair_reassign
Core0.OgRejected.pair_alias -> Core0.OgRejected.pair_alias
Core0.OgRejected.pair_fields -> Core0.OgRejected.pair_fields
Core0.OgRejected.pair_branch_gap -> Core0.OgRejected.pair_branch_gap
Core0.OgRejected.pair_join -> Core0.OgRejected.pair_join
Core0.OgRejected.pair_back_edge -> Core0.OgRejected.pair_back_edge
Core0.OgRejected.pair_argument -> Core0.OgRejected.pair_argument
Core0.OgRejected.pair_argument_take -> Core0.OgRejected.pair_argument_take
Core0.OgRejected.enum_view -> Core0.OgRejected.enum_view
Core0.OgRejected.pair_copy_payload -> Core0.OgRejected.pair_copy_payload
Core0.OgRejected.pair_match_arm -> Core0.OgRejected.pair_match_arm
Core0.OgRejected.pair_pattern -> Core0.OgRejected.pair_pattern
Core0.OgRejected.pair_defer_order -> Core0.OgRejected.pair_defer_order
Core0.OgRejected.closure_loop -> Core0.OgRejected.closure_loop
Core0.OgRejected.pair_closure_gap -> Core0.OgRejected.pair_closure_gap
Core0.OgRejected.pair_capture -> Core0.OgRejected.pair_capture
Core0.OgRejected.pair_capture_view -> Core0.OgRejected.pair_capture_view
Core0.OgRejected.pair_argument_closure -> Core0.OgRejected.pair_argument_closure
Core0.OgRejected.closure_field -> Core0.OgRejected.closure_field
Core0.OgRejected.pair_index -> Core0.OgRejected.pair_index
Core0.OgRejected.pair_saved -> Core0.OgRejected.pair_saved
Core0.OgRejected.pair_break_value -> Core0.OgRejected.pair_break_value
Core0.OgRejected.view_list_alias -> Core0.OgRejected.view_list_alias
Core0.OgRejected.pair_stored -> Core0.OgRejected.pair_stored
Core0.OgRejected.view_list_sort -> Core0.OgRejected.view_list_sort
Core0.OgRejected.pair_returned -> Core0.OgRejected.pair_returned
Core0.OgRejected.method_view -> Core0.OgRejected.method_view
Core0.OgRejected.box_field -> Core0.OgRejected.box_field
Core0.OgRejected.str_name -> Core0.OgRejected.str_name
Core0.OgRejected.branch_value -> Core0.OgRejected.branch_value
Core0.OgRejected.return_live -> Core0.OgRejected.return_live
Core0.OgRejected.for_each_mut -> Core0.OgRejected.for_each_mut
Core0.OgRejected.logic -> Core0.OgRejected.logic
Core0.OgRejected.temp_scrutinee -> Core0.OgRejected.temp_scrutinee
Core0.OgRejected.temp_scrutinee_capture -> Core0.OgRejected.temp_scrutinee_capture
Core0.OgRejected.computed_index -> Core0.OgRejected.computed_index
Core0.OgRejected.copy_parts -> Core0.OgRejected.copy_parts
Core0.OgRejected.copy_units -> Core0.OgRejected.copy_units
Core0.OgRejected.copy_self -> Core0.OgRejected.copy_self
Core0.OgRejected.is_chain -> Core0.OgRejected.is_chain
Core0.OgRejected.built_take -> Core0.OgRejected.built_take
Core0.OgRejected.built_take_method -> Core0.OgRejected.built_take_method
Core0.OgRejected.built_take_moved -> Core0.OgRejected.built_take_moved
Core0.OgRejected.format_value -> Core0.OgRejected.format_value
Core0.OgRejected.format_call -> Core0.OgRejected.format_call
Core0.OgRejected.binding_store -> Core0.OgRejected.binding_store
Core0.OgRejected.binding_lend -> Core0.OgRejected.binding_lend
Core0.OgRejected.binding_loop -> Core0.OgRejected.binding_loop
Core0.OgRejected.copy_take -> Core0.OgRejected.copy_take
Core0.OgRejected.copy_unit -> Core0.OgRejected.copy_unit
Core0.OgRejected.binding_value -> Core0.OgRejected.binding_value
Core0.OgRejected.destructure -> Core0.OgRejected.destructure
Core0.OgRejected.question -> Core0.OgRejected.question
Core0.OgRejected.match_view -> Core0.OgRejected.match_view
Core0.OgRejected.question_twice -> Core0.OgRejected.question_twice
Core0.OgRejected.frozen_push -> Core0.OgRejected.frozen_push
Core0.OgRejected.hold_params -> Core0.OgRejected.hold_params
Core0.OgRejected.held_via -> Core0.OgRejected.held_via
Core0.OgRejected.continue_view -> Core0.OgRejected.continue_view
Core0.OgRejected.or_pattern -> Core0.OgRejected.or_pattern
Core0.OgRejected.text_compare -> Core0.OgRejected.text_compare
Core0.OgRejected.format_temp -> Core0.OgRejected.format_temp
Core0.OgRejected.format_hold -> Core0.OgRejected.format_hold
Core0.OgRejected.literal_temp -> Core0.OgRejected.literal_temp
Core0.OgRejected.never_call -> Core0.OgRejected.never_call
Core0.OgRejected.ref_watch -> Core0.OgRejected.ref_watch
Core0.OgRejected.ref_wide -> Core0.OgRejected.ref_wide
Core0.OgRejected.apart_view -> Core0.OgRejected.apart_view
Core0.OgRejected.builtin_temp -> Core0.OgRejected.builtin_temp
Core0.OgRejected.assign_built -> Core0.OgRejected.assign_built
Core0.OgRejected.branch_part -> Core0.OgRejected.branch_part
Core0.OgRejected.branch_live -> Core0.OgRejected.branch_live
Core0.OgRejected.or_copy -> Core0.OgRejected.or_copy
Core0.OgRejected.guard -> Core0.OgRejected.guard
Core0.OgRejected.guard_live -> Core0.OgRejected.guard_live
Core0.OgRejected.guard_index -> Core0.OgRejected.guard_index
Core0.OgRejected.guard_move -> Core0.OgRejected.guard_move
Core0.OgRejected.temp_is -> Core0.OgRejected.temp_is
Core0.OgRejected.nested_pat -> Core0.OgRejected.nested_pat
Core0.OgRejected.for_mut_param -> Core0.OgRejected.for_mut_param
Core0.OgRejected.for_mut_field -> Core0.OgRejected.for_mut_field
Core0.OgRejected.field_index -> Core0.OgRejected.field_index
Core0.OgRejected.guard_self -> Core0.OgRejected.guard_self
Core0.OgRejected.while_logic -> Core0.OgRejected.while_logic
Core0.OgRejected.take_literal -> Core0.OgRejected.take_literal
Core0.OgRejected.match_text -> Core0.OgRejected.match_text
Core0.OgRejected.text_builtin -> Core0.OgRejected.text_builtin
Core0.OgRejected.alt_bind -> Core0.OgRejected.alt_bind
Core0.OgRejected.view_read -> Core0.OgRejected.view_read
Core0.OgRejected.view_return -> Core0.OgRejected.view_return
Core0.OgRejected.instance -> Core0.OgRejected.instance_bad
Core0.OgRejected.hoist -> Core0.OgRejected.hoist
Core0.OgRejected.element_copy -> Core0.OgRejected.element_copy
Core0.OgRejected.element_test -> Core0.OgRejected.element_test
Core0.OgRejected.store_held -> Core0.OgRejected.store_held
Core0.OgRejected.element_write -> Core0.OgRejected.element_write
Core0.OgRejected.defer_write -> Core0.OgRejected.defer_write
Core0.OgRejected.element_lend -> Core0.OgRejected.element_lend
Core0.OgRejected.element_match -> Core0.OgRejected.element_match
Core0.OgRejected.element_store -> Core0.OgRejected.element_store
Core0.OgRejected.copy_lend -> Core0.OgRejected.copy_lend
Core0.OgRejected.copy_array -> Core0.OgRejected.copy_array
Core0.OgRejected.copy_view -> Core0.OgRejected.copy_view
Core0.OgRejected.element_arg -> Core0.OgRejected.element_arg
Core0.OgRejected.element_bind -> Core0.OgRejected.element_bind
Core0.OgRejected.element_builtin -> Core0.OgRejected.element_builtin
Core0.OgRejected.unused_binding -> Core0.OgRejected.unused_binding
Core0.OgRejected.unused_derived -> Core0.OgRejected.unused_derived
Core0.OgRejected.box_contents -> Core0.OgRejected.box_contents
Core0.OgRejected.hoist_branch -> Core0.OgRejected.hoist_branch
Core0.OgRejected.hoist_logic -> Core0.OgRejected.hoist_logic
Core0.OgRejected.built_lend -> Core0.OgRejected.built_lend
Core0.OgRejected.settled_test -> Core0.OgRejected.settled_test
Core0.OgRejected.receiver_read -> Core0.OgRejected.receiver_read
Core0.OgRejected.foreign_pointer -> Core0.OgRejected.foreign_pointer
Core0.OgRejected.own_index -> Core0.OgRejected.own_index
Core0.OgRejected.text_iter -> Core0.OgRejected.text_iter
Core0.OgRejected.static_text -> Core0.OgRejected.static_text
Core0.OgRejected.slice_bounds -> Core0.OgRejected.slice_bounds
Core0.OgRejected.call_view -> Core0.OgRejected.call_view
Core0.OgRejected.call_view_hold -> Core0.OgRejected.call_view_hold
Core0.OgRejected.ref_later -> Core0.OgRejected.ref_later
Core0.OgRejected.ref_early -> Core0.OgRejected.ref_early
Core0.OgRejected.if_branch -> Core0.OgRejected.if_branch
Core0.OgRejected.if_keep -> Core0.OgRejected.if_keep
Core0.OgRejected.receiver_later -> Core0.OgRejected.receiver_later
Core0.OgRejected.head_lend -> Core0.OgRejected.head_lend
Core0.OgRejected.ref_param -> Core0.OgRejected.ref_param
Core0.OgRejected.owned_first -> Core0.OgRejected.owned_first
Core0.OgRejected.owned_second -> Core0.OgRejected.owned_second
Core0.OgRejected.print_hold -> Core0.OgRejected.print_hold
Core0.OgRejected.for_temp -> Core0.OgRejected.for_temp
Core0.OgRejected.view_branch -> Core0.OgRejected.view_branch
```

### `Core0.OgReturnAfter` (10)

```text
Core0.OgReturnAfter.g -> Core0.OgReturnAfter.g
Core0.OgReturnAfter.ifc -> Core0.OgReturnAfter.ifc
Core0.OgReturnAfter.own -> Core0.OgReturnAfter.own
Core0.OgReturnAfter.ph -> Core0.OgReturnAfter.ph
Core0.OgReturnAfter.evidence -> Core0.OgReturnAfter.evidence
Core0.OgReturnAfter.main_rows -> Core0.OgReturnAfter.main_rows
Core0.OgReturnAfter.start -> Core0.OgReturnAfter.start
Core0.OgReturnAfter.result -> Core0.OgReturnAfter.result
Core0.OgReturnAfter.after -> Core0.OgReturnAfter.after
Core0.OgReturnAfter.verdict -> Core0.OgReturnAfter.verdict
```

### `Core0.OgReturnLive` (10)

```text
Core0.OgReturnLive.g -> Core0.OgReturnLive.g
Core0.OgReturnLive.ifc -> Core0.OgReturnLive.ifc
Core0.OgReturnLive.own -> Core0.OgReturnLive.own
Core0.OgReturnLive.ph -> Core0.OgReturnLive.ph
Core0.OgReturnLive.evidence -> Core0.OgReturnLive.evidence
Core0.OgReturnLive.main_rows -> Core0.OgReturnLive.main_rows
Core0.OgReturnLive.start -> Core0.OgReturnLive.start
Core0.OgReturnLive.result -> Core0.OgReturnLive.result
Core0.OgReturnLive.after -> Core0.OgReturnLive.after
Core0.OgReturnLive.verdict -> Core0.OgReturnLive.verdict
```

### `Core0.OgReturnNames` (10)

```text
Core0.OgReturnNames.g -> Core0.OgReturnNames.g
Core0.OgReturnNames.ifc -> Core0.OgReturnNames.ifc
Core0.OgReturnNames.own -> Core0.OgReturnNames.own
Core0.OgReturnNames.ph -> Core0.OgReturnNames.ph
Core0.OgReturnNames.evidence -> Core0.OgReturnNames.evidence
Core0.OgReturnNames.main_rows -> Core0.OgReturnNames.main_rows
Core0.OgReturnNames.start -> Core0.OgReturnNames.start
Core0.OgReturnNames.result -> Core0.OgReturnNames.result
Core0.OgReturnNames.after -> Core0.OgReturnNames.after
Core0.OgReturnNames.verdict -> Core0.OgReturnNames.verdict
```

### `Core0.OgRuns` (1)

```text
Core0.OgRuns.sample1_runs -> Core0.OgRuns.sample1_runs
```

### `Core0.OgSample1` (10)

```text
Core0.OgSample1.g -> Core0.OgSample1.g
Core0.OgSample1.ifc -> Core0.OgSample1.ifc
Core0.OgSample1.own -> Core0.OgSample1.own
Core0.OgSample1.ph -> Core0.OgSample1.ph
Core0.OgSample1.evidence -> Core0.OgSample1.evidence
Core0.OgSample1.main_rows -> Core0.OgSample1.main_rows
Core0.OgSample1.start -> Core0.OgSample1.start
Core0.OgSample1.result -> Core0.OgSample1.result
Core0.OgSample1.after -> Core0.OgSample1.after
Core0.OgSample1.verdict -> Core0.OgSample1.verdict
```

### `Core0.OgSettledTest` (10)

```text
Core0.OgSettledTest.g -> Core0.OgSettledTest.g
Core0.OgSettledTest.ifc -> Core0.OgSettledTest.ifc
Core0.OgSettledTest.own -> Core0.OgSettledTest.own
Core0.OgSettledTest.ph -> Core0.OgSettledTest.ph
Core0.OgSettledTest.evidence -> Core0.OgSettledTest.evidence
Core0.OgSettledTest.main_rows -> Core0.OgSettledTest.main_rows
Core0.OgSettledTest.start -> Core0.OgSettledTest.start
Core0.OgSettledTest.result -> Core0.OgSettledTest.result
Core0.OgSettledTest.after -> Core0.OgSettledTest.after
Core0.OgSettledTest.verdict -> Core0.OgSettledTest.verdict
```

### `Core0.OgSettledTestBad` (10)

```text
Core0.OgSettledTestBad.g -> Core0.OgSettledTestBad.g
Core0.OgSettledTestBad.ifc -> Core0.OgSettledTestBad.ifc
Core0.OgSettledTestBad.own -> Core0.OgSettledTestBad.own
Core0.OgSettledTestBad.ph -> Core0.OgSettledTestBad.ph
Core0.OgSettledTestBad.evidence -> Core0.OgSettledTestBad.evidence
Core0.OgSettledTestBad.main_rows -> Core0.OgSettledTestBad.main_rows
Core0.OgSettledTestBad.start -> Core0.OgSettledTestBad.start
Core0.OgSettledTestBad.result -> Core0.OgSettledTestBad.result
Core0.OgSettledTestBad.after -> Core0.OgSettledTestBad.after
Core0.OgSettledTestBad.verdict -> Core0.OgSettledTestBad.verdict
```

### `Core0.OgSliceBounds` (10)

```text
Core0.OgSliceBounds.g -> Core0.OgSliceBounds.g
Core0.OgSliceBounds.ifc -> Core0.OgSliceBounds.ifc
Core0.OgSliceBounds.own -> Core0.OgSliceBounds.own
Core0.OgSliceBounds.ph -> Core0.OgSliceBounds.ph
Core0.OgSliceBounds.evidence -> Core0.OgSliceBounds.evidence
Core0.OgSliceBounds.main_rows -> Core0.OgSliceBounds.main_rows
Core0.OgSliceBounds.start -> Core0.OgSliceBounds.start
Core0.OgSliceBounds.result -> Core0.OgSliceBounds.result
Core0.OgSliceBounds.after -> Core0.OgSliceBounds.after
Core0.OgSliceBounds.verdict -> Core0.OgSliceBounds.verdict
```

### `Core0.OgSliceBoundsBad` (10)

```text
Core0.OgSliceBoundsBad.g -> Core0.OgSliceBoundsBad.g
Core0.OgSliceBoundsBad.ifc -> Core0.OgSliceBoundsBad.ifc
Core0.OgSliceBoundsBad.own -> Core0.OgSliceBoundsBad.own
Core0.OgSliceBoundsBad.ph -> Core0.OgSliceBoundsBad.ph
Core0.OgSliceBoundsBad.evidence -> Core0.OgSliceBoundsBad.evidence
Core0.OgSliceBoundsBad.main_rows -> Core0.OgSliceBoundsBad.main_rows
Core0.OgSliceBoundsBad.start -> Core0.OgSliceBoundsBad.start
Core0.OgSliceBoundsBad.result -> Core0.OgSliceBoundsBad.result
Core0.OgSliceBoundsBad.after -> Core0.OgSliceBoundsBad.after
Core0.OgSliceBoundsBad.verdict -> Core0.OgSliceBoundsBad.verdict
```

### `Core0.OgSliceParam` (10)

```text
Core0.OgSliceParam.g -> Core0.OgSliceParam.g
Core0.OgSliceParam.ifc -> Core0.OgSliceParam.ifc
Core0.OgSliceParam.own -> Core0.OgSliceParam.own
Core0.OgSliceParam.ph -> Core0.OgSliceParam.ph
Core0.OgSliceParam.evidence -> Core0.OgSliceParam.evidence
Core0.OgSliceParam.main_rows -> Core0.OgSliceParam.main_rows
Core0.OgSliceParam.start -> Core0.OgSliceParam.start
Core0.OgSliceParam.result -> Core0.OgSliceParam.result
Core0.OgSliceParam.after -> Core0.OgSliceParam.after
Core0.OgSliceParam.verdict -> Core0.OgSliceParam.verdict
```

### `Core0.OgStaticText` (10)

```text
Core0.OgStaticText.g -> Core0.OgStaticText.g
Core0.OgStaticText.ifc -> Core0.OgStaticText.ifc
Core0.OgStaticText.own -> Core0.OgStaticText.own
Core0.OgStaticText.ph -> Core0.OgStaticText.ph
Core0.OgStaticText.evidence -> Core0.OgStaticText.evidence
Core0.OgStaticText.main_rows -> Core0.OgStaticText.main_rows
Core0.OgStaticText.start -> Core0.OgStaticText.start
Core0.OgStaticText.result -> Core0.OgStaticText.result
Core0.OgStaticText.after -> Core0.OgStaticText.after
Core0.OgStaticText.verdict -> Core0.OgStaticText.verdict
```

### `Core0.OgStaticTextBad` (10)

```text
Core0.OgStaticTextBad.g -> Core0.OgStaticTextBad.g
Core0.OgStaticTextBad.ifc -> Core0.OgStaticTextBad.ifc
Core0.OgStaticTextBad.own -> Core0.OgStaticTextBad.own
Core0.OgStaticTextBad.ph -> Core0.OgStaticTextBad.ph
Core0.OgStaticTextBad.evidence -> Core0.OgStaticTextBad.evidence
Core0.OgStaticTextBad.main_rows -> Core0.OgStaticTextBad.main_rows
Core0.OgStaticTextBad.start -> Core0.OgStaticTextBad.start
Core0.OgStaticTextBad.result -> Core0.OgStaticTextBad.result
Core0.OgStaticTextBad.after -> Core0.OgStaticTextBad.after
Core0.OgStaticTextBad.verdict -> Core0.OgStaticTextBad.verdict
```

### `Core0.OgStoreHeld` (10)

```text
Core0.OgStoreHeld.g -> Core0.OgStoreHeld.g
Core0.OgStoreHeld.ifc -> Core0.OgStoreHeld.ifc
Core0.OgStoreHeld.own -> Core0.OgStoreHeld.own
Core0.OgStoreHeld.ph -> Core0.OgStoreHeld.ph
Core0.OgStoreHeld.evidence -> Core0.OgStoreHeld.evidence
Core0.OgStoreHeld.main_rows -> Core0.OgStoreHeld.main_rows
Core0.OgStoreHeld.start -> Core0.OgStoreHeld.start
Core0.OgStoreHeld.result -> Core0.OgStoreHeld.result
Core0.OgStoreHeld.after -> Core0.OgStoreHeld.after
Core0.OgStoreHeld.verdict -> Core0.OgStoreHeld.verdict
```

### `Core0.OgStoreHeldBad` (10)

```text
Core0.OgStoreHeldBad.g -> Core0.OgStoreHeldBad.g
Core0.OgStoreHeldBad.ifc -> Core0.OgStoreHeldBad.ifc
Core0.OgStoreHeldBad.own -> Core0.OgStoreHeldBad.own
Core0.OgStoreHeldBad.ph -> Core0.OgStoreHeldBad.ph
Core0.OgStoreHeldBad.evidence -> Core0.OgStoreHeldBad.evidence
Core0.OgStoreHeldBad.main_rows -> Core0.OgStoreHeldBad.main_rows
Core0.OgStoreHeldBad.start -> Core0.OgStoreHeldBad.start
Core0.OgStoreHeldBad.result -> Core0.OgStoreHeldBad.result
Core0.OgStoreHeldBad.after -> Core0.OgStoreHeldBad.after
Core0.OgStoreHeldBad.verdict -> Core0.OgStoreHeldBad.verdict
```

### `Core0.OgStrName` (10)

```text
Core0.OgStrName.g -> Core0.OgStrName.g
Core0.OgStrName.ifc -> Core0.OgStrName.ifc
Core0.OgStrName.own -> Core0.OgStrName.own
Core0.OgStrName.ph -> Core0.OgStrName.ph
Core0.OgStrName.evidence -> Core0.OgStrName.evidence
Core0.OgStrName.main_rows -> Core0.OgStrName.main_rows
Core0.OgStrName.start -> Core0.OgStrName.start
Core0.OgStrName.result -> Core0.OgStrName.result
Core0.OgStrName.after -> Core0.OgStrName.after
Core0.OgStrName.verdict -> Core0.OgStrName.verdict
```

### `Core0.OgStrParam` (10)

```text
Core0.OgStrParam.g -> Core0.OgStrParam.g
Core0.OgStrParam.ifc -> Core0.OgStrParam.ifc
Core0.OgStrParam.own -> Core0.OgStrParam.own
Core0.OgStrParam.ph -> Core0.OgStrParam.ph
Core0.OgStrParam.evidence -> Core0.OgStrParam.evidence
Core0.OgStrParam.main_rows -> Core0.OgStrParam.main_rows
Core0.OgStrParam.start -> Core0.OgStrParam.start
Core0.OgStrParam.result -> Core0.OgStrParam.result
Core0.OgStrParam.after -> Core0.OgStrParam.after
Core0.OgStrParam.verdict -> Core0.OgStrParam.verdict
```

### `Core0.OgStrResult` (10)

```text
Core0.OgStrResult.g -> Core0.OgStrResult.g
Core0.OgStrResult.ifc -> Core0.OgStrResult.ifc
Core0.OgStrResult.own -> Core0.OgStrResult.own
Core0.OgStrResult.ph -> Core0.OgStrResult.ph
Core0.OgStrResult.evidence -> Core0.OgStrResult.evidence
Core0.OgStrResult.main_rows -> Core0.OgStrResult.main_rows
Core0.OgStrResult.start -> Core0.OgStrResult.start
Core0.OgStrResult.result -> Core0.OgStrResult.result
Core0.OgStrResult.after -> Core0.OgStrResult.after
Core0.OgStrResult.verdict -> Core0.OgStrResult.verdict
```

### `Core0.OgTakeLiteral` (10)

```text
Core0.OgTakeLiteral.g -> Core0.OgTakeLiteral.g
Core0.OgTakeLiteral.ifc -> Core0.OgTakeLiteral.ifc
Core0.OgTakeLiteral.own -> Core0.OgTakeLiteral.own
Core0.OgTakeLiteral.ph -> Core0.OgTakeLiteral.ph
Core0.OgTakeLiteral.evidence -> Core0.OgTakeLiteral.evidence
Core0.OgTakeLiteral.main_rows -> Core0.OgTakeLiteral.main_rows
Core0.OgTakeLiteral.start -> Core0.OgTakeLiteral.start
Core0.OgTakeLiteral.result -> Core0.OgTakeLiteral.result
Core0.OgTakeLiteral.after -> Core0.OgTakeLiteral.after
Core0.OgTakeLiteral.verdict -> Core0.OgTakeLiteral.verdict
```

### `Core0.OgTakeLiteralBad` (10)

```text
Core0.OgTakeLiteralBad.g -> Core0.OgTakeLiteralBad.g
Core0.OgTakeLiteralBad.ifc -> Core0.OgTakeLiteralBad.ifc
Core0.OgTakeLiteralBad.own -> Core0.OgTakeLiteralBad.own
Core0.OgTakeLiteralBad.ph -> Core0.OgTakeLiteralBad.ph
Core0.OgTakeLiteralBad.evidence -> Core0.OgTakeLiteralBad.evidence
Core0.OgTakeLiteralBad.main_rows -> Core0.OgTakeLiteralBad.main_rows
Core0.OgTakeLiteralBad.start -> Core0.OgTakeLiteralBad.start
Core0.OgTakeLiteralBad.result -> Core0.OgTakeLiteralBad.result
Core0.OgTakeLiteralBad.after -> Core0.OgTakeLiteralBad.after
Core0.OgTakeLiteralBad.verdict -> Core0.OgTakeLiteralBad.verdict
```

### `Core0.OgTempIs` (10)

```text
Core0.OgTempIs.g -> Core0.OgTempIs.g
Core0.OgTempIs.ifc -> Core0.OgTempIs.ifc
Core0.OgTempIs.own -> Core0.OgTempIs.own
Core0.OgTempIs.ph -> Core0.OgTempIs.ph
Core0.OgTempIs.evidence -> Core0.OgTempIs.evidence
Core0.OgTempIs.main_rows -> Core0.OgTempIs.main_rows
Core0.OgTempIs.start -> Core0.OgTempIs.start
Core0.OgTempIs.result -> Core0.OgTempIs.result
Core0.OgTempIs.after -> Core0.OgTempIs.after
Core0.OgTempIs.verdict -> Core0.OgTempIs.verdict
```

### `Core0.OgTempIsBad` (10)

```text
Core0.OgTempIsBad.g -> Core0.OgTempIsBad.g
Core0.OgTempIsBad.ifc -> Core0.OgTempIsBad.ifc
Core0.OgTempIsBad.own -> Core0.OgTempIsBad.own
Core0.OgTempIsBad.ph -> Core0.OgTempIsBad.ph
Core0.OgTempIsBad.evidence -> Core0.OgTempIsBad.evidence
Core0.OgTempIsBad.main_rows -> Core0.OgTempIsBad.main_rows
Core0.OgTempIsBad.start -> Core0.OgTempIsBad.start
Core0.OgTempIsBad.result -> Core0.OgTempIsBad.result
Core0.OgTempIsBad.after -> Core0.OgTempIsBad.after
Core0.OgTempIsBad.verdict -> Core0.OgTempIsBad.verdict
```

### `Core0.OgTempScrutinee` (10)

```text
Core0.OgTempScrutinee.g -> Core0.OgTempScrutinee.g
Core0.OgTempScrutinee.ifc -> Core0.OgTempScrutinee.ifc
Core0.OgTempScrutinee.own -> Core0.OgTempScrutinee.own
Core0.OgTempScrutinee.ph -> Core0.OgTempScrutinee.ph
Core0.OgTempScrutinee.evidence -> Core0.OgTempScrutinee.evidence
Core0.OgTempScrutinee.main_rows -> Core0.OgTempScrutinee.main_rows
Core0.OgTempScrutinee.start -> Core0.OgTempScrutinee.start
Core0.OgTempScrutinee.result -> Core0.OgTempScrutinee.result
Core0.OgTempScrutinee.after -> Core0.OgTempScrutinee.after
Core0.OgTempScrutinee.verdict -> Core0.OgTempScrutinee.verdict
```

### `Core0.OgTempScrutineeBad` (10)

```text
Core0.OgTempScrutineeBad.g -> Core0.OgTempScrutineeBad.g
Core0.OgTempScrutineeBad.ifc -> Core0.OgTempScrutineeBad.ifc
Core0.OgTempScrutineeBad.own -> Core0.OgTempScrutineeBad.own
Core0.OgTempScrutineeBad.ph -> Core0.OgTempScrutineeBad.ph
Core0.OgTempScrutineeBad.evidence -> Core0.OgTempScrutineeBad.evidence
Core0.OgTempScrutineeBad.main_rows -> Core0.OgTempScrutineeBad.main_rows
Core0.OgTempScrutineeBad.start -> Core0.OgTempScrutineeBad.start
Core0.OgTempScrutineeBad.result -> Core0.OgTempScrutineeBad.result
Core0.OgTempScrutineeBad.after -> Core0.OgTempScrutineeBad.after
Core0.OgTempScrutineeBad.verdict -> Core0.OgTempScrutineeBad.verdict
```

### `Core0.OgTempScrutineeCapture` (10)

```text
Core0.OgTempScrutineeCapture.g -> Core0.OgTempScrutineeCapture.g
Core0.OgTempScrutineeCapture.ifc -> Core0.OgTempScrutineeCapture.ifc
Core0.OgTempScrutineeCapture.own -> Core0.OgTempScrutineeCapture.own
Core0.OgTempScrutineeCapture.ph -> Core0.OgTempScrutineeCapture.ph
Core0.OgTempScrutineeCapture.evidence -> Core0.OgTempScrutineeCapture.evidence
Core0.OgTempScrutineeCapture.main_rows -> Core0.OgTempScrutineeCapture.main_rows
Core0.OgTempScrutineeCapture.start -> Core0.OgTempScrutineeCapture.start
Core0.OgTempScrutineeCapture.result -> Core0.OgTempScrutineeCapture.result
Core0.OgTempScrutineeCapture.after -> Core0.OgTempScrutineeCapture.after
Core0.OgTempScrutineeCapture.verdict -> Core0.OgTempScrutineeCapture.verdict
```

### `Core0.OgTextBuiltin` (10)

```text
Core0.OgTextBuiltin.g -> Core0.OgTextBuiltin.g
Core0.OgTextBuiltin.ifc -> Core0.OgTextBuiltin.ifc
Core0.OgTextBuiltin.own -> Core0.OgTextBuiltin.own
Core0.OgTextBuiltin.ph -> Core0.OgTextBuiltin.ph
Core0.OgTextBuiltin.evidence -> Core0.OgTextBuiltin.evidence
Core0.OgTextBuiltin.main_rows -> Core0.OgTextBuiltin.main_rows
Core0.OgTextBuiltin.start -> Core0.OgTextBuiltin.start
Core0.OgTextBuiltin.result -> Core0.OgTextBuiltin.result
Core0.OgTextBuiltin.after -> Core0.OgTextBuiltin.after
Core0.OgTextBuiltin.verdict -> Core0.OgTextBuiltin.verdict
```

### `Core0.OgTextBuiltinBad` (10)

```text
Core0.OgTextBuiltinBad.g -> Core0.OgTextBuiltinBad.g
Core0.OgTextBuiltinBad.ifc -> Core0.OgTextBuiltinBad.ifc
Core0.OgTextBuiltinBad.own -> Core0.OgTextBuiltinBad.own
Core0.OgTextBuiltinBad.ph -> Core0.OgTextBuiltinBad.ph
Core0.OgTextBuiltinBad.evidence -> Core0.OgTextBuiltinBad.evidence
Core0.OgTextBuiltinBad.main_rows -> Core0.OgTextBuiltinBad.main_rows
Core0.OgTextBuiltinBad.start -> Core0.OgTextBuiltinBad.start
Core0.OgTextBuiltinBad.result -> Core0.OgTextBuiltinBad.result
Core0.OgTextBuiltinBad.after -> Core0.OgTextBuiltinBad.after
Core0.OgTextBuiltinBad.verdict -> Core0.OgTextBuiltinBad.verdict
```

### `Core0.OgTextCompare` (10)

```text
Core0.OgTextCompare.g -> Core0.OgTextCompare.g
Core0.OgTextCompare.ifc -> Core0.OgTextCompare.ifc
Core0.OgTextCompare.own -> Core0.OgTextCompare.own
Core0.OgTextCompare.ph -> Core0.OgTextCompare.ph
Core0.OgTextCompare.evidence -> Core0.OgTextCompare.evidence
Core0.OgTextCompare.main_rows -> Core0.OgTextCompare.main_rows
Core0.OgTextCompare.start -> Core0.OgTextCompare.start
Core0.OgTextCompare.result -> Core0.OgTextCompare.result
Core0.OgTextCompare.after -> Core0.OgTextCompare.after
Core0.OgTextCompare.verdict -> Core0.OgTextCompare.verdict
```

### `Core0.OgTextCompareBad` (10)

```text
Core0.OgTextCompareBad.g -> Core0.OgTextCompareBad.g
Core0.OgTextCompareBad.ifc -> Core0.OgTextCompareBad.ifc
Core0.OgTextCompareBad.own -> Core0.OgTextCompareBad.own
Core0.OgTextCompareBad.ph -> Core0.OgTextCompareBad.ph
Core0.OgTextCompareBad.evidence -> Core0.OgTextCompareBad.evidence
Core0.OgTextCompareBad.main_rows -> Core0.OgTextCompareBad.main_rows
Core0.OgTextCompareBad.start -> Core0.OgTextCompareBad.start
Core0.OgTextCompareBad.result -> Core0.OgTextCompareBad.result
Core0.OgTextCompareBad.after -> Core0.OgTextCompareBad.after
Core0.OgTextCompareBad.verdict -> Core0.OgTextCompareBad.verdict
```

### `Core0.OgTextIter` (10)

```text
Core0.OgTextIter.g -> Core0.OgTextIter.g
Core0.OgTextIter.ifc -> Core0.OgTextIter.ifc
Core0.OgTextIter.own -> Core0.OgTextIter.own
Core0.OgTextIter.ph -> Core0.OgTextIter.ph
Core0.OgTextIter.evidence -> Core0.OgTextIter.evidence
Core0.OgTextIter.main_rows -> Core0.OgTextIter.main_rows
Core0.OgTextIter.start -> Core0.OgTextIter.start
Core0.OgTextIter.result -> Core0.OgTextIter.result
Core0.OgTextIter.after -> Core0.OgTextIter.after
Core0.OgTextIter.verdict -> Core0.OgTextIter.verdict
```

### `Core0.OgTextIterBad` (10)

```text
Core0.OgTextIterBad.g -> Core0.OgTextIterBad.g
Core0.OgTextIterBad.ifc -> Core0.OgTextIterBad.ifc
Core0.OgTextIterBad.own -> Core0.OgTextIterBad.own
Core0.OgTextIterBad.ph -> Core0.OgTextIterBad.ph
Core0.OgTextIterBad.evidence -> Core0.OgTextIterBad.evidence
Core0.OgTextIterBad.main_rows -> Core0.OgTextIterBad.main_rows
Core0.OgTextIterBad.start -> Core0.OgTextIterBad.start
Core0.OgTextIterBad.result -> Core0.OgTextIterBad.result
Core0.OgTextIterBad.after -> Core0.OgTextIterBad.after
Core0.OgTextIterBad.verdict -> Core0.OgTextIterBad.verdict
```

### `Core0.OgUnusedBinding` (10)

```text
Core0.OgUnusedBinding.g -> Core0.OgUnusedBinding.g
Core0.OgUnusedBinding.ifc -> Core0.OgUnusedBinding.ifc
Core0.OgUnusedBinding.own -> Core0.OgUnusedBinding.own
Core0.OgUnusedBinding.ph -> Core0.OgUnusedBinding.ph
Core0.OgUnusedBinding.evidence -> Core0.OgUnusedBinding.evidence
Core0.OgUnusedBinding.main_rows -> Core0.OgUnusedBinding.main_rows
Core0.OgUnusedBinding.start -> Core0.OgUnusedBinding.start
Core0.OgUnusedBinding.result -> Core0.OgUnusedBinding.result
Core0.OgUnusedBinding.after -> Core0.OgUnusedBinding.after
Core0.OgUnusedBinding.verdict -> Core0.OgUnusedBinding.verdict
```

### `Core0.OgUnusedBindingBad` (10)

```text
Core0.OgUnusedBindingBad.g -> Core0.OgUnusedBindingBad.g
Core0.OgUnusedBindingBad.ifc -> Core0.OgUnusedBindingBad.ifc
Core0.OgUnusedBindingBad.own -> Core0.OgUnusedBindingBad.own
Core0.OgUnusedBindingBad.ph -> Core0.OgUnusedBindingBad.ph
Core0.OgUnusedBindingBad.evidence -> Core0.OgUnusedBindingBad.evidence
Core0.OgUnusedBindingBad.main_rows -> Core0.OgUnusedBindingBad.main_rows
Core0.OgUnusedBindingBad.start -> Core0.OgUnusedBindingBad.start
Core0.OgUnusedBindingBad.result -> Core0.OgUnusedBindingBad.result
Core0.OgUnusedBindingBad.after -> Core0.OgUnusedBindingBad.after
Core0.OgUnusedBindingBad.verdict -> Core0.OgUnusedBindingBad.verdict
```

### `Core0.OgUnusedDerivedBad` (10)

```text
Core0.OgUnusedDerivedBad.g -> Core0.OgUnusedDerivedBad.g
Core0.OgUnusedDerivedBad.ifc -> Core0.OgUnusedDerivedBad.ifc
Core0.OgUnusedDerivedBad.own -> Core0.OgUnusedDerivedBad.own
Core0.OgUnusedDerivedBad.ph -> Core0.OgUnusedDerivedBad.ph
Core0.OgUnusedDerivedBad.evidence -> Core0.OgUnusedDerivedBad.evidence
Core0.OgUnusedDerivedBad.main_rows -> Core0.OgUnusedDerivedBad.main_rows
Core0.OgUnusedDerivedBad.start -> Core0.OgUnusedDerivedBad.start
Core0.OgUnusedDerivedBad.result -> Core0.OgUnusedDerivedBad.result
Core0.OgUnusedDerivedBad.after -> Core0.OgUnusedDerivedBad.after
Core0.OgUnusedDerivedBad.verdict -> Core0.OgUnusedDerivedBad.verdict
```

### `Core0.OgViewBranch` (10)

```text
Core0.OgViewBranch.g -> Core0.OgViewBranch.g
Core0.OgViewBranch.ifc -> Core0.OgViewBranch.ifc
Core0.OgViewBranch.own -> Core0.OgViewBranch.own
Core0.OgViewBranch.ph -> Core0.OgViewBranch.ph
Core0.OgViewBranch.evidence -> Core0.OgViewBranch.evidence
Core0.OgViewBranch.main_rows -> Core0.OgViewBranch.main_rows
Core0.OgViewBranch.start -> Core0.OgViewBranch.start
Core0.OgViewBranch.result -> Core0.OgViewBranch.result
Core0.OgViewBranch.after -> Core0.OgViewBranch.after
Core0.OgViewBranch.verdict -> Core0.OgViewBranch.verdict
```

### `Core0.OgViewBranchBad` (10)

```text
Core0.OgViewBranchBad.g -> Core0.OgViewBranchBad.g
Core0.OgViewBranchBad.ifc -> Core0.OgViewBranchBad.ifc
Core0.OgViewBranchBad.own -> Core0.OgViewBranchBad.own
Core0.OgViewBranchBad.ph -> Core0.OgViewBranchBad.ph
Core0.OgViewBranchBad.evidence -> Core0.OgViewBranchBad.evidence
Core0.OgViewBranchBad.main_rows -> Core0.OgViewBranchBad.main_rows
Core0.OgViewBranchBad.start -> Core0.OgViewBranchBad.start
Core0.OgViewBranchBad.result -> Core0.OgViewBranchBad.result
Core0.OgViewBranchBad.after -> Core0.OgViewBranchBad.after
Core0.OgViewBranchBad.verdict -> Core0.OgViewBranchBad.verdict
```

### `Core0.OgViewField` (10)

```text
Core0.OgViewField.g -> Core0.OgViewField.g
Core0.OgViewField.ifc -> Core0.OgViewField.ifc
Core0.OgViewField.own -> Core0.OgViewField.own
Core0.OgViewField.ph -> Core0.OgViewField.ph
Core0.OgViewField.evidence -> Core0.OgViewField.evidence
Core0.OgViewField.main_rows -> Core0.OgViewField.main_rows
Core0.OgViewField.start -> Core0.OgViewField.start
Core0.OgViewField.result -> Core0.OgViewField.result
Core0.OgViewField.after -> Core0.OgViewField.after
Core0.OgViewField.verdict -> Core0.OgViewField.verdict
```

### `Core0.OgViewListAlias` (10)

```text
Core0.OgViewListAlias.g -> Core0.OgViewListAlias.g
Core0.OgViewListAlias.ifc -> Core0.OgViewListAlias.ifc
Core0.OgViewListAlias.own -> Core0.OgViewListAlias.own
Core0.OgViewListAlias.ph -> Core0.OgViewListAlias.ph
Core0.OgViewListAlias.evidence -> Core0.OgViewListAlias.evidence
Core0.OgViewListAlias.main_rows -> Core0.OgViewListAlias.main_rows
Core0.OgViewListAlias.start -> Core0.OgViewListAlias.start
Core0.OgViewListAlias.result -> Core0.OgViewListAlias.result
Core0.OgViewListAlias.after -> Core0.OgViewListAlias.after
Core0.OgViewListAlias.verdict -> Core0.OgViewListAlias.verdict
```

### `Core0.OgViewListSort` (10)

```text
Core0.OgViewListSort.g -> Core0.OgViewListSort.g
Core0.OgViewListSort.ifc -> Core0.OgViewListSort.ifc
Core0.OgViewListSort.own -> Core0.OgViewListSort.own
Core0.OgViewListSort.ph -> Core0.OgViewListSort.ph
Core0.OgViewListSort.evidence -> Core0.OgViewListSort.evidence
Core0.OgViewListSort.main_rows -> Core0.OgViewListSort.main_rows
Core0.OgViewListSort.start -> Core0.OgViewListSort.start
Core0.OgViewListSort.result -> Core0.OgViewListSort.result
Core0.OgViewListSort.after -> Core0.OgViewListSort.after
Core0.OgViewListSort.verdict -> Core0.OgViewListSort.verdict
```

### `Core0.OgViewRead` (10)

```text
Core0.OgViewRead.g -> Core0.OgViewRead.g
Core0.OgViewRead.ifc -> Core0.OgViewRead.ifc
Core0.OgViewRead.own -> Core0.OgViewRead.own
Core0.OgViewRead.ph -> Core0.OgViewRead.ph
Core0.OgViewRead.evidence -> Core0.OgViewRead.evidence
Core0.OgViewRead.main_rows -> Core0.OgViewRead.main_rows
Core0.OgViewRead.start -> Core0.OgViewRead.start
Core0.OgViewRead.result -> Core0.OgViewRead.result
Core0.OgViewRead.after -> Core0.OgViewRead.after
Core0.OgViewRead.verdict -> Core0.OgViewRead.verdict
```

### `Core0.OgViewReadBad` (10)

```text
Core0.OgViewReadBad.g -> Core0.OgViewReadBad.g
Core0.OgViewReadBad.ifc -> Core0.OgViewReadBad.ifc
Core0.OgViewReadBad.own -> Core0.OgViewReadBad.own
Core0.OgViewReadBad.ph -> Core0.OgViewReadBad.ph
Core0.OgViewReadBad.evidence -> Core0.OgViewReadBad.evidence
Core0.OgViewReadBad.main_rows -> Core0.OgViewReadBad.main_rows
Core0.OgViewReadBad.start -> Core0.OgViewReadBad.start
Core0.OgViewReadBad.result -> Core0.OgViewReadBad.result
Core0.OgViewReadBad.after -> Core0.OgViewReadBad.after
Core0.OgViewReadBad.verdict -> Core0.OgViewReadBad.verdict
```

### `Core0.OgViewReturnBad` (10)

```text
Core0.OgViewReturnBad.g -> Core0.OgViewReturnBad.g
Core0.OgViewReturnBad.ifc -> Core0.OgViewReturnBad.ifc
Core0.OgViewReturnBad.own -> Core0.OgViewReturnBad.own
Core0.OgViewReturnBad.ph -> Core0.OgViewReturnBad.ph
Core0.OgViewReturnBad.evidence -> Core0.OgViewReturnBad.evidence
Core0.OgViewReturnBad.main_rows -> Core0.OgViewReturnBad.main_rows
Core0.OgViewReturnBad.start -> Core0.OgViewReturnBad.start
Core0.OgViewReturnBad.result -> Core0.OgViewReturnBad.result
Core0.OgViewReturnBad.after -> Core0.OgViewReturnBad.after
Core0.OgViewReturnBad.verdict -> Core0.OgViewReturnBad.verdict
```

### `Core0.OgWhileLogic` (10)

```text
Core0.OgWhileLogic.g -> Core0.OgWhileLogic.g
Core0.OgWhileLogic.ifc -> Core0.OgWhileLogic.ifc
Core0.OgWhileLogic.own -> Core0.OgWhileLogic.own
Core0.OgWhileLogic.ph -> Core0.OgWhileLogic.ph
Core0.OgWhileLogic.evidence -> Core0.OgWhileLogic.evidence
Core0.OgWhileLogic.main_rows -> Core0.OgWhileLogic.main_rows
Core0.OgWhileLogic.start -> Core0.OgWhileLogic.start
Core0.OgWhileLogic.result -> Core0.OgWhileLogic.result
Core0.OgWhileLogic.after -> Core0.OgWhileLogic.after
Core0.OgWhileLogic.verdict -> Core0.OgWhileLogic.verdict
```

### `Core0.OgWhileLogicBad` (10)

```text
Core0.OgWhileLogicBad.g -> Core0.OgWhileLogicBad.g
Core0.OgWhileLogicBad.ifc -> Core0.OgWhileLogicBad.ifc
Core0.OgWhileLogicBad.own -> Core0.OgWhileLogicBad.own
Core0.OgWhileLogicBad.ph -> Core0.OgWhileLogicBad.ph
Core0.OgWhileLogicBad.evidence -> Core0.OgWhileLogicBad.evidence
Core0.OgWhileLogicBad.main_rows -> Core0.OgWhileLogicBad.main_rows
Core0.OgWhileLogicBad.start -> Core0.OgWhileLogicBad.start
Core0.OgWhileLogicBad.result -> Core0.OgWhileLogicBad.result
Core0.OgWhileLogicBad.after -> Core0.OgWhileLogicBad.after
Core0.OgWhileLogicBad.verdict -> Core0.OgWhileLogicBad.verdict
```
