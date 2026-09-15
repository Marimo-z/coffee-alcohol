# -*- coding: utf-8 -*-
"""把 IBA 公开配方骨架写成中文图鉴，并绘制本地静物示意图。"""

from __future__ import annotations

import json
import random
import re
import sys
import unicodedata
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from iba_copy import INTROS, STEPS, SUMMARIES, TIPS

ROOT = Path(__file__).resolve().parents[1]
CACHE = ROOT / "tool" / "iba_cache.json"
CATALOG = ROOT / "assets" / "seed" / "catalog.json"
IMG_DIR = ROOT / "assets" / "images" / "drinks"
ATTR = ROOT / "docs" / "seed" / "ATTRIBUTION.md"
W, H = 800, 1000

def drink_id(slug: str) -> str:
    safe = re.sub(r"[^a-z0-9]+", "_", slug.lower()).strip("_")
    return f"drink_iba_{safe}"

NAMES = {
    "alexander": "亚历山大",
    "americano": "美洲客",
    "angel-face": "天使面容",
    "aviation": "航空",
    "bees-knees": "蜜蜂之膝",
    "bellini": "贝里尼",
    "between-the-sheets": "床单之间",
    "black-russian": "黑俄罗斯",
    "bloody-mary": "血腥玛丽",
    "boulevardier": "林荫大道",
    "bramble": "黑莓丛",
    "brandy-crusta": "白兰地克拉斯塔",
    "caipirinha": "卡匹林纳",
    "canchanchara": "坎昌查拉",
    "cardinale": "红衣主教",
    "casino": "赌场",
    "champagne-cocktail": "香槟鸡尾酒",
    "chartreuse-swizzle": "查特勒斯搅棒",
    "clover-club": "三叶草俱乐部",
    "corpse-reviver-2": "起死回生二号",
    "cosmopolitan": "大都会",
    "cuba-libre": "自由古巴",
    "daiquiri": "代基里",
    "dark-n-stormy": "黑暗风暴",
    "dons-special-daiquiri": "唐氏特调代基里",
    "dry-martini": "干马天尼",
    "garibaldi": "加里波第",
    "grand-margarita": "格兰玛格丽塔",
    "iba-tiki": "IBA提基",
    "porn-star-martini": "百香马天尼",
    "rabo-de-galo": "公鸡尾",
    "three-dots-and-a-dash": "三点一划",
    "espresso-martini": "浓缩马天尼",
    "fernandito": "费尔南迪托",
    "french-75": "法兰西75",
    "french-connection": "法国联络",
    "french-martini": "法式马天尼",
    "gin-basil-smash": "金酒罗勒碎击",
    "gin-fizz": "金菲士",
    "golden-dream": "金色梦境",
    "grasshopper": "蚱蜢",
    "hanky-panky": "汉基潘基",
    "hemingway-special": "海明威特调",
    "horses-neck": "马颈",
    "illegal": "非法",
    "irish-coffee": "爱尔兰咖啡",
    "john-collins": "约翰柯林斯",
    "kir": "基尔",
    "last-word": "最后的话",
    "lemon-drop-martini": "柠檬糖马天尼",
    "long-island-iced-tea": "长岛冰茶",
    "mai-tai": "迈泰",
    "manhattan": "曼哈顿",
    "margarita": "玛格丽塔",
    "martinez": "马丁内斯",
    "mary-pickford": "玛丽·皮克福德",
    "mimosa": "含羞草",
    "mint-julep": "薄荷朱利酒",
    "missionarys-downfall": "传教士落难",
    "mojito": "莫吉托",
    "monkey-gland": "猴子腺体",
    "moscow-mule": "莫斯科骡子",
    "naked-and-famous": "赤裸与闻名",
    "negroni": "内格罗尼",
    "new-york-sour": "纽约酸",
    "old-cuban": "老古巴",
    "old-fashioned": "古典",
    "paloma": "帕洛玛",
    "paper-plane": "纸飞机",
    "paradise": "天堂",
    "penicillin": "青霉素",
    "pina-colada": "椰林飘香",
    "pisco-sour": "皮斯科酸",
    "planters-punch": "庄园潘趣",
    "porto-flip": "波特翻转",
    "ramos-fizz": "拉莫斯菲士",
    "ramos-gin-fizz": "拉莫斯金菲士",
    "remember-the-maine": "缅因号",
    "russian-spring-punch": "俄罗斯春日潘趣",
    "rusty-nail": "锈钉",
    "sazerac": "萨泽拉克",
    "sea-breeze": "海风",
    "sex-on-the-beach": "沙滩风情",
    "sidecar": "边车",
    "singapore-sling": "新加坡司令",
    "south-side": "南边",
    "southside": "南边",
    "spicy-fifty": "辣五十",
    "spritz": "司普利兹",
    "stinger": "毒刺",
    "suffering-bastard": "苦难私生子",
    "tequila-sunrise": "龙舌兰日出",
    "tipperary": "蒂珀雷里",
    "tommys-margarita": "汤米玛格丽塔",
    "trinidad-sour": "特立尼达酸",
    "tuxedo": "燕尾服",
    "ve-n-to": "VE.N.TO",
    "vento": "VE.N.TO",
    "vesper": "维斯珀",
    "vieux-carre": "老广场",
    "whiskey-sour": "威士忌酸",
    "whisky-sour": "威士忌酸",
    "white-lady": "白色佳人",
    "zombie": "僵尸",
    "army-navy": "陆海军",
    "bee-s-knees": "蜜蜂之膝",
    "brandy-alexander": "白兰地亚历山大",
    "el-presidente": "总统",
    "gin-gin-mule": "金金骡",
    "jungle-bird": "丛林鸟",
    "mezcal-last-word": "梅斯卡尔最后的话",
    "new-york-cocktail": "纽约鸡尾酒",
    "painkiller": "止痛药",
    "pisco-punch": "皮斯科潘趣",
    "rum-old-fashioned": "朗姆古典",
    "sherry-cobbler": "雪利可布勒",
    "soju-sour": "烧酒酸",
    "the-last-word": "最后的话",
    "tom-collins": "汤姆柯林斯",
    "white-negroni": "白内格罗尼",
    "white-russian": "白俄罗斯",
    "yellow-bird": "黄鸟",
    "aperol-spritz": "阿佩罗斯普利兹",
    "espresso-martini-2": "浓缩马天尼",
}

INGREDIENTS = [
    ("ing_espresso_blend", "bean", "意式拼配", "多产地拼配", "厚实油脂，适合浓缩与奶咖。",
     "意式拼配混合数个产地，追求稳定的苦甜与持久油脂。吧台用它做浓缩底，再做成美式或奶咖。",
     ["可可", "坚果", "焦糖"], ["浓缩", "美式", "奶咖"]),
    ("ing_ethiopia", "bean", "埃塞俄比亚水洗", "耶加雪菲一带", "干净的柑橘与花香，适合手冲。",
     "水洗处理把果胶洗去，杯测更干净。浅中烘常见柠檬与茉莉。手冲时略降水温，花香会先出来。",
     ["柑橘", "花香", "茶感"], ["手冲", "冷萃"]),
    ("ing_gin", "spirit", "金酒", "伦敦干金", "杜松子为骨，柑橘与草本为翼。",
     "金酒以杜松子为香气核心。伦敦干金干净、偏干，是马天尼、内格罗尼与金菲士的常见骨架。选酒时看杜松是否清晰。",
     ["杜松", "柑橘", "草本"], ["搅拌", "摇和", "高球"]),
    ("ing_vodka", "spirit", "伏特加", "中性烈酒", "干净的酒体，让辅料自己说话。",
     "伏特加在鸡尾酒里常常当透明骨架：莫斯科骡子、大都会、浓缩马天尼都靠它把味道推平。选酒时避开香精感，冰镇后入口要干净。",
     ["干净", "谷物", "中性"], ["摇和", "高球", "骡杯"]),
    ("ing_whisky", "spirit", "威士忌", "波本 / 黑麦 / 苏格兰", "谷物与橡木，短饮和酸酒都能撑住。",
     "短饮常用波本或黑麦：前者更甜更圆，后者更干更香料。苏格兰则给青霉素、锈钉那种麦芽与泥煤。酸酒要选不被柠檬盖过的酒体。",
     ["橡木", "香草", "谷物"], ["搅拌", "摇和", "净饮"]),
    ("ing_rum", "spirit", "朗姆", "白朗姆 / 金朗姆 / 农耕朗姆", "甘蔗底，热带与古巴系酒单的骨架。",
     "白朗姆干净，适合莫吉托和代基里；金朗姆与深色朗姆带桶味，长饮更暖。农耕朗姆草本更冲，迈泰一类要靠它站出来。",
     ["甘蔗", "香草", "热带"], ["摇和", "捣棒", "高球"]),
    ("ing_tequila", "spirit", "龙舌兰", "墨西哥 Blanco", "龙舌兰植物的草本与胡椒。",
     "未过桶的 Blanco 更接近植物本身：草、胡椒、一点柑橘。玛格丽塔要这层干净，而不是被糖浆和盐圈盖住。",
     ["草本", "胡椒", "柑橘"], ["摇和", "高球"]),
    ("ing_mezcal", "spirit", "梅斯卡尔", "墨西哥烟熏龙舌兰酒", "烟熏与植物，新纪元酒单里的锐角。",
     "梅斯卡尔把龙舌兰的植物感加上烟。用量要克制，否则一杯只剩篝火。它适合和柑橘、苦酒对撞，而不是灌进甜利口酒里。",
     ["烟熏", "植物", "胡椒"], ["摇和", "搅拌"]),
    ("ing_brandy", "spirit", "白兰地", "干邑 / 苹果白兰地", "葡萄蒸馏的暖与果干。",
     "干邑给亚历山大、边车和床单之间做骨架；卡尔瓦多斯则把苹果皮推进天使面容。选酒时看果香清不清晰，不要只用颜色判断。",
     ["葡萄", "果干", "暖"], ["摇和", "搅拌"]),
    ("ing_campari", "spirit", "金巴丽", "意大利苦酒", "苦橙与草药，红色那一笔。",
     "金巴丽几乎不单独喝得很长，却能把金酒、威士忌或气泡酒拉出轮廓。内格罗尼里它负责苦，少一点会甜，多一点会涩。",
     ["苦橙", "草药", "苦"], ["搅拌", "高球"]),
    ("ing_sweet_vermouth", "spirit", "甜苦艾酒", "意大利红苦艾", "草药甜与葡萄底，短饮里的柔软那一层。",
     "甜苦艾是加了草药的加强葡萄酒。开瓶后要冷藏。它在内格罗尼和曼哈顿里负责甜与草本，用量与烈酒对等时酒体才站得住。",
     ["草药", "甜", "葡萄"], ["搅拌", "加冰净饮"]),
    ("ing_dry_vermouth", "spirit", "干苦艾酒", "法国干苦艾", "干、草本，马天尼里的那一层薄雾。",
     "干苦艾酒决定马天尼是「湿」还是「干」。它不是水，是草本和葡萄的骨架。开瓶后同样要冷藏，香气变钝就该换。",
     ["草本", "干", "花香"], ["搅拌", "净饮"]),
    ("ing_sparkling", "spirit", "起泡酒", "香槟 / 普罗塞克", "气泡把短饮拉长，也把酸甜摊开。",
     "贝里尼、含羞草、法兰西75和司普利兹都靠气泡。香槟更干更紧，普罗塞克更果香。倒的时候沿棒，少搅，气才留得住。",
     ["气泡", "面包", "果香"], ["高球", "笛形杯"]),
    ("ing_absinthe", "spirit", "苦艾酒", "茴香与草本", "只用漂洗或几滴，不当主酒硬灌。",
     "萨泽拉克和起死回生二号用苦艾酒给杯壁上一层茴香。它很冲，多了会盖掉别的味道。漂洗后把余液倒掉，留下香即可。",
     ["茴香", "草本", "锐"], ["漂洗", "滴加"]),
    ("ing_cachaca", "spirit", "卡莎萨", "巴西甘蔗酒", "新鲜甘蔗与青草，卡匹林纳的骨头。",
     "卡莎萨不是白朗姆的替代品。它更青、更贴近甘蔗田。卡匹林纳里它要压过青柠和糖，而不是被砂糖淹没。",
     ["甘蔗", "青草", "胡椒"], ["捣棒", "摇和"]),
    ("ing_pisco", "spirit", "皮斯科", "秘鲁 / 智利葡萄蒸馏酒", "葡萄花香，酸酒里依然要被喝到。",
     "皮斯科酸靠蛋清和青柠出泡沫，但酒本身得有花香和葡萄皮。摇和够冷，糖只负责把酸磨平，不要做成甜羹。",
     ["葡萄", "花香", "柑橘"], ["摇和"]),
    ("ing_coffee_liqueur", "spirit", "咖啡利口酒", "咖啡与糖", "浓缩马天尼和黑俄罗斯的甜苦夹层。",
     "咖啡利口酒提供烘焙甜，不是拿来当糖浆。它要和真正的浓缩或伏特加分开层次：一口先咖啡，再酒，最后甜。",
     ["咖啡", "甜", "烘焙"], ["摇和", "叠层"]),
    ("ing_orange_liqueur", "spirit", "橙味利口酒", "君度 / 三秒", "橙皮香与甜，酸酒里的润滑。",
     "边车、玛格丽塔、大都会都用橙味利口酒补香。它容易把杯子做成甜橙水，所以酸要足、烈酒要在。",
     ["橙皮", "甜", "香"], ["摇和", "搅拌"]),
    ("ing_grappa", "spirit", "格拉帕", "意大利葡萄蒸馏酒", "锐、干、带着葡萄皮。",
     "格拉帕比干邑更冲、更干。VE.N.TO 用它当骨架，再用蜂蜜和洋甘菊把棱角磨平。选酒时看清不清晰，不要选香精感。",
     ["葡萄", "锐", "干"], ["摇和"]),
]

ING_BY_ID = {row[0]: row for row in INGREDIENTS}

PHRASES = [
    ("creme de mure", "黑莓利口酒"),
    ("crème de mûre", "黑莓利口酒"),
    ("cuban aguardiente", "古巴甘蔗烈酒"),
    ("white cane sugar", "白砂糖"),
    ("white cuban ron", "古巴白朗姆"),
    ("cuban ron", "古巴朗姆"),
    ("vodka citron", "柑橘伏特加"),
    ("agave nectar", "龙舌兰糖浆"),
    ("tequila 100% agave", "百分百龙舌兰"),
    ("rhum martinique agricole", "马提尼克农耕朗姆"),
    ("blended aged rum", "陈年调和朗姆"),
    ("allspice saint elizabeth", "玉果利口酒"),
    ("donn's mix", "唐氏混合液"),
    ("donn’s mix", "唐氏混合液"),
    ("jamaican dark rum", "牙买加深色朗姆"),
    ("gold puerto rican rum", "波多黎各金朗姆"),
    ("demerara rum", "德麦拉拉朗姆"),
    ("grenadine syrup", "红石榴糖浆"),
    ("chamomile cordial", "洋甘菊糖浆"),
    ("honey mix", "蜂蜜糖浆"),
    ("lime cut into small wedges", "青柠小块"),
    ("cherry sangue morlacco", "莫拉科樱桃利口酒"),
    ("dom benedictine", "本尼迪克汀"),
    ("martinique molasses rhum", "马提尼克糖蜜朗姆"),
    ("ron profundo havana club", "哈瓦那俱乐部深色朗姆"),
    ("ron smoky havana club", "哈瓦那俱乐部烟熏朗姆"),
    ("licor frangelico", "榛子利口酒"),
    ("frangelico", "榛子利口酒"),
    ("passion fruit syrup", "百香果糖浆"),
    ("raspberry liqueur", "覆盆子利口酒"),
    ("peach schnapps", "桃味利口酒"),
    ("elderflower cordial", "接骨木花糖浆"),
    ("amontillado sherry", "阿蒙蒂亚雪利"),
    ("palo cortado", "帕洛可塔多雪利"),
    ("superfine sugar (or granulated)", "细砂糖"),
    ("superfine sugar", "细砂糖"),
    ("powdered sugar", "糖粉"),
    ("vanilla sugar", "香草糖"),
    ("sugar cane juice", "甘蔗汁"),
    ("lagavulin 16y", "拉加维林十六年"),
    ("1 pc gengibre slice", "姜片"),
    ("gengibre slice", "姜片"),
    ("3 to 4 pcs pineapple chunks", "三四块菠萝"),
    ("pineapple chunks", "菠萝块"),
    ("3 pcs cloves", "三粒丁香"),
    ("2 thin slices red chili pepper", "红辣椒薄片"),
    ("up to taste", "适量"),
    ("optional", "可选"),
    ("or granulated", "或细砂糖"),
    ("kahlúa", "咖啡利口酒"),
    ("kahlua", "咖啡利口酒"),
    ("curaçao", "橙味利口酒"),
    ("curacao", "橙味利口酒"),
    ("creme de cacao (brown)", "棕色可可利口酒"),
    ("crème de cacao (brown)", "棕色可可利口酒"),
    ("creme de cacao", "可可利口酒"),
    ("crème de cacao", "可可利口酒"),
    ("creme de violette", "紫罗兰利口酒"),
    ("crème de violette", "紫罗兰利口酒"),
    ("maraschino luxardo", "马拉希诺樱桃利口酒"),
    ("luxardo maraschino", "马拉希诺樱桃利口酒"),
    ("bitter campari", "金巴丽"),
    ("sweet red vermouth", "甜红苦艾酒"),
    ("red vermouth", "甜红苦艾酒"),
    ("extra dry vermouth", "特干苦艾酒"),
    ("dry vermouth", "干苦艾酒"),
    ("blanc vermouth", "白苦艾酒"),
    ("white vermouth", "白苦艾酒"),
    ("fresh heavy cream", "鲜奶油"),
    ("fresh cream", "鲜奶油"),
    ("heavy cream", "淡奶油"),
    ("fresh lemon juice", "柠檬汁"),
    ("fresh lime juice", "青柠汁"),
    ("fresh orange juice", "橙汁"),
    ("fresh grapefruit juice", "葡萄柚汁"),
    ("fresh pineapple juice", "菠萝汁"),
    ("fresh egg white", "蛋清"),
    ("egg white", "蛋清"),
    ("soda water", "苏打水"),
    ("sparkling water", "气泡水"),
    ("tonic water", "汤力水"),
    ("ginger beer", "姜汁啤酒"),
    ("ginger ale", "姜汁汽水"),
    ("honey syrup", "蜂蜜糖浆"),
    ("sugar syrup", "糖浆"),
    ("simple syrup", "糖浆"),
    ("gomme syrup", "胶质糖浆"),
    ("gum syrup", "胶质糖浆"),
    ("agave syrup", "龙舌兰糖浆"),
    ("demerara syrup", "德麦拉拉糖浆"),
    ("raspberry syrup", "覆盆子糖浆"),
    ("grenadine", "红石榴糖浆"),
    ("angostura bitters", "安格斯图拉苦精"),
    ("angostura", "安格斯图拉苦精"),
    ("peychaud's bitters", "佩诺苦精"),
    ("peychauds bitters", "佩诺苦精"),
    ("orange bitters", "橙苦精"),
    ("aromatic bitters", "芳香苦精"),
    ("apricot brandy", "杏子白兰地"),
    ("cherry brandy", "樱桃白兰地"),
    ("coffee liqueur", "咖啡利口酒"),
    ("orange curacao", "橙味利口酒"),
    ("orange curaçao", "橙味利口酒"),
    ("blue curacao", "蓝橙酒"),
    ("blue curaçao", "蓝橙酒"),
    ("triple sec", "橙味利口酒"),
    ("cointreau", "君度"),
    ("grand marnier", "金万利"),
    ("green chartreuse", "绿查特勒斯"),
    ("yellow chartreuse", "黄查特勒斯"),
    ("chartreuse", "查特勒斯"),
    ("white smooth grappa", "格拉帕"),
    ("grappa", "格拉帕"),
    ("creme de menthe", "薄荷利口酒"),
    ("crème de menthe", "薄荷利口酒"),
    ("creme de cassis", "黑醋栗利口酒"),
    ("crème de cassis", "黑醋栗利口酒"),
    ("amaretto", "杏仁利口酒"),
    ("passion fruit liqueur", "百香果利口酒"),
    ("vanilla vodka", "香草伏特加"),
    ("vanilla liqueur", "香草利口酒"),
    ("allspice dram", "玉果利口酒"),
    ("white peach puree", "白桃泥"),
    ("peach puree", "桃泥"),
    ("passion fruit puree", "百香果泥"),
    ("coconut cream", "椰浆"),
    ("coconut water", "椰水"),
    ("tomato juice", "番茄汁"),
    ("cranberry juice", "蔓越莓汁"),
    ("pineapple juice", "菠萝汁"),
    ("grapefruit soda", "葡萄柚汽水"),
    ("grapefruit juice", "葡萄柚汁"),
    ("orange flower water", "橙花水"),
    ("orange blossom water", "橙花水"),
    ("islay single malt scotch whisky", "艾雷岛单一麦芽威士忌"),
    ("islay single malt whisky", "艾雷岛单一麦芽威士忌"),
    ("blended scotch whisky", "调和苏格兰威士忌"),
    ("scotch whisky", "苏格兰威士忌"),
    ("irish whiskey", "爱尔兰威士忌"),
    ("bourbon whiskey", "波本威士忌"),
    ("bourbon whisky", "波本威士忌"),
    ("rye whiskey", "黑麦威士忌"),
    ("rye whisky", "黑麦威士忌"),
    ("london dry gin", "伦敦干金酒"),
    ("old tom gin", "老汤姆金酒"),
    ("dry gin", "金酒"),
    ("sloe gin", "黑刺李金酒"),
    ("white rum", "白朗姆"),
    ("gold rum", "金朗姆"),
    ("dark rum", "深色朗姆"),
    ("aged rum", "陈年朗姆"),
    ("jamaican rum", "牙买加朗姆"),
    ("overproof rum", "高度朗姆"),
    ("rhum agricole", "农耕朗姆"),
    ("cachaca", "卡莎萨"),
    ("cachaça", "卡莎萨"),
    ("mezcal", "梅斯卡尔"),
    ("blanco tequila", "白龙舌兰"),
    ("tequila", "龙舌兰"),
    ("cognac", "干邑"),
    ("calvados", "卡尔瓦多斯"),
    ("armagnac", "雅文邑"),
    ("brandy", "白兰地"),
    ("pisco", "皮斯科"),
    ("prosecco", "普罗塞克起泡酒"),
    ("champagne", "香槟"),
    ("sparkling wine", "起泡酒"),
    ("dry white wine", "干白葡萄酒"),
    ("red port", "红波特"),
    ("tawny port", "茶色波特"),
    ("ruby port", "宝石红波特"),
    ("port wine", "波特酒"),
    ("lillet blanc", "丽乐白"),
    ("cocchi americano", "科奇美洲客"),
    ("amaro nonino", "诺尼诺苦酒"),
    ("aperol", "阿佩罗"),
    ("campari", "金巴丽"),
    ("cynar", "西纳尔"),
    ("fernet branca", "方津布兰卡"),
    ("fernet-branca", "方津布兰卡"),
    ("fernet", "方津布兰卡"),
    ("drambuie", "杜林标"),
    ("benedictine", "本尼迪克汀"),
    ("bénédictine", "本尼迪克汀"),
    ("absinthe", "苦艾酒"),
    ("pastis", "茴香酒"),
    ("pernod", "佩诺茴香酒"),
    ("maraschino cherry", "鸡尾酒樱桃"),
    ("cocktail cherry", "鸡尾酒樱桃"),
    ("mint leaves", "薄荷叶"),
    ("fresh mint", "薄荷"),
    ("basil leaves", "罗勒叶"),
    ("fresh basil", "罗勒"),
    ("jalapeño", "墨西哥辣椒"),
    ("jalapeno", "墨西哥辣椒"),
    ("worcestershire sauce", "伍斯特酱"),
    ("tabasco", "塔巴斯科辣椒酱"),
    ("black pepper", "黑胡椒"),
    ("celery salt", "芹菜盐"),
    ("vanilla sugar", "香草糖"),
    ("caster sugar", "细砂糖"),
    ("white sugar", "白砂糖"),
    ("brown sugar", "红糖"),
    ("sugar cube", "方糖"),
    ("sugar", "糖"),
    ("runny honey", "蜂蜜"),
    ("honey", "蜂蜜"),
    ("espresso", "浓缩咖啡"),
    ("hot coffee", "热咖啡"),
    ("freshly brewed coffee", "热咖啡"),
    ("cola", "可乐"),
    ("coca cola", "可乐"),
    ("coca-cola", "可乐"),
    ("orgeat syrup", "杏仁糖浆"),
    ("orgeat", "杏仁糖浆"),
    ("falernum", "法勒南"),
    ("vanilla extract", "香草精"),
    ("nutmeg", "肉豆蔻"),
    ("salt rim", "盐圈"),
    ("salt", "盐"),
    ("soda", "苏打水"),
    ("water", "水"),
    ("gin", "金酒"),
    ("vodka", "伏特加"),
    ("whiskey", "威士忌"),
    ("whisky", "威士忌"),
    ("rum", "朗姆"),
    ("vermouth", "苦艾酒"),
    ("bitters", "苦精"),
    ("lime", "青柠"),
    ("lemon", "柠檬"),
    ("orange", "橙"),
    ("mint", "薄荷"),
    ("basil", "罗勒"),
    ("egg", "鸡蛋"),
    ("cream", "奶油"),
    ("wine", "葡萄酒"),
    ("beer", "啤酒"),
]

# 修正 PHRASES 里误写的字符串项
PHRASES = [p for p in PHRASES if isinstance(p, tuple)]

LINK = [
    ("金酒", "ing_gin"),
    ("伏特加", "ing_vodka"),
    ("威士忌", "ing_whisky"),
    ("波本", "ing_whisky"),
    ("苏格兰", "ing_whisky"),
    ("爱尔兰威士忌", "ing_whisky"),
    ("朗姆", "ing_rum"),
    ("龙舌兰", "ing_tequila"),
    ("梅斯卡尔", "ing_mezcal"),
    ("干邑", "ing_brandy"),
    ("白兰地", "ing_brandy"),
    ("卡尔瓦多斯", "ing_brandy"),
    ("金巴丽", "ing_campari"),
    ("甜红苦艾", "ing_sweet_vermouth"),
    ("干苦艾", "ing_dry_vermouth"),
    ("特干苦艾", "ing_dry_vermouth"),
    ("香槟", "ing_sparkling"),
    ("普罗塞克", "ing_sparkling"),
    ("起泡酒", "ing_sparkling"),
    ("苦艾酒", "ing_absinthe"),
    ("卡莎萨", "ing_cachaca"),
    ("皮斯科", "ing_pisco"),
    ("咖啡利口酒", "ing_coffee_liqueur"),
    ("橙味利口酒", "ing_orange_liqueur"),
    ("君度", "ing_orange_liqueur"),
    ("金万利", "ing_orange_liqueur"),
    ("格拉帕", "ing_grappa"),
]

FEATURED = {
    "negroni",
    "old-fashioned",
    "dry-martini",
    "whisky-sour",
    "whiskey-sour",
    "espresso-martini",
    "mojito",
    "paper-plane",
    "paloma",
}

ERA_CAT = (
    ("unforget", "cat_iba_unforgettable", "不朽经典"),
    ("contempor", "cat_iba_contemporary", "当代经典"),
    ("new", "cat_iba_new_era", "新纪元"),
)


def hex_rgb(color: str) -> tuple[int, int, int]:
    color = color.lstrip("#")
    return tuple(int(color[i : i + 2], 16) for i in (0, 2, 4))  # type: ignore[return-value]


def era_to_cat(era: str) -> str:
    text = era.lower()
    if "unforget" in text:
        return "cat_iba_unforgettable"
    if "contempor" in text:
        return "cat_iba_contemporary"
    return "cat_iba_new_era"


def zh_name(slug: str, fallback: str) -> str:
    if slug in NAMES:
        return NAMES[slug]
    key = slug.replace("'", "").replace("'", "")
    return NAMES.get(key, fallback)


def fold_text(text: str) -> str:
    text = unicodedata.normalize("NFKD", text)
    text = "".join(ch for ch in text if unicodedata.category(ch) != "Mn")
    return re.sub(r"\s+", " ", text).strip().lower()


def zh_ingredient(name: str) -> str:
    raw = re.sub(r"\s+", " ", name).strip()
    low = fold_text(raw).replace("ç", "c")
    for en, zh in PHRASES:
        needle = fold_text(en).replace("ç", "c")
        if needle and needle in low:
            return zh
    return raw


def bilingual_name(raw: str) -> str:
    en = re.sub(r"\s+", " ", raw).strip().strip("*")
    zh = zh_ingredient(en)
    if re.search(r"[\u4e00-\u9fff]", zh):
        return zh
    return en


def parse_amount(line: str) -> dict:
    text = re.sub(r"\s+", " ", line).strip().strip(".")
    m = re.match(
        r"^(?:a\s+)?(?P<qty>\d+(?:[./]\d+)?)\s*(?P<unit>ml|cl|oz|dashes?|drops?|bar spoons?|teaspoons?|tsp|tablespoons?|tbsp|spoons?)\s+(?P<name>.+)$",
        text,
        flags=re.I,
    )
    if m:
        qty_s = m.group("qty")
        if "/" in qty_s:
            a, b = qty_s.split("/", 1)
            qty = float(a) / float(b)
        else:
            qty = float(qty_s)
        unit = m.group("unit").lower()
        name = bilingual_name(m.group("name"))
        if unit == "cl":
            return {"name": name, "amountMl": round(qty * 10, 1), "amountLabel": None}
        if unit == "ml":
            return {"name": name, "amountMl": qty, "amountLabel": None}
        if unit == "oz":
            return {"name": name, "amountMl": round(qty * 30, 1), "amountLabel": None}
        labels = {
            "dash": "滴",
            "dashes": "滴",
            "drop": "滴",
            "drops": "滴",
            "bar spoon": "吧勺",
            "bar spoons": "吧勺",
            "teaspoon": "茶匙",
            "teaspoons": "茶匙",
            "tsp": "茶匙",
            "tablespoon": "汤匙",
            "tablespoons": "汤匙",
            "tbsp": "汤匙",
            "spoon": "勺",
            "spoons": "勺",
        }
        label_unit = labels.get(unit, unit)
        return {"name": name, "amountMl": None, "amountLabel": f"{qty_s} {label_unit}"}
    m = re.match(r"^(?:a\s+splash\s+of|splash\s+of|top\s+with|top\s+up\s+with)\s+(?P<name>.+)$", text, flags=re.I)
    if m:
        return {"name": bilingual_name(m.group("name")), "amountMl": None, "amountLabel": "少许"}
    m = re.match(r"^(?:few\s+drops?\s+of|a\s+few\s+drops?\s+of)\s+(?P<name>.+)$", text, flags=re.I)
    if m:
        return {"name": bilingual_name(m.group("name")), "amountMl": None, "amountLabel": "数滴"}
    m = re.match(r"^(?P<name>.+?)\s*\((?P<label>[^)]+)\)$", text)
    if m and not re.match(r"^\d", text):
        return {"name": bilingual_name(m.group("name")), "amountMl": None, "amountLabel": bilingual_name(m.group("label"))}
    return {"name": bilingual_name(text), "amountMl": None, "amountLabel": None}


def link_ingredient(name: str) -> str | None:
    for needle, iid in LINK:
        if needle in name:
            if needle == "苦艾酒" and "甜" in name:
                continue
            if needle == "苦艾酒" and ("干" in name or "特干" in name or "红" in name):
                continue
            return iid
    return None


def is_base_spirit(name: str, iid: str | None) -> bool:
    if iid in {
        "ing_gin",
        "ing_vodka",
        "ing_whisky",
        "ing_rum",
        "ing_tequila",
        "ing_mezcal",
        "ing_brandy",
        "ing_cachaca",
        "ing_pisco",
        "ing_grappa",
    }:
        return True
    return False


def flavor_tags(names: list[str], method: str) -> list[str]:
    tags: list[str] = []

    def add(tag: str) -> None:
        if tag not in tags:
            tags.append(tag)

    blob = " ".join(names) + " " + method
    mapping = [
        ("金酒", "杜松"),
        ("柠檬", "柠檬"),
        ("青柠", "青柠"),
        ("橙", "柑橘"),
        ("金巴丽", "苦"),
        ("阿佩罗", "苦橙"),
        ("甜红苦艾", "草药"),
        ("干苦艾", "草本"),
        ("薄荷", "薄荷"),
        ("咖啡", "咖啡"),
        ("奶油", "奶香"),
        ("蜂蜜", "蜂蜜"),
        ("姜", "姜"),
        ("气泡", "气泡"),
        ("香槟", "气泡"),
        ("苏打", "气泡"),
        ("烟熏", "烟熏"),
        ("梅斯卡尔", "烟熏"),
        ("威士忌", "橡木"),
        ("朗姆", "甘蔗"),
        ("龙舌兰", "草本"),
        ("罗勒", "香草"),
        ("蛋清", "顺滑"),
        ("番茄", "辛香"),
        ("辣椒", "辣"),
        ("紫罗兰", "花香"),
        ("可可", "巧克力"),
        ("杏仁", "坚果"),
        ("葡萄柚", "葡萄柚"),
        ("菠萝", "热带"),
        ("椰子", "椰子"),
    ]
    for needle, tag in mapping:
        if needle in blob:
            add(tag)
    if "苦艾酒" in blob and not any(x in blob for x in ("红苦艾", "干苦艾", "特干苦艾", "白苦艾", "甜苦艾")):
        add("茴香")
    if "stir" in method.lower():
        add("清澈")
    if "shake" in method.lower():
        add("冷冽")
    if not tags:
        add("经典")
    return tags[:4]


def radar_for(names: list[str], method: str, abv: float) -> list[dict]:
    blob = " ".join(names).lower() + " " + method.lower()

    def clamp(n: int) -> int:
        return max(0, min(5, n))

    acid = 1
    sweet = 2
    bitter = 1
    body = 2
    spice = 1
    if any(x in blob for x in ("柠檬", "青柠", "sour", "juice")):
        acid += 3
    if any(x in blob for x in ("糖", "蜂蜜", "利口", "cream", "syrup", "桃", "椰")):
        sweet += 2
    if any(x in blob for x in ("金巴丽", "苦精", "汤力", "阿佩罗", "苦酒")):
        bitter += 3
    if abv >= 28:
        body += 2
    elif abv >= 18:
        body += 1
    if any(x in blob for x in ("威士忌", "胡椒", "辣椒", "姜", "梅斯卡尔", "苦艾")):
        spice += 2
    if "egg" in blob or "蛋清" in blob:
        body += 1
        acid = max(acid - 1, 1)
    return [
        {"axis": "acid", "label": "酸", "value": clamp(acid)},
        {"axis": "sweet", "label": "甜", "value": clamp(sweet)},
        {"axis": "bitter", "label": "苦", "value": clamp(bitter)},
        {"axis": "body", "label": "酒体", "value": clamp(body)},
        {"axis": "spice", "label": "香料", "value": clamp(spice)},
    ]


def estimate_abv(parts: list[dict], method: str) -> float:
    spirit_ml = 0.0
    mixer_ml = 0.0
    spirit_ids = {
        "ing_gin",
        "ing_vodka",
        "ing_whisky",
        "ing_rum",
        "ing_tequila",
        "ing_mezcal",
        "ing_brandy",
        "ing_cachaca",
        "ing_pisco",
        "ing_grappa",
        "ing_absinthe",
        "ing_campari",
        "ing_coffee_liqueur",
        "ing_orange_liqueur",
        "ing_sweet_vermouth",
        "ing_dry_vermouth",
        "ing_sparkling",
    }
    for part in parts:
        ml = part.get("amountMl") or 0
        name = part["name"]
        iid = part.get("ingredientId")
        if iid in spirit_ids or any(k in name for k in ("酒", "威士忌", "朗姆", "金酒", "伏特加")):
            if any(k in name for k in ("苏打", "汤力", "可乐", "汁", "汽水")):
                mixer_ml += ml or 80
            elif iid == "ing_sparkling" or "起泡" in name or "香槟" in name:
                mixer_ml += ml or 90
                spirit_ml += (ml or 90) * 0.25
            elif iid in {"ing_sweet_vermouth", "ing_dry_vermouth", "ing_campari", "ing_orange_liqueur", "ing_coffee_liqueur"}:
                spirit_ml += (ml or 20) * 0.45
            else:
                spirit_ml += ml or 30
        else:
            mixer_ml += ml or 0
    dilution = 25 if "shake" in method.lower() else 18
    total = spirit_ml + mixer_ml + dilution
    if total <= 0:
        return 18
    abv = (spirit_ml * 0.4) / total * 100
    return round(max(5, min(38, abv)), 0)


def glass_and_color(slug: str, names: list[str], method: str) -> tuple[str, str]:
    blob = " ".join(names) + " " + method + " " + slug
    low = blob.lower()
    if any(k in low for k in ("irish-coffee", "hot coffee", "热咖啡")):
        glass = "mug"
    elif any(k in low for k in ("julep", "朱利")):
        glass = "julep"
    elif any(k in low for k in ("champagne", "prosecco", "bellini", "mimosa", "flute", "french-75", "香槟", "笛")):
        glass = "flute"
    elif any(k in low for k in ("colada", "blend", "zombie", "swizzle")):
        glass = "highball"
    elif any(k in low for k in ("mule", "collins", "fizz", "highball", "soda", "tonic", "libre", "paloma", "mojito", "spritz", "punch", "tea", "breeze")):
        glass = "highball"
    elif any(k in low for k in ("old fashioned", "old-fashioned", "negroni", "directly into", "rocks", "on the rocks")):
        glass = "rocks"
    else:
        glass = "coupe"

    if any(k in low for k in ("campari", "negroni", "boulevardier", "cardinale", "金巴丽")):
        color = "#C44536"
    elif any(k in low for k in ("aperol", "spritz", "sunrise", "阿佩罗")):
        color = "#E07A3D"
    elif any(k in low for k in ("coffee", "espresso", "black-russian", "咖啡")):
        color = "#3B2416"
    elif any(k in low for k in ("cream", "alexander", "grasshopper", "golden-dream", "奶油")):
        color = "#E6D3B0"
    elif "grasshopper" in low or "chartreuse" in low or "绿" in blob:
        color = "#7A9A4E"
    elif any(k in low for k in ("bloody", "tomato", "番茄")):
        color = "#A33B32"
    elif any(k in low for k in ("whisky", "whiskey", "old-fashioned", "rusty", "sazerac", "曼哈顿")):
        color = "#C47A3A"
    elif any(k in low for k in ("rum", "mai-tai", "朗姆")):
        color = "#B56A32"
    elif any(k in low for k in ("mint", "mojito", "south", "薄荷")):
        color = "#B7D4A8"
    elif any(k in low for k in ("violet", "aviation", "紫罗兰")):
        color = "#B7A7D9"
    elif any(k in low for k in ("gin", "vodka", "martini", "vesper", "金酒")):
        color = "#D9E2C7"
    else:
        color = "#D4B483"
    return glass, color


def zh_garnish(text: str) -> str | None:
    raw = re.sub(r"\s+", " ", text or "").strip()
    if not raw or raw.upper() in {"N/A", "NA", "NONE", "-"}:
        return None
    low = raw.lower()
    low = re.sub(r"^garnish (with|by)\s+", "", low)
    low = re.sub(r"^optionally garnish with\s+", "", low)
    low = re.sub(r"^optional\s+", "", low)
    low = re.sub(r"^sprinkle\s+", "", low)
    phrases = [
        ("half orange slice and a lemon zest", "半片橙与柠檬皮"),
        ("half orange slice", "半片橙"),
        ("orange slice", "橙片"),
        ("orange zest", "橙皮"),
        ("lemon zest", "柠檬皮"),
        ("lime zest", "青柠皮"),
        ("lemon twist", "柠檬皮"),
        ("orange twist", "橙皮"),
        ("lime wheel", "青柠片"),
        ("lemon wheel", "柠檬片"),
        ("fresh ground nutmeg on top", "肉豆蔻粉"),
        ("fresh ground nutmeg", "肉豆蔻粉"),
        ("maraschino cherry", "鸡尾酒樱桃"),
        ("mint sprig", "薄荷枝"),
        ("sprig of mint", "薄荷枝"),
        ("mint spring", "薄荷枝"),
        ("mint leaves", "薄荷叶"),
        ("celery stick", "芹菜杆"),
        ("celery, lemon wedge", "芹菜与柠檬角"),
        ("lemon wedge", "柠檬角"),
        ("lime wedge", "青柠角"),
        ("lime slice", "青柠片"),
        ("lemon slice and blackberries", "柠檬片与黑莓"),
        ("lemon slice", "柠檬片"),
        ("fresh raspberries", "新鲜覆盆子"),
        ("three cherries and a rectangular chunk of pineapple", "三颗樱桃与一块菠萝"),
        ("orange zest and maraschino cherry", "橙皮与鸡尾酒樱桃"),
        ("lemon zest and white grapes", "柠檬皮与白葡萄"),
        ("lemon zest and a maraschino cherry", "柠檬皮与鸡尾酒樱桃"),
        ("half orange slice and maraschino cherry", "半片橙与鸡尾酒樱桃"),
        ("olive", "橄榄"),
        ("cherry and lemon zest", "樱桃与柠檬皮"),
        ("white grapes", "白葡萄"),
        ("slice of orange", "橙片"),
    ]
    for en, zh in phrases:
        if en in low:
            return zh
    zh = zh_ingredient(low)
    if re.search(r"[\u4e00-\u9fff]", zh):
        return zh.rstrip("。.")
    return "按杯型点缀即可"


METHOD_PHRASES = [
    ("pour all ingredients into cocktail shaker filled with ice cubes", "将全部材料倒入装满冰块的雪克杯"),
    ("pour all ingredients into a cocktail shaker filled with ice cubes", "将全部材料倒入装满冰块的雪克杯"),
    ("pour all ingredients into cocktail shaker filled with ice", "将全部材料倒入装满冰块的雪克杯"),
    ("pour all ingredients into a cocktail shaker", "将全部材料倒入雪克杯"),
    ("pour all ingredients into the shaker", "将全部材料倒入雪克杯"),
    ("pour all ingredients into mixing glass with ice cubes", "将全部材料倒入加冰的搅拌杯"),
    ("pour all ingredients into mixing glass with ice", "将全部材料倒入加冰的搅拌杯"),
    ("pour all ingredients into a mixing glass with ice cubes", "将全部材料倒入加冰的搅拌杯"),
    ("add all ingredients into a cocktail shaker", "将全部材料加入雪克杯"),
    ("add all ingredients into a shaker with ice", "将全部材料加入装冰的雪克杯"),
    ("add all ingredients into cocktail shaker filled with ice", "将全部材料加入装满冰块的雪克杯"),
    ("add all ingredients into shaker with ice", "将全部材料加入装冰的雪克杯"),
    ("add all ingredients into an electric blender with 170 grams of cracked ice", "将全部材料与约 170 克碎冰放入电动搅拌器"),
    ("add all ingredients into highball glass filled with ice", "将全部材料倒入装满冰块的高球杯"),
    ("add all ingredients into the shaker", "将全部材料加入雪克杯"),
    ("shake with cracked ice and strain into a chilled cocktail glass", "加碎冰摇匀，滤入冰镇鸡尾酒杯"),
    ("shake with ice and strain into a chilled cocktail glass", "加冰摇匀，滤入冰镇鸡尾酒杯"),
    ("pour all ingredients into cocktails shaker", "将全部材料倒入雪克杯"),
    ("pour all ingredients into a shaker with ice", "将全部材料倒入装冰的雪克杯"),
    ("pour all ingredients into shaker filled with ice", "将全部材料倒入装满冰块的雪克杯"),
    ("pour all ingredients into shaker with ice", "将全部材料倒入装冰的雪克杯"),
    ("pour all ingredients into the shaker", "将全部材料倒入雪克杯"),
    ("pour all ingredients except soda water in a cocktail shaker with ice", "除苏打水外，将其余材料倒入装冰的雪克杯"),
    ("pour all ingredients into cocktail shaker except the crème de mûre", "除黑莓利口酒外，将其余材料倒入雪克杯"),
    ("pour all ingredients into cocktail shaker except the creme de mure", "除黑莓利口酒外，将其余材料倒入雪克杯"),
    ("pour all ingredients into cocktail shaker except the wine", "除葡萄酒外，将其余材料倒入雪克杯"),
    ("pour all ingredients into cocktail shaker except the sparkling wine", "除起泡酒外，将其余材料倒入雪克杯"),
    ("pour all ingredients into cocktail shaker except the ginger beer", "除姜汁啤酒外，将其余材料倒入雪克杯"),
    ("pour all the ingredients, except champagne, into a shaker", "除香槟外，将其余材料倒入雪克杯"),
    ("pour all ingredients directly into old fashioned glass filled with ice cubes", "将全部材料直接倒入装满冰块的古典杯"),
    ("pour all ingredients directly into highball filled with ice", "将全部材料直接倒入装满冰块的高球杯"),
    ("pour all ingredients directly into an old fashioned glass filled with ice", "将全部材料直接倒入装满冰块的古典杯"),
    ("pour all ingredients directly in a small tumbler or a typical terracotta glass", "将全部材料直接倒入小平底杯或陶杯"),
    ("build all ingredients in a highball glass filled with ice", "高球杯加满冰块，倒入全部材料"),
    ("build all ingredients into a wine glass filled with ice", "酒杯加满冰块，倒入全部材料"),
    ("shake and strain into a chilled cocktail glass", "摇匀后滤入冰镇鸡尾酒杯"),
    ("shake and strain into a chilled goblet glass", "摇匀后滤入冰镇高脚杯"),
    ("shake and pour into a double rocks glass or an highball glass", "摇匀后倒入双份洛克杯或高球杯"),
    ("shake well and strain into large cocktail glass", "充分摇匀，滤入较大的鸡尾酒杯"),
    ("shake vigorously and pour into chilled cocktail glass", "大力摇匀，倒入冰镇鸡尾酒杯"),
    ("shake vigorously with ice", "加冰大力摇匀"),
    ("shake well with ice", "加冰充分摇匀"),
    ("shake well", "充分摇匀"),
    ("strain into chilled cocktail glass", "滤入冰镇鸡尾酒杯"),
    ("strain into a chilled cocktail glass", "滤入冰镇鸡尾酒杯"),
    ("strain into chilled martini cocktail glass", "滤入冰镇马天尼杯"),
    ("strain into a chilled small tumbler glass filled with ice", "滤入装冰的小型平底杯"),
    ("strain into chilled glass", "滤入冰镇杯"),
    ("stir well", "搅拌均匀"),
    ("stir gently", "轻轻搅拌"),
    ("mix the ingredients directly in an old fashioned glass filled with ice cubes", "在装满冰块的古典杯中直接混合材料"),
    ("pour all ingredients directly into chilled old fashioned glass filled with ice", "将全部材料直接倒入装满冰块的冰镇古典杯"),
    ("blend all the ingredients with half cup of crushed ice", "将全部材料与半杯碎冰一起搅拌"),
    ("blend all the ingredients with ice in a electric blender", "用电动搅拌器将全部材料与冰块打匀"),
    ("pour into a large glass and serve with straws", "倒入大杯，配吸管饮用"),
    ("serve it in a coppa grande", "盛入大号杯"),
    ("serve in a tall tumbler glass", "盛入高筒杯"),
    ("with pulse bottom blend for a few seconds", "用脉冲档搅拌数秒"),
    ("add a splash of soda water", "再加少许苏打水"),
    ("top with prosecco", "用普罗塞克起泡酒补满"),
    ("top with champagne", "用香槟补满"),
    ("top with soda water", "用苏打水补满"),
    ("filled with ice cubes", "加满冰块"),
    ("filled with ice", "加满冰块"),
]


def translate_method(method: str) -> str:
    text = re.sub(r"\s+", " ", method or "").strip()
    text = text.replace("\xa0", " ")
    for en, zh in sorted(METHOD_PHRASES, key=lambda x: -len(x[0])):
        text = re.sub(re.escape(en), zh, text, flags=re.I)
    return text.strip()


def write_steps(method: str, garnish: str | None, slug: str = "") -> list[str]:
    if slug and slug in STEPS:
        return list(STEPS[slug])
    translated = translate_method(method)
    chunks = re.split(r"(?:NOTE\s*:)|[。.!?\n]+", translated)
    steps: list[str] = []
    for chunk in chunks:
        text = chunk.strip(" ;,")
        if not text:
            continue
        if not re.search(r"[\u4e00-\u9fff]", text):
            continue
        if len(text) < 8:
            continue
        if not text.endswith("。"):
            text += "。"
        if text not in steps:
            steps.append(text)
    if garnish:
        g = garnish if garnish.endswith("。") else f"用{garnish}点缀。"
        if len(g) < 8:
            g = f"用{garnish}点缀。"
        if g not in steps:
            steps.append(g)
    return steps[:6] or ["将材料加冰混合，滤入冰镇杯中即可。"]


def write_intro(slug: str, zh: str, en: str, era_en: str, raw_lines: list[str], method: str) -> str:
    if slug in INTROS:
        return INTROS[slug]
    tags = "、".join(raw_lines[:3]) if raw_lines else "经典配方"
    low = method.lower()
    if "shake" in low:
        how = "加冰摇匀后滤出"
    elif "stir" in low:
        how = "加冰搅拌后滤出"
    elif "blend" in low:
        how = "与碎冰一起打匀"
    elif "build" in low or "directly" in low:
        how = "在杯中直接搭建"
    else:
        how = "按配方混合完成"
    text = f"{zh}（{en}）是一杯有来历的鸡尾酒。常用材料包括{tags}，{how}。先按原配方做一杯，再按口味微调。"
    if len(text) < 40:
        text += "短饮要够冷，长饮则把冰加满。"
    return text


def write_summary(slug: str, en: str, era_en: str) -> str:
    if slug in SUMMARIES:
        return SUMMARIES[slug][:40]
    return zh_name(slug, en)[:40]


def write_tips(slug: str, garnish_raw: str | None, method: str) -> str | None:
    if slug in TIPS:
        return TIPS[slug]
    bits = []
    if "shake" in method.lower():
        bits.append("摇和要够冷，滤的时候去掉碎冰渣。")
    if "stir" in method.lower():
        bits.append("搅拌见雾即可，不要搅到发浑。")
    return " ".join(bits) or None


def render(path: Path, *, domain: str, glass: str, color: str, seed: str) -> None:
    liquid = hex_rgb(color)
    rng = random.Random(seed)
    if domain == "coffee":
        bg1, bg2 = (247, 241, 232), (226, 208, 184)
        line = (44, 24, 16, 220)
        glass_fill = (255, 251, 245, 40)
    else:
        bg1, bg2 = (18, 16, 14), (48, 36, 28)
        line = (243, 230, 201, 200)
        glass_fill = (255, 255, 255, 28)
    img = Image.new("RGBA", (W, H), bg1 + (255,))
    draw = ImageDraw.Draw(img, "RGBA")
    for y in range(H):
        t = y / (H - 1)
        c = tuple(int(bg1[i] * (1 - t) + bg2[i] * t) for i in range(3)) + (255,)
        draw.line((0, y, W, y), fill=c)
    cx, cy = W // 2, int(H * 0.52)
    liq = liquid + (235,)
    wobble = rng.randint(-8, 8)

    if glass == "cup":
        draw.ellipse((cx - 240, cy + 150, cx + 240, cy + 250), fill=(44, 24, 16, 40))
        draw.polygon([(cx - 190, cy - 10), (cx + 190, cy - 10), (cx + 150, cy + 170), (cx - 150, cy + 170)], fill=glass_fill)
        draw.polygon([(cx - 150, cy + 30), (cx + 150, cy + 30), (cx + 135, cy + 150), (cx - 135, cy + 150)], fill=liq)
        draw.ellipse((cx - 190, cy - 40, cx + 190, cy + 20), outline=line, width=6)
        draw.arc((cx + 150, cy - 10, cx + 250, cy + 110), 270, 90, fill=line, width=6)
    elif glass == "mug":
        draw.ellipse((cx - 200, cy + 160, cx + 200, cy + 230), fill=(0, 0, 0, 50))
        draw.rounded_rectangle((cx - 140, cy - 40, cx + 140, cy + 180), radius=24, fill=glass_fill, outline=line, width=6)
        draw.rectangle((cx - 120, cy + 20, cx + 120, cy + 160), fill=liq)
        draw.arc((cx + 120, cy - 10, cx + 230, cy + 120), 270, 90, fill=line, width=8)
    elif glass == "rocks":
        draw.ellipse((cx - 210, cy + 170, cx + 210, cy + 240), fill=(0, 0, 0, 55))
        draw.rounded_rectangle((cx - 150 + wobble, cy - 20, cx + 150 + wobble, cy + 190), radius=18, fill=glass_fill, outline=line, width=5)
        draw.rectangle((cx - 130 + wobble, cy + 40, cx + 130 + wobble, cy + 170), fill=liq)
        for i in range(3):
            ox = cx - 70 + i * 55 + wobble
            draw.polygon([(ox, cy + 50), (ox + 36, cy + 62), (ox + 28, cy + 108), (ox - 8, cy + 96)], fill=(255, 255, 255, 50), outline=line)
    elif glass == "highball":
        draw.ellipse((cx - 160, cy + 200, cx + 160, cy + 250), fill=(0, 0, 0, 50))
        draw.polygon([(cx - 90, cy - 80), (cx + 90, cy - 80), (cx + 110, cy + 210), (cx - 110, cy + 210)], fill=glass_fill, outline=line)
        draw.polygon([(cx - 80, cy + 20), (cx + 80, cy + 20), (cx + 98, cy + 190), (cx - 98, cy + 190)], fill=liq)
        draw.line((cx - 90, cy - 80, cx + 90, cy - 80), fill=line, width=5)
    elif glass == "flute":
        draw.ellipse((cx - 120, cy + 210, cx + 120, cy + 250), fill=(0, 0, 0, 45))
        draw.polygon([(cx - 36, cy - 90), (cx + 36, cy - 90), (cx + 48, cy + 70), (cx - 48, cy + 70)], fill=glass_fill, outline=line)
        draw.polygon([(cx - 28, cy - 10), (cx + 28, cy - 10), (cx + 40, cy + 60), (cx - 40, cy + 60)], fill=liq)
        draw.line((cx, cy + 70, cx, cy + 200), fill=line, width=6)
        draw.ellipse((cx - 70, cy + 196, cx + 70, cy + 226), outline=line, width=5)
    elif glass == "julep":
        draw.ellipse((cx - 180, cy + 180, cx + 180, cy + 240), fill=(0, 0, 0, 45))
        draw.polygon([(cx - 110, cy - 40), (cx + 110, cy - 40), (cx + 130, cy + 180), (cx - 130, cy + 180)], fill=(200, 205, 210, 70), outline=line)
        draw.polygon([(cx - 95, cy + 10), (cx + 95, cy + 10), (cx + 115, cy + 160), (cx - 115, cy + 160)], fill=liq)
    else:  # coupe
        draw.ellipse((cx - 150, cy + 200, cx + 150, cy + 250), fill=(0, 0, 0, 45))
        draw.polygon([(cx - 200, cy - 10), (cx + 200, cy - 10), (cx + 40, cy + 80), (cx - 40, cy + 80)], fill=glass_fill, outline=line)
        draw.polygon([(cx - 160, cy + 8), (cx + 160, cy + 8), (cx + 36, cy + 70), (cx - 36, cy + 70)], fill=liq)
        draw.line((cx, cy + 80, cx, cy + 200), fill=line, width=6)
        draw.ellipse((cx - 80, cy + 190, cx + 80, cy + 226), outline=line, width=5)

    highlight = (255, 255, 255, 35)
    draw.arc((cx - 220, cy - 160, cx - 40, cy + 40), 200, 320, fill=highlight, width=10)
    img = img.filter(ImageFilter.SMOOTH).convert("RGB")
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "JPEG", quality=88, optimize=True)


def coffee_glass(drink_id_value: str, name: str) -> tuple[str, str]:
    blob = drink_id_value + name
    if any(k in blob for k in ("latte", "cappuccino", "flat", "mocha", "拿铁", "卡布", "摩卡")):
        return "cup", "#C4A484"
    if any(k in blob for k in ("ice", "cold", "冰")):
        return "highball", "#D7C4A8"
    return "cup", "#4A2F23"


def build_recipe(raw_lines: list[str], garnish: str | None) -> list[dict]:
    parts: list[dict] = []
    base_set = False
    for line in raw_lines:
        parsed = parse_amount(line)
        iid = link_ingredient(parsed["name"])
        is_base = False
        if not base_set and is_base_spirit(parsed["name"], iid):
            is_base = True
            base_set = True
        parts.append(
            {
                "ingredientId": iid,
                "name": parsed["name"],
                "amountMl": parsed["amountMl"],
                "amountLabel": parsed["amountLabel"],
                "isBase": is_base,
            }
        )
    if garnish:
        gname = garnish
        if not any(gname in p["name"] or p["name"] in gname for p in parts):
            parts.append(
                {
                    "ingredientId": None,
                    "name": gname if len(gname) <= 16 else "装饰",
                    "amountMl": None,
                    "amountLabel": "点缀",
                    "isBase": False,
                }
            )
    if not any(p["isBase"] for p in parts) and parts:
        parts[0]["isBase"] = True
    return parts


def to_drink(item: dict) -> dict:
    slug = item["slug"]
    en = item.get("name_en") or item.get("title") or slug.replace("-", " ").title()
    zh = zh_name(slug, en)
    cat = era_to_cat(item.get("era") or "")
    era_en = (item.get("era") or "").strip() or {
        "cat_iba_unforgettable": "The Unforgettables",
        "cat_iba_contemporary": "Contemporary Classics",
        "cat_iba_new_era": "New Era",
    }[cat]
    garnish_raw = item.get("garnish") or ""
    garnish = zh_garnish(garnish_raw)
    parts = build_recipe(item.get("ingredients") or [], garnish)
    method = item.get("method") or ""
    tags = flavor_tags([p["name"] for p in parts], method)
    abv = estimate_abv(parts, method)
    glass, color = glass_and_color(slug, [p["name"] for p in parts], method)
    did = drink_id(slug)
    image = f"assets/images/drinks/{did}.jpg"
    dest = IMG_DIR / f"{did}.jpg"
    if not dest.exists():
        render(dest, domain="alcohol", glass=glass, color=color, seed=did)
    intro = write_intro(slug, zh, en, era_en, item.get("ingredients") or [], method)
    steps = write_steps(method, garnish, slug)
    summary = write_summary(slug, en, era_en)
    return {
        "id": did,
        "domain": "alcohol",
        "categoryId": cat,
        "nameZh": zh,
        "nameEn": en,
        "summary": summary,
        "intro": intro,
        "abvPercent": abv,
        "featured": slug in FEATURED,
        "imageAsset": image,
        "tips": write_tips(slug, garnish_raw, method),
        "flavorTags": tags,
        "flavorRadar": radar_for([p["name"] for p in parts], method, abv),
        "recipe": parts,
        "steps": steps,
        "_glass": glass,
        "_color": color,
    }


def main() -> None:
    cache = json.loads(CACHE.read_text(encoding="utf-8"))
    cocktails = cache.get("cocktails") or []
    if len(cocktails) < 80:
        raise SystemExit(f"IBA cache too small: {len(cocktails)} (wait for fetch)")
    missing = [c["slug"] for c in cocktails if not c.get("ingredients")]
    if missing:
        raise SystemExit(f"incomplete details: {missing[:8]}")

    old = json.loads(CATALOG.read_text(encoding="utf-8"))
    coffee = [d for d in old["drinks"] if d.get("domain") == "coffee"]
    coffee_cats = [c for c in old["categories"] if c.get("domain") == "coffee"]
    for drink in coffee:
        did = drink["id"]
        glass, color = coffee_glass(did, drink["nameZh"])
        drink["imageAsset"] = f"assets/images/drinks/{did}.jpg"
        dest = IMG_DIR / f"{did}.jpg"
        if not dest.exists():
            render(dest, domain="coffee", glass=glass, color=color, seed=did)

    alcohol = []
    seen_ids: set[str] = set()
    unnamed: list[str] = []
    for item in cocktails:
        slug = item["slug"]
        if slug not in NAMES:
            unnamed.append(f"{slug} ({item.get('name_en')})")
        drink = to_drink(item)
        if drink["id"] in seen_ids:
            continue
        seen_ids.add(drink["id"])
        alcohol.append({k: v for k, v in drink.items() if not k.startswith("_")})

    alcohol.sort(key=lambda d: (d.get("nameEn") or d["nameZh"]).casefold())

    categories = coffee_cats + [
        {"id": "cat_iba_unforgettable", "domain": "alcohol", "name": "不朽经典", "sortOrder": 0, "coverAsset": None},
        {"id": "cat_iba_contemporary", "domain": "alcohol", "name": "当代经典", "sortOrder": 1, "coverAsset": None},
        {"id": "cat_iba_new_era", "domain": "alcohol", "name": "新纪元", "sortOrder": 2, "coverAsset": None},
    ]
    ingredients = []
    for row in INGREDIENTS:
        ingredients.append(
            {
                "id": row[0],
                "kind": row[1],
                "name": row[2],
                "origin": row[3],
                "summary": row[4],
                "body": row[5],
                "flavorTags": row[6],
                "methods": row[7],
                "imageAsset": None,
            }
        )

    catalog = {
        "version": 5,
        "categories": categories,
        "ingredients": ingredients,
        "drinks": coffee + alcohol,
    }
    CATALOG.parent.mkdir(parents=True, exist_ok=True)
    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    keep = {Path(d["imageAsset"]).name for d in coffee + alcohol if d.get("imageAsset")}
    for jpg in IMG_DIR.glob("*.jpg"):
        if jpg.name not in keep:
            jpg.unlink()

    ATTR.parent.mkdir(parents=True, exist_ok=True)
    ATTR.write_text(
        "\n".join(
            [
                "# 图鉴素材致谢",
                "",
                "酒单 102 款与 [IBA World All Cocktails](https://iba-world.com/cocktails/all-cocktails/) 公开名册一一对应。",
                "英文名、分类（The Unforgettables / Contemporary Classics / New Era）与用量取自官网条目。",
                "",
                "IBA 官网照片与长文案受版权保护，App 内配图仍是本地绘制的杯型示意图，不是官网实拍。",
                "介绍与步骤按公开配方结构改写为中文短文，便于对照学习。",
                "",
                f"- 咖啡 {len(coffee)} 款，鸡尾酒 {len(alcohol)} 款",
                "- 图片路径：`assets/images/drinks/{drink.id}.jpg`，id 为 `drink_iba_{slug}`，与官网路径一致",
                "- 种子版本：5",
                "",
            ]
        ),
        encoding="utf-8",
    )
    print(f"coffee {len(coffee)} alcohol {len(alcohol)} images {len(list(IMG_DIR.glob('*.jpg')))}")
    if unnamed:
        print("unmapped names:")
        for line in unnamed:
            print(" ", line)


if __name__ == "__main__":
    main()
