-- CIGARRO (Cigarette Overhaul), etapa 11. Duas teclas que o jogo nao usa a pe nem no veiculo: J e K (trocam no F5).
--   J duas vezes: poe na boca / a mao pega de volta.   Segurar J: traga (a brasa acende); soltou, sai a fumaca. Um toque: tragadinha.
--   Segurar K: joga fora. Na mao, Q fuma e R solta como sempre; na boca, Q e R sao so do jogo (parede, recarregar).
--   No controle: LB + seta para baixo (J) e LB + seta para a esquerda (K).
-- Com ele na boca os bracos ficam soltos: o fumar do jogo termina e so recomeca para a mao vir buscar.
-- No carro e nas animacoes/cutscenes ele continua na boca, e J e K funcionam igual (tragar, soltar fumaca e jogar fora).
-- O cigarro so acaba jogando fora (o contador interno e renovado antes do fim), e fumar nao tira vida.
-- Focus: +5% a cada tragada (Q ou J) e bonus ao jogar fora (ate +25%), usando _CHANGE_PED_SPECIAL_ABILITY_METER.
-- Atendimento: no posto/mercado perto ou interagindo com o funcionario, aparece o prompt nativo "OPCOES DE CIGARROS" (A / Espaco, ou seta p/ baixo / J)
-- com menu so de cigarros, sem baguncar o menu de compras normal do jogo. Carteira aberta da marca ao acender (add-ons .zft/.ztyp no VISE).
-- Nomes do jogo; com lib/cigarro_marcas.luau (vem com o pacote de texturas do Brasil), os nomes de la.
-- Medidas e estados vieram da anotacao de 30/12 (NOTAS.md). Linhas "CIGARRO ..." no vise.log contam o que aconteceu.

-- Ajustes -------------------------------------------------------------------------------------------------------
local TOQUE_DUPLO = 0.40    -- segundos entre os dois toques
local SEGURAR = 0.35        -- mais que isto ja nao e um toque
local JOGAR = 0.4           -- segurando K por este tempo joga fora
local TRAGADINHA = 0.5      -- o que dura a tragada de um toque so
local FOCO_TRAGADA = 0.10   -- base por tragada (cada item define seu proprio ganho em ITEMS)
local FOCO_JOGAR = 0.35     -- base ao jogar fora (cada item define seu proprio bonus em ITEMS)
local GASTO_REFILL = 5      -- renova o contador interno do jogo antes de chegar nas animacoes de ultima tragada (7-8)
local GASTO_MAX = 8         -- reserva: o jogo acaba com o cigarro no 9o gasto; se a renovacao falhar, para antes

-- Comandos do jogo ----------------------------------------------------------------------------------------------
local PED_ID = "PLAYER::PLAYER_PED_ID"
local COORDS = "ENTITY::GET_ENTITY_COORDS"
local MODEL = "ENTITY::GET_ENTITY_MODEL"
local EXISTS = "ENTITY::DOES_ENTITY_EXIST"
local DEAD = "ENTITY::IS_ENTITY_DEAD"
local HEALTH = "ENTITY::GET_ENTITY_HEALTH"
local SET_HEALTH = "ENTITY::SET_ENTITY_HEALTH"
local OFFSET = "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS"
local ATTACH = "ENTITY::ATTACH_ENTITY_TO_ENTITY"
local ATTACHED = "ENTITY::IS_ENTITY_ATTACHED_TO_ENTITY"
local DETACH = "ENTITY::DETACH_ENTITY"
local VISIBLE = "ENTITY::SET_ENTITY_VISIBLE"
local BONE_COORDS = "PED::GET_PED_BONE_COORDS"
local BONE_INDEX = "PED::GET_PED_BONE_INDEX"
local IN_VEHICLE = "PED::IS_PED_IN_ANY_VEHICLE"
local SCENE = "ANIMSCENE::_IS_CUTSCENE_PLAYING"
local FADED = "CAMERA::IS_SCREEN_FADED_OUT"
local FACE = "PED::PLAY_FACIAL_ANIM"
local CHARGE_FOCUS = "PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER"
local SET_FOCUS = "PLAYER::_SET_PLAYER_SPECIAL_ABILITY_METER"
local FOCUS = "PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER"
local CLOSEST = "OBJECT::GET_CLOSEST_OBJECT_OF_TYPE"
local DELETE = "OBJECT::DELETE_OBJECT"
local CREATE = "VISE::_CREATE_OBJECT"
local RIGHT = "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND"
local ITEM_ON = "TASK::IS_PED_RUNNING_TASK_ITEM_INTERACTION"
local ITEM_ID = "TASK::GET_ITEM_INTERACTION_ITEM_ID"
local ITEM_STATE = "TASK::GET_ITEM_INTERACTION_STATE"
local SET_STATE = "TASK::_SET_ITEM_INTERACTION_STATE"
local ITEM_COUNT = "TASK::_GET_ITEM_INTERACTION_ITEM_COUNT"
local OVERRIDE_AMOUNT = "TASK::_OVERRIDE_PED_ITEM_INTERACTION_ITEM_AMOUNT"
local PROP_ITEM = "TASK::_GET_ITEM_INTERACTION_PROP_ENTITY"
local START = "TASK::_START_ITEM_INTERACTION"
local CLEAR = "TASK::_TASK_CLEAR_ITEM_INTERACTION"
local PLAY_ANIM = "TASK::PLAY_ENTITY_SCRIPTED_ANIM"
local IS_PLAYING = "ENTITY::IS_ENTITY_PLAYING_ANIM"
local ANIM_TIME = "ENTITY::GET_ENTITY_ANIM_CURRENT_TIME"
local MODEL_VALID = "STREAMING::IS_MODEL_VALID"
local SHOP_NAT = {
    target = "PLAYER::GET_PLAYER_INTERACTION_TARGET_ENTITY",
    closest_ped = "PED::GET_CLOSEST_PED",
    scenario = "PED::IS_PED_USING_SCENARIO_HASH",
    ctrl_pressed = "PAD::IS_CONTROL_PRESSED",
    add_cash = "VISE::_ADD_CASH",
    give_item = "VISE::_GIVE_ITEM_TO_PED",
}
local INVENTORY = "INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED"
local QUANTITY = "INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID"
local MONEY = "INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_IN_PATHSET"
local SUBTITLE = "VISE::_SHOW_SUBTITLE"
local PHYSICS = "PHYSICS::ACTIVATE_PHYSICS"
local ASK_DICT = "STREAMING::REQUEST_ANIM_DICT"
local HAS_DICT = "STREAMING::HAS_ANIM_DICT_LOADED"
local FX_ASSET = "GRAPHICS::USE_PARTICLE_FX_ASSET"
local FX_HAS = "STREAMING::HAS_NAMED_PTFX_ASSET_LOADED"
local FX_ON = "GRAPHICS::_START_PTFX_LOOPED_ON_ENTITY"
local FX_STOP = "GRAPHICS::STOP_PARTICLE_FX_LOOPED"
local FX_LIVE = "GRAPHICS::DOES_PARTICLE_FX_LOOPED_EXIST"
local FX_SET = "GRAPHICS::SET_PARTICLE_FX_LOOPED_EVOLUTION"
local FX_ONCE = "GRAPHICS::_START_PARTICLE_FX_NON_LOOPED_ON_ENTITY_BONE" -- vise-validate: ignore (o efeito sai; so a resposta dela e sempre 0)

local CIGARETTES = 0x3C9C3511

-- Itens fumaveis suportados (medidos no jogo real em 30/12 e 01/01): Cigarro, Charuto (Macizo) e Baseado (Joint).
local ITEMS = {
    [0x3C9C3511] = {
        id = 0x3C9C3511, name = "cigarro", has_packs = true, cigar_fx = 0,
        foco_puff = 0.10, foco_throw_min = 0.20, foco_throw_max = 0.35, high_puff = 0, high_throw = 0,
        model = "0x53442208CADE38BC", -- vise-validate: model-hash (prop_am_cigarette_01a)
        idle = 0xDAB19AE6, throw = 0xF9D1E8D1, drag = 0x2FEA41C9,
        lights = { [0x268B2F28] = true, [0x090EB8F6] = true, [0xDCF98940] = true, [0x05E8DD9C] = true, [0x4AD5A8F8] = true },
        drags = { [0x2FEA41C9] = true, [0x4CD59202] = true, [0x63B3BFBE] = true, [0x7676FC17] = true, [0x3FBC77D0] = true },
        lower = { [0x2FEA41C9] = 0x32DDB5C4, [0x4CD59202] = 0x239C3FEB, [0x63B3BFBE] = 0x3426D188, [0x7676FC17] = 0x1AC829B7, [0x3FBC77D0] = 0x3426D188 },
        lowers = { [0x32DDB5C4] = true, [0x3426D188] = true, [0x1AC829B7] = true, [0x239C3FEB] = true },
        rests = { [0xDAB19AE6] = true, [0x32DDB5C4] = true, [0x1AC829B7] = true, [0x3426D188] = true, [0xAFEE922E] = true, [0x239C3FEB] = true },
        tip = { 0, 0.0356, 0 },
        head_turn = { { 0.004, -0.424, 0.906 }, { 0.011, 0.906, 0.424 }, { -1.000, 0.008, 0.009 } },
        hand_turn = { { -0.572, -0.135, 0.809 }, { 0.711, -0.574, 0.406 }, { 0.410, 0.808, 0.424 } },
        places = {
            ["0xFBF1DAE41545B75D"] = { head = { -0.027, 0.116, 0.002 }, hand = { 0.154, 0.032, -0.056 } }, -- vise-validate: model-hash
            ["0x6B13B6B43F959856"] = { head = { -0.023, 0.109, 0.000 }, hand = { 0.124, 0.026, -0.050 } }, -- vise-validate: model-hash
        },
        any_place = { head = { -0.025, 0.112, 0.001 }, hand = { 0.139, 0.029, -0.053 } },
    },
    [0x2C9435B6] = {
        id = 0x2C9435B6, name = "charuto", has_packs = false, cigar_fx = 1.0,
        foco_puff = 0.15, foco_throw_min = 0.30, foco_throw_max = 0.50, high_puff = 0, high_throw = 0,
        model = "0xC3FD797A0FA6A16C", -- vise-validate: model-hash (prop_am_ped_cigar_01a)
        idle = 0xB2B2B088, throw = 0x64243385, drag = 0x14FA30D8,
        lights = { [0xFAEAFD45] = true },
        drags = { [0x14FA30D8] = true },
        lower = { [0x14FA30D8] = 0x36ABD683 },
        lowers = { [0x36ABD683] = true },
        rests = { [0xB2B2B088] = true, [0x36ABD683] = true },
        tip = { 0, 0.070, 0 },
        head_turn = { { -0.416, 0.041, -0.908 }, { -0.042, 0.997, 0.064 }, { 0.908, 0.064, -0.413 } },
        hand_turn = { { 0.199, 0.139, -0.970 }, { -0.064, -0.986, -0.155 }, { -0.978, 0.093, -0.187 } },
        places = {
            ["0xFBF1DAE41545B75D"] = { head = { -0.020, 0.156, 0.006 }, hand = { 0.126, 0.013, -0.028 } }, -- vise-validate: model-hash
            ["0x6B13B6B43F959856"] = { head = { -0.016, 0.149, 0.004 }, hand = { 0.100, 0.007, -0.022 } }, -- vise-validate: model-hash
        },
        any_place = { head = { -0.018, 0.152, 0.005 }, hand = { 0.113, 0.010, -0.025 } },
    },
    [0xA1DE5A95] = {
        id = 0xA1DE5A95, name = "baseado", has_packs = false, cigar_fx = 0.35,
        foco_puff = 0.12, foco_throw_min = 0.25, foco_throw_max = 0.45, high_puff = 0.22, high_throw = 0.28,
        model = "0x954972CC61470DE4", -- vise-validate: model-hash (prop_am_joint_01a)
        idle = 0x0EE3098C, throw = 0x79EEBF15, drag = 0x1AF21F22,
        lights = { [0x61305CC2] = true },
        drags = { [0x1AF21F22] = true, [0xECFDDD8E] = true },
        lower = { [0x1AF21F22] = 0xF1211C5D, [0xECFDDD8E] = 0xF1211C5D },
        lowers = { [0xF1211C5D] = true },
        rests = { [0x0EE3098C] = true, [0xF1211C5D] = true },
        tip = { 0, 0.045, 0 },
        head_turn = { { 0.977, -0.197, -0.078 }, { 0.178, 0.964, -0.197 }, { 0.114, 0.178, 0.977 } },
        hand_turn = { { 1.000, 0.000, 0.000 }, { 0.000, -0.998, 0.057 }, { 0.000, -0.057, -0.998 } },
        places = {
            ["0xFBF1DAE41545B75D"] = { head = { -0.030, 0.126, 0.002 }, hand = { 0.105, 0.038, -0.084 } }, -- vise-validate: model-hash
            ["0x6B13B6B43F959856"] = { head = { -0.026, 0.119, 0.000 }, hand = { 0.082, 0.032, -0.078 } }, -- vise-validate: model-hash
        },
        any_place = { head = { -0.028, 0.122, 0.001 }, hand = { 0.094, 0.035, -0.081 } },
    },
}

-- Idiomas do GTA VI (LOCALIZATION::GET_CURRENT_LANGUAGE): detecta sozinho pelo idioma do jogo.
-- Campos: { smoke, put_mouth, to_hand, drop, shop_prompt, f5_on, f5_high, f5_brand, f5_keys, full_pack, changed, no_cash, bought, stole, cant_hand, latin }
local LANG_MAP = { [0] = "en", [1] = "fr", [2] = "de", [3] = "it", [4] = "es", [5] = "pt", [6] = "pl", [7] = "ru", [8] = "ko", [9] = "zh", [10] = "ja", [11] = "es", [12] = "zh" }
local I18N = {
    pt = { smoke = "FUMAR", put_mouth = "PÔR NA BOCA", to_hand = "PEGAR NA MÃO", drop = "SOLTAR", prompt = "OPÇÕES DE CIGARROS",
           f5_on = "Mod ligado (Cigarro, Charuto e Baseado)", f5_high = "Brisa da maconha ligada", f5_brand = "Marca de agora: ", f5_keys = "Teclas: ",
           changed = "Marca trocada para ", full = " (carteira cheia: ", no_cash = " (sem $", bought = "Comprou ", stole = "Pegou uma carteira de ", cant = "Agora não dá para pegar na mão", blue = "azul", orange = "laranja", latin = true },
    en = { smoke = "SMOKE", put_mouth = "PUT IN MOUTH", to_hand = "HOLD IN HAND", drop = "DROP", prompt = "CIGARETTE OPTIONS",
           f5_on = "Smoking Overhaul (Cigarette, Cigar & Joint)", f5_high = "Joint high effect enabled", f5_brand = "Current brand: ", f5_keys = "Keys: ",
           changed = "Brand switched to ", full = " (pack full: ", no_cash = " (not enough $", bought = "Bought ", stole = "Picked up a pack of ", cant = "Can't move to hand right now", blue = "Blue", orange = "Orange", latin = true },
    es = { smoke = "FUMAR", put_mouth = "A LA BOCA", to_hand = "A LA MANO", drop = "SOLTAR", prompt = "OPCIONES DE CIGARRILLOS",
           f5_on = "Mod activo (Cigarrillo, Puro y Porro)", f5_high = "Efecto de marihuana activo", f5_brand = "Marca actual: ", f5_keys = "Teclas: ",
           changed = "Marca cambiada a ", full = " (paquete lleno: ", no_cash = " (sin $", bought = "Compraste ", stole = "Tomaste un paquete de ", cant = "No se puede pasar a la mano ahora", blue = "azul", orange = "naranja", latin = true },
    fr = { smoke = "FUMER", put_mouth = "EN BOUCHE", to_hand = "EN MAIN", drop = "JETER", prompt = "OPTIONS CIGARETTES",
           f5_on = "Mod actif (Cigarette, Cigare & Joint)", f5_high = "Effet du joint actif", f5_brand = "Marque actuelle : ", f5_keys = "Touches : ",
           changed = "Marque changée : ", full = " (paquet plein : ", no_cash = " (pas assez $", bought = "Acheté ", stole = "Pris un paquet de ", cant = "Impossible de prendre en main", blue = "Bleu", orange = "Orange", latin = true },
    de = { smoke = "RAUCHEN", put_mouth = "IN DEN MUND", to_hand = "IN DIE HAND", drop = "WERFEN", prompt = "ZIGARETTEN-OPTIONEN",
           f5_on = "Mod aktiv (Zigarette, Zigarre & Joint)", f5_high = "Joint-Rausch aktiv", f5_brand = "Aktuelle Marke: ", f5_keys = "Tasten: ",
           changed = "Marke gewechselt: ", full = " (Packung voll: ", no_cash = " (nicht genug $", bought = "Gekauft: ", stole = "Packung genommen: ", cant = "Gerade nicht in die Hand möglich", blue = "Blau", orange = "Orange", latin = true },
    it = { smoke = "FUMARE", put_mouth = "IN BOCCA", to_hand = "IN MANO", drop = "GETTA", prompt = "OPZIONI SIGARETTE",
           f5_on = "Mod attivo (Sigaretta, Sigaro e Spinello)", f5_high = "Effetto spinello attivo", f5_brand = "Marca attuale: ", f5_keys = "Tasti: ",
           changed = "Marca cambiata in ", full = " (pacchetto pieno: ", no_cash = " (non abbastanza $", bought = "Acquistato ", stole = "Preso un pacchetto di ", cant = "Non puoi prenderlo in mano ora", blue = "Blu", orange = "Arancione", latin = true },
    pl = { smoke = "PAL", put_mouth = "DO UST", to_hand = "DO REKI", drop = "RZUC", prompt = "OPCJE PAPIEROSOW",
           f5_on = "Mod wlaczony (Papieros, Cygaro i Skret)", f5_high = "Efekt skreta wlaczony", f5_brand = "Aktualna marka: ", f5_keys = "Klawisze: ",
           changed = "Zmieniono marke na ", full = " (pelna paczka: ", no_cash = " (brak $", bought = "Kupiono ", stole = "Zabrano paczke ", cant = "Nie mozna teraz wziac do reki", blue = "Niebieskie", orange = "Pomaranczowe", latin = true },
    ru = { smoke = "SMOKE", put_mouth = "PUT IN MOUTH", to_hand = "HOLD IN HAND", drop = "DROP", prompt = "ВЫБОР СИГАРЕТ",
           f5_on = "Мод курения (Сигарета, Сигара и Косяк)", f5_high = "Эффект косяка включён", f5_brand = "Текущая марка: ", f5_keys = "Клавиши: ",
           changed = "Марка изменена на ", full = " (пачка полна: ", no_cash = " (не хватает $", bought = "Куплено: ", stole = "Взята пачка ", cant = "Сейчас нельзя взять в руку", blue = "Blue", orange = "Orange", latin = false },
    ko = { smoke = "SMOKE", put_mouth = "PUT IN MOUTH", to_hand = "HOLD IN HAND", drop = "DROP", prompt = "담배 옵션",
           f5_on = "흡연 모드 (담배, 시가, 조인트)", f5_high = "조인트 취기 효과 사용", f5_brand = "현재 브랜드: ", f5_keys = "키: ",
           changed = "브랜드 변경: ", full = " (가득 참: ", no_cash = " (잔액 부족 $", bought = "구매함: ", stole = "챙긴 담배: ", cant = "지금은 손에 들 수 없음", blue = "Blue", orange = "Orange", latin = false },
    ja = { smoke = "SMOKE", put_mouth = "PUT IN MOUTH", to_hand = "HOLD IN HAND", drop = "DROP", prompt = "タバコの選択",
           f5_on = "喫煙MOD (タバコ・葉巻・ジョイント)", f5_high = "ジョイントの酔い効果", f5_brand = "現在の銘柄: ", f5_keys = "キー: ",
           changed = "銘柄を変更: ", full = " (満タン: ", no_cash = " (残高不足 $", bought = "購入: ", stole = "手に入れた銘柄: ", cant = "今は手に持てません", blue = "Blue", orange = "Orange", latin = false },
    zh = { smoke = "SMOKE", put_mouth = "PUT IN MOUTH", to_hand = "HOLD IN HAND", drop = "DROP", prompt = "香烟选项",
           f5_on = "吸烟模组 (香烟、雪茄、大麻卷)", f5_high = "大麻致幻效果开启", f5_brand = "当前品牌: ", f5_keys = "按键: ",
           changed = "已切换品牌: ", full = " (已满: ", no_cash = " (余额不足 $", bought = "已购买 ", stole = "拿了一包 ", cant = "暂时无法拿到手里", blue = "Blue", orange = "Orange", latin = false },
}
local L = I18N.pt

-- Marcas: { nome, maco fechado do jogo, id da marca, carteira aberta add-on do VISE (nil na Redwood, que ja e a original) }.
local BRANDS = {
    { "Redwood", "0x8C1460D37D550A37", "redwood_01a", nil }, -- vise-validate: model-hash
    { "Cardiaque", "0xC35C6E4CC770E0DC", "cardiaque_01a", "0xB050195CB6530D7B" }, -- vise-validate: model-hash
    { "Sphynx (azul)", "0x665DAF2B1DE58C25", "sphynx_01c", "0x15E210C0D3812F63" }, -- vise-validate: model-hash
    { "Sphynx (laranja)", "0x289AEE6D4BA5F2BA", "sphynx_01d", "0xB85BE964FAF66210" }, -- vise-validate: model-hash
    { "Sphynx", "0x3154B7B492AD0441", "sphynx_01a", "0xFD25E04130971537" }, -- vise-validate: model-hash
    { "No. 13", "0x2FB84B65D4748523", "no_13_01a", "0xDB5CF04E2164BF20" }, -- vise-validate: model-hash
    { "Debonaire", "0x46FF34C7B78B6EE3", "debonaire_01a", "0x2F6D0798108752FE" }, -- vise-validate: model-hash
}
local PACK_DICTS = {
    vise.joaat("ambient@iteminteraction@smoke@cigarette@righthand@male@overhandgrip"),
    vise.joaat("ambient@iteminteraction@smoke@cigarette@righthand@male@overhandgrip@high"),
    vise.joaat("ambient@iteminteraction@smoke@cigarette@lefthand@male@overhandgrip"),
    vise.joaat("ambient@iteminteraction@smoke@cigarette@lefthand@male@overhandgrip@high"),
}
local PACK_CLIPS = {
    { "i_intro", vise.joaat("i_intro") },
    { "i_intro_alt", vise.joaat("i_intro_alt") },
    { "i_intro_alt_a", vise.joaat("i_intro_alt_a") },
    { "i_intro_no_tap", vise.joaat("i_intro_no_tap") },
    { "i_intro_1h", vise.joaat("i_intro_1h") },
    { "i_intro_1h_alt_a", vise.joaat("i_intro_1h_alt_a") },
    { "i_intro_breakout_a", vise.joaat("i_intro_breakout_a") },
}
-- Funcionarios de posto, conveniencia, mercado, bodega e loja de bebidas (catalogo 1.0.2.1).
local SHOP_DATA = {
    wallet = 0x96F2DE61,
    bank = 0x545AA73A,
    opt2 = vise.joaat("INPUT_INTERACT_OPTION2"), -- D-Pad baixo no controle / seta p/ baixo no TrueKeys
    price = 12,
    count = 20,
    max_cigs = 40,
    clerks = {
        ["0x8E717F7A58C010DD"] = true, -- vise-validate: model-hash (s_m_x_aa_gasstation_00)
        ["0xF3BFD1424BB6885D"] = true, -- vise-validate: model-hash (s_m_x_aa_gasstation_uniform_mixed_mid_00)
        ["0x365BC2CCB8FAF1F3"] = true, -- vise-validate: model-hash (s_f_x_aa_gasstation_uniform_mixed_mid_00)
        ["0x89CE90F5A669ABBC"] = true, -- vise-validate: model-hash (s_m_x_aa_shopkeeperconveniencestorefranchise_00)
        ["0xE20B19E5DA026C07"] = true, -- vise-validate: model-hash (s_f_x_aa_shopkeeperconveniencestorefranchise_00)
        ["0xDF0E54B4C4DB2A5C"] = true, -- vise-validate: model-hash (s_m_x_aa_shopkeeperconveniencestoremarket_00)
        ["0xB699F6873437CD94"] = true, -- vise-validate: model-hash (s_f_x_aa_shopkeeperconveniencestoremarket_00)
        ["0xCBBE9E407F67D2CC"] = true, -- vise-validate: model-hash (s_m_x_aa_shopkeeperbodega_00)
        ["0x4DDB80509ECA7DE7"] = true, -- vise-validate: model-hash (s_f_x_aa_shopkeeperbodega_00)
        ["0x73D7FFFC4F4E5175"] = true, -- vise-validate: model-hash (s_m_x_aa_shopliquor_00)
        ["0x7D023DCE2FE11E84"] = true, -- vise-validate: model-hash (s_f_x_aa_shopliquor_00)
        ["0xD9D34D3F77704724"] = true, -- vise-validate: model-hash (s_m_x_aa_shopliquorlow_00)
        ["0x2F792E16FB6D07AE"] = true, -- vise-validate: model-hash (s_f_x_aa_shopliquorlow_00)
        ["0xDA82F898AF0D7473"] = true, -- vise-validate: model-hash (a_m_x_kl_genshopkeeper_00)
        ["0x730BC1ACDBE180FD"] = true, -- vise-validate: model-hash (a_f_x_kl_genshopkeeper_00)
        ["0x1FE69E3D06CFD711"] = true, -- vise-validate: model-hash (cs_cuban_shopkeeper)
    },
    props = {
        "0x41AA4628E6E2F1D1", -- vise-validate: model-hash (prop_am_display_tobacco_01a)
        "0x9FDBD85A1BAB90B8", -- vise-validate: model-hash (prop_am_display_tobacco_01b)
        "0x6A54FCE6354A2F0D", -- vise-validate: model-hash (prop_am_till_01a)
        "0x2F2FFA11161ED137", -- vise-validate: model-hash (prop_am_till_03a)
        "0x4306C6398CC9A8B8", -- vise-validate: model-hash (prop_am_till_04a)
        "0xAA5B3F6809D4080B", -- vise-validate: model-hash (prop_am_till_scanner_01a)
    },
    scenarios = {
        0x42F05C9B, -- stand_counter_shopkeeper
        0x2380A8BF, -- stand_shopkeeper
        0xDB4724A2, -- stand_till_soil
    },
    rows_buy = {},
    rows_free = {},
}
local has_names, NAMES = pcall(require, "cigarro_marcas")
if has_names and type(NAMES) == "table" then
    for _, b in BRANDS do
        if type(NAMES[b[3]]) == "string" then b[1] = NAMES[b[3]] end
    end
end
-- Textos fixos para o menu de cigarros do balcao (nao cria strings novas a cada abertura).
for i, b in BRANDS do
    SHOP_DATA.rows_buy[i] = string.format("%s ($%d)", b[1], SHOP_DATA.price)
    SHOP_DATA.rows_free[i] = b[1]
end

-- Os efeitos do proprio jogo (nomes lidos no data.rpf, pacote "core"). O do cigarro ja traz fumaca e brasa; "inhale" acende a brasa.
local CORE = 0xC27BFEA1
local FX_CIG = "ent_anm_smoking_cig"
local FX_OUT = "ent_anm_smoking_cig_exhale_mth"
local INHALE = vise.joaat("inhale")
local LIPS = { -0.025, 0.13, 0 } -- a boca, no osso da cabeca

-- Ossos usados para prender na cabeca, mao direita e mao esquerda (SKEL_*: compativeis com GET_PED_BONE_COORDS e ATTACH_ENTITY_TO_ENTITY).
local HEAD_IDS, HAND_IDS, LEFT_IDS = { 885341815, 21030, 31086 }, { -1285899645, 22798, 57005 }, { -1533297341, 34606, 18905 }

-- Base ----------------------------------------------------------------------------------------------------------
local clock = vise.time.clock
local valid = vise.native.handle_valid
local M = nil -- o cigarro de agora
local ready, next_look = false, 0
local on_switch = vise.storage.get("ligado") ~= false
local brand = vise.storage.get("marca")
if type(brand) ~= "number" or BRANDS[brand] == nil then brand = 1 end

vise.storage.set("historico_antes", vise.storage.get("historico") or "")
local queue, history = {}, vise.time.date("%d/%m %H:%M") .. "\n"
local function say(text)
    if M ~= nil then text = string.format("%.2f %s", clock() - M.t0, text) end
    text = string.sub(text, 1, 236)
    if #queue < 300 then table.insert(queue, text) end
    if #history + #text < 12000 then history ..= text .. "\n" end
end
local function flush()
    for _ = 1, math.min(6, #queue) do vise.log("CIGARRO " .. table.remove(queue, 1)) end
end

local fails, told, slow = {}, {}, {}
local function rd(name, sig, ...)
    if (fails[name] or 0) >= 3 then return nil end
    local t = clock()
    local ok, a, b, c = pcall(vise.native.call, name, sig, ...)
    t = (clock() - t) * 1000
    if t > 6 and (slow[name] or 0) < 3 then
        slow[name] = (slow[name] or 0) + 1
        say(string.format("LENTO %s: %.0f ms", name, t))
    end
    if ok then
        fails[name] = nil
        return a, b, c
    end
    fails[name] = (fails[name] or 0) + 1
    if not told[name] then
        told[name] = true
        say("NAO DEU " .. name .. ": " .. tostring(a))
    end
    return nil
end
local function exists(h) return h ~= nil and valid(h) and rd(EXISTS, "h->b", h) == true end
local function show(h, on) if exists(h) then rd(VISIBLE, "h,b->", h, on) end end
local function hex(n) return if type(n) == "number" then string.format("0x%08X", n) else tostring(n) end
local function dist(ax, ay, az, bx, by, bz)
    local x, y, z = ax - bx, ay - by, az - bz
    return math.sqrt(x * x + y * y + z * z)
end

-- Contas de giro (m[linha][coluna], colunas = eixos) ------------------------------------------------------------
local function mul(a, b)
    local r = { {}, {}, {} }
    for i = 1, 3 do
        for j = 1, 3 do r[i][j] = a[i][1] * b[1][j] + a[i][2] * b[2][j] + a[i][3] * b[3][j] end
    end
    return r
end
local function apart(a, b)
    local most = 0
    for i = 1, 3 do
        for j = 1, 3 do most = math.max(most, math.abs(a[i][j] - b[i][j])) end
    end
    return most
end
local function about(axis, a)
    local c, s = math.cos(a), math.sin(a)
    if axis == 1 then return { { 1, 0, 0 }, { 0, c, -s }, { 0, s, c } } end
    if axis == 2 then return { { c, 0, s }, { 0, 1, 0 }, { -s, 0, c } } end
    return { { c, -s, 0 }, { s, c, 0 }, { 0, 0, 1 } }
end
local PERMS = { { 2, 1, 3 }, { 1, 2, 3 }, { 1, 3, 2 }, { 2, 3, 1 }, { 3, 1, 2 }, { 3, 2, 1 } }
local function compose(p, ang) return mul(about(p[3], ang[p[3]]), mul(about(p[2], ang[p[2]]), about(p[1], ang[p[1]]))) end
local function decompose(p, m)
    local i, j, k = p[1], p[2], p[3]
    local s = if (j - i) % 3 == 1 then 1 else -1
    local ang = { 0, 0, 0 }
    ang[j] = math.asin(math.clamp(-s * m[k][i], -1, 1))
    ang[i] = math.atan2(s * m[k][j], m[k][k])
    ang[k] = math.atan2(s * m[j][i], m[i][i])
    return ang
end

-- Origem e eixos de um osso ou objeto.
local function frame(read)
    local ox, oy, oz = read(0, 0, 0)
    if ox == nil then return nil end
    local m = { {}, {}, {} }
    for i = 1, 3 do
        local x, y, z = read(if i == 1 then 1 else 0, if i == 2 then 1 else 0, if i == 3 then 1 else 0)
        if x == nil then return nil end
        x, y, z = x - ox, y - oy, z - oz
        local len = math.sqrt(x * x + y * y + z * z)
        if len < 0.8 or len > 1.25 then return nil end
        m[1][i], m[2][i], m[3][i] = x / len, y / len, z / len
    end
    return m
end
local function bone_at(ped, bone, off) return rd(BONE_COORDS, "h,i32,v3->v3", ped, bone.id, off[1], off[2], off[3]) end

-- Prender -------------------------------------------------------------------------------------------------------
-- A ordem dos giros do jogo e conferida na primeira vez que o cigarro vai para a boca, e fica guardada.
local fit = vise.storage.get("giro")
if type(fit) ~= "number" or fit < 1 or fit > 12 then fit = 1 end -- 1 a 6: radianos; 7 a 12: graus
local fit_sure = vise.storage.get("giro_certo") == true

local function pin(h, ped, bone, off, turn)
    local ang = decompose(PERMS[(fit - 1) % 6 + 1], turn)
    local k = if fit > 6 then 180 / math.pi else 1
    M.pin = { h = h, bone = bone, off = off, turn = turn, ang = ang, t = clock() }
    rd(ATTACH, "h,h,i32,v3,v3,b,b,b,b,i32->", h, ped, bone.index, off[1], off[2], off[3], ang[1] * k, ang[2] * k, ang[3] * k, false, false, false, false, 2)
end

local function check_pin(now)
    local p = M.pin
    if p == nil or fit_sure or now - p.t < 0.1 then return end
    M.pin = nil
    if not exists(p.h) or rd(ATTACHED, "h,h->b", p.h, M.ped) ~= true then return end
    local b = frame(function(x, y, z) return bone_at(M.ped, p.bone, { x, y, z }) end)
    local o = frame(function(x, y, z) return rd(OFFSET, "h,v3->v3", p.h, x, y, z) end)
    if b == nil or o == nil then return end
    local got = mul({ { b[1][1], b[2][1], b[3][1] }, { b[1][2], b[2][2], b[3][2] }, { b[1][3], b[2][3], b[3][3] } }, o)
    if apart(got, p.turn) < 0.2 then
        fit_sure = true
        local x, y, z = rd(COORDS, "h,b->v3", p.h, true)
        local hx, hy, hz = bone_at(M.ped, p.bone, p.off)
        if x ~= nil and hx ~= nil then say(string.format("  a %.0f mm do lugar certo", dist(x, y, z, hx, hy, hz) * 1000)) end
        vise.storage.set("giro", fit)
        vise.storage.set("giro_certo", true)
        say("posicao na boca conferida (giro " .. fit .. ")")
        return
    end
    local sent, best, best_d = if fit > 6 then 180 / math.pi else 1, nil, 0.2
    for n = 1, 12 do
        local k = if n > 6 then math.pi / 180 else 1
        local d = apart(compose(PERMS[(n - 1) % 6 + 1], { p.ang[1] * sent * k, p.ang[2] * sent * k, p.ang[3] * sent * k }), got)
        if d < best_d then best, best_d = n, d end
    end
    M.fit_tries = (M.fit_tries or 0) + 1
    say(string.format("giro %d nao serviu, o jogo usa %s", fit, tostring(best)))
    if best ~= nil and best ~= fit and M.fit_tries < 4 then
        fit = best
        pin(p.h, M.ped, p.bone, p.off, p.turn)
    end
end

local function find_bone(ped, ids)
    for _, id in ids do
        local index = rd(BONE_INDEX, "h,i32->i32", ped, id)
        if index ~= nil and index >= 0 then return { id = id, index = index } end
    end
    return nil
end

-- Copias (o cigarro na boca quando o jogo larga o dele, e o maco da marca) -----------------------------------------
local copies = {} -- { model, at, t, h, tag }; as que o script fez, para apagar todas
local function park(c) -- escondido, junto do personagem, ate ser usado
    show(c.h, false)
    if c.ped ~= nil and valid(c.ped) then rd(ATTACH, "h,h,i32,v3,v3,b,b,b,b,i32->", c.h, c.ped, 0, 0, 0, 0, 0, 0, 0, false, false, false, false, 2) end
end

local function ask_copy(tag, model, ped)
    local x, y, z = rd(COORDS, "h,b->v3", ped or M.ped, true)
    if x == nil then return nil end
    local before = {}
    if tag ~= "cigarro" then
        for _, mission in { true, false } do
            local h = rd(CLOSEST, "v3,f32,u64,u64,b->h", x, y, z - 0.4, 1.2, model, 0, mission)
            if exists(h) then before[h] = true end
        end
    end
    local queued = rd(CREATE, "u64,v3,b->i32", model, x, y, z + 0.15, false)
    if queued == nil or queued == 0 then return nil end
    local c = { tag = tag, model = model, at = { x, y, z + 0.15 }, t = clock(), before = before }
    table.insert(copies, c)
    return c
end
local function drop_copy(c)
    if c == nil then return end
    c.dead = true
    if c.fx ~= nil then rd(FX_STOP, "i32,b->", c.fx, false) end
    c.fx = nil
    if c.h ~= nil and exists(c.h) then
        rd(DETACH, "h,b,b->", c.h, false, false)
        rd(DELETE, "buf->", buffer.fromstring(c.h))
    end
end
-- Criar um objeto trava uns 30 ms: o que sobra de um cigarro fica guardado, escondido, para o proximo.
local spare = {}
local function get_copy(tag, model, ped)
    ped = ped or M.ped
    local c = spare[model]
    spare[model] = nil
    if c ~= nil then
        if c.ped == ped and c.h ~= nil and exists(c.h) then
            c.worn, c.t = nil, clock()
            return c
        end
        drop_copy(c)
    end
    c = ask_copy(tag, model, ped)
    if c ~= nil then c.ped = ped end
    return c
end
local function keep_copy(c)
    if c == nil then return end
    if c.h == nil or c.die ~= nil or c.dead or spare[c.model] ~= nil or not exists(c.h) or not valid(c.ped) or rd(PED_ID, "->h") ~= c.ped then return drop_copy(c) end
    park(c)
    spare[c.model] = c
end
local function read_copies(now)
    for i = #copies, 1, -1 do
        local c = copies[i]
        if c.h == nil and now - c.t < 30 then
            for turn = 1, (if c.tag == "cigarro" then 2 else 4) do -- as carteiras caem assim que nascem: procura tambem mais embaixo
                local wide = turn > 2
                local h = rd(CLOSEST, "v3,f32,u64,u64,b->h", c.at[1], c.at[2], c.at[3] - (if wide then 0.55 else 0), if wide then 1.2 else 0.1, c.model, 0, turn % 2 == 1)
                if exists(h) and not (wide and c.before[h]) and (M == nil or (h ~= M.prop and h ~= M.pack_sec)) and rd(MODEL, "h->u64", h) == c.model then
                    local mine = false
                    for _, o in copies do mine = mine or o.h == h end
                    if not mine then
                        c.h = h
                        park(c)
                        break
                    end
                end
            end
        end
        if c.fall_t ~= nil and now - c.fall_t > 0.35 then
            c.fall_t = nil
            local x, y, z = rd(COORDS, "h,b->v3", c.h, true)
            if z == nil or c.fall_z == nil or z > c.fall_z - 0.05 then -- ficou parado no ar: some na hora
                say("o cigarro solto nao caiu: apago")
                c.die = now
            end
        end
        if c.die ~= nil and now >= c.die then drop_copy(c) end
        if c.dead then
            if c.h ~= nil then
                if exists(c.h) then drop_copy(c) end
                table.remove(copies, i)
            elseif now - c.t > 30 then
                table.remove(copies, i)
            end
        end
    end
end

-- Fumaca e rosto ------------------------------------------------------------------------------------------------
local function signed(n) return if n >= 2147483648 then n - 4294967296 else n end
local SEC_ITEM = signed(vise.joaat("secondaryitem"))
local function stop_smoke(id) if id ~= nil then rd(FX_STOP, "i32,b->", id, false) end end
local function smoke(h)
    if not exists(h) or rd(FX_HAS, "u32->b", CORE) ~= true then return nil end
    rd(FX_ASSET, "i32->", signed(CORE))
    local tip = M.it.tip
    local id = rd(FX_ON, "i32,h,v3,v3,f32,b,b,b,b,i32->i32", signed(vise.joaat(FX_CIG)), h, tip[1], tip[2], tip[3], 0, 0, 0, 1, false, false, false, false, 0)
    if id ~= nil and id > 0 and M.it.cigar_fx > 0 then
        rd(FX_SET, "i32,i32,f32->", id, signed(vise.joaat("cigar")), M.it.cigar_fx)
    end
    return if id ~= nil and id > 0 then id else nil
end
-- Sopra a fumaca pela boca. Quanto mais longa a tragada, mais fumaca.
local function blow(long)
    if M.head == nil or rd(FX_HAS, "u32->b", CORE) ~= true then return end
    rd(FX_ASSET, "i32->", signed(CORE))
    rd(FX_ONCE, "u32,h,i32,v3,v3,f32,b,b,b,b,i32->", vise.joaat(FX_OUT), M.ped, M.head.index, LIPS[1], LIPS[2], LIPS[3], 0, 0, 0,
        math.clamp(0.6 + long * 0.3, 0.7, 1.5), false, false, false, false, 0)
    if not told.blow then say("soprou a fumaca") end
    told.blow = true
end
-- Fumaca e brasa no cigarro do mod (o da mao, do jogo, ja tem as dele). Segurando J a brasa acende aos poucos.
local function ember(now)
    local h = nil
    if M.copy_at ~= nil and M.copy ~= nil and exists(M.copy.h) then h = M.copy.h
    elseif M.prop_head and exists(M.prop) then h = M.prop end
    if h ~= M.fx_h then
        stop_smoke(M.fx)
        M.fx, M.fx_h, M.fx_next, M.fx_fails = nil, h, 0, 0
    end
    if h == nil then return end
    if M.fx ~= nil and now >= M.fx_next then
        M.fx_next = now + 1
        if rd(FX_LIVE, "i32->b", M.fx) == false then M.fx = nil end
    end
    if M.fx == nil then
        if now < M.fx_next or M.fx_fails >= 8 then return end
        M.fx, M.fx_next, M.glow_sent = smoke(h), now + 1, nil
        if M.fx == nil then
            M.fx_fails += 1
            if not told.fx then say("a fumaca do cigarro nao ligou") end
        elseif not told.fx then say("fumaca e brasa ligadas") end
        told.fx = true
        if M.fx == nil then return end
    end
    local dt = math.min(now - (M.glow_t or now), 0.2)
    M.glow_t = now
    local pulling = M.pull_t ~= nil or (M.copy_at == "mao" and M.drag == true)
    M.glow = math.clamp((M.glow or 0) + (if pulling then dt / 0.3 else -dt / 0.7), 0, 1)
    if M.glow ~= M.glow_sent then
        M.glow_sent = M.glow
        rd(FX_SET, "i32,i32,f32->", M.fx, signed(INHALE), M.glow)
    end
end

-- Legenda do proprio jogo, embaixo no meio.
local function tell(text, ms) rd(SUBTITLE, "buf,i32->u32", buffer.fromstring(text .. "\0"), ms or 4000) end

-- Quantos cigarros (e quanto dinheiro na carteira + banco) o personagem tem. So le.
local function stock()
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) then return nil end
    local inv = rd(INVENTORY, "h->i32", ped)
    if inv == nil or inv == 0 or inv == -1 then return nil end
    local cigs = rd(QUANTITY, "i32,u32,b->i64", inv, CIGARETTES, false)
    local w = rd(MONEY, "i32,u32,u32->i64", inv, 0x7C407083, SHOP_DATA.wallet) or 0
    local b = rd(MONEY, "i32,u32,u32->i64", inv, 0x7C407083, SHOP_DATA.bank) or 0
    return cigs, w + b, inv, w, b
end

-- O cigarro da boca (ou da mao) cai no chao e some depois.
local function let_fall()
    local c = M.copy
    if c == nil or c.h == nil or M.copy_at == nil or not exists(c.h) then return end
    local x, y, z = rd(COORDS, "h,b->v3", c.h, true)
    rd(DETACH, "h,b,b->", c.h, true, true)
    rd(PHYSICS, "h->", c.h)
    c.die, c.fall_t, c.fall_z = clock() + 6, clock(), z
    c.fx, M.fx, M.fx_h = M.fx, nil, nil -- continua soltando fumaca no chao
    if c.fx ~= nil then rd(FX_SET, "i32,i32,f32->", c.fx, signed(INHALE), 0) end
    M.copy, M.copy_at, M.glue = nil, nil, nil
end

local FACES = { -- homem e mulher
    { vise.joaat("face@face_human@gen_male@items@smoking@loop@cig"), vise.joaat("smoke_cig_loop") },
    { vise.joaat("face@face_human@gen_female@items@smoking@loop@cig"), vise.joaat("smoke_cig_loop") },
}
local function pull_face()
    for i = 1, 2 do
        local f = FACES[if M.woman then 3 - i else i]
        if rd(HAS_DICT, "u32->b", f[1]) == true then
            rd(FACE, "h,u32,u32->", M.ped, f[2], f[1])
            if not told.face then say("rosto de fumar pedido") end
            told.face = true
            return
        end
    end
    if not told.face then say("o rosto de fumar nao carregou") end
    told.face = true
end

-- Teclas --------------------------------------------------------------------------------------------------------
-- Nenhuma destas o jogo usa a pe (truekeys.ini).
local KEYS = { { "J", 0x4A, "K", 0x4B }, { "U", 0x55, "I", 0x49 }, { "O", 0x4F, "L", 0x4C } }
local key = vise.storage.get("tecla")
if type(key) ~= "number" or KEYS[key] == nil then key = 1 end
local function tell_keys()
    local k = KEYS[key]
    tell("Segurar " .. k[1] .. ": fumar   |   " .. k[1] .. " duas vezes: pegar na mão   |   Segurar " .. k[3] .. ": jogar fora", 5000)
end

local K = { q = false, q_t = -9, r = false, r_t = -9, thrown_t = -9, j = false, j_t = -9, k = false, k_t = -9, used_t = -9, ddown = false, opt2 = false, pad = false }
local function read_keys(now)
    local pad = vise.input.pad_connected()
    local lb = pad and vise.input.pad_is_down("LB")
    local ddown = pad and not lb and vise.input.pad_is_down("DPAD_DOWN")
    local opt2 = ready and (rd(SHOP_NAT.ctrl_pressed, "i32,u32->b", 0, SHOP_DATA.opt2) == true)
    local q = vise.input.is_key_down(0x51) or (pad and vise.input.pad_is_down("RB"))
    local r = vise.input.is_key_down(0x52) or (pad and (vise.input.pad_is_down("B") or vise.input.pad_is_down("X")))
    local j = vise.input.is_key_down(KEYS[key][2]) or (lb and vise.input.pad_is_down("DPAD_DOWN"))
    local k = vise.input.is_key_down(KEYS[key][4]) or (lb and vise.input.pad_is_down("DPAD_LEFT"))
    K.press, K.tap, K.twice, K.hold, K.throw, K.shop_press = false, false, false, false, false, false
    if (ddown and not K.ddown) or (opt2 and not K.opt2 and not lb) or (M == nil and j and not K.j) then K.shop_press = true end
    K.ddown, K.opt2, K.pad = ddown, opt2, pad
    if q and not K.q then K.q_t = now end
    if r and not K.r then K.r_t = now end
    if r and now - K.r_t >= 0.25 then K.thrown_t = now end
    if j and not K.j then
        if K.wait and now - K.j_t <= TOQUE_DUPLO then
            K.twice, K.wait, K.j_done, K.j_t = true, false, true, -9
        else K.press, K.wait, K.j_done, K.j_t = true, true, false, now end
    elseif j and not K.j_done and now - K.j_t >= SEGURAR then
        K.hold, K.wait, K.j_done = true, false, true
    elseif not j and K.wait and now - K.j_t > TOQUE_DUPLO then
        K.tap, K.wait = true, false -- foi um toque so
    end
    if k and not K.k then K.k_t, K.k_done = now, false end
    if k and not K.k_done and now - K.k_t >= JOGAR then K.throw, K.k_done = true, true end
    if j or k then K.used_t = now end
    K.q, K.r, K.j, K.k = q, r, j, k
end

-- Aviso no canto, com a fonte dos botoes do proprio jogo --------------------------------------------------------------
-- O on_tick decide as linhas; o desenho so le. Medidas do HUD do jogo num print de 30/12 (tela de 1080 de altura).
-- Cada linha: { slot, texto, tecla, kind } onde kind = "hold_j" | "hold_k" | "double_j" | nil.
local hud = { ok = false, rows = nil, last = nil, t = -9, next = 0, show_t = nil, gone_t = nil, flash_t = -9, blocked = false, check_t = 0, menu_open = false, extra = 0, lift = 0, lift_t = 0 }
local shop_prompt_active, shop_prompt_hud = false, false
local function read_atlas(now)
    if hud.font ~= nil or now < hud.next or (hud.tries or 0) >= 30 then return end
    hud.next, hud.tries = now + 2, (hud.tries or 0) + 1
    if vise.gameui == nil or vise.gameui.game_atlas == nil or vise.ui == nil or vise.ui.draw_game_atlas == nil then return end
    local ok, a = pcall(vise.gameui.game_atlas)
    if not ok or type(a) ~= "table" then return end
    local best = nil
    for _, f in a.fonts do
        if f.face == "heavy" and (best == nil or f.size > best.size) then best = f end
    end
    best = best or a.fonts[1]
    if best == nil then return end
    local map = {}
    for i = 1, #best.glyphs, 7 do map[best.glyphs[i]] = i end
    for with, plain in { [0xD4] = 79, [0xC3] = 65, [0xC7] = 67, [0xD5] = 79 } do map[with] = map[with] or map[plain] end -- sem acento na fonte: vai a letra pura
    hud.w, hud.h, hud.map, hud.font = a.width, a.height, map, best
    say("aviso no canto com a fonte do jogo (" .. tostring(best.face) .. " " .. tostring(best.size) .. ")")
end
local function codes(text) -- letras do texto (UTF-8, so ate dois bytes: basta para o portugues)
    local list, i = {}, 1
    while i <= #text do
        local b = string.byte(text, i)
        if b >= 0xC0 and i < #text then
            table.insert(list, (b % 32) * 64 + string.byte(text, i + 1) % 64)
            i += 2
        else
            table.insert(list, b)
            i += 1
        end
    end
    return list
end
local function word(text, x, top, cap, grey, edge, a) -- x = fim da palavra se edge; letra a letra, do desenho da fonte do jogo
    local al = if a ~= nil then a else 1
    if al <= 0.01 then return end
    local f, map, list = hud.font, hud.map, codes(text)
    local k, w = cap / f.cap, 0
    for _, code in list do
        local i = map[code] or map[63]
        if i ~= nil then w += f.glyphs[i + 6] * k end
    end
    local function run(dx, dy, c, alpha)
        local pen = x - (if edge then w else w / 2)
        for _, code in list do
            local i = map[code] or map[63]
            if i ~= nil then
                local g = f.glyphs
                local gx, gy, gw, gh = g[i + 1], g[i + 2], g[i + 3], g[i + 4]
                if code ~= 32 then
                    vise.ui.draw_game_atlas(pen + g[i + 5] * k + dx, top - (f.cap_top or f.pad) * k + dy, gw * k, gh * k,
                        gx / hud.w, gy / hud.h, (gx + gw) / hud.w, (gy + gh) / hud.h, c, c, c, alpha)
                end
                pen += g[i + 6] * k
            end
        end
    end
    if edge then
        local o = cap * 0.09
        for _, d in { { -o, 0 }, { o, 0 }, { 0, -o }, { 0, o }, { -o, -o }, { o, -o }, { -o, o }, { o, o } } do run(d[1], d[2], 0, al) end
    end
    run(0, 0, grey, al)
end
local function disc(x, y, r, c, a) vise.ui.draw_rect(x - r, y - r, r * 2, r * 2, c, c, c, a, r) end
local function draw_rows()
    local W, H = vise.ui.viewport_size()
    if W <= 0 or H <= 0 then return end
    local now = clock()
    local want = hud.rows ~= nil and now - hud.t <= 0.3
    local raw_a
    if want then
        hud.last = hud.rows
        hud.gone_t = nil
        if hud.show_t == nil then hud.show_t = now end
        raw_a = math.clamp((now - hud.show_t) / 0.16, 0.25, 1)
    else
        hud.show_t = nil
        if hud.gone_t == nil then hud.gone_t = now end
        raw_a = math.clamp(1 - (now - hud.gone_t) / 0.22, 0, 1)
        if raw_a <= 0.01 then hud.last = nil return end
    end
    local rows = hud.last
    if rows == nil then return end
    local al = raw_a * raw_a * (3 - 2 * raw_a) -- smoothstep
    local slide = (1 - al) * 18
    local dt_l = math.clamp(now - (hud.lift_t or now), 0.001, 0.05)
    hud.lift_t = now
    hud.lift = hud.lift + ((hud.extra or 0) - hud.lift) * math.min(1, dt_l * 12)
    local s = H / 1080
    for _, row in rows do
        local kind = row[4]
        local y = H - (39.5 + 52.5 * (row[1] + hud.lift - 1)) * s
        local x = W - (53 - slide) * s
        -- Progresso do anel animado e escala de aperto (igual aos botoes nativos do GTA VI)
        local prog, pressed, warm = 0, false, false
        if kind == "hold_k" and K.k and K.k_t > 0 then
            pressed = true
            prog = math.clamp((now - K.k_t) / JOGAR, 0, 1)
        elseif kind == "hold_j" and K.j and K.j_t > 0 then
            pressed = true
            warm = now - K.j_t >= SEGURAR
            prog = math.clamp((now - K.j_t) / SEGURAR, 0, 1)
        elseif kind == "double_j" then
            if K.wait and K.j_t > 0 then
                pressed = K.j
                warm = true
                prog = math.clamp(1 - (now - K.j_t) / TOQUE_DUPLO, 0, 1)
            elseif now - hud.flash_t < 0.25 then
                warm = true
                prog = 1 - (now - hud.flash_t) / 0.25
            end
        end
        local sc = if pressed then 0.92 else 1.0
        -- Base do botao (1 unico botao!)
        disc(x, y, 21.5 * s, 0, 0.9 * al)
        disc(x, y, 19.8 * s, 0.42, al)
        -- Anel de progresso circular animado ao segurar / duplo toque
        if prog > 0.01 then
            local steps = math.max(1, math.floor(prog * 28 + 0.5))
            local rr, pr = 18.2 * s, 2.3 * s
            local cr, cg, cb = if warm then 1 else 1, if warm then 0.72 else 1, if warm then 0.22 else 1
            for i = 0, steps do
                local ang = -math.pi * 0.5 + (i / 28) * math.pi * 2
                local px, py = x + math.cos(ang) * rr, y + math.sin(ang) * rr
                vise.ui.draw_rect(px - pr, py - pr, pr * 2, pr * 2, cr, cg, cb, al, pr)
            end
        end
        disc(x, y, 16.6 * s, 0.1, al)
        local kw = 27.6 * s * sc
        local kr, kg, kb = if warm and kind == "double_j" then 1 else 1, if warm and kind == "double_j" then 0.85 else 1, if warm and kind == "double_j" then 0.45 else 1
        vise.ui.draw_rect(x - kw * 0.5, y - kw * 0.5, kw, kw, kr, kg, kb, al, 4 * s)
        word(row[3], x, y - 6 * s * sc, 12 * s * sc, 0.08, false, al)
        -- Badge "2X" ao lado do botao unico (2xJ)
        local text_x = x - 27 * s
        if kind == "double_j" then
            local bw, bh = 30 * s, 22 * s
            local bx = x - 25 * s - bw
            vise.ui.draw_rect(bx, y - bh * 0.5, bw, bh, 0, 0, 0, 0.78 * al, 5 * s)
            if warm then
                vise.ui.draw_rect(bx + 1.5 * s, y - bh * 0.5 + 1.5 * s, bw - 3 * s, bh - 3 * s, 1, 0.65, 0.15, 0.9 * al, 4 * s)
                word("2X", bx + bw * 0.5, y - 6.5 * s, 13 * s, 0.08, false, al)
            else
                vise.ui.draw_rect(bx + 1 * s, y - bh * 0.5 + 1 * s, bw - 2 * s, bh - 2 * s, 0.22, 0.22, 0.24, 0.88 * al, 4 * s)
                word("2X", bx + bw * 0.5, y - 6.5 * s, 13 * s, 1, false, al)
            end
            text_x = bx - 8 * s
        end
        word(row[2], text_x, y - 10.3 * s, 20.6 * s, 1, true, al)
    end
end
if vise.ui ~= nil and vise.ui.on_hud ~= nil then
    vise.ui.on_hud(function()
        if hud.font == nil then return end
        if hud.rows == nil and hud.last == nil then return end
        local ok, why = pcall(draw_rows)
        if not ok and not hud.bad then hud.bad = tostring(why) end
    end)
end
-- Na mao, uma linha acima do FUMAR/SOLTAR do jogo. Na boca, aparece com fade suave e some se outro prompt/interacao estiver na tela.
local function read_hud(now)
    hud.rows, hud.t = nil, now
    if hud.bad ~= nil then
        if hud.bad ~= "" then say("aviso no canto falhou: " .. string.sub(hud.bad, 1, 160)) end
        hud.bad, hud.ok = "", false
        return
    end
    hud.ok = hud.font ~= nil
    if not hud.ok then return end
    if K.twice then hud.flash_t = now end
    local k = KEYS[key]
    local need_hud_prompt = on_switch and shop_prompt_active and shop_prompt_hud
    if M == nil or M.scene or M.thrown then
        if need_hud_prompt then hud.rows = { { 4, L.prompt, k[1] } } end
        return
    end
    -- Evita sobrepor outros botoes do jogo: esconde quando ha menu aberto, celular, mira ou interacao com alvo no mundo,
    -- e sobe suavemente acima dos botoes do jogo quando sentado (sofa/cenario), em veiculo ou perto de atendente.
    if hud.menu_open then
        return
    end
    if now - hud.check_t >= 0.12 then
        hud.check_t = now
        local aiming = rd("PLAYER::IS_PLAYER_FREE_AIMING", "i32->b", 0) == true
        local phone = rd("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK", "h,b->b", M.ped, true) == true
        local has_tgt = false
        local tb = buffer.create(16)
        if rd(SHOP_NAT.target, "i32,buf,b,b->b", 0, tb, false, false) == true then
            local h = buffer.readstring(tb, 0, 16)
            has_tgt = h ~= M.ped and exists(h)
        end
        local scen = rd("PED::IS_PED_USING_ANY_SCENARIO", "h,b->b", M.ped, true) == true
            or rd("TASK::IS_PED_ACTIVE_IN_SCENARIO", "h,b->b", M.ped, true) == true
        local veh = rd(IN_VEHICLE, "h,b,b,b->b", M.ped, true, false, false) == true
        hud.blocked = aiming or phone or has_tgt
        hud.extra = if scen or veh then 3 elseif shop_prompt_active then 2 else 0
    end
    if hud.blocked then return end
    if M.mode == "mao" and M.smoking and M.lit and M.state ~= M.it.throw and not M.it.lights[M.state or 0] then
        hud.rows = { { 3, L.put_mouth, k[1], "double_j" } }
    elseif M.mode == "boca" and (now - M.mouth_t < 6 or now - K.used_t < 3.5 or K.j or K.k or K.wait) then
        hud.rows = {
            { 3, L.smoke, k[1], "hold_j" },
            { 2, L.to_hand, k[1], "double_j" },
            { 1, L.drop, k[3], "hold_k" },
        }
    end
    if hud.rows ~= nil then
        hud.gone_t = nil
        if hud.show_t == nil then hud.show_t = now end
    elseif hud.gone_t == nil then
        hud.gone_t = now
    end
end

-- Vida, Focus e Brisa da maconha --------------------------------------------------------------------------------
-- _CHANGE_PED_SPECIAL_ABILITY_METER(ped, 0, fracao, true, false) soma direto na barra de Focus (igual ao Kerosene, verificado na 1.0.2.1).
-- Brisa (Joint): usa PED::_SET_PED_DRUNKNESS(ped, true, nivel) + CAMERA::SHAKE_GAMEPLAY_CAM(DRUNK_SHAKE, amp) + AUDIO::SET_PED_IS_DRUNK (todos verificados na 1.0.2.1).
local focus_now, focus_max = nil, 20
local high = { on = vise.storage.get("brisa") ~= false, lvl = 0, peak_t = 0, next = 0, active = false }
local function add_high(delta, why)
    if not high.on or delta == nil or delta <= 0 then return end
    local ped = if M ~= nil then M.ped else rd(PED_ID, "->h")
    if ped == nil or not valid(ped) then return end
    high.lvl = math.clamp(high.lvl + delta, 0, 0.85)
    high.peak_t = clock()
    high.active = true
    rd("PED::_SET_PED_DRUNKNESS", "h,b,f32->", ped, true, high.lvl)
    rd("AUDIO::SET_PED_IS_DRUNK", "h,b->", ped, high.lvl >= 0.35)
    rd("CAMERA::SHAKE_GAMEPLAY_CAM", "u32,f32->", 0x38208C89, math.clamp(high.lvl * 0.75, 0.12, 0.65))
    say(string.format("brisa da maconha -> %.2f (%s)", high.lvl, why))
end
local function read_high(now)
    if not high.active or now < high.next then return end
    high.next = now + 0.5
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) or rd(DEAD, "h->b", ped) == true or not high.on then
        if ped ~= nil and valid(ped) then
            rd("PED::_RESET_PED_DRUNKNESS", "h->", ped)
            rd("AUDIO::SET_PED_IS_DRUNK", "h,b->", ped, false)
        end
        rd("CAMERA::STOP_GAMEPLAY_CAM_SHAKING", "b->", false)
        high.lvl, high.active = 0, false
        return
    end
    -- Mantem firme por 25 s apos a ultima tragada, depois baixa suavemente ate passar (~55 s total).
    if now - high.peak_t > 25 then
        high.lvl = math.max(0, high.lvl - 0.015)
        if high.lvl <= 0.02 then
            rd("PED::_RESET_PED_DRUNKNESS", "h->", ped)
            rd("AUDIO::SET_PED_IS_DRUNK", "h,b->", ped, false)
            rd("CAMERA::STOP_GAMEPLAY_CAM_SHAKING", "b->", false)
            high.lvl, high.active = 0, false
            say("brisa da maconha passou")
        else
            rd("PED::_SET_PED_DRUNKNESS", "h,b,f32->", ped, true, high.lvl)
            rd("CAMERA::SHAKE_GAMEPLAY_CAM", "u32,f32->", 0x38208C89, math.clamp(high.lvl * 0.65, 0.05, 0.60))
        end
    end
end
local function add_focus(part, why)
    local before = rd(FOCUS, "h,i32->f32", M.ped, 0)
    if part <= 0 or before == nil then return end
    rd(CHARGE_FOCUS, "h,i32,f32,b,b->", M.ped, 0, math.clamp(part, 0.01, 1), true, false)
    focus_now = { ped = M.ped, before = before, part = part, why = why, t = clock(), fallback = false }
end
local function read_focus(now)
    local f = focus_now
    if f == nil or now - f.t < 0.15 then return end
    local v = if valid(f.ped) then rd(FOCUS, "h,i32->f32", f.ped, 0) else nil
    if not f.fallback and v ~= nil and math.abs(v - f.before) < 0.01 and f.before < focus_max - 0.1 then
        f.fallback, f.t = true, now
        rd(SET_FOCUS, "h,i32,f32->", f.ped, 0, math.clamp(f.before / focus_max + f.part, 0.01, 1))
        return
    end
    if v ~= nil and v > f.before + 0.05 and f.part > 0 and f.part < 1 and not f.fallback then
        focus_max = math.max(focus_max, (v - f.before) / f.part)
    end
    say(string.format("foco %.1f -> %s (%s)%s", f.before, tostring(v), f.why, if f.fallback then " [reserva]" else ""))
    focus_now = nil
end
local function reward()
    local it = M.it
    local lo, hi = it.foco_throw_min or 0.20, it.foco_throw_max or FOCO_JOGAR
    local bonus = math.clamp(lo + M.puffs * 0.05, lo, hi)
    add_focus(bonus, "jogou fora (" .. it.name .. ")")
    if it.high_throw > 0 then add_high(it.high_throw, "jogou fora (" .. it.name .. ")") end
end

local function count_puff(where)
    M.puffs += 1
    say("tragada " .. M.puffs .. " " .. where)
    add_focus(M.it.foco_puff or FOCO_TRAGADA, "tragada " .. M.puffs)
    if M.it.high_puff > 0 then add_high(M.it.high_puff, "tragada " .. M.puffs) end
end

-- Fumar tira 3 de vida por vez, sempre dentro da tragada. So esse pedacinho volta: tiro, soco e queda continuam valendo.
local function read_health(now)
    local h = rd(HEALTH, "h->i32", M.ped)
    if h == nil then return end
    local lost = if M.health ~= nil then M.health - h else 0
    local smoking = M.smoking and M.state ~= M.it.idle and M.state ~= M.it.throw
    if smoking and h > 0 and lost >= 1 and lost <= 5 and now - M.tick_t > 0.3 then
        M.tick_t = now
        M.spent += 1
        M.drag_ticks += 1
        rd(SET_HEALTH, "h,i32,u64,u64,b,b->", M.ped, h + lost, "0x0000000000000000", "0x0000000000000000", false, false)
        M.back += lost
        h = rd(HEALTH, "h->i32", M.ped) or h
    elseif lost > 0 and M.damage < 10 then
        M.damage += 1
        say("dano de fora, nao mexi: " .. lost)
    end
    M.health = h
end

-- O contador do proprio jogo: no 9o gasto ele acaba com o cigarro. Volta a zero quando o fumar recomeca.
local function used() return rd(ITEM_COUNT, "h,b->i32", M.ped, true) or M.spent end

local function on_head(h) pin(h, M.ped, M.head, M.place.head, M.it.head_turn) end
local function on_hand(h) pin(h, M.ped, M.hand, M.place.hand, M.it.hand_turn) end

-- Comeco e fim --------------------------------------------------------------------------------------------------
local function finish(why)
    if M == nil then return end
    if M.smoking and not M.thrown and exists(M.prop) then -- o jogo ainda fuma: o cigarro dele volta para a mao
        show(M.prop, true)
        if M.prop_head and M.hand ~= nil then on_hand(M.prop) end
    elseif M.mode ~= "mao" and exists(M.prop) and rd(ATTACHED, "h,h->b", M.prop, M.ped) == true then
        rd(DETACH, "h,b,b->", M.prop, true, true)
    end
    if M.thrown and M.copy_at == "mao" and M.copy ~= nil then
        if exists(M.prop) then
            put_copy_away()
            show(M.prop, true)
        else let_fall() end
    end
    if exists(M.pack_sec) then
        show(M.pack_sec, true)
        rd("ENTITY::_SET_ENTITY_APPEARANCE_VISIBLE", "h,b->", M.pack_sec, true)
    end
    keep_copy(M.pack_copy)
    stop_smoke(M.fx)
    keep_copy(M.copy)
    say(string.format("FIM %s | tragadas %d | vida devolvida %d | gasto %d | maos soltas %d | voltas %d", why, M.puffs, M.back, M.spent, M.clears_all, M.restarts))
    vise.storage.set("historico", history)
    M = nil
end

local function begin(ped, state, item_id)
    local it = ITEMS[item_id or CIGARETTES] or ITEMS[CIGARETTES]
    local model = tostring(rd(MODEL, "h->u64", ped))
    M = {
        t0 = clock(), ped = ped, it = it, mode = "mao", state = nil, smoking = true, puffs = 0, back = 0, spent = 0, drag_ticks = 0,
        tick_t = 0, damage = 0, repins = 0, cancels = 0, drag_t = 0, state_t = clock(), place = it.places[model] or it.any_place, ped_model = model,
        clears = 0, clears_all = 0, starts = 0, restarts = 0, kept = 0, mouth_t = 0, copy_fails = 0, pack_fails = 0,
        woman = model == "0x6B13B6B43F959856", -- vise-validate: model-hash
    }
    M.head, M.hand, M.left = find_bone(ped, HEAD_IDS), find_bone(ped, HAND_IDS), find_bone(ped, LEFT_IDS)
    say("COMECO (" .. it.name .. ") | personagem " .. model .. (if it.places[model] == nil then " (sem medida propria)" else "") .. (if it.has_packs then " | marca " .. BRANDS[brand][1] else "") .. " | estado " .. hex(state))
    if M.head == nil or M.hand == nil then say("sem osso da cabeca ou da mao: so cuido da vida e do foco") end
    for _, f in FACES do rd(ASK_DICT, "u32->", f[1]) end
    if it.has_packs and BRANDS[brand][4] ~= nil then
        for _, d in PACK_DICTS do rd(ASK_DICT, "u32->", d) end
    end
end

local function set_state(state, why)
    say("mando o jogo para " .. hex(state) .. " (" .. why .. ")")
    rd(SET_STATE, "h,u32,f32->", M.ped, state, -1)
end

-- Comeca de novo a animacao de fumar do proprio jogo, ja no estado pedido (0 = o jogo escolhe).
local function start(state)
    local b = buffer.create(128)
    buffer.writeu32(b, 0x00, M.it.id)
    buffer.writeu32(b, 0x04, state)
    buffer.writei32(b, 0x08, -1)
    buffer.writef32(b, 0x28, -1)
    buffer.writef32(b, 0x2C, -1)
    local ok = rd(START, "h,buf->b", M.ped, b)
    say("recomeco o fumar do jogo (" .. M.it.name .. ") em " .. hex(state) .. ": " .. tostring(ok))
end

-- Distancia entre o lugar do cigarro na boca e o lugar dele nos dedos: perto de zero, a mao esta na boca.
local function reach()
    local ax, ay, az = bone_at(M.ped, M.head, M.place.head)
    local bx, by, bz = bone_at(M.ped, M.hand, M.place.hand)
    if ax == nil or bx == nil then return 9 end
    return dist(ax, ay, az, bx, by, bz)
end

-- Cola uma copia no lugar exato de um objeto que o jogo segura (e que fica escondido). Vai presa no osso da mao: presa no
-- proprio objeto ela some junto com ele (visto em 30/12). O acerto compara os dois objetos, que tem o mesmo atraso ao andar.
local function pose(h)
    local x, y, z = rd(OFFSET, "h,v3->v3", h, 0, 0, 0)
    if x == nil then return nil end
    local m = frame(function(a, b, c) return rd(OFFSET, "h,v3->v3", h, a, b, c) end)
    return if m ~= nil then { x, y, z } else nil, m
end
local function from(m, p, q) -- q visto de quem esta em p com os eixos m
    local x, y, z = q[1] - p[1], q[2] - p[2], q[3] - p[3]
    return { m[1][1] * x + m[2][1] * y + m[3][1] * z, m[1][2] * x + m[2][2] * y + m[3][2] * z, m[1][3] * x + m[2][3] * y + m[3][3] * z }
end
local function turned(m) return { { m[1][1], m[2][1], m[3][1] }, { m[1][2], m[2][2], m[3][2] }, { m[1][3], m[2][3], m[3][3] } } end
local STILL = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
local function glue(g, now) -- { h, to, bone, smooth }; g.ok = ja esta no lugar
    if not g.smooth and g.t ~= nil and now - g.t < (if g.good ~= nil and g.good > 3 then 0.5 else 0.09) then return end
    if not fit_sure and M.pin ~= nil and g.t ~= nil and now - g.t < 1 then return end -- primeira vez: espera conferir o giro
    if not exists(g.h) or not exists(g.to) then return end
    local tp, tm = pose(g.to)
    if tp == nil or tm == nil then return end
    if g.smooth or g.off == nil then
        local bx, by, bz = bone_at(M.ped, g.bone, { 0, 0, 0 })
        local bm = frame(function(x, y, z) return bone_at(M.ped, g.bone, { x, y, z }) end)
        if bx == nil or bm == nil then return end
        local off, turn = from(bm, { bx, by, bz }, tp), mul(turned(bm), tm)
        if g.smooth and g.off ~= nil and dist(off[1], off[2], off[3], g.off[1], g.off[2], g.off[3]) < 0.0005 and apart(turn, g.turn) < 0.005 then
            g.t, g.ok = now, true
            return
        end
        g.off, g.turn, g.n, g.good = off, turn, (g.n or 0) + 1, 0
        if g.smooth then g.ok = true end
    else
        local cp, cm = pose(g.h)
        if cp == nil or cm == nil then return end
        local e, et = from(cm, cp, tp), mul(turned(cm), tm)
        g.err = dist(e[1], e[2], e[3], 0, 0, 0)
        if g.err < 0.004 and apart(et, STILL) < 0.04 then
            g.t, g.ok, g.good = now, true, g.good + 1
            return
        end
        for i = 1, 3 do g.off[i] += g.turn[i][1] * e[1] + g.turn[i][2] * e[2] + g.turn[i][3] * e[3] end
        g.turn, g.good = mul(g.turn, et), 0
        g.n += 1
        if g.n >= 3 then g.ok = true end
    end
    g.t = now
    pin(g.h, M.ped, g.bone, g.off, g.turn)
end

-- A copia: um cigarro igual, do mod. Na boca vale sempre ela, para o jogo poder largar o dele e soltar os bracos.
local function ready_copy(now)
    local c = M.copy
    if c == nil then
        if now >= (M.copy_next or 0) and M.copy_fails < 3 then
            M.copy_next = now + 2
            M.copy = get_copy("cigarro", M.it.model)
        end
        return nil
    end
    if c.h == nil then
        if now - c.t > 8 then
            drop_copy(c)
            M.copy = nil
            M.copy_fails += 1
        end
        return nil
    end
    if not exists(c.h) then
        c.dead = true
        M.copy, M.copy_at = nil, nil
        return nil
    end
    return c
end
local function wear_copy(c, at)
    M.glue = nil
    if at == "boca" then on_head(c.h)
    elseif exists(M.prop) then
        M.glue = { h = c.h, to = M.prop, bone = M.hand }
        glue(M.glue, clock())
        if M.glue.off == nil then on_hand(c.h) end
    else on_hand(c.h) end
    show(c.h, true)
    M.copy_at = at
    if exists(M.prop) then show(M.prop, false) end
end
local function put_copy_away()
    if M.copy_at ~= nil and M.copy ~= nil then show(M.copy.h, false) end
    M.copy_at, M.glue = nil, nil
end

-- Carteira aberta da marca (add-on .zft/.ztyp no VISE): anexa direto na carteira aberta original do jogo (1 unica vez!)
-- e esconde a original via alpha=0 (mantendo filhos anexados visiveis), acompanhando a animacao do motor a 100% dos FPS com 0 ms de delay.
local function play_pack_anim(h, dict, clip, phase)
    local b = buffer.create(0x90)
    buffer.writeu32(b, 0x08, dict)
    buffer.writeu32(b, 0x0C, clip)
    buffer.writef32(b, 0x10, math.clamp(phase or 0, 0, 0.99))
    buffer.writef32(b, 0x14, 1.0)
    buffer.writef32(b, 0x18, 1.0)
    buffer.writef32(b, 0x20, 0.0)
    buffer.writef32(b, 0x24, 0.05)
    buffer.writei32(b, 0x28, -1)
    buffer.writeu32(b, 0x38, 2) -- kAnimFlagHoldLastFrame: mantem a tampa aberta ate guardar
    buffer.writef32(b, 0x50, -1.0)
    rd(PLAY_ANIM, "h,buf->", h, b)
end

local function ready_pack(now, open_model)
    local c = M.pack_copy
    if c == nil then
        if now >= (M.pack_next or 0) and M.pack_fails < 3 then
            M.pack_next = now + 2
            M.pack_copy = get_copy("carteira_aberta", open_model)
        end
        return nil
    end
    if c.h == nil then
        if now - c.t > 8 then
            drop_copy(c)
            M.pack_copy = nil
            M.pack_fails += 1
        end
        return nil
    end
    if not exists(c.h) then
        c.dead = true
        M.pack_copy, M.pack_glue, M.pack_shown = nil, nil, nil
        return nil
    end
    return c
end

local function end_pack()
    if exists(M.pack_sec) then
        show(M.pack_sec, true)
        rd("ENTITY::_SET_ENTITY_APPEARANCE_VISIBLE", "h,b->", M.pack_sec, true)
    end
    M.pack_sec = nil
    if M.pack_copy ~= nil then
        keep_copy(M.pack_copy)
        M.pack_copy = nil
    end
    M.pack_glue, M.pack_anim, M.pack_shown, M.pack_show_t = nil, nil, nil, nil
end

local function follow_pack(now)
    if not M.it.has_packs or not M.smoking or not M.it.lights[M.state or 0] then
        if M.pack_copy ~= nil or M.pack_sec ~= nil then end_pack() end
        return
    end
    local open_model = BRANDS[brand][4]
    if open_model == nil then return end
    if M.pack_ok == nil then
        M.pack_ok = rd(MODEL_VALID, "u64->b", open_model) == true
        if not M.pack_ok then
            say("carteira aberta " .. BRANDS[brand][1] .. " nao registrada no VISE: fica a original")
            return
        end
    end
    if not M.pack_ok then return end
    local c = ready_pack(now, open_model)
    local sec = rd(PROP_ITEM, "h,i32->h", M.ped, SEC_ITEM)
    if not exists(sec) then
        if exists(M.pack_sec) then
            show(M.pack_sec, true)
            rd("ENTITY::_SET_ENTITY_APPEARANCE_VISIBLE", "h,b->", M.pack_sec, true)
        end
        if M.pack_shown and c ~= nil then park(c) end
        M.pack_sec, M.pack_glue, M.pack_anim, M.pack_shown, M.pack_show_t = nil, nil, nil, nil, nil
        return
    end
    if c == nil then return end
    -- Anexa c.h direto em sec (1 unica vez, 0 mm erro, 100% FPS do motor sem travar/atrasar).
    -- SET_ENTITY_VISIBLE(sec, false) passa bUpdateChildren=true (0x142083165), por isso chamamos show(c.h, true) LOGO DEPOIS
    -- (e _SET_ENTITY_APPEARANCE_VISIBLE(sec, false) no proprio drawable de sec): sec some 100% e c.h fica visivel!
    if M.pack_sec ~= sec then
        M.pack_sec, M.pack_anim, M.pack_shown, M.pack_show_t = sec, nil, true, now
        rd(ATTACH, "h,h,i32,v3,v3,b,b,b,b,i32->", c.h, sec, 0, 0, 0, 0, 0, 0, 0, false, false, false, false, 2)
        show(sec, false)
        rd("ENTITY::_SET_ENTITY_APPEARANCE_VISIBLE", "h,b->", sec, false)
        show(c.h, true)
        say("carteira aberta na mao: " .. BRANDS[brand][1] .. " (direto em sec)")
    elseif rd("ENTITY::IS_ENTITY_VISIBLE", "h->b", sec) == true then
        show(sec, false)
        rd("ENTITY::_SET_ENTITY_APPEARANCE_VISIBLE", "h,b->", sec, false)
        show(c.h, true)
    end
    if M.pack_anim == nil or M.pack_anim == "reserva" then
        for _, d in PACK_DICTS do
            for _, cl in PACK_CLIPS do
                if rd(IS_PLAYING, "h,u32,u32,i32->b", sec, d, cl[2], 3) == true then
                    local phase = rd(ANIM_TIME, "h,u32,u32->f32", sec, d, cl[2]) or 0
                    if rd(HAS_DICT, "u32->b", d) == true then
                        play_pack_anim(c.h, d, cl[2], phase)
                        M.pack_anim = cl[1]
                        say(string.format("tampa sincronizada: %s (fase %.2f)", cl[1], phase))
                    end
                    break
                end
            end
            if M.pack_anim ~= nil and M.pack_anim ~= "reserva" then break end
        end
        if M.pack_anim == nil and M.pack_show_t ~= nil and now - M.pack_show_t >= 0.08 then
            for _, d in PACK_DICTS do
                if rd(HAS_DICT, "u32->b", d) == true then
                    play_pack_anim(c.h, d, PACK_CLIPS[1][2], 0.05)
                    M.pack_anim = "reserva"
                    say("tampa iniciada por reserva: i_intro")
                    break
                end
            end
            M.pack_anim = M.pack_anim or "sem_dict"
        end
    end
end

local lessons = 0
local function to_mouth(now, why)
    M.mode, M.mouth_t, M.clears, M.clear_next, M.lowered, M.lower_ask = "boca", now, 0, 0, false, nil
    say("NA BOCA (" .. why .. ")")
    if M.drag and M.smoking then count_puff("na mao, e ficou na boca") end
    if M.copy ~= nil and M.copy.h ~= nil and exists(M.copy.h) then
        wear_copy(M.copy, "boca") -- o do jogo continua nos dedos, invisivel, e a mao desce como sempre
    elseif exists(M.prop) and (M.smoking or rd(ATTACHED, "h,h->b", M.prop, M.ped) == true) then
        M.prop_head = true
        on_head(M.prop)
    end
    ember(now)
    if lessons < 3 and why ~= "cutscene" and not hud.ok then
        lessons += 1
        tell_keys()
    end
end

local function to_hand(now)
    say(string.format("DE VOLTA NA MAO (mao a %.0f mm)", (M.touch or 0) * 1000))
    if exists(M.prop) and rd(MODEL, "h->u64", M.prop) == M.it.model then
        put_copy_away()
        show(M.prop, true)
        if M.prop_head then on_hand(M.prop) end
    elseif M.copy ~= nil and M.copy.h ~= nil then
        wear_copy(M.copy, "mao")
    end
    M.mode, M.prop_head = "mao", nil
    M.lower_ask = M.drag -- a tragada que o mod pediu nao termina sozinha: baixa assim que ele soltar o Q
end
local function lower(now, why)
    M.lower_t, M.lower_ask = now, nil
    set_state(M.it.lower[M.state] or M.it.idle, why)
end

-- Os momentos ---------------------------------------------------------------------------------------------------
local function wait_touch(now) -- a mao ficou na boca por um quarto de segundo
    M.touch = reach()
    if M.touch > 0.07 then
        M.touch_t = nil
        return false
    end
    M.touch_t = M.touch_t or now
    return now - M.touch_t >= 0.25
end

local function in_hand(now)
    if M.head == nil or M.hand == nil then return end
    if M.it.lights[M.state or 0] or M.state == M.it.throw then return end
    if K.twice then
        M.mode, M.arm_t, M.touch_t, M.asked = "indo", now, nil, false
        return say(KEYS[key][1] .. " duas vezes: vai para a boca")
    elseif K.throw and M.smoking then
        K.thrown_t = now
        return set_state(M.it.throw, "segurou " .. KEYS[key][3] .. " com ele na mao")
    elseif (K.hold or K.tap) and M.state == M.it.idle then
        M.lower_ask, M.lower_after = true, now + 1.3
        return set_state(M.it.drag, "fuma com a mao pelo " .. KEYS[key][1])
    end
    if M.lower_ask and now >= (M.lower_after or 0) and not (M.drag and (K.q or K.j)) then
        if M.drag then lower(now, "a mao desce com ele") end
        M.lower_ask, M.lower_after = nil, nil
    end
    if not M.mine then return end
    -- o fumar que o mod recomecou pode nao ouvir as teclas: se o jogo nao reagiu, quem manda e o mod
    if M.state == M.it.idle and K.q_t > M.state_t and now - K.q_t > 0.7 and now - K.q_t < 1.3 and M.assist_t ~= K.q_t then
        M.assist_t = K.q_t -- espera bastante: se o Q encostou na parede, o jogo larga o cigarro antes disto
        set_state(M.it.drag, "o jogo nao ouviu o Q")
    elseif M.state == M.it.idle and K.r and K.r_t > M.state_t and now - K.r_t > 0.6 and M.assist_r ~= K.r_t then
        M.assist_r = K.r_t
        set_state(M.it.throw, "o jogo nao ouviu o R")
    elseif M.drag and not K.q and not K.j and now - M.drag_t > 2.6 then
        lower(now, "a tragada nao terminou sozinha")
        M.drag_t = now
    end
end

local function going(now)
    if M.state == M.it.throw then
        M.mode = "mao"
        return
    end
    ready_copy(now)
    if wait_touch(now) then return to_mouth(now, string.format("mao a %.0f mm", M.touch * 1000)) end
    -- Correndo / andando rapido / sentado em cenario: a animacao de tragada parado nao encosta na boca; passa direto sem travar.
    local spd = rd("ENTITY::GET_ENTITY_SPEED", "h->f32", M.ped) or 0
    if spd > 1.8 and now - M.arm_t >= 0.35 then
        return to_mouth(now, string.format("em movimento (%.1f m/s)", spd))
    end
    if not M.asked and not M.drag and M.touch > 0.2 then
        M.asked = true
        set_state(M.it.drag, "a mao nao subiu")
    elseif now - M.arm_t > 1.4 then
        return to_mouth(now, string.format("direto para a boca (mao a %.0f mm)", M.touch * 1000))
    end
end

local function hide_given() -- o cigarro que o jogo poe na mao fica escondido ate a mao chegar na boca
    local h = rd(RIGHT, "h->h", M.ped)
    if h ~= nil and valid(h) and h ~= M.prop and (M.copy == nil or h ~= M.copy.h) then
        M.prop = h
        show(h, false)
        say("o jogo pos na mao " .. tostring(rd(MODEL, "h->u64", h)))
    end
end

-- A mao vem buscar: o fumar do jogo recomeca com o cigarro dele escondido, e a troca acontece quando a mao encosta na boca.
local function returning(now)
    if not M.smoking then
        if now < (M.start_next or 0) then return end
        M.starts += 1
        if M.starts > 3 then
            M.mode = "boca"
            tell(L.cant, 2500)
            return say("o jogo nao deixou a mao voltar: fica na boca")
        end
        M.start_next, M.mine, M.prop, M.prop_head, M.spent = now + 0.5, true, nil, nil, 0
        start(({ M.it.drag, M.it.idle, 0 })[M.starts])
        return hide_given()
    end
    if M.starts > 0 then hide_given() end
    if not M.asked and not M.drag and now - M.arm_t > 0.25 and now - M.state_t > 0.12 then
        M.asked = true
        set_state(M.it.drag, "a mao vem buscar")
    end
    if wait_touch(now) or now - M.arm_t > 5 then
        if M.starts > 0 then
            M.restarts += 1
            say("cigarros com voce: " .. tostring(stock()))
        end
        to_hand(now)
    end
end

local function end_pull(now, quiet)
    if M.pull_t == nil then return end
    local long = now - M.pull_t
    M.pull_t = nil
    if quiet then return end -- era o primeiro dos dois toques
    blow(long)
    if long > 1 or now - (M.puff_t or -9) > 2 then
        M.puff_t = now
        count_puff(string.format("na boca, %.1f s", long))
    end
end

-- Segura o cigarro na boca. Falso: a copia nao apareceu e o cigarro terminou.
local function keep_mouth(now)
    local c = ready_copy(now)
    if c ~= nil then
        if M.copy_at ~= "boca" then
            local given = M.prop_head and M.smoking and exists(M.prop)
            wear_copy(c, "boca")
            if given then -- segurava o do jogo enquanto a copia nao vinha: devolve para os dedos, invisivel
                local p = M.pin
                on_hand(M.prop)
                M.pin = p
            end
            M.prop_head = nil
        elseif rd(ATTACHED, "h,h->b", c.h, M.ped) ~= true and now - (M.repin_t or -9) > 0.2 then
            M.repin_t = now
            M.repins += 1
            say("o cigarro soltou da boca: prendo de novo (" .. M.repins .. ")")
            wear_copy(c, "boca")
        end
        return true
    end
    M.copy_at = nil
    if exists(M.prop) and rd(ATTACHED, "h,h->b", M.prop, M.ped) == true then
        -- enquanto a copia nao chega, segura o do jogo; se ele puxar de volta para a mao, prende de novo
        local x, y, z = rd(COORDS, "h,b->v3", M.prop, true)
        local hx, hy, hz = bone_at(M.ped, M.head, M.place.head)
        if x ~= nil and hx ~= nil and M.repins < 6 and now - M.mouth_t > 0.1 and dist(x, y, z, hx, hy, hz) > 0.25 then
            M.repins += 1
            M.prop_head = true
            on_head(M.prop)
        end
    elseif M.copy_fails >= 3 then
        finish("a copia nao apareceu")
        return false
    end
    return true
end

-- Solta os bracos: com o cigarro do mod na boca, o fumar do jogo termina assim que a mao desce.
local function free_arms(now)
    if not M.smoking then
        if M.prop ~= nil and M.copy_at == "boca" then
            say("bracos soltos (o cigarro do jogo " .. (if exists(M.prop) then "ficou escondido)" else "sumiu)"))
            M.prop = nil
        end
        return
    end
    if M.copy_at ~= "boca" then return end
    if M.drag and M.state_t <= M.mouth_t and not K.q and not M.lowered and now - M.mouth_t > 0.3 then
        M.lowered = true
        lower(now, "a mao desce vazia")
    end
    -- espera a mao descer; se o Q dele levantar a mao de novo, solta na hora
    local down = M.state_t > M.mouth_t and not M.it.lowers[M.state or 0] and now - M.state_t > (if M.drag then 0 else 0.1)
    if not down and now - M.mouth_t < 5 or now < (M.clear_next or 0) or M.clears >= 5 then return end
    M.clears += 1
    M.clears_all += 1
    M.clear_next = now + 0.7
    say("solto os bracos (pedido " .. M.clears .. ", estado " .. hex(M.state) .. ")")
    rd(CLEAR, "h,b,b,b->h", M.ped, true, false, M.clears >= 3)
end

local function mouth_throw(now)
    end_pull(now, true)
    if M.smoking then rd(CLEAR, "h,b,b,b->h", M.ped, true, false, false) end
    reward()
    let_fall()
    M.thrown = true
    finish("jogou fora da boca")
end

local function mouth_smoke(now)
    if M.pull_t == nil and K.press then
        M.pull_t, M.face_t = now, now
        pull_face()
    elseif M.pull_t ~= nil and K.j and now - M.face_t > 2.2 then -- segurando: continua fumando
        M.face_t = now
        pull_face()
    elseif M.pull_t ~= nil and not K.j and now - M.pull_t >= TRAGADINHA then
        end_pull(now)
    end
end

local function in_mouth(now)
    if not keep_mouth(now) then return end
    free_arms(now)
    if K.twice then
        end_pull(now, true)
        M.mode, M.arm_t, M.touch_t, M.asked, M.starts, M.start_next = "voltando", now, nil, false, 0, 0
        return say(KEYS[key][1] .. " duas vezes: a mao vem buscar")
    elseif K.throw then
        return mouth_throw(now)
    end
    mouth_smoke(now)
end

-- Cutscene / animacao de cena: o cigarro fica na boca (o da mao passa para ela). J traga e sopra fumaca igual, K joga fora.
local function in_scene(now)
    M.smoking = rd(ITEM_ON, "h,b->b", M.ped, true) == true
    if not M.scene then
        M.scene = true
        say("cutscene: o cigarro fica na boca (estava: " .. M.mode .. ")")
        if M.mode ~= "boca" then
            end_pull(now, true)
            M.drag = false
            to_mouth(now, "cutscene")
        end
    end
    M.scene_t = now
    M.health = rd(HEALTH, "h->i32", M.ped) or M.health
    check_pin(now)
    if not keep_mouth(now) then return end
    if K.throw then return mouth_throw(now) end
    mouth_smoke(now)
    ember(now)
end

local function follow(now)
    local scene = rd(SCENE, "->b") == true
    local ped = rd(PED_ID, "->h")
    if ped ~= M.ped then
        -- a cena (ou a volta dela) pode usar outro boneco do mesmo personagem: o cigarro vai junto
        local carry = ped ~= nil and valid(ped) and M.head ~= nil and M.hand ~= nil and (scene or now - (M.scene_t or -9) < 3)
            and tostring(rd(MODEL, "h->u64", ped)) == M.ped_model and rd(DEAD, "h->b", ped) ~= true
        local puffs, carry_it = M.puffs, M.it.id
        finish(if carry then "o jogo trocou o boneco na cutscene" else "trocou de personagem ou carregou")
        if not carry then return end
        begin(ped, nil, carry_it)
        if M.head == nil or M.hand == nil then return finish("boneco da cena sem osso") end
        M.scene_t, M.smoking, M.lit, M.puffs = now, false, true, puffs
        return to_mouth(now, "boneco novo")
    end
    if rd(DEAD, "h->b", ped) == true then return finish("morreu") end
    if rd(FADED, "->b") == true then return end -- tela preta: espera, sem criar nem prender nada
    if scene and M.head ~= nil and M.hand ~= nil then return in_scene(now) end
    if M.scene then
        M.scene = false
        say("fim da cutscene")
    end
    local veh = rd(IN_VEHICLE, "h,b,b,b->b", ped, true, false, false) == true
    if veh ~= (M.veh == true) then
        M.veh = veh
        say(if veh then "entrou no carro (cigarro continua)" else "saiu do carro")
    end

    local on = rd(ITEM_ON, "h,b->b", ped, true) == true
    local item = if on then rd(ITEM_ID, "h,b->u32", ped, true) else nil
    if on and item ~= M.it.id and ITEMS[item] ~= nil and M.mode == "boca" then
        M.prop = nil
        return finish("acendeu outro fumavel")
    end
    if on and item ~= M.it.id and M.mode ~= "boca" and M.mode ~= "mao" then return finish("pegou outro item") end
    M.smoking = on and item == M.it.id
    local state = if M.smoking then rd(ITEM_STATE, "h->u32", ped) else nil
    if state ~= M.state then
        say("estado " .. hex(state))
        local was = M.drag
        M.drag = state ~= nil and (M.it.drags[state] == true or (not M.it.rests[state] and not M.it.lights[state] and state ~= M.it.throw and now - K.q_t < 0.4))
        if M.drag and not was then
            M.drag_t, M.drag_ticks, M.cut = now, 0, false
        elseif was and not M.drag and M.mode ~= "boca" then
            M.kept = 0
            if M.drag_ticks > 0 or now - M.drag_t > 1.2 then
                if M.drag_ticks == 0 and now - M.drag_t > 1.6 and not M.mine then M.spent += 1 end -- com vida infinita nao ha perda para contar
                if M.mode ~= "voltando" then count_puff("na mao") end
            end
        end
        M.state, M.state_t = state, now
    end
    if M.smoking and M.mode == "mao" then
        local h = rd(RIGHT, "h->h", ped)
        if h ~= nil and valid(h) and h ~= M.prop and (M.copy == nil or h ~= M.copy.h) and rd(MODEL, "h->u64", h) == M.it.model then
            if not M.lit then ready_copy(now) end -- ja deixa o item do mod pronto
            M.prop, M.lit = h, true
            if M.copy_at == "mao" then put_copy_away() end
            show(h, true)
        elseif not M.lit and M.state == M.it.idle then
            -- Acendeu correndo (ex.: 0xDCF98940) e ja chegou no descanso: garante que o HUD e o 2xJ funcionem.
            M.lit = true
            ready_copy(now)
        end
    end
    read_health(now)
    check_pin(now)
    follow_pack(now)
    ember(now)

    -- jogar fora: so vale se ele segurou o botao. O jogo tentando acabar sozinho volta para o descanso.
    if M.state == M.it.throw and not M.thrown then
        if now - K.thrown_t < 1.5 then
            if M.mode == "voltando" then to_hand(now) end
            if M.mode == "boca" then -- soltou no R antes de a mao descer: vale o da mao, o da boca some
                put_copy_away()
                show(M.prop, true)
                if M.prop_head then on_hand(M.prop) end
            end
            M.thrown, M.thrown_t, M.mode, M.lower_ask, M.lower_t = true, now, "mao", nil, nil
            reward()
        elseif M.mode ~= "boca" and now - (M.kept_t or -9) > 0.5 and M.kept < 6 then
            M.kept += 1
            M.kept_t = now
            set_state(M.it.idle, "o jogo quis acabar sozinho")
        end
    end
    if M.glue ~= nil then glue(M.glue, now) end
    if M.thrown then
        if M.copy_at == "mao" then -- a copia segue a mao; quando o do jogo voa, e ele que aparece
            if not exists(M.prop) then let_fall()
            elseif rd(ATTACHED, "h,h->b", M.prop, M.ped) ~= true then
                put_copy_away()
                show(M.prop, true)
            end
        end
        if not M.smoking then finish("jogou fora") end
        return
    end
    if M.mode == "boca" and M.it.lights[M.state or 0] then
        M.prop = nil -- o da boca cai; o novo comeca do zero
        return finish("acendeu outro")
    end
    if not M.smoking and (M.mode == "mao" or M.mode == "indo") then
        -- soltou no R (mesmo num toque): acabou, e nada volta para a boca
        if now - K.r_t < 1.5 then
            say(string.format("soltou no R, ha %.1f s", now - K.r_t))
            M.thrown = true
            reward()
            return finish("jogou fora")
        end
        -- o jogo largou sem ele pedir (arma, pulo, parede): vai para a boca, e so sai de la quando ele quiser
        show(M.prop, false)
        if now - M.state_t < 0.15 then return end
        if not M.lit or M.head == nil or M.hand == nil then return finish("o jogo guardou o item") end
        say(string.format("o jogo largou: Q ha %.1f s", now - K.q_t))
        to_mouth(now, "o jogo largou da mao")
    end

    -- nao acabar sozinho: renova o contador interno do jogo antes das animacoes de ultima tragada (7-8), evitando o flick no Q
    if M.mode == "mao" and M.smoking and M.lit and not M.thrown and M.state ~= M.it.throw and now - (M.refill_t or -9) > 1.0 then
        local u = used()
        if (M.state == M.it.idle and u >= GASTO_REFILL) or (M.drag and u >= GASTO_MAX - 1) then
            M.refill_t = now
            rd(OVERRIDE_AMOUNT, "h,i32->", M.ped, 1)
            local after = rd(ITEM_COUNT, "h,b->i32", M.ped, true)
            M.spent = after or 1
            say("contador renovado: " .. tostring(u) .. " -> " .. tostring(after))
        end
    end
    -- reserva: se a renovacao falhar, para a tragada na mao antes do gasto que faria o jogo jogar fora
    if M.mode == "mao" and M.smoking and M.drag and not M.cut and now - M.drag_t > 1.15 and used() >= GASTO_MAX then
        M.cut = true
        lower(now, "para o item nao acabar")
    end
    if M.lower_t ~= nil and now - M.lower_t > 0.4 then
        M.lower_t = nil
        if M.drag and not K.q and not K.j then set_state(M.it.idle, "a mao nao desceu") end
    end

    if M.mode == "mao" then in_hand(now)
    elseif M.mode == "indo" then going(now)
    elseif M.mode == "boca" then in_mouth(now)
    else
        if keep_mouth(now) then returning(now) end
    end
end

-- Marcas: atendimento com funcionario de posto e mercado --------------------------------------------------------
local shop = { ok = false, next = 0, clerk = nil, clerk_t = -99, clerk_cache = {}, stock_next = 0, can_give = true, buy_check = nil, prompt_id = nil, prompt_bad = false, sub_t = -99 }
do
    local ok_l, list = pcall(require, "list_menu_helpers")
    shop.ok, shop.list = ok_l, list
    if not shop.ok then vise.log("CIGARRO sem menu de balcao: " .. string.sub(tostring(list), 1, 180)) end
end

function shop.hide_prompt()
    shop_prompt_active, shop_prompt_hud = false, false
    if shop.prompt_id ~= nil then
        local id = shop.prompt_id
        shop.prompt_id = nil
        if vise.gameui ~= nil and vise.gameui.prompt_hide ~= nil then
            pcall(vise.gameui.prompt_hide, id)
        end
    end
end

function shop.show_prompt()
    shop_prompt_active = true
    if shop.prompt_id ~= nil then return end
    if not shop.prompt_bad and vise.gameui ~= nil and vise.gameui.prompt ~= nil then
        local ok, id = pcall(vise.gameui.prompt, L.prompt)
        if ok and type(id) == "number" and id ~= 0 then
            shop.prompt_id = id
            shop_prompt_hud = false
            say("prompt nativo OPCOES DE CIGARROS ligado (id=" .. tostring(id) .. ")")
            return
        end
        shop.prompt_bad = true
    end
    shop_prompt_hud = true
    -- Se o prompt nativo falhou (ex.: prompt lock no motor Native) e o HUD nao esta desenhando, avisa via legenda nativa.
    local now = clock()
    if not hud.ok and now - shop.sub_t > 6 then
        shop.sub_t = now
        tell(L.prompt .. " — D-Pad / " .. KEYS[key][1], 4000)
    end
end

function shop.prompt_pressed()
    if not shop_prompt_active then return false, nil end
    if shop.prompt_id ~= nil and vise.gameui ~= nil and vise.gameui.prompt_pressed ~= nil then
        local ok, pressed = pcall(vise.gameui.prompt_pressed, shop.prompt_id)
        if ok and pressed == true then return true, "prompt" end
    end
    if K.shop_press then return true, "atalho" end
    return false, nil
end

function shop.is_clerk(cand, now)
    local cached = shop.clerk_cache[cand]
    if cached ~= nil and now - cached.t < 10 then return cached.ok end
    local ok = false
    local model = tostring(rd(MODEL, "h->u64", cand))
    if SHOP_DATA.clerks[model] then
        ok = true
    else
        for _, sc in SHOP_DATA.scenarios do
            if rd(SHOP_NAT.scenario, "h,u32->b", cand, sc) == true then
                ok = true
                break
            end
        end
        if not ok then
            local cx, cy, cz = rd(COORDS, "h,b->v3", cand, true)
            if cx ~= nil then
                for _, prop in SHOP_DATA.props do
                    local h = rd(CLOSEST, "v3,f32,u64,u64,b->h", cx, cy, cz, 2.8, prop, 0, false)
                    if exists(h) then
                        ok = true
                        break
                    end
                end
            end
        end
    end
    shop.clerk_cache[cand] = { ok = ok, t = now }
    return ok
end

function shop.find_clerk(ped, now)
    if rd(IN_VEHICLE, "h,b,b,b->b", ped, true, false, false) == true or rd(SCENE, "->b") == true or rd(FADED, "->b") == true then
        return nil
    end
    local px, py, pz = rd(COORDS, "h,b->v3", ped, true)
    if px == nil then return nil end
    -- Mantem o mesmo atendente firme enquanto estiver vivo e perto (ate 5,5 m), evitando piscar ao soltar a mira.
    if shop.clerk ~= nil and exists(shop.clerk) and rd(DEAD, "h->b", shop.clerk) ~= true then
        local cx, cy, cz = rd(COORDS, "h,b->v3", shop.clerk, true)
        if cx ~= nil and dist(px, py, pz, cx, cy, cz) <= 5.5 then
            return shop.clerk, false
        end
    end
    local cands = {}
    local tb = buffer.create(16)
    if rd(SHOP_NAT.target, "i32,buf,b,b->b", 0, tb, false, false) == true then
        local h = buffer.readstring(tb, 0, 16)
        if h ~= ped and exists(h) then table.insert(cands, { h = h, max_d = 6.0, locked = true }) end
    end
    local pb = buffer.create(16)
    if rd(SHOP_NAT.closest_ped, "v3,f32,b,b,buf,b,b,b,b->b", px, py, pz, 5.5, true, true, pb, false, false, false, false) == true then
        local h = buffer.readstring(pb, 0, 16)
        if h ~= ped and exists(h) and (cands[1] == nil or cands[1].h ~= h) then
            table.insert(cands, { h = h, max_d = 5.5, locked = false })
        end
    end
    for _, c in cands do
        if rd(DEAD, "h->b", c.h) ~= true then
            local cx, cy, cz = rd(COORDS, "h,b->v3", c.h, true)
            if cx ~= nil and dist(px, py, pz, cx, cy, cz) <= c.max_d and shop.is_clerk(c.h, now) then
                return c.h, c.locked
            end
        end
    end
    return nil
end

-- A carteira escolhida aparece uns segundos na mao esquerda.
local view = nil
local function read_view(now)
    local v = view
    if v == nil then return end
    if v.c == nil or now - v.t > (if v.worn then 5 else 10) or rd(PED_ID, "->h") ~= v.ped then
        keep_copy(v.c)
        view = nil
    elseif v.c.h ~= nil and not v.worn then
        local bone = find_bone(v.ped, LEFT_IDS)
        if bone == nil then
            say("sem osso da mao esquerda: a carteira nao aparece")
            v.t = -99
            return
        end
        v.worn, v.t = true, now
        rd(ATTACH, "h,h,i32,v3,v3,b,b,b,b,i32->", v.c.h, v.ped, bone.index, 0.10, 0.03, 0.04, 0, 0, 0, false, false, false, false, 2)
        show(v.c.h, true)
        say("carteira na mao esquerda: " .. BRANDS[brand][1])
    end
end

-- Pre-aquecimento da carteira aberta da marca escolhida: cria escondida antes de acender para aparecer na hora (0 ms).
local warm = { next = 0, tries = 0, brand = nil, c = nil }
local function read_warm(now)
    if warm.c ~= nil then
        if warm.c.h ~= nil then
            keep_copy(warm.c)
            warm.c = nil
            say("carteira aberta pre-aquecida: " .. BRANDS[brand][1])
        elseif now - warm.c.t > 8 then
            drop_copy(warm.c)
            warm.c = nil
        end
        return
    end
    local open_model = BRANDS[brand][4]
    if open_model == nil or spare[open_model] ~= nil then return end
    if warm.brand ~= brand then warm.brand, warm.tries, warm.next = brand, 0, 0 end
    if M ~= nil or now < warm.next or warm.tries >= 10 then return end
    warm.next, warm.tries = now + 3, warm.tries + 1
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) or rd(FADED, "->b") == true then return end
    if rd(MODEL_VALID, "u64->b", open_model) ~= true then return end
    warm.c = get_copy("carteira_aberta", open_model, ped)
end

local function choose(n, where)
    brand = n
    vise.storage.set("marca", n)
    say("marca escolhida " .. where .. ": " .. BRANDS[n][1])
    if where == "no F5" then tell(L.changed .. BRANDS[n][1], 3000) end
    if warm.c ~= nil then
        drop_copy(warm.c)
        warm.c = nil
    end
    warm.brand, warm.tries, warm.next = n, 0, 0
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) then return end
    if view ~= nil then keep_copy(view.c) end
    for i, b in BRANDS do -- so a marca escolhida fica guardada
        if i ~= n then
            if spare[b[2]] ~= nil then
                drop_copy(spare[b[2]])
                spare[b[2]] = nil
            end
            if b[4] ~= nil and spare[b[4]] ~= nil then
                drop_copy(spare[b[4]])
                spare[b[4]] = nil
            end
        end
    end
    view = { ped = ped, t = clock(), c = get_copy("carteira", BRANDS[n][2], ped) }
end

-- Compra no menu de cigarros do balcao: sempre troca a marca na hora (mesmo com carteira cheia); se tiver espaco (<40) e $12, compra +20.
function shop.buy_brand(row, now)
    choose(row, "no balcao")
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) then return end
    local cigs, cash, _, wallet, bank = stock()
    if cigs ~= nil and cigs >= SHOP_DATA.max_cigs then
        tell(L.changed .. BRANDS[row][1] .. L.full .. cigs .. ")", 3500)
        return
    end
    local pay_bucket = if (wallet or 0) >= SHOP_DATA.price then SHOP_DATA.wallet
        elseif (bank or 0) >= SHOP_DATA.price then SHOP_DATA.bank else nil
    local can_pay = shop.can_give and pay_bucket ~= nil
        and vise.native.resolve(SHOP_NAT.add_cash) ~= nil and vise.native.resolve(SHOP_NAT.give_item) ~= nil
    if not can_pay then
        if shop.can_give and cash ~= nil and cash < SHOP_DATA.price then
            tell(L.changed .. BRANDS[row][1] .. L.no_cash .. SHOP_DATA.price .. ")", 3500)
        else
            tell(L.changed .. BRANDS[row][1], 3000)
        end
        return
    end
    local bal = rd(SHOP_NAT.add_cash, "u32,i64->i64", pay_bucket, -SHOP_DATA.price)
    if bal == nil or bal < 0 then
        tell(L.changed .. BRANDS[row][1], 3000)
        return
    end
    local gave = rd(SHOP_NAT.give_item, "h,u32,i32,i32->i32", ped, CIGARETTES, SHOP_DATA.count, 3)
    if gave ~= 1 then
        rd(SHOP_NAT.add_cash, "u32,i64->i64", pay_bucket, SHOP_DATA.price)
        shop.can_give = false
        say("compra no balcao: _GIVE_ITEM_TO_PED recusou (" .. tostring(gave) .. "), $12 devolvidos")
        tell(L.changed .. BRANDS[row][1], 3000)
        return
    end
    shop.buy_check = { brand = row, cigs0 = cigs or 0, bucket = pay_bucket, t = now }
    say("compra no balcao pedida: " .. BRANDS[row][1] .. " (-$" .. SHOP_DATA.price .. ", +" .. SHOP_DATA.count .. " cigarros)")
end

function shop.read_buy(now)
    local b = shop.buy_check
    if b == nil or now - b.t < 0.8 then return end
    shop.buy_check = nil
    local cigs = stock()
    if cigs ~= nil and cigs > b.cigs0 then
        shop.n = cigs -- evita disparar deteccao de roubo/compra normal
        say(string.format("compra no balcao confirmada: %s (%d -> %d)", BRANDS[b.brand][1], b.cigs0, cigs))
        tell(L.bought .. BRANDS[b.brand][1] .. " (+" .. (cigs - b.cigs0) .. ")", 3500)
    else
        rd(SHOP_NAT.add_cash, "u32,i64->i64", b.bucket or SHOP_DATA.wallet, SHOP_DATA.price)
        shop.can_give = false
        say("compra no balcao: quantidade nao subiu (" .. tostring(cigs) .. "), $12 devolvidos")
        tell(L.changed .. BRANDS[b.brand][1], 3500)
    end
end

-- Roubo (pegou sem pagar no expositor, longe do atendente): sorteia uma marca. Compra normal no caixa mantem a marca escolhida.
local function read_stock(now)
    if now < shop.stock_next then return end
    shop.stock_next = now + 1
    if rd(FADED, "->b") == true then shop.inv = nil end -- carregando: a conta comeca de novo
    local n, cash, inv = stock()
    if n == nil then return end
    if inv ~= shop.inv then
        if n ~= shop.n then say("cigarros com voce: " .. tostring(n)) end
        shop.inv, shop.n, shop.cash, shop.base_t = inv, n, {}, now
    end
    table.insert(shop.cash, cash or 0)
    if #shop.cash > 8 then table.remove(shop.cash, 1) end
    if shop.buy_check == nil and n > shop.n and now - shop.base_t > 10 then
        local paid = math.max(table.unpack(shop.cash)) > (cash or 0) or (now - shop.clerk_t < 15)
        say(string.format("cigarros %s -> %s (%s)", tostring(shop.n), tostring(n), if paid then "comprou" else "sem pagar"))
        if paid then
            tell(L.bought .. BRANDS[brand][1] .. " — " .. L.prompt, 3500)
        else
            local pick = math.random(1, #BRANDS)
            choose(pick, "no roubo")
            tell(L.stole .. BRANDS[pick][1])
        end
    end
    shop.n = n
end

local function read_shop(now)
    if not shop.ok then return end
    shop.read_buy(now)
    if shop.list.is_open() then
        hud.menu_open = true
        shop.hide_prompt()
        local event, row = shop.list.update()
        if event == "picked" and BRANDS[row] ~= nil then shop.buy_brand(row, now) end
        local ped = rd(PED_ID, "->h")
        if ped == nil or not valid(ped) or rd(DEAD, "h->b", ped) == true or (shop.clerk ~= nil and not exists(shop.clerk)) then
            shop.list.close()
        end
        return
    end
    hud.menu_open = false
    if not (on_switch and (M == nil or M.mode == "boca")) then
        shop.clerk = nil
        shop.hide_prompt()
        return
    end
    local pressed, via = shop.prompt_pressed()
    if pressed then
        shop.hide_prompt()
        local cigs = stock()
        local can_buy = (cigs == nil or cigs < SHOP_DATA.max_cigs) and shop.can_give
            and vise.native.resolve(SHOP_NAT.add_cash) ~= nil and vise.native.resolve(SHOP_NAT.give_item) ~= nil
        local rows = if can_buy then SHOP_DATA.rows_buy else SHOP_DATA.rows_free
        local ok, why = shop.list.open(rows, { highlight = brand })
        say("menu de cigarros no atendente (" .. tostring(via) .. "): " .. (if ok then "abriu" else "nao abriu, " .. tostring(why)))
        return
    end
    if now < shop.next then return end
    shop.next = now + 0.3
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) or rd(DEAD, "h->b", ped) == true then
        shop.clerk = nil
        shop.hide_prompt()
        return
    end
    local clerk, locked = shop.find_clerk(ped, now)
    if clerk ~= nil then
        if shop.clerk ~= clerk then
            say("atendente de posto/mercado detectado" .. (if locked then " (interagindo)" else " (no balcao)"))
        end
        shop.clerk, shop.clerk_t = clerk, now
        shop.show_prompt()
    else
        shop.clerk = nil
        shop.hide_prompt()
    end
end

-- F5 > Cigarro (so mexe em variaveis; quem fala com o jogo e o on_tick)
local wanted = {}
if vise.ui ~= nil and vise.ui.on_menu ~= nil then
    vise.ui.on_menu(function()
        local k = KEYS[key][1]
        local k2 = KEYS[key][3]
        vise.ui.text("2x " .. k .. ": " .. L.put_mouth .. " / " .. L.to_hand .. "  |  " .. k .. ": " .. L.smoke .. "  |  " .. k2 .. ": " .. L.drop)
        local now_on = vise.ui.checkbox(L.f5_on, on_switch)
        if now_on ~= on_switch then wanted.on = now_on end
        local now_high = vise.ui.checkbox(L.f5_high, high.on)
        if now_high ~= high.on then wanted.high = now_high end
        vise.ui.text(L.f5_brand .. BRANDS[brand][1])
        for i, b in BRANDS do
            if vise.ui.button(b[1]) then wanted.brand = i end
        end
        vise.ui.text(L.f5_keys .. k .. " / " .. k2)
        for i, b in KEYS do
            if vise.ui.button(b[1] .. " / " .. b[3]) then wanted.key = i end
        end
    end)
end

-- Laco ----------------------------------------------------------------------------------------------------------
vise.log("CIGARRO mod iniciado")
vise.on_tick(function(dt)
    flush()
    local now = clock()
    if not ready then
        if now < next_look then return end
        next_look = now + 1
        if not vise.native.available() then return end
        ready = true
        local lid = rd("LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
        local code = if type(lid) == "number" then LANG_MAP[lid] else nil
        if code ~= nil and I18N[code] ~= nil then L = I18N[code] end
        if not has_names then
            BRANDS[3][1] = "Sphynx (" .. L.blue .. ")"
            BRANDS[4][1] = "Sphynx (" .. L.orange .. ")"
            for i, b in BRANDS do
                SHOP_DATA.rows_buy[i] = string.format("%s ($%d)", b[1], SHOP_DATA.price)
                SHOP_DATA.rows_free[i] = b[1]
            end
        end
        say("pronto | lang " .. tostring(code or "pt") .. " | marca " .. BRANDS[brand][1] .. (if on_switch then "" else " | desligado no F5"))
    end
    if wanted.brand ~= nil then choose(wanted.brand, "no F5") end
    if wanted.on ~= nil then
        on_switch = wanted.on
        vise.storage.set("ligado", on_switch)
    end
    if wanted.high ~= nil then
        high.on = wanted.high
        vise.storage.set("brisa", high.on)
    end
    if wanted.key ~= nil then
        key = wanted.key
        vise.storage.set("tecla", key)
        tell_keys()
    end
    wanted.brand, wanted.on, wanted.high, wanted.key = nil, nil, nil, nil
    read_keys(now)
    if #copies > 0 then read_copies(now) end
    read_focus(now)
    read_high(now)
    read_view(now)
    read_atlas(now)
    read_hud(now)
    if not on_switch then
        shop.hide_prompt()
        if shop.ok and shop.list.is_open() then shop.list.close() end
        if warm.c ~= nil then
            drop_copy(warm.c)
            warm.c = nil
        end
        finish("desligado no F5")
        return
    end
    read_warm(now)
    read_shop(now)
    read_stock(now)
    if M ~= nil then return follow(now) end
    if now < next_look then return end
    next_look = now + 0.2
    local ped = rd(PED_ID, "->h")
    if ped == nil or not valid(ped) then return end
    if rd(ITEM_ON, "h,b->b", ped, true) == true and rd(DEAD, "h->b", ped) ~= true
        and rd(SCENE, "->b") ~= true and rd(FADED, "->b") ~= true then
        local it_id = rd(ITEM_ID, "h,b->u32", ped, true)
        if ITEMS[it_id] ~= nil then
            fails, told = {}, {}
            begin(ped, rd(ITEM_STATE, "h->u32", ped), it_id)
        end
    end
end)

vise.on_unload(function()
    shop.hide_prompt()
    finish("script desligado")
    for _, c in copies do drop_copy(c) end
    if shop.ok and shop.list.is_open() then shop.list.close() end
end)
