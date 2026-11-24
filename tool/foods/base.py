# Temel besinler. Değerler USDA SR Legacy'den NDB numarasıyla okunur ("=kcal,P,C,Y" = USDA'da olmayan, etiket ortalamasından tahmin).
# key, group, cuisine, usda ("#NDB" ya da "=..."), en, en_aliases, tr, tr_aliases
# APPROX: USDA'da birebir karşılığı olmayan, en yakın USDA besinle eşlenenler (JSON'da approx=true).
APPROX = {"cheese_kashar": "provolone", "kaymak": "heavy cream", "pomegranate_molasses": "molasses", "sea_bream": "scup", "cheese_gravyer": "swiss cheese", "ayran": "cultured buttermilk", "corn_flakes": "brand corn flakes"}
B = [
# --- meat
("beef_mince_20_raw", "meat", "generic", "#23572", "Ground Beef 20% Fat (Raw)", "minced beef, hamburger meat", "Dana Kıyma %20 Yağlı (Çiğ)", "kıyma, yağlı kıyma"),  # Beef, ground, 80% lean meat / 20% fat, raw
("beef_mince_10_raw", "meat", "generic", "#23562", "Lean Ground Beef 10% Fat (Raw)", "lean mince", "Az Yağlı Dana Kıyma %10 (Çiğ)", "yağsız kıyma"),  # Beef, ground, 90% lean meat / 10% fat, raw
("beef_mince_15_cooked", "meat", "generic", "#23570", "Ground Beef 15% Fat (Cooked)", "browned mince", "Dana Kıyma %15 Yağlı (Pişmiş)", "kavrulmuş kıyma"),  # Beef, ground, 85% lean meat / 15% fat, crumbles, cooked, pan-browned
("beef_steak_sirloin", "meat", "generic", "#13932", "Sirloin Steak (Grilled)", "steak", "Dana Biftek (Izgara)", "steak, sirloin"),  # Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, choice, c
("beef_tenderloin", "meat", "generic", "#23600", "Beef Tenderloin (Grilled)", "filet mignon", "Dana Bonfile (Izgara)", "bonfile, fileto"),  # Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, all grades, c
("beef_ribeye", "meat", "generic", "#13952", "Ribeye Steak (Grilled)", "entrecote", "Dana Antrikot (Izgara)", "antrikot, ribeye"),  # Beef, rib eye, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat
("beef_stew_meat", "meat", "generic", "#13810", "Beef Stew Meat (Braised)", "chuck, pot roast", "Dana Kuşbaşı (Haşlanmış/Sote)", "kuşbaşı, haşlama et"),  # Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, all gra
("beef_raw_lean", "meat", "generic", "#23609", "Lean Beef (Raw)", "beef round", "Yağsız Dana Eti (Çiğ)", "dana eti, kırmızı et"),  # Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, all gra
("lamb_leg", "meat", "generic", "#17231", "Lamb Leg (Roasted)", "", "Kuzu But (Fırın)", "kuzu eti, kuzu"),  # Lamb, leg, whole (shank and sirloin), separable lean and fat, trimmed to 1/8" fa
("lamb_chop", "meat", "generic", "#17237", "Lamb Chop (Grilled)", "lamb loin", "Kuzu Pirzola (Izgara)", "pirzola, kuzu kotlet"),  # Lamb, loin, separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled
("lamb_mince_raw", "meat", "generic", "#17224", "Ground Lamb (Raw)", "minced lamb", "Kuzu Kıyma (Çiğ)", "kuzu kıyması"),  # Lamb, ground, raw
("beef_lean_cooked", "meat", "generic", "#23598", "Lean Beef (Cooked)", "eye of round, lean roast beef", "Yağsız Dana Eti (Pişmiş)", "haşlama et, dana haşlama, yağsız et, dana but, fit et, sporcu"),
("veal_cooked", "meat", "generic", "#17100", "Veal (Braised)", "", "Dana Eti, Buzağı (Pişmiş)", "buzağı"),  # Veal, leg (top round), separable lean only, cooked, braised
("beef_liver", "meat", "generic", "#13327", "Beef Liver (Pan-Fried)", "", "Dana Ciğer (Tavada)", "ciğer, arnavut ciğeri"),  # Beef, variety meats and by-products, liver, cooked, pan-fried
("pork_chop", "meat", "generic", "#10038", "Pork Chop (Grilled)", "", "Domuz Pirzola (Izgara)", "domuz eti"),  # Pork, fresh, loin, center loin (chops), bone-in, separable lean and fat, cooked,
("pork_tenderloin", "meat", "generic", "#10061", "Pork Tenderloin (Roasted)", "", "Domuz Bonfile (Fırın)", "domuz eti"),  # Pork, fresh, loin, tenderloin, separable lean only, cooked, roasted
("bacon", "meat", "generic", "#10862", "Bacon (Cooked)", "", "Bacon / Domuz Pastırması", "bacon"),  # Pork, cured, bacon, pre-sliced, cooked, pan-fried
("ham", "meat", "generic", "#7029", "Ham (Sliced)", "deli ham", "Jambon (Dilim)", "domuz jambon"),  # Ham, sliced, regular (approximately 11% fat)
("sucuk", "meat", "turkish", "=320,18,2,26", "Spicy Beef Sausage (Sucuk-style)", "sujuk, sucuk", "Sucuk", "sucuk, sujuk"),  # tahmin
("salami", "meat", "generic", "#7926", "Salami", "", "Salam", "salam"),  # Salami, Italian, pork
# --- poultry
("turkey_breast_deli", "poultry", "generic", "#7081", "Turkey Breast Slices (Deli)", "turkey ham", "Hindi Füme (Dilim)", "hindi jambon, hindi salam"),  # Turkey breast, sliced, prepackaged
# --- meat
("sausage_hot_dog", "meat", "generic", "#7022", "Hot Dog / Frankfurter", "wiener", "Sosis", "sosis, frankfurter"),  # Frankfurter, beef, unheated
("pastirma", "meat", "turkish", "=240,32,3,11", "Cured Dried Beef (Pastirma-style)", "pastrami, bresaola", "Pastırma", "pastırma, kurutulmuş et"),  # tahmin
# --- poultry
("chicken_breast_cooked", "poultry", "generic", "#5064", "Roasted Chicken Breast", "baked chicken breast, chicken fillet", "Fırın Tavuk Göğsü", "tavuk göğsü pişmiş, tavuk fileto, tavuk göğüs, sporcu"),  # Chicken, broilers or fryers, breast, meat only, cooked, roasted
("chicken_breast_boiled", "poultry", "generic", "#5065", "Boiled Chicken Breast", "poached chicken, stewed chicken breast, meal prep", "Haşlanmış Tavuk Göğsü", "tavuk haşlama, haşlama tavuk, haşlanmış tavuk, fit tavuk, diyet tavuk, sporcu"),
("chicken_breast_grilled", "poultry", "generic", "#5747", "Grilled Chicken Breast (Skinless)", "grilled chicken, chicken fillet, meal prep", "Izgara Tavuk Göğsü", "ızgara tavuk, tavuk ızgara, tavuk fileto, fit tavuk, sporcu"),
("chicken_breast_pan", "poultry", "generic", "#5063", "Pan-Fried Chicken Breast", "sauteed chicken breast", "Tavada Tavuk Göğsü", "tavuk sote, tavada tavuk"),
("chicken_breast_raw", "poultry", "generic", "#5062", "Chicken Breast (Raw)", "chicken fillet", "Tavuk Göğsü (Çiğ)", "tavuk fileto"),  # Chicken, broiler or fryers, breast, skinless, boneless, meat only, raw
("chicken_thigh_cooked", "poultry", "generic", "#5098", "Chicken Thigh, Skinless (Cooked)", "boneless thigh", "Tavuk But, Derisiz (Pişmiş)", "tavuk pirzola, but"),  # Chicken, broilers or fryers, thigh, meat only, cooked, roasted
("chicken_thigh_skin", "poultry", "generic", "#5094", "Chicken Thigh with Skin (Roasted)", "", "Tavuk But, Derili (Fırın)", "but, baget"),  # Chicken, broilers or fryers, thigh, meat and skin, cooked, roasted
("chicken_drumstick", "poultry", "generic", "#5069", "Chicken Drumstick (Roasted)", "", "Tavuk Baget (Fırın)", "baget"),  # Chicken, broilers or fryers, drumstick, meat and skin, cooked, roasted
("chicken_wing", "poultry", "generic", "#5103", "Chicken Wing (Roasted)", "wings", "Tavuk Kanat (Fırın)", "kanat"),  # Chicken, broilers or fryers, wing, meat and skin, cooked, roasted
("chicken_whole_roast", "poultry", "generic", "#5009", "Roast Chicken, Meat and Skin", "rotisserie chicken", "Fırın Tavuk (Derili)", "bütün tavuk, çevirme tavuk"),  # Chicken, broilers or fryers, meat and skin, cooked, roasted
("chicken_mince_raw", "poultry", "generic", "#5332", "Ground Chicken (Raw)", "minced chicken", "Tavuk Kıyma (Çiğ)", "tavuk kıyması"),  # Chicken, ground, raw
("turkey_breast_roast", "poultry", "generic", "#5220", "Turkey Breast (Roasted)", "", "Hindi Göğsü (Fırın)", "hindi eti, sporcu"),  # Turkey, whole, breast, meat only, cooked, roasted
("turkey_mince_raw", "poultry", "generic", "#5665", "Ground Turkey 7% Fat (Raw)", "minced turkey", "Hindi Kıyma (Çiğ)", "hindi kıyması"),  # Turkey, ground, 93% lean, 7% fat, raw
("duck_roast", "poultry", "generic", "#5142", "Duck (Roasted)", "", "Ördek (Fırın)", "ördek eti"),  # Duck, domesticated, meat only, cooked, roasted
# --- fish
("salmon_cooked", "fish", "generic", "#15237", "Salmon (Cooked)", "atlantic salmon", "Somon (Pişmiş)", "somon balığı, norveç somonu, sporcu"),  # Fish, salmon, Atlantic, farmed, cooked, dry heat
("salmon_raw", "fish", "generic", "#15236", "Salmon (Raw)", "sashimi salmon", "Somon (Çiğ)", "somon"),  # Fish, salmon, Atlantic, farmed, raw
("tuna_canned_water", "fish", "generic", "#15121", "Tuna, Canned in Water (Drained)", "canned tuna", "Ton Balığı, Su İçinde (Süzülmüş)", "konserve ton, ton balığı, sporcu"),  # Fish, tuna, light, canned in water, drained solids (Includes foods for USDA's Fo
("tuna_canned_oil", "fish", "generic", "#15119", "Tuna, Canned in Oil (Drained)", "", "Ton Balığı, Yağlı (Süzülmüş)", "konserve ton, ton balığı"),  # Fish, tuna, light, canned in oil, drained solids
("tuna_steak", "fish", "generic", "#15127", "Tuna Steak (Raw)", "yellowfin, ahi", "Taze Ton Balığı (Çiğ)", "ton balığı"),  # Fish, tuna, fresh, yellowfin, raw
("sea_bass", "fish", "generic", "#15092", "Sea Bass (Cooked)", "branzino", "Levrek (Pişmiş)", "levrek"),  # Fish, sea bass, mixed species, cooked, dry heat
("sea_bream", "fish", "generic", "#15213", "Sea Bream (Cooked)", "dorade, porgy", "Çipura (Pişmiş)", "çipura"),  # Fish, scup, cooked, dry heat
("anchovy", "fish", "generic", "#15001", "Anchovy (Raw)", "", "Hamsi (Çiğ)", "hamsi"),  # Fish, anchovy, european, raw
("sardine_canned", "fish", "generic", "#15088", "Sardines, Canned in Oil", "", "Sardalya Konservesi", "sardalya"),  # Fish, sardine, Atlantic, canned in oil, drained solids with bone
("mackerel", "fish", "generic", "#15047", "Mackerel (Cooked)", "", "Uskumru (Pişmiş)", "uskumru, kolyoz"),  # Fish, mackerel, Atlantic, cooked, dry heat
("bluefish", "fish", "generic", "#15189", "Bluefish (Cooked)", "", "Lüfer (Pişmiş)", "lüfer, çinekop"),  # Fish, bluefish, cooked, dry heat
("trout", "fish", "generic", "#15241", "Trout (Cooked)", "rainbow trout", "Alabalık (Pişmiş)", "alabalık"),  # Fish, trout, rainbow, farmed, cooked, dry heat
("cod", "fish", "generic", "#15016", "Cod (Cooked)", "white fish", "Morina (Pişmiş)", "mezgit, beyaz balık"),  # Fish, cod, Atlantic, cooked, dry heat
("tilapia", "fish", "generic", "#15262", "Tilapia (Cooked)", "", "Tilapia (Pişmiş)", ""),  # Fish, tilapia, cooked, dry heat
("shrimp_cooked", "fish", "generic", "#15151", "Shrimp (Cooked)", "prawns", "Karides (Pişmiş)", "karides"),  # Crustaceans, shrimp, mixed species, cooked, moist heat (may contain additives to
("squid_fried", "fish", "generic", "#15176", "Fried Calamari", "squid", "Kalamar Tava", "kalamar, mürekkep balığı"),  # Mollusks, squid, mixed species, cooked, fried
("mussels", "fish", "generic", "#15165", "Mussels (Cooked)", "", "Midye (Pişmiş)", "midye"),  # Mollusks, mussel, blue, cooked, moist heat
("octopus", "fish", "generic", "#15230", "Octopus (Cooked)", "", "Ahtapot (Pişmiş)", "ahtapot"),  # Mollusks, octopus, common, cooked, moist heat
("smoked_salmon", "fish", "generic", "#15077", "Smoked Salmon", "lox", "Füme Somon", "somon füme"),  # Fish, salmon, chinook, smoked
# --- egg
("egg_whole", "egg", "generic", "#1123", "Egg", "whole egg", "Yumurta", "yumurta, çiğ yumurta"),  # Egg, whole, raw, fresh
("egg_boiled", "egg", "generic", "#1129", "Hard-Boiled Egg", "boiled egg", "Haşlanmış Yumurta", "katı yumurta, rafadan, sporcu"),  # Egg, whole, cooked, hard-boiled
("egg_fried", "egg", "generic", "#1128", "Fried Egg", "sunny side up", "Sahanda Yumurta", "yağda yumurta, göz yumurta"),  # Egg, whole, cooked, fried
("egg_scrambled", "egg", "generic", "#1132", "Scrambled Eggs", "", "Çırpılmış Yumurta", "scrambled"),  # Egg, whole, cooked, scrambled
("egg_white", "egg", "generic", "#1124", "Egg White", "egg whites, liquid egg white", "Yumurta Akı", "yumurta beyazı, haşlanmış yumurta akı, sıvı yumurta akı, protein, sporcu"),  # Egg, white, raw, fresh
("egg_yolk", "egg", "generic", "#1125", "Egg Yolk", "", "Yumurta Sarısı", ""),  # Egg, yolk, raw, fresh
# --- sports
("soy_protein", "sports", "generic", "#14067", "Soy Protein Powder", "vegan protein, plant protein", "Soya Protein Tozu", "bitkisel protein, vegan protein, protein tozu, sporcu"),
("casein_protein", "sports", "generic", "=360,80,6,1.5", "Casein Protein Powder", "micellar casein, night protein", "Kazein Protein Tozu", "kazein, gece proteini, protein tozu, sporcu"),
("mass_gainer", "sports", "generic", "=380,20,70,3", "Mass Gainer", "weight gainer", "Kilo Aldırıcı (Gainer)", "gainer, mass gainer, karbonhidrat tozu, sporcu"),
("egg_white_powder", "sports", "generic", "#1173", "Egg White Powder", "albumen powder", "Yumurta Akı Tozu", "albumin, yumurta proteini, sporcu"),
("protein_bar", "sports", "generic", "#25067", "Protein Bar", "protein snack bar", "Protein Bar", "protein barı, bar, sporcu"),
("beef_jerky", "sports", "generic", "#19002", "Beef Jerky", "dried beef snack", "Kurutulmuş Et (Jerky)", "jerky, et kurusu, sporcu"),
# --- dairy
("milk_whole", "dairy", "generic", "#1077", "Whole Milk", "full-fat milk", "Tam Yağlı Süt", "süt"),  # Milk, whole, 3.25% milkfat, with added vitamin D
("milk_semi", "dairy", "generic", "#1079", "Semi-Skimmed Milk (2%)", "reduced fat milk", "Yarım Yağlı Süt", "süt, light süt"),  # Milk, reduced fat, fluid, 2% milkfat, with added vitamin A and vitamin D
("milk_skim", "dairy", "generic", "#1085", "Skim Milk", "fat-free milk", "Yağsız Süt", "süt"),  # Milk, nonfat, fluid, with added vitamin A and vitamin D (fat free or skim)
("yogurt_whole", "dairy", "generic", "#1116", "Plain Yogurt (Whole Milk)", "", "Tam Yağlı Yoğurt", "yoğurt"),  # Yogurt, plain, whole milk
("yogurt_low", "dairy", "generic", "#1117", "Plain Yogurt (Low Fat)", "", "Az Yağlı Yoğurt", "light yoğurt, yoğurt"),  # Yogurt, plain, low fat
("yogurt_greek", "dairy", "generic", "#1293", "Greek Yogurt (Whole Milk)", "strained yogurt", "Süzme Yoğurt", "süzme, greek yoğurt"),  # Yogurt, Greek, plain, whole milk
("yogurt_greek_nonfat", "dairy", "generic", "#1256", "Greek Yogurt (Nonfat)", "", "Yağsız Süzme Yoğurt", "süzme, greek yoğurt, protein, sporcu"),  # Yogurt, Greek, plain, nonfat (Includes foods for USDA's Food Distribution Progra
("ayran", "dairy", "turkish", "#1088", "Ayran / Buttermilk", "yogurt drink, kefir", "Ayran", "ayran, yayık"),  # Milk, buttermilk, fluid, cultured, lowfat
("kefir", "dairy", "generic", "#1289", "Kefir", "", "Kefir", "kefir"),  # Kefir, lowfat, plain, LIFEWAY
("cheese_feta", "dairy", "turkish", "#1019", "Feta Cheese", "white cheese", "Beyaz Peynir", "feta, ezine, beyaz peynir"),  # Cheese, feta
("cheese_cheddar", "dairy", "generic", "#1009", "Cheddar Cheese", "", "Çedar Peyniri", "cheddar, çedar"),  # Cheese, cheddar (Includes foods for USDA's Food Distribution Program)
("cheese_kashar", "dairy", "turkish", "#1035", "Kashar Cheese (Provolone-style)", "kasseri, provolone", "Kaşar Peyniri", "kaşar, eski kaşar"),  # Cheese, provolone
("cheese_mozzarella", "dairy", "generic", "#1026", "Mozzarella", "", "Mozzarella", "mozarella"),  # Cheese, mozzarella, whole milk
("cheese_mozzarella_light", "dairy", "generic", "#1028", "Mozzarella (Part-Skim)", "light mozzarella", "Light Mozzarella", "mozarella, light peynir"),  # Cheese, mozzarella, part skim milk
("cheese_parmesan", "dairy", "generic", "#1032", "Parmesan (Grated)", "parmigiano", "Parmesan (Rendelenmiş)", "parmesan"),  # Cheese, parmesan, grated
("milk_1", "dairy", "generic", "#1082", "Low-Fat Milk (1%)", "light milk", "Light Süt (%1)", "az yağlı süt, light süt, süt"),
("yogurt_greek_low", "dairy", "generic", "#1287", "Greek Yogurt (Low Fat)", "", "Az Yağlı Süzme Yoğurt", "süzme, light süzme, greek yoğurt, protein"),
("cheese_cottage_nonfat", "dairy", "generic", "#1014", "Cottage Cheese (Nonfat)", "", "Yağsız Lor", "lor, yağsız lor peyniri, çökelek, cottage, protein, sporcu"),
("cheese_cottage", "dairy", "generic", "#1015", "Cottage Cheese (Low Fat)", "", "Lor / Cottage Peyniri", "lor, çökelek, cottage, sporcu"),  # Cheese, cottage, lowfat, 2% milkfat
("cheese_cream", "dairy", "generic", "#1017", "Cream Cheese", "philadelphia", "Krem Peynir", "labne, krem peynir"),  # Cheese, cream
("cheese_ricotta", "dairy", "generic", "#1036", "Ricotta", "", "Ricotta (Lor)", "lor peyniri"),  # Cheese, ricotta, whole milk
("cheese_gravyer", "dairy", "generic", "#1040", "Hard Cheese (Swiss-style)", "swiss, emmental, gruyere", "Gravyer Peyniri", "gravyer, tulum"),  # Cheese, swiss
("butter", "dairy", "generic", "#1001", "Butter", "", "Tereyağı", "tereyağ"),  # Butter, salted
("cream_heavy", "dairy", "generic", "#1053", "Heavy Cream", "whipping cream", "Krema (Sıvı)", "şanti krema, sıvı krema"),  # Cream, fluid, heavy whipping
("sour_cream", "dairy", "generic", "#1056", "Sour Cream", "", "Ekşi Krema", ""),  # Cream, sour, cultured
("kaymak", "dairy", "turkish", "#1053", "Clotted Cream (Kaymak)", "clotted cream", "Kaymak", "kaymak"),  # Cream, fluid, heavy whipping
("whey_protein", "dairy", "generic", "#14066", "Whey Protein Powder", "protein shake, whey concentrate", "Whey Protein Tozu", "protein tozu, protein, whey, sporcu"),  # Beverages, Whey protein powder isolate
# --- grain
("rice_white_cooked", "grain", "generic", "#20045", "White Rice (Cooked)", "steamed rice", "Beyaz Pirinç (Pişmiş)", "pilav, pirinç, haşlanmış pirinç, sporcu"),  # Rice, white, long-grain, regular, enriched, cooked
("rice_white_dry", "grain", "generic", "#20044", "White Rice (Uncooked)", "", "Beyaz Pirinç (Çiğ)", "pirinç"),  # Rice, white, long-grain, regular, raw, enriched
("rice_brown_cooked", "grain", "generic", "#20037", "Brown Rice (Cooked)", "", "Esmer Pirinç (Pişmiş)", "esmer pirinç, kahverengi pirinç"),  # Rice, brown, long-grain, cooked (Includes foods for USDA's Food Distribution Pro
("rice_basmati", "grain", "generic", "#20047", "Basmati / Parboiled Rice (Cooked)", "basmati", "Basmati Pirinç (Pişmiş)", "baldo, basmati"),  # Rice, white, long-grain, parboiled, enriched, cooked
("bulgur_cooked", "grain", "generic", "#20013", "Bulgur (Cooked)", "cracked wheat", "Bulgur (Pişmiş)", "bulgur pilavı"),  # Bulgur, cooked
("bulgur_dry", "grain", "generic", "#20012", "Bulgur (Uncooked)", "", "Bulgur (Çiğ)", "pilavlık bulgur, köftelik bulgur"),  # Bulgur, dry
("pasta_cooked", "grain", "generic", "#20121", "Pasta (Cooked)", "spaghetti, penne, macaroni", "Makarna (Haşlanmış)", "makarna, spagetti, penne"),  # Pasta, cooked, enriched, without added salt
("pasta_dry", "grain", "generic", "#20120", "Pasta (Dry)", "", "Makarna (Çiğ)", "makarna"),  # Pasta, dry, enriched
("pasta_whole_cooked", "grain", "generic", "#20125", "Whole-Wheat Pasta (Cooked)", "", "Tam Buğday Makarna (Haşlanmış)", "tam buğday"),  # Pasta, whole-wheat, cooked (Includes foods for USDA's Food Distribution Program)
("egg_noodles", "grain", "generic", "#20310", "Egg Noodles (Cooked)", "", "Erişte (Haşlanmış)", "erişte"),  # Noodles, egg, cooked, enriched, with added salt
("rice_noodles", "grain", "generic", "#20134", "Rice Noodles (Cooked)", "", "Pirinç Eriştesi (Haşlanmış)", "noodle"),  # Rice noodles, cooked
("couscous", "grain", "generic", "#20029", "Couscous (Cooked)", "", "Kuskus (Pişmiş)", "kuskus"),  # Couscous, cooked
("oats", "grain", "generic", "#8120", "Rolled Oats", "oatmeal, porridge oats", "Yulaf Ezmesi", "yulaf, sporcu"),  # Cereals, oats, regular and quick, not fortified, dry
("oats_instant", "grain", "generic", "#8122", "Instant Oats", "quick oats, instant oatmeal", "Hazır Yulaf (Instant)", "yulaf, instant yulaf, hazır yulaf ezmesi"),
("oatmeal_cooked", "grain", "generic", "#8121", "Oatmeal (Cooked with Water)", "porridge", "Yulaf Lapası (Suyla)", "lapa"),  # Cereals, oats, regular and quick, unenriched, cooked with water (includes boilin
("quinoa", "grain", "generic", "#20137", "Quinoa (Cooked)", "", "Kinoa (Pişmiş)", "kinoa"),  # Quinoa, cooked
("buckwheat", "grain", "generic", "#20010", "Buckwheat (Cooked)", "kasha", "Karabuğday (Pişmiş)", "karabuğday"),  # Buckwheat groats, roasted, cooked
("corn_flakes", "grain", "generic", "#8506", "Corn Flakes", "cereal", "Mısır Gevreği", "corn flakes, kahvaltılık gevrek"),  # Cereals ready-to-eat, RALSTON Corn Flakes
("granola", "grain", "generic", "#8037", "Granola", "muesli", "Granola", "granola, müsli"),  # Cereals ready-to-eat, granola, homemade
("flour_wheat", "grain", "generic", "#20081", "Wheat Flour", "all-purpose flour", "Buğday Unu", "un"),  # Wheat flour, white, all-purpose, enriched, bleached
("flour_whole", "grain", "generic", "#20080", "Whole-Wheat Flour", "", "Tam Buğday Unu", "tam buğday unu"),  # Wheat flour, whole-grain (Includes foods for USDA's Food Distribution Program)
("semolina", "grain", "generic", "#20066", "Semolina", "", "İrmik", "irmik"),  # Semolina, enriched
("cornmeal", "grain", "generic", "#20020", "Cornmeal", "polenta", "Mısır Unu", "mısır unu, polenta"),  # Cornmeal, whole-grain, yellow
("popcorn", "grain", "generic", "#19034", "Popcorn (Air-Popped)", "", "Patlamış Mısır", "patlamış mısır, popcorn"),  # Snacks, popcorn, air-popped
# --- bread
("bread_white", "bread", "generic", "#18069", "White Bread", "", "Beyaz Ekmek", "ekmek, francala, somun"),  # Bread, white, commercially prepared (includes soft bread crumbs)
("bread_whole", "bread", "generic", "#18075", "Whole-Wheat Bread", "wholemeal bread", "Tam Buğday Ekmeği", "tam buğday ekmek, kepekli"),  # Bread, whole-wheat, commercially prepared
("bread_rye", "bread", "generic", "#18060", "Rye Bread", "", "Çavdar Ekmeği", "çavdar"),  # Bread, rye
("bread_multigrain", "bread", "generic", "#28397", "Multigrain Bread", "", "Tahıllı Ekmek", "çok tahıllı ekmek"),  # Bread, multi-grain (includes whole-grain)
("bread_french", "bread", "generic", "#18029", "Baguette / Sourdough", "french bread", "Baget / Ekşi Mayalı Ekmek", "baget, ekşi maya"),  # Bread, french or vienna (includes sourdough)
("pita", "bread", "generic", "#18041", "Pita Bread", "", "Pide / Pita", "pide, pita"),  # Bread, pita, white, enriched
("tortilla_flour", "bread", "generic", "#18364", "Flour Tortilla / Wrap", "wrap", "Lavaş / Tortilla", "lavaş, dürüm, tortilla"),  # Tortillas, ready-to-bake or -fry, flour, refrigerated
("tortilla_corn", "bread", "generic", "#18363", "Corn Tortilla", "", "Mısır Tortilla", ""),  # Tortillas, ready-to-bake or -fry, corn
("bagel", "bread", "generic", "#18001", "Bagel", "", "Bagel", ""),  # Bagels, plain, enriched, with calcium propionate (includes onion, poppy, sesame)
("croissant", "bread", "generic", "#18239", "Croissant", "", "Kruvasan", "kruvasan, croissant"),  # Croissants, butter
("crackers", "bread", "generic", "#18228", "Crackers", "saltines", "Kraker", "kraker, tuzlu kraker"),  # Crackers, saltines (includes oyster, soda, soup)
("rice_cake", "bread", "generic", "#19816", "Rice Cake", "", "Pirinç Patlağı", "pirinç keki, galeta, sporcu"),  # Snacks, rice cakes, brown rice, plain, unsalted
("breadsticks", "bread", "generic", "#18080", "Breadsticks", "grissini", "Grissini / Galeta", "grissini, galeta"),  # Bread, sticks, plain
# --- legume
("lentils_cooked", "legume", "generic", "#16070", "Lentils (Cooked)", "", "Mercimek (Haşlanmış)", "kırmızı mercimek, yeşil mercimek"),  # Lentils, mature seeds, cooked, boiled, without salt
("lentils_dry", "legume", "generic", "#16069", "Lentils (Dry)", "", "Mercimek (Çiğ)", "mercimek"),  # Lentils, raw
("red_lentils_dry", "legume", "generic", "#16144", "Red Lentils (Dry)", "", "Kırmızı Mercimek (Çiğ)", "kırmızı mercimek"),  # Lentils, pink or red, raw
("chickpeas_cooked", "legume", "generic", "#16057", "Chickpeas (Cooked)", "garbanzo", "Nohut (Haşlanmış)", "nohut"),  # Chickpeas (garbanzo beans, bengal gram), mature seeds, cooked, boiled, without s
("chickpeas_dry", "legume", "generic", "#16056", "Chickpeas (Dry)", "", "Nohut (Çiğ)", "nohut"),  # Chickpeas (garbanzo beans, bengal gram), mature seeds, raw
("white_beans_cooked", "legume", "generic", "#16050", "White Beans (Cooked)", "cannellini, navy beans", "Kuru Fasulye (Haşlanmış)", "kuru fasulye, beyaz fasulye"),  # Beans, white, mature seeds, cooked, boiled, without salt
("kidney_beans_cooked", "legume", "generic", "#16028", "Kidney Beans (Cooked)", "red beans", "Barbunya (Haşlanmış)", "barbunya, kırmızı fasulye"),  # Beans, kidney, all types, mature seeds, cooked, boiled, without salt
("black_beans_cooked", "legume", "generic", "#16015", "Black Beans (Cooked)", "", "Siyah Fasulye (Haşlanmış)", ""),  # Beans, black, mature seeds, cooked, boiled, without salt
("broad_beans", "legume", "generic", "#16053", "Fava Beans (Cooked)", "broad beans", "Bakla (Haşlanmış)", "bakla, fava"),  # Broadbeans (fava beans), mature seeds, cooked, boiled, without salt
("mung_beans", "legume", "generic", "#16081", "Mung Beans (Cooked)", "", "Maş Fasulyesi (Haşlanmış)", "maş"),  # Mung beans, mature seeds, cooked, boiled, without salt
("peas_split", "legume", "generic", "#16086", "Split Peas (Cooked)", "", "Kuru Bezelye (Haşlanmış)", ""),  # Peas, split, mature seeds, cooked, boiled, without salt
("edamame", "legume", "generic", "#11212", "Edamame", "", "Edamame", "soya fasulyesi"),  # Edamame, frozen, prepared
("tofu", "legume", "generic", "#16126", "Tofu (Firm)", "", "Tofu", "tofu"),  # Tofu, firm, prepared with calcium sulfate and magnesium chloride (nigari)
("soy_milk", "legume", "generic", "#16120", "Soy Milk", "", "Soya Sütü", "soya sütü, bitkisel süt"),  # Soymilk, original and vanilla, unfortified
("hummus_plain", "legume", "generic", "#16158", "Hummus", "houmous", "Humus", "humus"),  # Hummus, commercial
# --- nut
("peanuts", "nut", "generic", "#16390", "Peanuts (Roasted)", "", "Yer Fıstığı (Kavrulmuş)", "fıstık, yer fıstığı"),  # Peanuts, all types, dry-roasted, without salt
("peanut_butter", "nut", "generic", "#16398", "Peanut Butter", "", "Fıstık Ezmesi", "fıstık ezmesi, sporcu"),  # Peanut butter, smooth style, without salt
("almonds", "nut", "generic", "#12061", "Almonds", "", "Badem", "badem, çiğ badem"),  # Nuts, almonds
("walnuts", "nut", "generic", "#12155", "Walnuts", "", "Ceviz", "ceviz içi"),  # Nuts, walnuts, english
("hazelnuts", "nut", "generic", "#12120", "Hazelnuts", "filberts", "Fındık", "fındık"),  # Nuts, hazelnuts or filberts
("pistachios", "nut", "generic", "#12152", "Pistachios", "", "Antep Fıstığı", "fıstık, antep fıstığı, şam fıstığı"),  # Nuts, pistachio nuts, dry roasted, without salt added
("cashews", "nut", "generic", "#12087", "Cashews", "", "Kaju", "kaju"),  # Nuts, cashew nuts, raw
("sunflower_seeds", "nut", "generic", "#12037", "Sunflower Seeds (Kernels)", "", "Ay Çekirdeği (İçi)", "çekirdek, ay çekirdeği"),  # Seeds, sunflower seed kernels, dry roasted, without salt
("pumpkin_seeds", "nut", "generic", "#12014", "Pumpkin Seeds (Kernels)", "pepitas", "Kabak Çekirdeği (İçi)", "kabak çekirdeği"),  # Seeds, pumpkin and squash seed kernels, dried
("chia", "nut", "generic", "#12006", "Chia Seeds", "", "Chia Tohumu", "chia"),  # Seeds, chia seeds, dried
("flaxseed", "nut", "generic", "#12220", "Flaxseed", "linseed", "Keten Tohumu", "keten tohumu"),  # Seeds, flaxseed
("sesame", "nut", "generic", "#12023", "Sesame Seeds", "", "Susam", "susam"),  # Seeds, sesame seeds, whole, dried
("tahini", "nut", "generic", "#12166", "Tahini", "sesame paste", "Tahin", "tahin"),  # Seeds, sesame butter, tahini, from roasted and toasted kernels (most common type
("coconut_dried", "nut", "generic", "#12108", "Desiccated Coconut", "", "Hindistan Cevizi Rendesi", "hindistan cevizi"),  # Nuts, coconut meat, dried (desiccated), not sweetened
("almond_milk", "nut", "generic", "#14091", "Almond Milk (Unsweetened)", "", "Badem Sütü (Şekersiz)", "badem sütü, bitkisel süt"),  # Beverages, almond milk, unsweetened, shelf stable
# --- vegetable
("tomato", "vegetable", "generic", "#11529", "Tomato", "", "Domates", "domates"),  # Tomatoes, red, ripe, raw, year round average
("cherry_tomato", "vegetable", "generic", "#11529", "Cherry Tomatoes", "", "Çeri Domates", "kiraz domates"),  # Tomatoes, red, ripe, raw, year round average
("cucumber", "vegetable", "generic", "#11205", "Cucumber", "", "Salatalık", "hıyar, salatalık"),  # Cucumber, with peel, raw
("lettuce", "vegetable", "generic", "#11251", "Lettuce (Romaine)", "romaine", "Marul", "marul, göbek"),  # Lettuce, cos or romaine, raw
("iceberg", "vegetable", "generic", "#11252", "Iceberg Lettuce", "", "Aysberg", "iceberg, göbek marul"),  # Lettuce, iceberg (includes crisphead types), raw
("arugula", "vegetable", "generic", "#11959", "Arugula", "rocket", "Roka", "roka"),  # Arugula, raw
("spinach_raw", "vegetable", "generic", "#11457", "Spinach (Raw)", "", "Ispanak (Çiğ)", "ıspanak"),  # Spinach, raw
("spinach_cooked", "vegetable", "generic", "#11458", "Spinach (Cooked)", "", "Ispanak (Haşlanmış)", "ıspanak"),  # Spinach, cooked, boiled, drained, without salt
("onion", "vegetable", "generic", "#11282", "Onion", "", "Soğan", "kuru soğan"),  # Onions, raw
("green_onion", "vegetable", "generic", "#11291", "Spring Onion", "scallion", "Yeşil Soğan", "taze soğan"),  # Onions, spring or scallions (includes tops and bulb), raw
("garlic", "vegetable", "generic", "#11215", "Garlic", "", "Sarımsak", "sarımsak"),  # Garlic, raw
("pepper_green", "vegetable", "generic", "#11333", "Green Pepper", "bell pepper", "Yeşil Biber", "sivri biber, çarliston, dolmalık biber"),  # Peppers, sweet, green, raw
("pepper_red", "vegetable", "generic", "#11821", "Red Bell Pepper", "capsicum", "Kırmızı Biber", "kapya biber, kırmızı dolmalık"),  # Peppers, sweet, red, raw
("chili_pepper", "vegetable", "generic", "#11670", "Hot Chili Pepper", "", "Acı Biber", "acı sivri"),  # Peppers, hot chili, green, raw
("carrot", "vegetable", "generic", "#11124", "Carrot", "", "Havuç", "havuç"),  # Carrots, raw
("potato_boiled", "vegetable", "generic", "#11365", "Potato (Boiled)", "", "Patates (Haşlanmış)", "haşlanmış patates, sporcu"),  # Potatoes, boiled, cooked in skin, flesh, without salt
("potato_baked", "vegetable", "generic", "#11674", "Baked Potato", "jacket potato", "Fırın Patates", "kumpir patates"),  # Potatoes, baked, flesh and skin, without salt
("potato_raw", "vegetable", "generic", "#11352", "Potato (Raw)", "", "Patates (Çiğ)", "patates"),  # Potatoes, flesh and skin, raw
("french_fries", "vegetable", "generic", "#11360", "French Fries (Oven)", "chips", "Patates Kızartması (Fırın)", "cips patates, patates kızartması"),  # Potatoes, french fried, crinkle or regular cut, salt added in processing, frozen
("french_fries_fried", "vegetable", "generic", "#21138", "French Fries (Fried)", "fast food fries", "Patates Kızartması (Kızartma)", "patates kızartması"),  # Fast foods, potato, french fried in vegetable oil
("sweet_potato", "vegetable", "generic", "#11508", "Sweet Potato (Baked)", "", "Tatlı Patates (Fırın)", "tatlı patates, sporcu"),  # Sweet potato, cooked, baked in skin, flesh, without salt
("eggplant", "vegetable", "generic", "#11209", "Eggplant", "aubergine", "Patlıcan", "patlıcan, kemer patlıcan"),  # Eggplant, raw
("eggplant_cooked", "vegetable", "generic", "#11210", "Eggplant (Cooked)", "", "Patlıcan (Pişmiş)", "közlenmiş patlıcan"),  # Eggplant, cooked, boiled, drained, without salt
("zucchini", "vegetable", "generic", "#11477", "Zucchini", "courgette", "Kabak", "sakız kabağı, kabak"),  # Squash, summer, zucchini, includes skin, raw
("broccoli_raw", "vegetable", "generic", "#11090", "Broccoli (Raw)", "", "Brokoli (Çiğ)", "brokoli"),  # Broccoli, raw
("broccoli_cooked", "vegetable", "generic", "#11091", "Broccoli (Cooked)", "", "Brokoli (Haşlanmış)", "brokoli, sporcu"),  # Broccoli, cooked, boiled, drained, without salt
("cauliflower", "vegetable", "generic", "#11135", "Cauliflower", "", "Karnabahar", "karnabahar"),  # Cauliflower, raw
("cabbage", "vegetable", "generic", "#11109", "Cabbage", "", "Lahana", "beyaz lahana"),  # Cabbage, raw
("red_cabbage", "vegetable", "generic", "#11112", "Red Cabbage", "", "Kırmızı Lahana", "mor lahana"),  # Cabbage, red, raw
("green_beans", "vegetable", "generic", "#11052", "Green Beans", "string beans", "Taze Fasulye", "taze fasulye, çalı fasulye"),  # Beans, snap, green, raw
("peas_green", "vegetable", "generic", "#11313", "Green Peas (Cooked)", "", "Bezelye (Pişmiş)", "bezelye"),  # Peas, green, frozen, cooked, boiled, drained, without salt
("corn_sweet", "vegetable", "generic", "#11172", "Sweet Corn (Canned)", "", "Mısır (Konserve)", "haşlanmış mısır, konserve mısır"),  # Corn, sweet, yellow, canned, whole kernel, drained solids
("corn_cob", "vegetable", "generic", "#11168", "Corn on the Cob (Boiled)", "", "Haşlanmış Mısır (Koçan)", "mısır koçanı"),  # Corn, sweet, yellow, cooked, boiled, drained, without salt
("mushroom", "vegetable", "generic", "#11260", "Mushrooms", "button mushroom", "Mantar", "kültür mantarı"),  # Mushrooms, white, raw
("leek", "vegetable", "generic", "#11246", "Leek", "", "Pırasa", "pırasa"),  # Leeks, (bulb and lower leaf-portion), raw
("celery", "vegetable", "generic", "#11143", "Celery", "", "Sap Kereviz", "kereviz sapı"),  # Celery, raw
("celeriac", "vegetable", "generic", "#11141", "Celeriac", "celery root", "Kereviz", "kök kereviz"),  # Celeriac, raw
("okra", "vegetable", "generic", "#11278", "Okra", "", "Bamya", "bamya"),  # Okra, raw
("artichoke", "vegetable", "generic", "#11008", "Artichoke (Cooked)", "", "Enginar (Pişmiş)", "enginar"),  # Artichokes, (globe or french), cooked, boiled, drained, without salt
("beetroot", "vegetable", "generic", "#11081", "Beetroot (Cooked)", "beets", "Pancar (Haşlanmış)", "kırmızı pancar"),  # Beets, cooked, boiled, drained
("radish", "vegetable", "generic", "#11429", "Radish", "", "Turp", "kırmızı turp"),  # Radishes, raw
("pumpkin", "vegetable", "generic", "#11422", "Pumpkin", "", "Bal Kabağı", "balkabağı"),  # Pumpkin, raw
("asparagus", "vegetable", "generic", "#11011", "Asparagus", "", "Kuşkonmaz", "kuşkonmaz"),  # Asparagus, raw
("brussels", "vegetable", "generic", "#11098", "Brussels Sprouts", "", "Brüksel Lahanası", ""),  # Brussels sprouts, raw
("kale", "vegetable", "generic", "#11233", "Kale", "", "Karalahana", "kale, kıvırcık lahana"),  # Kale, raw
("parsley", "vegetable", "generic", "#11297", "Parsley", "", "Maydanoz", "maydanoz"),  # Parsley, fresh
("dill", "vegetable", "generic", "#2045", "Dill", "", "Dereotu", "dereotu"),  # Dill weed, fresh
("mint_fresh", "vegetable", "generic", "#2065", "Fresh Mint", "", "Taze Nane", "nane"),  # Spearmint, fresh
("purslane", "vegetable", "generic", "#11427", "Purslane", "", "Semizotu", "semizotu"),  # Purslane, raw
("avocado", "vegetable", "generic", "#9037", "Avocado", "", "Avokado", "avokado"),  # Avocados, raw, all commercial varieties
("olives_green", "vegetable", "generic", "#9195", "Green Olives", "", "Yeşil Zeytin", "zeytin"),  # Olives, pickled, canned or bottled, green
("olives_black", "vegetable", "generic", "#9193", "Black Olives", "", "Siyah Zeytin", "zeytin, kahvaltılık zeytin"),  # Olives, ripe, canned (small-extra large)
("pickles", "vegetable", "generic", "#11937", "Pickles", "gherkins", "Turşu (Salatalık)", "turşu, kornişon"),  # Pickles, cucumber, dill or kosher dill
("tomato_paste", "vegetable", "generic", "#11546", "Tomato Paste", "", "Domates Salçası", "salça"),  # Tomato products, canned, paste, without salt added (Includes foods for USDA's Fo
("tomato_canned", "vegetable", "generic", "#11531", "Canned Tomatoes", "chopped tomatoes", "Konserve Domates", "doğranmış domates"),  # Tomatoes, red, ripe, canned, packed in tomato juice
("tomato_sauce", "vegetable", "generic", "#6931", "Pasta Sauce (Marinara)", "tomato sauce", "Domates Sosu (Makarna)", "domates sos, marinara"),  # Sauce, pasta, spaghetti/marinara, ready-to-serve
("pepper_paste", "vegetable", "turkish", "=85,3,15,1", "Red Pepper Paste", "biber salcasi", "Biber Salçası", "biber salçası"),  # tahmin
("mixed_veg", "vegetable", "generic", "#11584", "Mixed Vegetables (Cooked)", "", "Karışık Sebze (Pişmiş)", "garnitür"),  # Vegetables, mixed, frozen, cooked, boiled, drained, without salt
("ginger", "vegetable", "generic", "#11216", "Ginger", "", "Zencefil", "taze zencefil"),  # Ginger root, raw
# --- fruit
("lemon_juice", "fruit", "generic", "#9152", "Lemon Juice", "", "Limon Suyu", "limon"),  # Lemon juice, raw
("apple", "fruit", "generic", "#9003", "Apple", "", "Elma", "elma, yeşil elma"),  # Apples, raw, with skin (Includes foods for USDA's Food Distribution Program)
("banana", "fruit", "generic", "#9040", "Banana", "", "Muz", "muz"),  # Bananas, raw
("orange", "fruit", "generic", "#9200", "Orange", "", "Portakal", "portakal"),  # Oranges, raw, all commercial varieties
("mandarin", "fruit", "generic", "#9218", "Mandarin", "tangerine, clementine", "Mandalina", "mandalina"),  # Tangerines, (mandarin oranges), raw
("grapefruit", "fruit", "generic", "#9112", "Grapefruit", "", "Greyfurt", "greyfurt"),  # Grapefruit, raw, pink and red, all areas
("lemon", "fruit", "generic", "#9150", "Lemon", "", "Limon", ""),  # Lemons, raw, without peel
("pear", "fruit", "generic", "#9252", "Pear", "", "Armut", "armut"),  # Pears, raw
("peach", "fruit", "generic", "#9236", "Peach", "", "Şeftali", "şeftali"),  # Peaches, yellow, raw
("apricot", "fruit", "generic", "#9021", "Apricot", "", "Kayısı", "kayısı, zerdali"),  # Apricots, raw
("dried_apricot", "fruit", "generic", "#9032", "Dried Apricots", "", "Kuru Kayısı", "kuru kayısı, gün kurusu"),  # Apricots, dried, sulfured, uncooked
("plum", "fruit", "generic", "#9279", "Plum", "", "Erik", "erik, can erik"),  # Plums, raw
("cherries", "fruit", "generic", "#9070", "Cherries", "", "Kiraz", "kiraz"),  # Cherries, sweet, raw
("sour_cherries", "fruit", "generic", "#9063", "Sour Cherries", "", "Vişne", "vişne"),  # Cherries, sour, red, raw
("grapes", "fruit", "generic", "#9132", "Grapes", "", "Üzüm", "üzüm"),  # Grapes, red or green (European type, such as Thompson seedless), raw
("raisins", "fruit", "generic", "#9298", "Raisins", "", "Kuru Üzüm", "kuru üzüm"),  # Raisins, dark, seedless (Includes foods for USDA's Food Distribution Program)
("strawberries", "fruit", "generic", "#9316", "Strawberries", "", "Çilek", "çilek"),  # Strawberries, raw
("blueberries", "fruit", "generic", "#9050", "Blueberries", "", "Yaban Mersini", "yaban mersini, blueberry"),  # Blueberries, raw
("raspberries", "fruit", "generic", "#9302", "Raspberries", "", "Ahududu", "ahududu, frambuaz"),  # Raspberries, raw
("blackberries", "fruit", "generic", "#9042", "Blackberries", "", "Böğürtlen", "böğürtlen"),  # Blackberries, raw
("mulberries", "fruit", "generic", "#9190", "Mulberries", "", "Dut", "dut"),  # Mulberries, raw
("watermelon", "fruit", "generic", "#9326", "Watermelon", "", "Karpuz", "karpuz"),  # Watermelon, raw
("melon", "fruit", "generic", "#9184", "Melon (Honeydew)", "", "Kavun", "kavun"),  # Melons, honeydew, raw
("cantaloupe", "fruit", "generic", "#9181", "Cantaloupe", "", "Kantalup Kavun", ""),  # Melons, cantaloupe, raw
("kiwi", "fruit", "generic", "#9148", "Kiwi", "", "Kivi", "kivi"),  # Kiwifruit, green, raw
("pineapple", "fruit", "generic", "#9266", "Pineapple", "", "Ananas", "ananas"),  # Pineapple, raw, all varieties
("mango", "fruit", "generic", "#9176", "Mango", "", "Mango", "mango"),  # Mangos, raw
("pomegranate", "fruit", "generic", "#9286", "Pomegranate", "", "Nar", "nar, nar taneleri"),  # Pomegranates, raw
("fig_fresh", "fruit", "generic", "#9089", "Fig (Fresh)", "", "İncir (Taze)", "incir"),  # Figs, raw
("fig_dried", "fruit", "generic", "#9094", "Dried Figs", "", "Kuru İncir", "kuru incir"),  # Figs, dried, uncooked
("dates", "fruit", "generic", "#9421", "Dates (Medjool)", "", "Hurma", "medjool hurma"),  # Dates, medjool
("quince", "fruit", "generic", "#9296", "Quince", "", "Ayva", "ayva"),  # Quinces, raw
("persimmon", "fruit", "generic", "#9263", "Persimmon", "kaki", "Trabzon Hurması", "cennet hurması, kaki"),  # Persimmons, japanese, raw
("prunes", "fruit", "generic", "#9291", "Prunes", "dried plums", "Kuru Erik", "kuru erik"),  # Plums, dried (prunes), uncooked
("coconut_fresh", "fruit", "generic", "#12104", "Coconut (Fresh)", "", "Hindistan Cevizi (Taze)", ""),  # Nuts, coconut meat, raw
("papaya", "fruit", "generic", "#9226", "Papaya", "", "Papaya", ""),  # Papayas, raw
("lychee", "fruit", "generic", "#9164", "Lychee", "", "Liçi", ""),  # Litchis, raw
# --- oil
("olive_oil", "oil", "generic", "#4053", "Olive Oil", "extra virgin", "Zeytinyağı", "zeytinyağ, sızma"),  # Oil, olive, salad or cooking
("sunflower_oil", "oil", "generic", "#4060", "Sunflower Oil", "vegetable oil", "Ayçiçek Yağı", "sıvı yağ, ayçiçeği yağı"),  # Oil, sunflower, linoleic (less than 60%)
("vegetable_oil", "oil", "generic", "#4582", "Canola Oil", "rapeseed oil", "Kanola Yağı", "sıvı yağ"),  # Oil, canola
("coconut_oil", "oil", "generic", "#4047", "Coconut Oil", "", "Hindistan Cevizi Yağı", ""),  # Oil, coconut
("margarine", "oil", "generic", "#4610", "Margarine", "", "Margarin", "margarin"),  # Margarine, regular, 80% fat, composite, stick, with salt
# --- condiment
("mayonnaise", "condiment", "generic", "#4025", "Mayonnaise", "mayo", "Mayonez", "mayonez"),  # Salad dressing, mayonnaise, regular
("mayonnaise_light", "condiment", "generic", "#4641", "Light Mayonnaise", "", "Light Mayonez", ""),  # Salad dressing, mayonnaise, light
("ketchup", "condiment", "generic", "#11935", "Ketchup", "", "Ketçap", "ketçap"),  # Catsup
("mustard", "condiment", "generic", "#2046", "Mustard", "", "Hardal", "hardal"),  # Mustard, prepared, yellow
("soy_sauce", "condiment", "generic", "#16123", "Soy Sauce", "", "Soya Sosu", "soya sos"),  # Soy sauce made from soy and wheat (shoyu)
("bbq_sauce", "condiment", "generic", "#6150", "Barbecue Sauce", "bbq", "Barbekü Sosu", ""),  # Sauce, barbecue
("pesto", "condiment", "generic", "#6626", "Pesto", "", "Pesto Sos", ""),  # Sauce, pesto, ready-to-serve, refrigerated
("salsa", "condiment", "generic", "#6164", "Salsa", "", "Salsa Sos", ""),  # Sauce, salsa, ready-to-serve
("pomegranate_molasses", "condiment", "turkish", "#19304", "Pomegranate / Grape Molasses", "pekmez", "Pekmez / Nar Ekşisi", "pekmez, üzüm pekmezi, nar ekşisi"),  # Molasses
("vinegar", "condiment", "generic", "#2048", "Vinegar", "apple cider vinegar", "Sirke", "elma sirkesi, üzüm sirkesi"),  # Vinegar, cider
("salt", "condiment", "generic", "#2047", "Salt", "", "Tuz", "tuz"),  # Salt, table
("hot_sauce", "condiment", "generic", "#6168", "Hot Sauce", "", "Acı Sos", "acı sos"),  # Sauce, ready-to-serve, pepper or hot
("balsamic", "condiment", "generic", "#2069", "Balsamic Vinegar", "", "Balzamik Sirke", ""),  # Vinegar, balsamic
("caesar_dressing", "condiment", "generic", "#43015", "Caesar Dressing", "", "Sezar Sos", ""),  # Salad dressing, caesar dressing, regular
("ranch_dressing", "condiment", "generic", "#4639", "Ranch Dressing", "", "Ranch Sos", ""),  # Salad dressing, ranch dressing, regular
("red_pepper_flakes", "condiment", "generic", "#2031", "Red Pepper Flakes", "chili flakes, cayenne", "Pul Biber", "pul biber, kırmızı toz biber"),  # Spices, pepper, red or cayenne
("cumin", "condiment", "generic", "#2014", "Cumin", "", "Kimyon", "kimyon"),  # Spices, cumin seed
("cinnamon", "condiment", "generic", "#2010", "Cinnamon", "", "Tarçın", "tarçın"),  # Spices, cinnamon, ground
("cocoa", "condiment", "generic", "#19165", "Cocoa Powder", "", "Kakao", "kakao tozu"),  # Cocoa, dry powder, unsweetened
# --- sweet
("sugar", "sweet", "generic", "#19335", "Sugar", "", "Toz Şeker", "şeker, çay şekeri"),  # Sugars, granulated
("brown_sugar", "sweet", "generic", "#19334", "Brown Sugar", "", "Esmer Şeker", ""),  # Sugars, brown
("honey", "sweet", "generic", "#19296", "Honey", "", "Bal", "süzme bal, çiçek balı"),  # Honey
("jam", "sweet", "generic", "#19297", "Jam", "preserves", "Reçel", "reçel, marmelat"),  # Jams and preserves
("chocolate_dark", "sweet", "generic", "#19904", "Dark Chocolate (70-85%)", "", "Bitter Çikolata (%70-85)", "bitter, siyah çikolata"),  # Chocolate, dark, 70-85% cacao solids
("chocolate_milk_bar", "sweet", "generic", "#19120", "Milk Chocolate", "", "Sütlü Çikolata", "çikolata"),  # Candies, milk chocolate
("hazelnut_spread", "sweet", "generic", "#19125", "Chocolate Hazelnut Spread", "nutella", "Kakaolu Fındık Kreması", "nutella, sürülebilir çikolata"),  # Chocolate-flavored hazelnut spread
("ice_cream", "sweet", "generic", "#19095", "Vanilla Ice Cream", "", "Vanilyalı Dondurma", "dondurma"),  # Ice creams, vanilla
("cookies_choc", "sweet", "generic", "#18159", "Chocolate Chip Cookies", "", "Çikolatalı Kurabiye", "kurabiye, cookie"),  # Cookies, chocolate chip, commercially prepared, regular, higher fat, enriched
("biscuits_plain", "sweet", "generic", "#18155", "Butter Biscuits", "", "Bisküvi", "bisküvi, petibör"),  # Cookies, butter, commercially prepared, enriched
("potato_chips", "sweet", "generic", "#19411", "Potato Chips", "crisps", "Cips", "patates cipsi"),  # Snacks, potato chips, plain, salted
("gummies", "sweet", "generic", "#19106", "Gummy Candy", "jelly beans", "Jelibon", "jelibon, şekerleme"),  # Candies, gumdrops, starch jelly pieces
("halva", "sweet", "turkish", "#19117", "Halva (Tahini)", "halawa", "Tahin Helvası", "helva"),  # Candies, halavah, plain
("turkish_delight", "sweet", "turkish", "=360,0.2,89,0.2", "Turkish Delight", "lokum", "Lokum", "lokum"),  # tahmin
("granola_bar", "sweet", "generic", "#19015", "Granola Bar", "cereal bar", "Granola Bar", "tahıl barı, bar"),  # Snacks, granola bars, hard, plain
("maple_syrup", "sweet", "generic", "#19353", "Maple Syrup", "", "Akçaağaç Şurubu", ""),  # Syrups, maple
("donut", "sweet", "generic", "#18248", "Donut", "doughnut", "Donut", "donut"),  # Doughnuts, cake-type, plain (includes unsugared, old-fashioned)
("muffin", "sweet", "generic", "#18274", "Muffin", "", "Muffin", "kek, muffin"),  # Muffins, blueberry, commercially prepared (Includes mini-muffins)
("pound_cake", "sweet", "generic", "#18120", "Pound Cake", "", "Sade Kek", "kek, ev keki"),  # Cake, pound, commercially prepared, butter (includes fresh and frozen)
("cheesecake", "sweet", "generic", "#18147", "Cheesecake", "", "Cheesecake", "cheesecake"),  # Cake, cheesecake, commercially prepared
("brownie", "sweet", "generic", "#18151", "Brownie", "", "Brownie", ""),  # Cookies, brownies, commercially prepared
("pancake", "sweet", "generic", "#18293", "Pancakes", "", "Pankek", "pancake, pankek"),  # Pancakes, plain, prepared from recipe
("waffle", "sweet", "generic", "#18403", "Waffle", "", "Waffle", ""),  # Waffles, plain, frozen, ready -to-heat, toasted
# --- drink
("cola", "drink", "generic", "#14148", "Cola", "soda, soft drink", "Kola", "gazlı içecek, kola"),  # Beverages, carbonated, cola, regular
("orange_juice", "drink", "generic", "#9206", "Orange Juice (Fresh)", "", "Portakal Suyu (Taze)", "sıkma portakal suyu"),  # Orange juice, raw (Includes foods for USDA's Food Distribution Program)
("apple_juice", "drink", "generic", "#9016", "Apple Juice", "", "Elma Suyu", "meyve suyu"),  # Apple juice, canned or bottled, unsweetened, without added ascorbic acid
("coffee_black", "drink", "generic", "#14209", "Coffee (Black)", "filter coffee, americano", "Filtre Kahve (Sade)", "kahve, americano, filtre"),  # Beverages, coffee, brewed, prepared with tap water
("espresso", "drink", "generic", "#14210", "Espresso", "", "Espresso", "espresso"),  # Beverages, coffee, brewed, espresso, restaurant-prepared
("tea_black", "drink", "generic", "#14355", "Black Tea", "", "Çay (Şekersiz)", "çay, demli çay"),  # Beverages, tea, black, brewed, prepared with tap water
("green_tea", "drink", "generic", "#14278", "Green Tea", "", "Yeşil Çay", "yeşil çay"),  # Beverages, tea, green, brewed, regular
("beer", "drink", "generic", "#14003", "Beer", "", "Bira", "bira"),  # Alcoholic beverage, beer, regular, all
("wine_red", "drink", "generic", "#14096", "Red Wine", "", "Kırmızı Şarap", "şarap"),  # Alcoholic beverage, wine, table, red
("wine_white", "drink", "generic", "#14106", "White Wine", "", "Beyaz Şarap", "şarap"),  # Alcoholic beverage, wine, table, white
("spirits", "drink", "generic", "#14037", "Spirits (Vodka, Whisky, Gin)", "liquor", "Sert İçki (Rakı, Votka, Viski)", "rakı, votka, viski, cin"),  # Alcoholic beverage, distilled, all (gin, rum, vodka, whiskey) 80 proof
("energy_drink", "drink", "generic", "#14154", "Energy Drink", "", "Enerji İçeceği", "red bull, enerji içeceği"),  # Beverages, Energy drink, RED BULL
("sports_drink", "drink", "generic", "#14461", "Sports Drink", "isotonic", "Sporcu İçeceği", "izotonik"),  # Beverages, COCA-COLA, POWERADE, lemon-lime flavored, ready-to-drink
("hot_chocolate", "drink", "generic", "#1105", "Hot Chocolate", "cocoa", "Sıcak Çikolata", "kakao"),  # Milk, chocolate beverage, hot cocoa, homemade
("lemonade", "drink", "generic", "#14293", "Lemonade", "", "Limonata", "limonata"),  # Lemonade, frozen concentrate, white, prepared with water
("coconut_water", "drink", "generic", "#12119", "Coconut Water", "", "Hindistan Cevizi Suyu", ""),  # Nuts, coconut water (liquid from coconuts)
("tomato_juice", "drink", "generic", "#11540", "Tomato Juice", "", "Domates Suyu", ""),  # Tomato juice, canned, with salt added
]
