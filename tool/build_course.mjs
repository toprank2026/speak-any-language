// Source of truth for the Chinese course. Run: node tool/build_course.mjs
// Writes assets/content/zh/course.json (levels → units → lessons → words + sentences).
import { writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');

// art helpers
const il = (key) => ({ type: 'illustration', key });
const num = (value) => ({ type: 'number', value });
const glyph = { type: 'glyph' };
const color = (value) => ({ type: 'color', value });
const clock = (h, m) => ({ type: 'clock', h, m });
const weekday = (value) => ({ type: 'weekday', value });
const t3 = (en, ar, zh) => ({ en, ar, zh });

// word: [text, pinyin, en, ar, art]
// sentence: [tokens "我|wǒ 是|shì 学生|xué sheng 。|", en, ar]
const parseTokens = (s) => s.split(' ').map((t) => { const [h, p = ''] = t.split('|'); return [h, p.replace(/_/g, ' ')]; });

const levels = [
  {
    id: 'l1', hsk: 1, color: 'sky',
    title: t3('Level 1 · First steps', 'المستوى 1 · الخطوات الأولى', '第一级 · 入门'),
    units: [
      { id: 'u1', icon: 'hello', color: 'sun',
        title: t3('Hello!', 'مرحبًا!', '你好！'),
        description: t3('Greet people and be polite', 'حيِّ الناس وكن مهذبًا', '打招呼，讲礼貌'),
        lessons: [
          { title: t3('Say hello', 'قل مرحبًا', '问好'),
            words: [['你好', 'nǐ hǎo', 'hello', 'مرحبًا', il('hello')], ['你', 'nǐ', 'you', 'أنت', il('you')], ['好', 'hǎo', 'good', 'جيد', il('pic_good')], ['我', 'wǒ', 'I; me', 'أنا', il('me')], ['很', 'hěn', 'very', 'جدًا', glyph]],
            sentences: [['你好|nǐ_hǎo ！|', 'Hello!', 'مرحبًا!'], ['我|wǒ 很|hěn 好|hǎo 。|', "I'm very well.", 'أنا بخير جدًا.']] },
          { title: t3('Thank you', 'شكرًا', '谢谢'),
            words: [['谢谢', 'xiè xie', 'thank you', 'شكرًا', il('thank_you')], ['不客气', 'bú kè qi', "you're welcome", 'عفوًا', il('welcome')], ['再见', 'zài jiàn', 'goodbye', 'مع السلامة', il('goodbye')]],
            sentences: [['谢谢|xiè_xie 你|nǐ ！|', 'Thank you!', 'شكرًا لك!']] },
          { title: t3('Sorry & please', 'آسف ومن فضلك', '对不起和请'),
            words: [['对不起', 'duì bu qǐ', 'sorry', 'آسف', il('sorry')], ['没关系', 'méi guān xi', "it's OK", 'لا بأس', il('no_problem')], ['请', 'qǐng', 'please', 'من فضلك', il('please')]],
            sentences: [] },
        ] },
      { id: 'u2', icon: 'pic_tree', color: 'grass',
        title: t3('Picture characters', 'حروف مصوَّرة', '象形字'),
        description: t3('Characters that look like what they mean', 'حروف تشبه معانيها', '看图识字'),
        lessons: [
          { title: t3('People', 'الناس', '人'),
            words: [['人', 'rén', 'person', 'شخص', il('pic_person')], ['大', 'dà', 'big', 'كبير', il('pic_big')], ['小', 'xiǎo', 'small', 'صغير', il('pic_small')], ['天', 'tiān', 'sky; day', 'سماء؛ يوم', il('pic_sky')]],
            sentences: [] },
          { title: t3('Sun & moon', 'الشمس والقمر', '日和月'),
            words: [['日', 'rì', 'sun; day', 'شمس؛ يوم', il('pic_sun')], ['月', 'yuè', 'moon; month', 'قمر؛ شهر', il('pic_moon')], ['明', 'míng', 'bright', 'مضيء', il('pic_bright')], ['山', 'shān', 'mountain', 'جبل', il('pic_mountain')]],
            sentences: [] },
          { title: t3('Fire & water', 'النار والماء', '火和水'),
            words: [['火', 'huǒ', 'fire', 'نار', il('pic_fire')], ['水', 'shuǐ', 'water', 'ماء', il('pic_water')], ['木', 'mù', 'tree; wood', 'شجرة؛ خشب', il('pic_tree')], ['林', 'lín', 'woods', 'غابة صغيرة', il('pic_woods')]],
            sentences: [] },
          { title: t3('Doors & mouths', 'أبواب وأفواه', '口和门'),
            words: [['口', 'kǒu', 'mouth', 'فم', il('pic_mouth')], ['门', 'mén', 'door', 'باب', il('pic_door')], ['女', 'nǚ', 'woman', 'امرأة', il('pic_woman')], ['子', 'zǐ', 'child', 'طفل', il('pic_child')]],
            sentences: [] },
        ] },
      { id: 'u3', icon: 'name', color: 'plum',
        title: t3('About me', 'عنّي', '介绍自己'),
        description: t3("Say who you are and where you're from", 'قل من أنت ومن أين أنت', '说说你是谁、从哪里来'),
        lessons: [
          { title: t3('He, she, we', 'هو وهي ونحن', '他、她、我们'),
            words: [['他', 'tā', 'he; him', 'هو', il('he')], ['她', 'tā', 'she; her', 'هي', il('she')], ['我们', 'wǒ men', 'we; us', 'نحن', il('we')], ['他们', 'tā men', 'they; them', 'هم', il('they')]],
            sentences: [] },
          { title: t3('I am…', 'أنا…', '我是……'),
            words: [['是', 'shì', 'to be (am, is, are)', 'يكون', il('yes')], ['不', 'bù', 'not; no', 'لا', il('no')], ['学生', 'xué sheng', 'student', 'طالب', il('student')], ['老师', 'lǎo shī', 'teacher', 'معلم', il('teacher')]],
            sentences: [['我|wǒ 是|shì 学生|xué_sheng 。|', 'I am a student.', 'أنا طالب.'], ['她|tā 是|shì 老师|lǎo_shī 。|', 'She is a teacher.', 'هي معلمة.'], ['他|tā 不|bú 是|shì 老师|lǎo_shī 。|', 'He is not a teacher.', 'هو ليس معلمًا.']] },
          { title: t3('Names', 'الأسماء', '名字'),
            words: [['名字', 'míng zi', 'name', 'اسم', il('name')], ['什么', 'shén me', 'what', 'ماذا؛ ما', il('question')], ['叫', 'jiào', 'to be called', 'يُدعى', il('speak')]],
            sentences: [['你|nǐ 叫|jiào 什么|shén_me 名字|míng_zi ？|', "What's your name?", 'ما اسمك؟'], ['我|wǒ 叫|jiào 大山|Dà_shān 。|', 'My name is Dashan.', 'اسمي داشان.']] },
          { title: t3('Countries', 'البلدان', '国家'),
            words: [['中国', 'Zhōng guó', 'China', 'الصين', il('china')], ['国', 'guó', 'country', 'بلد', il('world')], ['哪', 'nǎ', 'which', 'أيّ', il('question')], ['埃及', 'Āi jí', 'Egypt', 'مصر', glyph]],
            sentences: [['我|wǒ 是|shì 中国|Zhōng_guó 人|rén 。|', 'I am Chinese.', 'أنا صيني.'], ['你|nǐ 是|shì 哪|nǎ 国|guó 人|rén ？|', 'Which country are you from?', 'من أي بلد أنت؟'], ['我|wǒ 是|shì 埃及|Āi_jí 人|rén 。|', 'I am Egyptian.', 'أنا مصري.']] },
        ] },
      { id: 'u4', icon: 'pic_three', color: 'sun',
        title: t3('Numbers', 'الأرقام', '数字'),
        description: t3('Count to ten and ask how many', 'عُدّ إلى عشرة واسأل كم', '从一数到十'),
        lessons: [
          { title: t3('One to five', 'من واحد إلى خمسة', '一到五'),
            words: [['一', 'yī', 'one', 'واحد', num(1)], ['二', 'èr', 'two', 'اثنان', num(2)], ['三', 'sān', 'three', 'ثلاثة', num(3)], ['四', 'sì', 'four', 'أربعة', num(4)], ['五', 'wǔ', 'five', 'خمسة', num(5)]],
            sentences: [] },
          { title: t3('Six to ten', 'من ستة إلى عشرة', '六到十'),
            words: [['六', 'liù', 'six', 'ستة', num(6)], ['七', 'qī', 'seven', 'سبعة', num(7)], ['八', 'bā', 'eight', 'ثمانية', num(8)], ['九', 'jiǔ', 'nine', 'تسعة', num(9)], ['十', 'shí', 'ten', 'عشرة', num(10)]],
            sentences: [] },
          { title: t3('How many?', 'كم؟', '几个？'),
            words: [['几', 'jǐ', 'how many (small numbers)', 'كم (للأعداد الصغيرة)', glyph], ['个', 'gè', 'measure word (general)', 'كلمة عدّ عامة', glyph], ['岁', 'suì', 'years old', 'سنة من العمر', il('birthday')], ['多少', 'duō shao', 'how many; how much', 'كم', il('many')]],
            sentences: [['你|nǐ 几|jǐ 岁|suì ？|', 'How old are you?', 'كم عمرك؟'], ['我|wǒ 八|bā 岁|suì 。|', "I'm eight years old.", 'عمري ثماني سنوات.'], ['三|sān 个|ge 人|rén 。|', 'Three people.', 'ثلاثة أشخاص.']] },
        ] },
      { id: 'u5', icon: 'family', color: 'rose',
        title: t3('Family', 'العائلة', '家人'),
        description: t3('Talk about the people you love', 'تحدّث عن أحبائك', '谈谈你的家人'),
        lessons: [
          { title: t3('Mom & dad', 'أمي وأبي', '爸爸妈妈'),
            words: [['爸爸', 'bà ba', 'dad', 'أب', il('father')], ['妈妈', 'mā ma', 'mom', 'أم', il('mother')], ['家', 'jiā', 'home; family', 'بيت؛ عائلة', il('house')], ['这', 'zhè', 'this', 'هذا', glyph]],
            sentences: [['这|zhè 是|shì 我|wǒ 妈妈|mā_ma 。|', 'This is my mom.', 'هذه أمي.'], ['这|zhè 是|shì 我|wǒ 家|jiā 。|', 'This is my home.', 'هذا بيتي.']] },
          { title: t3('Brothers & sisters', 'الإخوة والأخوات', '兄弟姐妹'),
            words: [['哥哥', 'gē ge', 'older brother', 'أخ أكبر', il('older_brother')], ['姐姐', 'jiě jie', 'older sister', 'أخت كبرى', il('older_sister')], ['弟弟', 'dì di', 'younger brother', 'أخ أصغر', il('younger_brother')], ['妹妹', 'mèi mei', 'younger sister', 'أخت صغرى', il('younger_sister')]],
            sentences: [['她|tā 是|shì 我|wǒ 姐姐|jiě_jie 。|', 'She is my older sister.', 'هي أختي الكبرى.']] },
          { title: t3('My family', 'عائلتي', '我的家'),
            words: [['有', 'yǒu', 'to have', 'يملك؛ لديه', il('gift')], ['没有', 'méi yǒu', 'not have', 'ليس لديه', il('no')], ['儿子', 'ér zi', 'son', 'ابن', il('son')], ['女儿', 'nǚ ér', 'daughter', 'ابنة', il('daughter')]],
            sentences: [['我|wǒ 有|yǒu 一|yí 个|ge 哥哥|gē_ge 。|', 'I have an older brother.', 'لدي أخ أكبر.'], ['我|wǒ 没有|méi_yǒu 妹妹|mèi_mei 。|', "I don't have a younger sister.", 'ليس لدي أخت صغرى.'], ['你|nǐ 家|jiā 有|yǒu 几|jǐ 个|ge 人|rén ？|', 'How many people are in your family?', 'كم شخصًا في عائلتك؟']] },
        ] },
      { id: 'u6', icon: 'noodles', color: 'flame',
        title: t3('Food & drink', 'الطعام والشراب', '吃喝'),
        description: t3('Say what you want to eat and drink', 'قل ما تريد أن تأكل وتشرب', '说说你想吃什么、喝什么'),
        lessons: [
          { title: t3('Eat & drink', 'الأكل والشرب', '吃和喝'),
            words: [['吃', 'chī', 'eat', 'يأكل', il('eat')], ['喝', 'hē', 'drink', 'يشرب', il('drink')], ['水', 'shuǐ', 'water', 'ماء', il('water_glass')], ['茶', 'chá', 'tea', 'شاي', il('tea')]],
            sentences: [['我|wǒ 喝|hē 水|shuǐ 。|', 'I drink water.', 'أنا أشرب الماء.'], ['你|nǐ 喝|hē 茶|chá 吗|ma ？|', 'Do you drink tea?', 'هل تشرب الشاي؟']] },
          { title: t3('Meals', 'الوجبات', '饭菜'),
            words: [['米饭', 'mǐ fàn', 'cooked rice', 'أرز مطبوخ', il('rice')], ['面条', 'miàn tiáo', 'noodles', 'نودلز', il('noodles')], ['苹果', 'píng guǒ', 'apple', 'تفاحة', il('apple')], ['菜', 'cài', 'dish; vegetables', 'طبق؛ خضار', il('vegetables')]],
            sentences: [['我|wǒ 吃|chī 米饭|mǐ_fàn 。|', 'I eat rice.', 'أنا آكل الأرز.'], ['我|wǒ 不|bù 吃|chī 苹果|píng_guǒ 。|', "I don't eat apples.", 'أنا لا آكل التفاح.']] },
          { title: t3("I'd like…", 'أريد…', '我想要……'),
            words: [['想', 'xiǎng', 'want to; think', 'يريد؛ يفكر', il('think')], ['要', 'yào', 'want', 'يريد', glyph], ['咖啡', 'kā fēi', 'coffee', 'قهوة', il('coffee')], ['牛奶', 'niú nǎi', 'milk', 'حليب', il('milk')]],
            sentences: [['我|wǒ 想|xiǎng 喝|hē 咖啡|kā_fēi 。|', 'I want to drink coffee.', 'أريد أن أشرب القهوة.'], ['我|wǒ 要|yào 牛奶|niú_nǎi 。|', 'I want milk.', 'أريد حليبًا.']] },
        ] },
    ],
  },
  {
    id: 'l2', hsk: 1, color: 'grass',
    title: t3('Level 2 · Everyday life', 'المستوى 2 · الحياة اليومية', '第二级 · 日常生活'),
    units: [
      { id: 'u7', icon: 'clock', color: 'teal',
        title: t3('Time', 'الوقت', '时间'),
        description: t3('Days, dates and telling the time', 'الأيام والتواريخ ومعرفة الوقت', '日期和时间'),
        lessons: [
          { title: t3('Today', 'اليوم', '今天'),
            words: [['今天', 'jīn tiān', 'today', 'اليوم', il('today')], ['明天', 'míng tiān', 'tomorrow', 'غدًا', il('tomorrow')], ['昨天', 'zuó tiān', 'yesterday', 'أمس', il('yesterday')]],
            sentences: [['明天|míng_tiān 见|jiàn ！|', 'See you tomorrow!', 'أراك غدًا!'], ['我|wǒ 今天|jīn_tiān 很|hěn 好|hǎo 。|', "I'm well today.", 'أنا بخير اليوم.']] },
          { title: t3('Dates', 'التواريخ', '日期'),
            words: [['年', 'nián', 'year', 'سنة', il('year')], ['号', 'hào', 'day of the month', 'يوم من الشهر', glyph], ['星期', 'xīng qī', 'week', 'أسبوع', il('week')], ['星期一', 'xīng qī yī', 'Monday', 'الاثنين', weekday(1)]],
            sentences: [['今天|jīn_tiān 几|jǐ 号|hào ？|', "What's the date today?", 'ما تاريخ اليوم؟'], ['今天|jīn_tiān 是|shì 星期一|xīng_qī_yī 。|', 'Today is Monday.', 'اليوم هو الاثنين.']] },
          { title: t3('What time is it?', 'كم الساعة؟', '几点了？'),
            words: [['现在', 'xiàn zài', 'now', 'الآن', il('now')], ['点', 'diǎn', "o'clock", 'الساعة (كذا)', clock(3, 0)], ['半', 'bàn', 'half', 'نصف', clock(3, 30)], ['分钟', 'fēn zhōng', 'minute', 'دقيقة', il('time')]],
            sentences: [['现在|xiàn_zài 几|jǐ 点|diǎn ？|', 'What time is it now?', 'كم الساعة الآن؟'], ['现在|xiàn_zài 三|sān 点|diǎn 半|bàn 。|', "It's half past three.", 'الساعة الآن الثالثة والنصف.']] },
        ] },
      { id: 'u8', icon: 'house', color: 'sky',
        title: t3('Places', 'الأماكن', '地方'),
        description: t3('Find your way around town', 'تنقّل في المدينة', '在城市里找地方'),
        lessons: [
          { title: t3('In town', 'في المدينة', '城市里'),
            words: [['学校', 'xué xiào', 'school', 'مدرسة', il('school')], ['医院', 'yī yuàn', 'hospital', 'مستشفى', il('hospital')], ['商店', 'shāng diàn', 'shop', 'متجر', il('shop')], ['饭店', 'fàn diàn', 'restaurant', 'مطعم', il('restaurant')]],
            sentences: [] },
          { title: t3('Where to?', 'إلى أين؟', '去哪里？'),
            words: [['去', 'qù', 'go', 'يذهب', il('go')], ['在', 'zài', 'at; in', 'في', glyph], ['哪里', 'nǎ lǐ', 'where', 'أين', il('map')], ['这里', 'zhè lǐ', 'here', 'هنا', glyph]],
            sentences: [['你|nǐ 去|qù 哪里|nǎ_lǐ ？|', 'Where are you going?', 'إلى أين تذهب؟'], ['我|wǒ 去|qù 学校|xué_xiào 。|', "I'm going to school.", 'أنا ذاهب إلى المدرسة.'], ['我|wǒ 在|zài 医院|yī_yuàn 。|', "I'm at the hospital.", 'أنا في المستشفى.']] },
          { title: t3('Travel', 'السفر', '旅行'),
            words: [['火车站', 'huǒ chē zhàn', 'train station', 'محطة القطار', il('train_station')], ['机场', 'jī chǎng', 'airport', 'مطار', il('airport')], ['酒店', 'jiǔ diàn', 'hotel', 'فندق', il('hotel')], ['北京', 'Běi jīng', 'Beijing', 'بكين', il('city')]],
            sentences: [['我|wǒ 去|qù 机场|jī_chǎng 。|', "I'm going to the airport.", 'أنا ذاهب إلى المطار.'], ['火车站|huǒ_chē_zhàn 在|zài 哪里|nǎ_lǐ ？|', 'Where is the train station?', 'أين محطة القطار؟']] },
        ] },
      { id: 'u9', icon: 'buy', color: 'coral',
        title: t3('Shopping', 'التسوق', '购物'),
        description: t3('Colors, things and prices', 'الألوان والأشياء والأسعار', '颜色、东西和价格'),
        lessons: [
          { title: t3('Colors', 'الألوان', '颜色'),
            words: [['红色', 'hóng sè', 'red', 'أحمر', color('#E53935')], ['白色', 'bái sè', 'white', 'أبيض', color('#FFFFFF')], ['黑色', 'hēi sè', 'black', 'أسود', color('#222222')], ['蓝色', 'lán sè', 'blue', 'أزرق', color('#1E88E5')]],
            sentences: [] },
          { title: t3('Things', 'الأشياء', '东西'),
            words: [['书', 'shū', 'book', 'كتاب', il('book')], ['杯子', 'bēi zi', 'cup', 'كوب', il('cup')], ['手机', 'shǒu jī', 'mobile phone', 'هاتف محمول', il('phone')], ['衣服', 'yī fu', 'clothes', 'ملابس', il('shirt')]],
            sentences: [['这|zhè 是|shì 我|wǒ 的|de 书|shū 。|', 'This is my book.', 'هذا كتابي.'], ['我|wǒ 要|yào 一|yí 个|ge 杯子|bēi_zi 。|', 'I want a cup.', 'أريد كوبًا.']] },
          { title: t3('How much?', 'بكم؟', '多少钱？'),
            words: [['买', 'mǎi', 'buy', 'يشتري', il('buy')], ['钱', 'qián', 'money', 'مال', il('money')], ['块', 'kuài', 'kuai (yuan)', 'كواي (يوان)', glyph], ['贵', 'guì', 'expensive', 'غالٍ', il('expensive')]],
            sentences: [['多少|duō_shao 钱|qián ？|', 'How much is it?', 'بكم هذا؟'], ['太|tài 贵|guì 了|le ！|', 'Too expensive!', 'غالٍ جدًا!'], ['我|wǒ 买|mǎi 这|zhè 个|ge 。|', "I'll buy this one.", 'سأشتري هذا.']] },
        ] },
      { id: 'u10', icon: 'weather', color: 'sky',
        title: t3('Weather & nature', 'الطقس والطبيعة', '天气和自然'),
        description: t3('Talk about the sky and the outdoors', 'تحدّث عن السماء والطبيعة', '聊聊天气和大自然'),
        lessons: [
          { title: t3('Hot & cold', 'حار وبارد', '冷和热'),
            words: [['天气', 'tiān qì', 'weather', 'طقس', il('weather')], ['热', 'rè', 'hot', 'حار', il('hot')], ['冷', 'lěng', 'cold', 'بارد', il('cold')], ['下雨', 'xià yǔ', 'to rain', 'تمطر', il('pic_rain')]],
            sentences: [['今天|jīn_tiān 很|hěn 热|rè 。|', "It's hot today.", 'الجو حار اليوم.'], ['明天|míng_tiān 下雨|xià_yǔ 。|', 'It will rain tomorrow.', 'ستمطر غدًا.']] },
          { title: t3('Rain & snow', 'المطر والثلج', '雨和雪'),
            words: [['雨', 'yǔ', 'rain', 'مطر', il('thunder')], ['雪', 'xuě', 'snow', 'ثلج', il('snow')], ['风', 'fēng', 'wind', 'ريح', il('windy')], ['云', 'yún', 'cloud', 'سحابة', il('pic_cloud')]],
            sentences: [['风|fēng 很|hěn 大|dà 。|', 'The wind is strong.', 'الرياح قوية.']] },
          { title: t3('Outdoors', 'في الطبيعة', '大自然'),
            words: [['太阳', 'tài yáng', 'sun', 'شمس', il('sunny')], ['花', 'huā', 'flower', 'زهرة', il('flower')], ['树', 'shù', 'tree', 'شجرة', il('pic_tree')], ['鸟', 'niǎo', 'bird', 'طائر', il('pic_bird')]],
            sentences: [['太阳|tài_yáng 很|hěn 大|dà 。|', 'The sun is strong.', 'الشمس قوية.']] },
        ] },
      { id: 'u11', icon: 'panda', color: 'grass',
        title: t3('Animals', 'الحيوانات', '动物'),
        description: t3('Pets, farm animals and wild animals', 'الحيوانات الأليفة وحيوانات المزرعة والحيوانات البرية', '宠物、家畜和野生动物'),
        lessons: [
          { title: t3('Pets', 'الحيوانات الأليفة', '宠物'),
            words: [['狗', 'gǒu', 'dog', 'كلب', il('dog')], ['猫', 'māo', 'cat', 'قطة', il('cat')], ['鱼', 'yú', 'fish', 'سمكة', il('pic_fish')], ['喜欢', 'xǐ huan', 'like', 'يحب', il('love')]],
            sentences: [['我|wǒ 喜欢|xǐ_huan 猫|māo 。|', 'I like cats.', 'أنا أحب القطط.'], ['你|nǐ 喜欢|xǐ_huan 狗|gǒu 吗|ma ？|', 'Do you like dogs?', 'هل تحب الكلاب؟']] },
          { title: t3('On the farm', 'في المزرعة', '农场'),
            words: [['马', 'mǎ', 'horse', 'حصان', il('pic_horse')], ['牛', 'niú', 'cow; ox', 'بقرة؛ ثور', il('pic_ox')], ['羊', 'yáng', 'sheep', 'خروف', il('pic_sheep')], ['猪', 'zhū', 'pig', 'خنزير', il('pig')]],
            sentences: [] },
          { title: t3('In the wild', 'في البرية', '野生动物'),
            words: [['熊猫', 'xióng māo', 'panda', 'باندا', il('panda')], ['老虎', 'lǎo hǔ', 'tiger', 'نمر', il('tiger')], ['猴子', 'hóu zi', 'monkey', 'قرد', il('monkey')], ['大象', 'dà xiàng', 'elephant', 'فيل', il('elephant')]],
            sentences: [['熊猫|xióng_māo 吃|chī 什么|shén_me ？|', 'What do pandas eat?', 'ماذا تأكل الباندا؟']] },
        ] },
    ],
  },
  {
    id: 'l3', hsk: 2, color: 'flame',
    title: t3('Level 3 · Out and about', 'المستوى 3 · في الخارج', '第三级 · 出行与休闲'),
    units: [
      { id: 'u12', icon: 'taxi', color: 'sun',
        title: t3('Getting around', 'التنقّل', '出行'),
        description: t3('Vehicles and directions', 'المركبات والاتجاهات', '交通和方向'),
        lessons: [
          { title: t3('Vehicles', 'المركبات', '交通工具'),
            words: [['车', 'chē', 'vehicle; car', 'مركبة؛ سيارة', il('pic_vehicle')], ['出租车', 'chū zū chē', 'taxi', 'سيارة أجرة', il('taxi')], ['飞机', 'fēi jī', 'airplane', 'طائرة', il('plane')], ['火车', 'huǒ chē', 'train', 'قطار', il('train')]],
            sentences: [] },
          { title: t3('On the move', 'في الطريق', '出发'),
            words: [['坐', 'zuò', 'sit; take (transport)', 'يجلس؛ يركب', il('sit')], ['开车', 'kāi chē', 'drive', 'يقود سيارة', il('car')], ['走', 'zǒu', 'walk', 'يمشي', il('walk')], ['来', 'lái', 'come', 'يأتي', il('come')]],
            sentences: [['我|wǒ 坐|zuò 飞机|fēi_jī 去|qù 北京|Běi_jīng 。|', "I'm flying to Beijing.", 'سأسافر إلى بكين بالطائرة.'], ['他|tā 开车|kāi_chē 。|', 'He drives.', 'هو يقود السيارة.'], ['你|nǐ 来|lái 吗|ma ？|', 'Are you coming?', 'هل ستأتي؟']] },
          { title: t3('Directions', 'الاتجاهات', '方向'),
            words: [['左边', 'zuǒ bian', 'left side', 'جهة اليسار', glyph], ['右边', 'yòu bian', 'right side', 'جهة اليمين', glyph], ['前面', 'qián mian', 'in front', 'أمام', il('go')], ['远', 'yuǎn', 'far', 'بعيد', il('map')]],
            sentences: [['学校|xué_xiào 很|hěn 远|yuǎn 吗|ma ？|', 'Is the school far?', 'هل المدرسة بعيدة؟'], ['商店|shāng_diàn 在|zài 右边|yòu_bian 。|', 'The shop is on the right.', 'المتجر على اليمين.']] },
        ] },
      { id: 'u13', icon: 'play', color: 'plum',
        title: t3('Free time', 'وقت الفراغ', '休闲'),
        description: t3('Hobbies and friends', 'الهوايات والأصدقاء', '爱好和朋友'),
        lessons: [
          { title: t3('Hobbies', 'الهوايات', '爱好'),
            words: [['看书', 'kàn shū', 'read (books)', 'يقرأ كتابًا', il('read')], ['电影', 'diàn yǐng', 'movie', 'فيلم', il('cinema')], ['音乐', 'yīn yuè', 'music', 'موسيقى', il('listen')], ['运动', 'yùn dòng', 'sports; exercise', 'رياضة', il('ball')]],
            sentences: [['我|wǒ 喜欢|xǐ_huan 看书|kàn_shū 。|', 'I like reading.', 'أحب القراءة.'], ['我们|wǒ_men 去|qù 看|kàn 电影|diàn_yǐng 吧|ba ！|', "Let's go see a movie!", 'لنذهب لمشاهدة فيلم!']] },
          { title: t3('Activities', 'الأنشطة', '活动'),
            words: [['唱歌', 'chàng gē', 'sing', 'يغني', il('sing')], ['跳舞', 'tiào wǔ', 'dance', 'يرقص', il('dance')], ['游泳', 'yóu yǒng', 'swim', 'يسبح', il('swim')], ['睡觉', 'shuì jiào', 'sleep', 'ينام', il('sleep')]],
            sentences: [['她|tā 喜欢|xǐ_huan 唱歌|chàng_gē 。|', 'She likes singing.', 'هي تحب الغناء.'], ['我|wǒ 想|xiǎng 去|qù 游泳|yóu_yǒng 。|', 'I want to go swimming.', 'أريد أن أذهب للسباحة.']] },
          { title: t3('Friends', 'الأصدقاء', '朋友'),
            words: [['朋友', 'péng you', 'friend', 'صديق', il('friends')], ['一起', 'yì qǐ', 'together', 'معًا', il('we')], ['玩', 'wán', 'play; have fun', 'يلعب؛ يستمتع', il('play')], ['高兴', 'gāo xìng', 'happy', 'سعيد', il('happy')]],
            sentences: [['我们|wǒ_men 是|shì 朋友|péng_you 。|', 'We are friends.', 'نحن أصدقاء.'], ['我们|wǒ_men 一起|yì_qǐ 玩|wán 吧|ba ！|', "Let's play together!", 'لنلعب معًا!'], ['认识|rèn_shi 你|nǐ 很|hěn 高兴|gāo_xìng ！|', 'Nice to meet you!', 'سعيد بلقائك!']] },
        ] },
    ],
  },
];

const course = {
  language: 'zh',
  levels: levels.map((lv) => ({
    ...lv,
    units: lv.units.map((u) => ({
      ...u,
      lessons: u.lessons.map((l, li) => {
        const id = `${u.id}l${li + 1}`;
        return {
          id,
          title: l.title,
          words: l.words.map(([text, pinyin, en, ar, art], i) => ({ id: `w_${id}_${i + 1}`, text, pinyin, meaning: { en, ar }, art })),
          sentences: l.sentences.map(([tokens, en, ar], i) => ({ id: `s_${id}_${i + 1}`, tokens: parseTokens(tokens), meaning: { en, ar } })),
        };
      }),
    })),
  })),
};

mkdirSync(join(root, 'assets', 'content', 'zh'), { recursive: true });
writeFileSync(join(root, 'assets', 'content', 'zh', 'course.json'), JSON.stringify(course, null, 1));
const lessons = course.levels.flatMap((l) => l.units.flatMap((u) => u.lessons));
console.log(`course.json: ${course.levels.length} levels, ${lessons.length} lessons, ${lessons.reduce((a, l) => a + l.words.length, 0)} words, ${lessons.reduce((a, l) => a + l.sentences.length, 0)} sentences`);
