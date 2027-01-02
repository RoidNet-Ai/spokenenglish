#!/usr/bin/env python3
"""Writes assets/content/course.json from the course data below.

The JSON is the app's whole content. It is generated from this file so the
course can be counted, checked and regenerated without hand-editing JSON:
`python3 tools/gen_content.py` rewrites the asset and must reproduce the
committed file byte for byte (the shared check regenerates and diffs it).

Every item carries:
  en    the English the learner says
  ar    its meaning in simple Modern Standard Arabic (no dialect)
  pron  how it sounds, written in Arabic letters
Numbers are Latin 0-9 everywhere, in both languages.
"""
import json
import os
import re

SECTIONS = []

# An English sentence inside an Arabic paragraph drags its own question mark or
# full stop into the Arabic direction run, where it renders at the wrong end of
# the line. Wrapping the English run in LRI (U+2066) ... PDI (U+2069) isolates
# it, so the mark stays with the sentence it belongs to.
_LTR_RUN = re.compile(r"[A-Za-z][\x20-\x7E]*")


def iso(text):
    def repl(m):
        run = m.group(0).rstrip()
        tail = m.group(0)[len(run):]
        return "\u2066" + run + "\u2069" + tail

    return _LTR_RUN.sub(repl, text)


def section(sid, title_en, title_ar, desc_ar, lessons):
    SECTIONS.append({
        "id": sid,
        "title_en": title_en,
        "title_ar": title_ar,
        "desc_ar": desc_ar,
        "lessons": lessons,
    })


def lesson(lid, title_en, title_ar, goal_ar, tip_ar, dialogue, phrases):
    return {
        "id": lid,
        "title_en": title_en,
        "title_ar": title_ar,
        "goal_ar": goal_ar,
        "tip_ar": tip_ar,
        "dialogue": [{"spk": s, "en": e, "ar": a, "pron": p} for (s, e, a, p) in dialogue],
        "phrases": [{"en": e, "ar": a, "pron": p} for (e, a, p) in phrases],
    }


# ---------------------------------------------------------------- 1 greetings
section(
    "greetings", "Greetings & Introductions", "التحيات والتعريف بالنفس",
    "أول ما تحتاجه في أي لقاء: تحية واضحة، وتعريف بنفسك، وسؤال عن الحال، ووداع مهذب.",
    [
        lesson(
            "greetings-1", "Saying hello", "إلقاء التحية",
            "تستطيع أن تحيي شخصًا في الصباح أو المساء وتجيب عن التحية.",
            "في الإنجليزية التحية سؤال في شكلها، لكنها ليست سؤالًا حقيقيًا. جوابها تحية مثلها.",
            [
                ("A", "Good morning!", "صباح الخير!", "غود مورنِنغ!"),
                ("B", "Good morning! How are you?", "صباح الخير! كيف حالك؟", "غود مورنِنغ! هاو آر يو؟"),
                ("A", "I'm fine, thank you. And you?", "أنا بخير، شكرًا. وأنت؟", "آيم فاين، ثانك يو. آند يو؟"),
                ("B", "I'm fine too, thanks.", "أنا بخير أيضًا، شكرًا.", "آيم فاين تو، ثانكس."),
            ],
            [
                ("Hello!", "مرحبًا!", "هَلو!"),
                ("Hi, nice to see you.", "أهلًا، سعيد برؤيتك.", "هاي، نايس تو سي يو."),
                ("Good evening.", "مساء الخير.", "غود إيفنِنغ."),
                ("How is it going?", "كيف الأمور؟", "هاو إز إت غوينغ؟"),
            ],
        ),
        lesson(
            "greetings-2", "Introducing yourself", "التعريف بنفسك",
            "تستطيع أن تقول اسمك وبلدك وعملك، وتسأل الشخص الآخر عن اسمه.",
            "نقول I am ثم الاسم. وللسؤال عن الاسم نقول What is your name? وليس How is your name?",
            [
                ("A", "Hi, I'm Omar. What's your name?", "أهلًا، أنا عمر. ما اسمك؟", "هاي، آيم عُمر. واتس يور نيم؟"),
                ("B", "I'm Sara. Nice to meet you.", "أنا سارة. سعيد بلقائك.", "آيم سارة. نايس تو ميت يو."),
                ("A", "Nice to meet you too. Where are you from?", "سعيد بلقائك أيضًا. من أين أنت؟", "نايس تو ميت يو تو. وير آر يو فروم؟"),
                ("B", "I'm from Jordan, but I live in Istanbul.", "أنا من الأردن، لكنني أعيش في إسطنبول.", "آيم فروم جوردان، بت آي ليف إن إسطنبول."),
            ],
            [
                ("My name is Ahmed.", "اسمي أحمد.", "ماي نيم إز أحمد."),
                ("I work as an engineer.", "أعمل مهندسًا.", "آي وورك آز آن إنجنير."),
                ("I'm here for work.", "أنا هنا للعمل.", "آيم هير فور وورك."),
                ("This is my colleague, Ali.", "هذا زميلي علي.", "ذِس إز ماي كوليغ، علي."),
            ],
        ),
        lesson(
            "greetings-3", "Asking about someone", "السؤال عن الحال",
            "تستطيع أن تسأل عن شخص وتفهم الجواب القصير وتكمل الحديث.",
            "بعد How are you? يأتي جواب قصير: I'm good أو I'm tired. لا نعيد السؤال بنفس الكلمات دائمًا.",
            [
                ("A", "How are you today?", "كيف حالك اليوم؟", "هاو آر يو توداي؟"),
                ("B", "Not bad, a little tired. And you?", "لا بأس، متعب قليلًا. وأنت؟", "نوت باد، آ ليتل تايرد. آند يو؟"),
                ("A", "I'm good, thanks. Busy week.", "أنا بخير، شكرًا. أسبوع مزدحم.", "آيم غود، ثانكس. بيزي ويك."),
                ("B", "Same here. Take care!", "وأنا كذلك. اعتنِ بنفسك!", "سيم هير. تيك كير!"),
            ],
            [
                ("How have you been?", "كيف كنت خلال هذه الفترة؟", "هاو هاف يو بين؟"),
                ("I'm doing well, thank you.", "أنا بخير، شكرًا لك.", "آيم دوينغ ويل، ثانك يو."),
                ("Long time no see!", "لم نتقابل منذ وقت طويل!", "لونغ تايم نو سي!"),
                ("I hope you are well.", "أتمنى أن تكون بخير.", "آي هوب يو آر ويل."),
            ],
        ),
        lesson(
            "greetings-4", "Saying goodbye", "الوداع",
            "تستطيع أن تنهي حديثًا بلطف وتتفق على لقاء آخر.",
            "See you later تعني إلى لقاء قريب، ولا تحتاج وقتًا محددًا. أما See you tomorrow فتحتاج يومًا معروفًا.",
            [
                ("A", "I have to go now. See you later!", "عليّ أن أذهب الآن. أراك لاحقًا!", "آي هاف تو غو ناو. سي يو ليتر!"),
                ("B", "See you! It was nice talking to you.", "أراك! كان حديثًا لطيفًا معك.", "سي يو! إت واز نايس توكينغ تو يو."),
                ("A", "Let's meet next week.", "لنتقابل الأسبوع القادم.", "ليتس ميت نيكست ويك."),
                ("B", "Sounds good. Have a nice day!", "يبدو جيدًا. أتمنى لك يومًا سعيدًا!", "ساوندز غود. هاف آ نايس داي!"),
            ],
            [
                ("Goodbye, take care.", "وداعًا، اعتنِ بنفسك.", "غودباي، تيك كير."),
                ("Talk to you soon.", "سأتحدث معك قريبًا.", "توك تو يو سون."),
                ("Have a good evening.", "أتمنى لك مساءً طيبًا.", "هاف آ غود إيفنِنغ."),
                ("Thanks for your time.", "شكرًا على وقتك.", "ثانكس فور يور تايم."),
            ],
        ),
    ],
)

# --------------------------------------------------------------- 2 directions
section(
    "directions", "Asking for Directions", "السؤال عن الاتجاهات",
    "كيف تسأل عن مكان، وتفهم الجواب، وتستخدم المواصلات أو التاكسي بثقة.",
    [
        lesson(
            "directions-1", "Where is the place?", "أين المكان؟",
            "تستطيع أن تسأل عن أي مكان قريب بأدب وتفهم أول جواب.",
            "نبدأ السؤال بـ Excuse me لتجذب الانتباه، ثم Where is...? ونضع اسم المكان بعدها.",
            [
                ("A", "Excuse me, where is the train station?", "عفوًا، أين محطة القطار؟", "إكسكيوز مي، وير إز ذا ترين ستايشن؟"),
                ("B", "It's near the main square.", "إنها قرب الساحة الرئيسية.", "إتس نير ذا مين سكوير."),
                ("A", "Is it far from here?", "هل هي بعيدة من هنا؟", "إز إت فار فروم هير؟"),
                ("B", "No, about five minutes on foot.", "لا، نحو خمس دقائق سيرًا.", "نو، أباوت فايف مينتس أون فوت."),
            ],
            [
                ("Excuse me, can you help me?", "عفوًا، هل يمكنك مساعدتي؟", "إكسكيوز مي، كان يو هيلب مي؟"),
                ("Where is the nearest pharmacy?", "أين أقرب صيدلية؟", "وير إز ذا نيَرست فارماسي؟"),
                ("How do I get to the airport?", "كيف أصل إلى المطار؟", "هاو دو آي غيت تو ذي إيربورت؟"),
                ("Is there a bank around here?", "هل يوجد مصرف قريب من هنا؟", "إز ذير آ بانك أراوند هير؟"),
            ],
        ),
        lesson(
            "directions-2", "Understanding the answer", "فهم الجواب",
            "تستطيع أن تفهم كلمات الاتجاه الأساسية وتطلب إعادة أو توضيحًا.",
            "أهم أربع كلمات: left يسار، right يمين، straight مستقيم، behind خلف. اطلب الإعادة بـ Could you repeat that?",
            [
                ("A", "Go straight, then turn right at the light.", "امشِ مستقيمًا، ثم انعطف يمينًا عند الإشارة.", "غو ستريت، ذِن تيرن رايت آت ذا لايت."),
                ("B", "Sorry, could you repeat that slowly?", "عذرًا، هل يمكنك إعادة ذلك ببطء؟", "سوري، كود يو ريبِت ذات سلو لي؟"),
                ("A", "Yes. Straight, then right.", "نعم. مستقيم، ثم يمين.", "يس. ستريت، ذِن رايت."),
                ("B", "Thank you. On the left or the right?", "شكرًا. على اليسار أم اليمين؟", "ثانك يو. أون ذا ليفت أور ذا رايت؟"),
            ],
            [
                ("Turn left at the corner.", "انعطف يسارًا عند الزاوية.", "تيرن ليفت آت ذا كورنر."),
                ("It's on your right.", "إنه على يمينك.", "إتس أون يور رايت."),
                ("It's behind the mosque.", "إنه خلف المسجد.", "إتس بِهايند ذا موسك."),
                ("It's next to the supermarket.", "إنه بجانب السوق.", "إتس نيكست تو ذا سوبرماركت."),
            ],
        ),
        lesson(
            "directions-3", "Public transport", "المواصلات العامة",
            "تستطيع أن تسأل عن خط الباص أو المترو وتشتري تذكرة.",
            "نستخدم Which line للخط، وHow much للتذكرة، وWhere do I change للتبديل بين خطين.",
            [
                ("A", "Which bus goes to the city center?", "أي باص يذهب إلى وسط المدينة؟", "ويتش باص غوز تو ذا سيتي سنتر؟"),
                ("B", "Number 12, from that stop.", "رقم 12، من تلك المحطة.", "نمبر تويلف، فروم ذات ستوب."),
                ("A", "How much is a ticket?", "كم سعر التذكرة؟", "هاو ماتش إز آ تيكِت؟"),
                ("B", "Two dollars. You can pay by card.", "دولارين. يمكنك الدفع بالبطاقة.", "تو دولارز. يو كان باي باي كارد."),
            ],
            [
                ("Where do I change lines?", "أين أبدّل الخط؟", "وير دو آي تشينج لاينز؟"),
                ("Does this bus stop at the museum?", "هل يتوقف هذا الباص عند المتحف؟", "داز ذِس باص ستوب آت ذا ميوزيم؟"),
                ("One ticket, please.", "تذكرة واحدة، من فضلك.", "وان تيكِت، بليز."),
                ("What time is the last train?", "ما وقت آخر قطار؟", "وات تايم إز ذا لاست ترين؟"),
            ],
        ),
        lesson(
            "directions-4", "Taxi and ride apps", "التاكسي وتطبيقات النقل",
            "تستطيع أن تطلب سيارة وتحدد الوجهة وتتفق على السعر.",
            "قل الوجهة بعد To، مثال: To the airport, please. وللسؤال عن السعر: How much to the airport?",
            [
                ("A", "To this address, please.", "إلى هذا العنوان، من فضلك.", "تو ذِس أدريس، بليز."),
                ("B", "Sure. About twenty minutes.", "بالتأكيد. نحو عشرين دقيقة.", "شور. أباوت توينتي مينتس."),
                ("A", "How much will it cost?", "كم ستكلف؟", "هاو ماتش ويل إت كوست؟"),
                ("B", "Around fifteen dollars, with traffic.", "نحو خمسة عشر دولارًا مع الزحام.", "أراوند فيفتين دولارز، وِث ترافِك."),
            ],
            [
                ("Please stop here.", "توقف هنا من فضلك.", "بليز ستوب هير."),
                ("Can you wait for five minutes?", "هل يمكنك الانتظار خمس دقائق؟", "كان يو ويت فور فايف مينتس؟"),
                ("I'm in a hurry, please.", "أنا مستعجل، من فضلك.", "آيم إن آ هَري، بليز."),
                ("Keep the change.", "احتفظ بالباقي.", "كيب ذا تشينج."),
            ],
        ),
    ],
)

# ------------------------------------------------------------------ 3 airport
section(
    "airport", "Airport & Travel", "المطار والسفر",
    "من مكتب التسجيل إلى الوصول: عبارات المطار التي تحتاجها في كل رحلة.",
    [
        lesson(
            "airport-1", "Check-in", "تسجيل الوصول",
            "تستطيع أن تسجل وصولك وتعطي حقيبتك وتختار مقعدك.",
            "في مكتب التسجيل يقولون passport جواز السفر وboarding pass بطاقة الصعود. اسمع الكلمتين دائمًا.",
            [
                ("A", "Good morning. Passport and ticket, please.", "صباح الخير. جواز السفر والتذكرة، من فضلك.", "غود مورنِنغ. باسبورت آند تيكِت، بليز."),
                ("B", "Here you are. One bag to check in.", "تفضل. حقيبة واحدة للتسجيل.", "هير يو آر. وان باغ تو تشيك إن."),
                ("A", "Window or aisle?", "نافذة أم ممر؟", "ويندو أور آيل؟"),
                ("B", "Aisle, please. What time is boarding?", "ممر، من فضلك. ما وقت الصعود؟", "آيل، بليز. وات تايم إز بوردينغ؟"),
            ],
            [
                ("I would like to check in, please.", "أريد تسجيل الوصول، من فضلك.", "آي وود لايك تو تشيك إن، بليز."),
                ("I have one carry-on bag.", "لدي حقيبة يد واحدة.", "آي هاف وان كاري أون باغ."),
                ("Can I have an extra bag tag?", "هل يمكنني الحصول على بطاقة حقيبة إضافية؟", "كان آي هاف آن إكسترا باغ تاغ؟"),
                ("Where is the gate?", "أين البوابة؟", "وير إز ذا غيت؟"),
            ],
        ),
        lesson(
            "airport-2", "Security and boarding", "التفتيش والصعود",
            "تستطيع أن تمر من التفتيش وتفهم تعليمات الصعود.",
            "في التفتيش يطلبون منك أن تضع الأشياء في الصندوق: put it in the tray. استخدم please دائمًا.",
            [
                ("A", "Please put your laptop in the tray.", "ضع حاسوبك في الصندوق من فضلك.", "بليز بوت يور لابتوب إن ذا تري."),
                ("B", "Do I need to take off my shoes?", "هل عليّ خلع حذائي؟", "دو آي نيد تو تيك أوف ماي شوز؟"),
                ("A", "No, you don't. Boarding starts at nine.", "لا، ليس عليك. يبدأ الصعود عند التاسعة.", "نو، يو دونت. بوردينغ ستارتس آت ناين."),
                ("B", "Thank you. Which gate is it?", "شكرًا. أي بوابة هي؟", "ثانك يو. ويتش غيت إز إت؟"),
            ],
            [
                ("Is this the line for boarding?", "هل هذا صف الصعود؟", "إز ذِس ذا لاين فور بوردينغ؟"),
                ("Here is my boarding pass.", "هذه بطاقة صعودي.", "هير إز ماي بوردينغ باس."),
                ("I have a connecting flight.", "لدي رحلة متابعة.", "آي هاف آ كونكتينغ فلايت."),
                ("Where can I fill my water bottle?", "أين يمكنني تعبئة قارورة الماء؟", "وير كان آي فيل ماي ووتر بوتل؟"),
            ],
        ),
        lesson(
            "airport-3", "Arrival and passport control", "الوصول ومراقبة الجوازات",
            "تستطيع أن تجيب عن أسئلة ضابط الجوازات بجمل قصيرة واضحة.",
            "الأسئلة هنا قصيرة: purpose of your visit سبب الزيارة، how long مدة الإقامة، where are you staying مكان الإقامة. أجب بجملة واحدة.",
            [
                ("A", "What is the purpose of your visit?", "ما سبب زيارتك؟", "وات إز ذا بيربَس أوف يور فيزِت؟"),
                ("B", "I'm here for tourism, for ten days.", "أنا هنا للسياحة، عشرة أيام.", "آيم هير فور توريزم، فور تين دايز."),
                ("A", "Where are you staying?", "أين تقيم؟", "وير آر يو ستايِنغ؟"),
                ("B", "At a hotel in the city center. Here is the booking.", "في فندق في وسط المدينة. هذا الحجز.", "آت آ هوتيل إن ذا سيتي سنتر. هير إز ذا بوكينغ."),
            ],
            [
                ("I'm travelling alone.", "أسافر وحدي.", "آيم ترافلينغ ألون."),
                ("I'm travelling with my family.", "أسافر مع عائلتي.", "آيم ترافلينغ وِث ماي فاميلي."),
                ("I will stay for one week.", "سأقيم أسبوعًا واحدًا.", "آي ويل ستاي فور وان ويك."),
                ("This is my return ticket.", "هذه تذكرة عودتي.", "ذِس إز ماي ريتيرن تيكِت."),
            ],
        ),
        lesson(
            "airport-4", "Lost luggage", "الحقيبة المفقودة",
            "تستطيع أن تبلّغ عن حقيبة لم تصل وتصفها بدقة.",
            "لوصف الحقيبة استخدم كلمات بسيطة: colour، size، wheels. ورقم الرحلة مهم جدًا في الشكوى.",
            [
                ("A", "My bag did not arrive. Where can I report it?", "لم تصل حقيبتي. أين أبلّغ؟", "ماي باغ دِد نوت أرايڤ. وير كان آي ريبورت إت؟"),
                ("B", "At the counter over there. Your flight number?", "عند المكتب هناك. رقم رحلتك؟", "آت ذا كاونتر أوفر ذير. يور فلايت نمبر؟"),
                ("A", "Flight 348 from Cairo. It's a large black bag.", "الرحلة 348 من القاهرة. إنها حقيبة سوداء كبيرة.", "فلايت ثري فور إيت فروم كايرو. إتس آ لارج بلاك باغ."),
                ("B", "Fill in this form and keep this number.", "املأ هذا النموذج واحتفظ بهذا الرقم.", "فيل إن ذِس فورم آند كيب ذِس نمبر."),
            ],
            [
                ("My suitcase is missing.", "حقيبتي مفقودة.", "ماي سوتكيس إز ميسينغ."),
                ("It has a red tag.", "عليها بطاقة حمراء.", "إت هاز آ ريد تاغ."),
                ("How long will it take?", "كم ستستغرق العملية؟", "هاو لونغ ويل إت تيك؟"),
                ("Please call me on this number.", "اتصل بي على هذا الرقم من فضلك.", "بليز كول مي أون ذِس نمبر."),
            ],
        ),
    ],
)

# -------------------------------------------------------------------- 4 hotel
section(
    "hotel", "Hotel", "الفندق",
    "حجز الغرفة وتسجيل الوصول وحل المشاكل والدفع عند المغادرة.",
    [
        lesson(
            "hotel-1", "Booking a room", "حجز غرفة",
            "تستطيع أن تحجز غرفة وتحدد عدد الليالي ونوع السرير.",
            "نقول for two nights لمدة ليلتين. وa double room غرفة بسرير مزدوج، a twin room غرفة بسريرين.",
            [
                ("A", "I'd like to book a room for three nights.", "أريد حجز غرفة لثلاث ليالٍ.", "آيد لايك تو بوك آ روم فور ثري نايتس."),
                ("B", "A single or a double?", "فردية أم مزدوجة؟", "آ سينغل أور آ دابل؟"),
                ("A", "A double room, with breakfast.", "غرفة مزدوجة مع الفطور.", "آ دابل روم، وِث بريكفاست."),
                ("B", "That's ninety dollars a night.", "ذلك تسعون دولارًا لليلة.", "ذاتس ناينتي دولارز آ نايت."),
            ],
            [
                ("Do you have any rooms available?", "هل لديكم غرف متاحة؟", "دو يو هاف إني رومز أفيلابل؟"),
                ("Is breakfast included?", "هل الفطور مشمول؟", "إز بريكفاست إنكلودِد؟"),
                ("I need a quiet room, please.", "أحتاج غرفة هادئة، من فضلك.", "آي نيد آ كوايِت روم، بليز."),
                ("Can I pay at the hotel?", "هل يمكنني الدفع في الفندق؟", "كان آي باي آت ذا هوتيل؟"),
            ],
        ),
        lesson(
            "hotel-2", "Check-in", "تسجيل الوصول",
            "تستطيع أن تسجل وصولك وتعرف وقت الفطور والواي فاي.",
            "عند الوصول قل I have a reservation باسمك. ثم اسأل عن Wi-Fi password وكلمة breakfast time.",
            [
                ("A", "Hello, I have a reservation under Salem.", "مرحبًا، لدي حجز باسم سالم.", "هَلو، آي هاف آ ريزيرفيشن أندر سالم."),
                ("B", "Yes, room 402. Here is your key.", "نعم، الغرفة 402. هذا مفتاحك.", "يس، روم فور أو تو. هير إز يور كي."),
                ("A", "What time is breakfast?", "ما وقت الفطور؟", "وات تايم إز بريكفاست؟"),
                ("B", "From 7 to 10 in the morning.", "من 7 إلى 10 صباحًا.", "فروم سيفن تو تين إن ذا مورنِنغ."),
            ],
            [
                ("I'd like to check in, please.", "أريد تسجيل الوصول، من فضلك.", "آيد لايك تو تشيك إن، بليز."),
                ("What is the Wi-Fi password?", "ما كلمة سر الواي فاي؟", "وات إز ذا واي فاي باسوورد؟"),
                ("Is there a lift?", "هل يوجد مصعد؟", "إز ذير آ ليفت؟"),
                ("Can I leave my bags here?", "هل يمكنني ترك حقائبي هنا؟", "كان آي ليف ماي باغز هير؟"),
            ],
        ),
        lesson(
            "hotel-3", "Problems in the room", "مشاكل في الغرفة",
            "تستطيع أن تشرح مشكلة في الغرفة وتطلب حلًا واضحًا.",
            "اذكر المشكلة ثم اطلب الحل: The air conditioner is not working. Could you send someone?",
            [
                ("A", "The air conditioner is not working.", "المكيف لا يعمل.", "ذا إير كونديشنر إز نوت ووركينغ."),
                ("B", "I'm sorry. I'll send someone now.", "أنا آسف. سأرسل أحدًا الآن.", "آيم سوري. آيل سيند ساموان ناو."),
                ("A", "Also, the room is noisy at night.", "أيضًا، الغرفة مزعجة في الليل.", "أولسو، ذا روم إز نويزي آت نايت."),
                ("B", "We can move you to another room.", "يمكننا نقلّك إلى غرفة أخرى.", "وي كان موڤ يو تو أنَذر روم."),
            ],
            [
                ("There is no hot water.", "لا يوجد ماء ساخن.", "ذير إز نو هوت ووتر."),
                ("The towel is missing.", "المنشفة غير موجودة.", "ذا تاول إز ميسينغ."),
                ("Could you bring an extra pillow?", "هل يمكنك إحضار وسادة إضافية؟", "كود يو برينغ آن إكسترا بيلو؟"),
                ("Can I change rooms, please?", "هل يمكنني تغيير الغرفة، من فضلك؟", "كان آي تشينج رومز، بليز؟"),
            ],
        ),
        lesson(
            "hotel-4", "Check-out", "تسجيل المغادرة",
            "تستطيع أن تسأل عن الفاتورة وتدفع وتطلب سيارة للمطار.",
            "اطلب الفاتورة: Could I have the bill? وتأكد من المبلغ قبل الدفع: Is everything included?",
            [
                ("A", "I'd like to check out, please.", "أريد تسجيل المغادرة، من فضلك.", "آيد لايك تو تشيك آوت، بليز."),
                ("B", "Of course. Room 402, four nights.", "بالطبع. الغرفة 402، أربع ليالٍ.", "أوف كورس. روم فور أو تو، فور نايتس."),
                ("A", "Could I have the bill?", "هل يمكنني الحصول على الفاتورة؟", "كود آي هاف ذا بيل؟"),
                ("B", "Here it is. Everything is included.", "تفضل. كل شيء مشمول.", "هير إت إز. إفريثينغ إز إنكلودِد."),
            ],
            [
                ("I'm checking out today.", "أسجل المغادرة اليوم.", "آيم تشيكينغ آوت توداي."),
                ("Can you call a taxi for me?", "هل يمكنك طلب تاكسي لي؟", "كان يو كول آ تاكسي فور مي؟"),
                ("Could I have a receipt?", "هل يمكنني الحصول على إيصال؟", "كود آي هاف آ ريسيت؟"),
                ("Thank you, everything was great.", "شكرًا، كان كل شيء رائعًا.", "ثانك يو، إفريثينغ واز غريت."),
            ],
        ),
    ],
)

# --------------------------------------------------------------- 5 restaurant
section(
    "restaurant", "Restaurant & Café", "المطعم والمقهى",
    "الطلب من القائمة والسؤال عن المكونات والدفع بلا ارتباك.",
    [
        lesson(
            "restaurant-1", "Ordering food", "طلب الطعام",
            "تستطيع أن تطلب طبقًا وتحدد الكمية وتطلب مشروبًا.",
            "نقول I'll have للطلب. وa table for two لطاولة لشخصين. الطلب دائمًا ينتهي بـ please.",
            [
                ("A", "A table for two, please.", "طاولة لشخصين، من فضلك.", "آ تيبل فور تو، بليز."),
                ("B", "This way, please. Are you ready to order?", "من هنا، من فضلك. هل أنت مستعد للطلب؟", "ذِس وي، بليز. آر يو ريدي تو أوردر؟"),
                ("A", "Yes. I'll have the chicken, and water.", "نعم. سآخذ الدجاج، وماء.", "يس. آيل هاف ذا تشيكن، آند ووتر."),
                ("B", "Would you like a starter?", "هل تريد مقبلات؟", "وود يو لايك آ ستارتر؟"),
            ],
            [
                ("Can I see the menu, please?", "هل يمكنني رؤية القائمة، من فضلك؟", "كان آي سي ذا مينيو، بليز؟"),
                ("I'll have the same.", "سآخذ نفس الطلب.", "آيل هاف ذا سيم."),
                ("Just water, thank you.", "ماء فقط، شكرًا.", "جست ووتر، ثانك يو."),
                ("No ice, please.", "بدون ثلج، من فضلك.", "نو آيس، بليز."),
            ],
        ),
        lesson(
            "restaurant-2", "Asking about the food", "السؤال عن الطعام",
            "تستطيع أن تسأل عن المكونات والحساسية ودرجة الحرارة.",
            "للسؤال عن مكوّن: Does this contain...? وللحساسية: I'm allergic to... وهذه جملة مهمة جدًا.",
            [
                ("A", "Does this dish contain nuts?", "هل يحتوي هذا الطبق على مكسرات؟", "داز ذِس دِش كونتاين نوتس؟"),
                ("B", "Yes, it has almonds. I can change it.", "نعم، فيه لوز. يمكنني تغييره.", "يس، إت هاز ألمندز. آي كان تشينج إت."),
                ("A", "Please do. I'm allergic to nuts.", "أرجوك افعل. لدي حساسية من المكسرات.", "بليز دو. آيم أليرجِك تو نوتس."),
                ("B", "No problem. Anything else?", "لا مشكلة. أي شيء آخر؟", "نو بروبلم. إني ثينغ إلس؟"),
            ],
            [
                ("Is this dish spicy?", "هل هذا الطبق حار؟", "إز ذِس دِش سبايسي؟"),
                ("I don't eat meat.", "أنا لا آكل اللحم.", "آي دونت إيت ميت."),
                ("Is there a vegetarian option?", "هل يوجد خيار نباتي؟", "إز ذير آ فيجيتيريان أوبشن؟"),
                ("Well done, please.", "مطبوخ جيدًا، من فضلك.", "ويل دون، بليز."),
            ],
        ),
        lesson(
            "restaurant-3", "At the café", "في المقهى",
            "تستطيع أن تطلب قهوة أو شاي بالحجم والنوع الذي تريده.",
            "في المقهى الكلمات المهمة: small، medium، large، and takeaway للطلب الخارجي.",
            [
                ("A", "A medium coffee, please.", "قهوة وسط، من فضلك.", "آ ميديوم كوفي، بليز."),
                ("B", "With milk or without?", "مع حليب أم بدونه؟", "وِث ميلك أور وِثآوت؟"),
                ("A", "With milk, and one sugar.", "مع حليب، وسكر واحد.", "وِث ميلك، آند وان شوغر."),
                ("B", "For here or takeaway?", "هنا أم للطلب الخارجي؟", "فور هير أور تيك أواي؟"),
            ],
            [
                ("An espresso, please.", "إسبريسو، من فضلك.", "آن إسبريسو، بليز."),
                ("A large water, please.", "ماء كبير، من فضلك.", "آ لارج ووتر، بليز."),
                ("Do you have mint tea?", "هل لديكم شاي بالنعناع؟", "دو يو هاف مينت تي؟"),
                ("Can I sit outside?", "هل يمكنني الجلوس في الخارج؟", "كان آي سِت آوتسايد؟"),
            ],
        ),
        lesson(
            "restaurant-4", "Paying the bill", "دفع الفاتورة",
            "تستطيع أن تطلب الفاتورة وتدفع بالبطاقة أو نقدًا وتترك البقشيش.",
            "Could we have the bill, please? هي الجملة المعتادة. وللدفع: Can I pay by card?",
            [
                ("A", "Could we have the bill, please?", "هل يمكن أن نحصل على الفاتورة، من فضلك؟", "كود وي هاف ذا بيل، بليز؟"),
                ("B", "Here you are. Cash or card?", "تفضل. نقدًا أم بالبطاقة؟", "هير يو آر. كاش أور كارد؟"),
                ("A", "Card, please. Is service included?", "بطاقة، من فضلك. هل الخدمة مشمولة؟", "كارد، بليز. إز سيرفِس إنكلودِد؟"),
                ("B", "Yes, it is.", "نعم، إنها مشمولة.", "يس، إت إز."),
            ],
            [
                ("The bill, please.", "الفاتورة، من فضلك.", "ذا بيل، بليز."),
                ("Can I pay by card?", "هل يمكنني الدفع بالبطاقة؟", "كان آي باي باي كارد؟"),
                ("Keep the change.", "احتفظ بالباقي.", "كيب ذا تشينج."),
                ("Everything was delicious.", "كان كل شيء لذيذًا.", "إفريثينغ واز دِليشَس."),
            ],
        ),
    ],
)

# ----------------------------------------------------------------- 6 shopping
section(
    "shopping", "Shopping & Prices", "التسوق والأسعار",
    "المقاس والسعر والتجربة والاسترجاع: تسوّق بلا إشارات ولا ترجمة.",
    [
        lesson(
            "shopping-1", "Asking for a size", "السؤال عن المقاس",
            "تستطيع أن تطلب مقاسًا معينًا أو لونًا آخر.",
            "نقول Do you have this in a medium? أي هل لديكم هذا بمقاس وسط؟ لا نقول size medium فقط.",
            [
                ("A", "Do you have this shirt in a large?", "هل لديكم هذا القميص بمقاس كبير؟", "دو يو هاف ذِس شيرت إن آ لارج؟"),
                ("B", "Let me check. Yes, here it is.", "دعني أتحقق. نعم، تفضل.", "ليت مي تشيك. يس، هير إت إز."),
                ("A", "Do you have it in blue?", "هل لديكم منه باللون الأزرق؟", "دو يو هاف إت إن بلو؟"),
                ("B", "Only in black and white.", "فقط بالأسود والأبيض.", "أونلي إن بلاك آند وايت."),
            ],
            [
                ("What sizes do you have?", "ما المقاسات المتوفرة لديكم؟", "وات سايزز دو يو هاف؟"),
                ("Do you have a smaller size?", "هل لديكم مقاس أصغر؟", "دو يو هاف آ سمالر سايز؟"),
                ("I'm looking for a jacket.", "أبحث عن جاكيت.", "آيم لوكينغ فور آ جاكِت."),
                ("Can I see that one?", "هل يمكنني رؤية ذلك؟", "كان آي سي ذات وان؟"),
            ],
        ),
        lesson(
            "shopping-2", "Asking the price", "السؤال عن السعر",
            "تستطيع أن تسأل عن السعر والخصم وتفهم المبلغ النهائي.",
            "How much is this? للسعر. وIs there a discount? للخصم. لا تنسَ أن تسمع الرقم كاملًا قبل الدفع.",
            [
                ("A", "How much is this bag?", "كم سعر هذه الحقيبة؟", "هاو ماتش إز ذِس باغ؟"),
                ("B", "It's forty dollars.", "إنها أربعون دولارًا.", "إتس فورتي دولارز."),
                ("A", "Is there a discount?", "هل يوجد خصم؟", "إز ذير آ دِسكاونت؟"),
                ("B", "Yes, twenty percent today.", "نعم، عشرون بالمئة اليوم.", "يس، توينتي بيرسنت توداي."),
            ],
            [
                ("How much does it cost?", "كم يكلف؟", "هاو ماتش داز إت كوست؟"),
                ("That's too expensive.", "هذا غالٍ جدًا.", "ذاتس تو إكسبنسِڤ."),
                ("Do you have a cheaper one?", "هل لديكم واحد أرخص؟", "دو يو هاف آ تشيبر وان؟"),
                ("Is the price fixed?", "هل السعر ثابت؟", "إز ذا برايس فيكست؟"),
            ],
        ),
        lesson(
            "shopping-3", "Trying on clothes", "تجربة الملابس",
            "تستطيع أن تسأل عن غرفة القياس وتصف المقاس المناسب.",
            "Fitting room غرفة القياس. وtoo tight ضيق جدًا، too loose واسع جدًا. هذه الكلمات تحل معظم الموقف.",
            [
                ("A", "Can I try this on?", "هل يمكنني تجربة هذا؟", "كان آي تراي ذِس أون؟"),
                ("B", "Of course. The fitting room is there.", "بالطبع. غرفة القياس هناك.", "أوف كورس. ذا فيتينغ روم إز ذير."),
                ("A", "It's too tight. Do you have a bigger size?", "إنه ضيق جدًا. هل لديكم مقاس أكبر؟", "إتس تو تايت. دو يو هاف آ بيغر سايز؟"),
                ("B", "Try this one, it's a medium.", "جرّب هذا، إنه مقاس وسط.", "تراي ذِس وان، إتس آ ميديوم."),
            ],
            [
                ("Where is the fitting room?", "أين غرفة القياس؟", "وير إز ذا فيتينغ روم؟"),
                ("It fits perfectly.", "إنه يناسب تمامًا.", "إت فيتس بيرفِكتلي."),
                ("It's too long.", "إنه طويل جدًا.", "إتس تو لونغ."),
                ("I'll take it.", "سآخذه.", "آيل تيك إت."),
            ],
        ),
        lesson(
            "shopping-4", "Returns and exchanges", "الاسترجاع والتبديل",
            "تستطيع أن ترجع منتجًا أو تبدله وتفهم سياسة المتجر.",
            "قبل الشراء اسأل: What is the return policy? وبعد الشراء: I'd like to return this.",
            [
                ("A", "I'd like to return this shirt.", "أريد إرجاع هذا القميص.", "آيد لايك تو ريتيرن ذِس شيرت."),
                ("B", "Do you have the receipt?", "هل لديك الإيصال؟", "دو يو هاف ذا ريسيت؟"),
                ("A", "Yes, here it is. It's the wrong size.", "نعم، تفضل. إنه مقاس خاطئ.", "يس، هير إت إز. إتس ذا رونغ سايز."),
                ("B", "You can exchange it or get a refund.", "يمكنك تبديله أو استرداد المبلغ.", "يو كان إكستشينج إت أور غيت آ ريفاند."),
            ],
            [
                ("Can I exchange this?", "هل يمكنني تبديل هذا؟", "كان آي إكستشينج ذِس؟"),
                ("I'd like a refund, please.", "أريد استرداد المبلغ، من فضلك.", "آيد لايك آ ريفاند، بليز."),
                ("What is the return policy?", "ما سياسة الإرجاع؟", "وات إز ذا ريتيرن بوليسي؟"),
                ("It's broken.", "إنه مكسور.", "إتس بروكِن."),
            ],
        ),
    ],
)

# ------------------------------------------------------------- 7 doctor
section(
    "doctor", "Doctor & Pharmacy", "الطبيب والصيدلية",
    "حجز موعد ووصف الأعراض وشراء الدواء وطلب المساعدة في حالة طارئة.",
    [
        lesson(
            "doctor-1", "Making an appointment", "حجز موعد",
            "تستطيع أن تحجز موعدًا عند الطبيب وتشرح سبب الزيارة بجملة واحدة.",
            "قل I'd like an appointment ثم الوقت المناسب لك. واذكر السبب باختصار: I have a sore throat.",
            [
                ("A", "I'd like an appointment, please.", "أريد موعدًا، من فضلك.", "آيد لايك آن أبوينتمنت، بليز."),
                ("B", "When would you like to come?", "متى تريد الحضور؟", "وين وود يو لايك تو كام؟"),
                ("A", "Tomorrow morning, if possible.", "غدًا صباحًا، إن أمكن.", "تومورو مورنِنغ، إف بوسبل."),
                ("B", "We have 10 o'clock free.", "لدينا الساعة 10 متاحة.", "وي هاف تين أوكلوك فري."),
            ],
            [
                ("Can I see a doctor today?", "هل يمكنني رؤية طبيب اليوم؟", "كان آي سي آ دكتور توداي؟"),
                ("I have a sore throat.", "أشعر بالتهاب في الحلق.", "آي هاف آ سور ثروت."),
                ("It's urgent, please.", "الأمر عاجل، من فضلك.", "إتس إرجنت، بليز."),
                ("Do you take insurance?", "هل تقبلون التأمين؟", "دو يو تيك إنسورنس؟"),
            ],
        ),
        lesson(
            "doctor-2", "Describing symptoms", "وصف الأعراض",
            "تستطيع أن تصف ألمك ومدة المرض بدقة قصيرة يفهمها الطبيب.",
            "استخدم I have مع العَرَض، وfor مع المدة: I have a headache for three days. والألم نقوله It hurts here.",
            [
                ("A", "What's the problem?", "ما المشكلة؟", "واتس ذا بروبلم؟"),
                ("B", "I have a headache and a fever.", "لدي صداع وحرارة.", "آي هاف آ هيديك آند آ فيڤر."),
                ("A", "How long have you had it?", "منذ متى وأنت هكذا؟", "هاو لونغ هاف يو هاد إت؟"),
                ("B", "For three days. It hurts here.", "منذ ثلاثة أيام. يؤلمني هنا.", "فور ثري دايز. إت هورتس هير."),
            ],
            [
                ("I don't feel well.", "لا أشعر أنني بحال جيدة.", "آي دونت فيل ويل."),
                ("I have a stomach ache.", "أشعر بألم في المعدة.", "آي هاف آ ستومَك إيك."),
                ("I can't sleep at night.", "لا أستطيع النوم في الليل.", "آي كانت سليب آت نايت."),
                ("I'm allergic to penicillin.", "لدي حساسية من البنسلين.", "آيم أليرجِك تو بنيسيلين."),
            ],
        ),
        lesson(
            "doctor-3", "At the pharmacy", "في الصيدلية",
            "تستطيع أن تطلب دواءً بوصفة أو بدونها وتسأل عن طريقة الاستخدام.",
            "قل I need something for ثم العَرَض، مثل something for a cough. واسأل How many times a day?",
            [
                ("A", "I need something for a cough.", "أحتاج شيئًا للسعال.", "آي نيد سامثينغ فور آ كوف."),
                ("B", "Do you have a prescription?", "هل لديك وصفة طبية؟", "دو يو هاف آ بريسكريبشن؟"),
                ("A", "No. Something without a prescription, please.", "لا. شيء بدون وصفة، من فضلك.", "نو. سامثينغ وِثآوت آ بريسكريبشن، بليز."),
                ("B", "Take one tablet twice a day after food.", "خذ قرصًا واحدًا مرتين يوميًا بعد الطعام.", "تيك وان تابلِت توايس آ داي آفتر فود."),
            ],
            [
                ("How much is this medicine?", "كم سعر هذا الدواء؟", "هاو ماتش إز ذِس ميديسِن؟"),
                ("How many times a day?", "كم مرة في اليوم؟", "هاو ميني تايمز آ داي؟"),
                ("Is it safe for children?", "هل هو آمن للأطفال؟", "إز إت سيف فور تشيلدرن؟"),
                ("Do you have a generic version?", "هل لديكم نسخة جنيسة؟", "دو يو هاف آ جينيرِك ڤيرژن؟"),
            ],
        ),
        lesson(
            "doctor-4", "Emergencies", "الحالات الطارئة",
            "تستطيع أن تطلب المساعدة العاجلة وتشرح الحالة بجملة قصيرة جدًا.",
            "في الطوارئ الجملة القصيرة أفضل: Call an ambulance. He is not breathing. لا تشرح كثيرًا.",
            [
                ("A", "Call an ambulance, please! It's an emergency.", "اتصل بالإسعاف، من فضلك! إنها حالة طارئة.", "كول آن أمبيولنس، بليز! إتس آن إميرجنسي."),
                ("B", "What happened?", "ماذا حدث؟", "وات هابد؟"),
                ("A", "My father fell and he can't stand.", "وقع أبي ولا يستطيع الوقوف.", "ماي فاذر فيل آند هي كانت ستاند."),
                ("B", "Stay with him. Help is coming.", "ابقَ معه. المساعدة قادمة.", "ستاي وِث هيم. هيلب إز كامينغ."),
            ],
            [
                ("I need help now.", "أحتاج مساعدة الآن.", "آي نيد هيلب ناو."),
                ("She is not breathing.", "إنها لا تتنفس.", "شي إز نوت بريثينغ."),
                ("Where is the nearest hospital?", "أين أقرب مستشفى؟", "وير إز ذا نيَرست هوسبيتل؟"),
                ("He is bleeding.", "إنه ينزف.", "هي إز بليدينغ."),
            ],
        ),
    ],
)

# ------------------------------------------------------------------ 8 phone
section(
    "phone", "Phone Calls", "الهاتف والمكالمات",
    "مكالمة واضحة: من أنت، وماذا تريد، وكيف تطلب الإعادة أو تترك رسالة.",
    [
        lesson(
            "phone-1", "Answering the phone", "الرد على المكالمة",
            "تستطيع أن ترد على مكالمة وتعرف من المتحدث وتطلب شخصًا.",
            "في الإنجليزية نقول Hello? أو This is Ahmed speaking. ولطلب شخص: Can I speak to...?",
            [
                ("A", "Hello?", "ألو؟", "هَلو؟"),
                ("B", "Hello, this is Sara from the office. Can I speak to Ahmed?", "مرحبًا، أنا سارة من المكتب. هل يمكنني التحدث إلى أحمد؟", "هَلو، ذِس إز سارة فروم ذي أوفِس. كان آي سبيك تو أحمد؟"),
                ("A", "This is Ahmed speaking.", "أنا أحمد أتحدث.", "ذِس إز أحمد سبيكينغ."),
                ("B", "Good morning. I'm calling about the meeting.", "صباح الخير. أتصل بخصوص الاجتماع.", "غود مورنِنغ. آيم كولينغ أباوت ذا ميتينغ."),
            ],
            [
                ("Who is calling, please?", "من المتحدث، من فضلك؟", "هو إز كولينغ، بليز؟"),
                ("I'm calling about my order.", "أتصل بخصوص طلبي.", "آيم كولينغ أباوت ماي أوردر."),
                ("Is this a good time?", "هل هذا وقت مناسب؟", "إز ذِس آ غود تايم؟"),
                ("Hold on a moment, please.", "انتظر لحظة، من فضلك.", "هولد أون آ مومنت، بليز."),
            ],
        ),
        lesson(
            "phone-2", "Asking to repeat", "طلب الإعادة",
            "تستطيع أن تطلب الإعادة أو التحدث ببطء دون أن تفقد المكالمة.",
            "Could you speak more slowly? أفضل من What? لأنها مهذبة. وCould you spell that? لتهجئة الاسم.",
            [
                ("A", "Could you speak more slowly, please?", "هل يمكنك التحدث ببطء أكثر، من فضلك؟", "كود يو سبيك مور سلو لي، بليز؟"),
                ("B", "Of course. Is this better?", "بالطبع. هل هذا أفضل؟", "أوف كورس. إز ذِس بيتر؟"),
                ("A", "Yes, thank you. Could you repeat the address?", "نعم، شكرًا. هل يمكنك إعادة العنوان؟", "يس، ثانك يو. كود يو ريبِت ذي أدريس؟"),
                ("B", "Number 12, Green Street.", "رقم 12، شارع غرين.", "نمبر تويلف، غرين ستريت."),
            ],
            [
                ("Sorry, I didn't catch that.", "عذرًا، لم أفهم ذلك.", "سوري، آي دِدنت كاتش ذات."),
                ("Could you say that again?", "هل يمكنك قول ذلك مرة أخرى؟", "كود يو سي ذات آغين؟"),
                ("Could you spell your name?", "هل يمكنك تهجئة اسمك؟", "كود يو سبيل يور نيم؟"),
                ("The line is not clear.", "الخط غير واضح.", "ذا لاين إز نوت كلير."),
            ],
        ),
        lesson(
            "phone-3", "Leaving a message", "ترك رسالة",
            "تستطيع أن تترك رسالة قصيرة واضحة أو تطلب معاودة الاتصال.",
            "الرسالة الجيدة ثلاث جمل: من أنت، لماذا اتصلت، ورقمك. Could you ask him to call me back?",
            [
                ("A", "He is not available right now.", "إنه غير متاح الآن.", "هي إز نوت أفيلابل رايت ناو."),
                ("B", "Could you ask him to call me back?", "هل يمكنك أن تطلب منه معاودة الاتصال بي؟", "كود يو آسك هيم تو كول مي باك؟"),
                ("A", "Of course. What is your number?", "بالطبع. ما رقمك؟", "أوف كورس. وات إز يور نمبر؟"),
                ("B", "It's 0555 123 45 67.", "إنه 0555 123 45 67.", "إتس زيرو فايف فايف فايف، وان تو ثري، فور فايف سيكس سيفن."),
            ],
            [
                ("Can I leave a message?", "هل يمكنني ترك رسالة؟", "كان آي ليف آ ميسِج؟"),
                ("Please tell him I called.", "أخبره من فضلك أنني اتصلت.", "بليز تيل هيم آي كولد."),
                ("I'll call back later.", "سأعيد الاتصال لاحقًا.", "آيل كول باك ليتر."),
                ("Thank you for your help.", "شكرًا على مساعدتك.", "ثانك يو فور يور هيلب."),
            ],
        ),
        lesson(
            "phone-4", "Wrong numbers and voicemail", "الرقم الخطأ والبريد الصوتي",
            "تستطيع أن تعتذر عن رقم خاطئ وتفهم رسالة البريد الصوتي.",
            "إذا أخطأت في الرقم قل I'm sorry, wrong number. وثم Goodbye بلا شرح طويل.",
            [
                ("A", "Hello, is this the dentist's office?", "مرحبًا، هل هذا مكتب طبيب الأسنان؟", "هَلو، إز ذِس ذا دينتِستس أوفِس؟"),
                ("B", "No, you have the wrong number.", "لا، رقمك خطأ.", "نو، يو هاف ذا رونغ نمبر."),
                ("A", "I'm sorry. Wrong number.", "عذرًا. الرقم خطأ.", "آيم سوري. رونغ نمبر."),
                ("B", "No problem. Goodbye.", "لا مشكلة. وداعًا.", "نو بروبلم. غودباي."),
            ],
            [
                ("Sorry to bother you.", "آسف على الإزعاج.", "سوري تو بوذر يو."),
                ("I think I dialled the wrong number.", "أظنني اتصلت بالرقم الخطأ.", "آي ثينك آي دايَلد ذا رونغ نمبر."),
                ("Please leave a message after the tone.", "اترك رسالة بعد النغمة من فضلك.", "بليز ليف آ ميسِج آفتر ذا تون."),
                ("I'll try again later.", "سأحاول مرة أخرى لاحقًا.", "آيل تراي آغين ليتر."),
            ],
        ),
    ],
)

# ------------------------------------------------------------------- 9 work
section(
    "work", "Work & Meetings", "العمل والاجتماعات",
    "لغة المكتب: بداية الاجتماع، إبداء الرأي، المواعيد النهائية، والرسائل القصيرة.",
    [
        lesson(
            "work-1", "Starting a meeting", "بداية الاجتماع",
            "تستطيع أن تفتتح اجتماعًا صغيرًا وتعرض جدول الأعمال.",
            "نقول Let's get started لنبدأ. وThe goal today is... الهدف اليوم هو... هكذا يعرف الجميع سبب الاجتماع.",
            [
                ("A", "Good morning, everyone. Let's get started.", "صباح الخير للجميع. لنبدأ.", "غود مورنِنغ، إفري وان. ليتس غيت ستارتد."),
                ("B", "Sure. We have thirty minutes.", "بالتأكيد. لدينا ثلاثون دقيقة.", "شور. وي هاف ثيرتي مينتس."),
                ("A", "The goal today is the new plan.", "الهدف اليوم هو الخطة الجديدة.", "ذا غول توداي إز ذا نيو بلان."),
                ("B", "I have one question before we start.", "لدي سؤال واحد قبل أن نبدأ.", "آي هاف وان كويستشن بيفور وي ستارت."),
            ],
            [
                ("Can everyone hear me?", "هل يسمعني الجميع؟", "كان إفري وان هير مي؟"),
                ("Let's move to the next point.", "لننتقل إلى النقطة التالية.", "ليتس موڤ تو ذا نيكست بوينت."),
                ("We are running out of time.", "وقتنا ينفد.", "وي آر رانينغ آوت أوف تايم."),
                ("Let's summarise.", "لنلخص.", "ليتس سَمَرايز."),
            ],
        ),
        lesson(
            "work-2", "Opinions and questions", "الرأي والأسئلة",
            "تستطيع أن تبدي رأيك وتختلف بأدب وتسأل سؤالًا واضحًا.",
            "للاadhب في الاختلاف: I see your point, but... ثم رأيك. هذا أفضل من No, you are wrong.",
            [
                ("A", "What do you think about this idea?", "ما رأيك في هذه الفكرة؟", "وات دو يو ثينك أباوت ذِس آيديا؟"),
                ("B", "I think it will work, but it needs time.", "أظن أنها ستنجح، لكنها تحتاج وقتًا.", "آي ثينك إت ويل وورك، بت إت نيدز تايم."),
                ("A", "I see your point, but the client wants it this week.", "أفهم وجهة نظرك، لكن العميل يريدها هذا الأسبوع.", "آي سي يور بوينت، بت ذا كلاينت وانتس إت ذِس ويك."),
                ("B", "Then we need two more people.", "إذن نحتاج شخصين إضافيين.", "ذِن وي نيد تو مور بيبل."),
            ],
            [
                ("In my opinion, this is better.", "في رأيي، هذا أفضل.", "إن ماي أوبينيون، ذِس إز بيتر."),
                ("Could you explain that again?", "هل يمكنك شرح ذلك مرة أخرى؟", "كود يو إكسبلين ذات آغين؟"),
                ("I agree with you.", "أتفق معك.", "آي آغري وِث يو."),
                ("I'm not sure about that.", "لست متأكدًا من ذلك.", "آيم نوت شور أباوت ذات."),
            ],
        ),
        lesson(
            "work-3", "Deadlines and follow-up", "المواعيد والمتابعة",
            "تستطيع أن تتفق على موعد نهائي وتتابع مهمة مع زميل.",
            "By Friday تعني قبل نهاية الجمعة. وللمتابعة: Could you send me an update? جملة قصيرة ومهنية.",
            [
                ("A", "Can you finish the report by Friday?", "هل يمكنك إنهاء التقرير قبل الجمعة؟", "كان يو فينِش ذا ريبورت باي فرايدي؟"),
                ("B", "Yes, I'll send a draft on Thursday.", "نعم، سأرسل مسودة الخميس.", "يس، آيل سيند آ درافت أون ثيرزداي."),
                ("A", "Great. Please copy me on the email.", "رائع. أرسل لي نسخة على البريد من فضلك.", "غريت. بليز كوبي مي أون ذي إيميل."),
                ("B", "No problem. Anything else?", "لا مشكلة. أي شيء آخر؟", "نو بروبلم. إني ثينغ إلس؟"),
            ],
            [
                ("It's due tomorrow.", "موعده غدًا.", "إتس دو تومورو."),
                ("I'm working on it now.", "أعمل عليه الآن.", "آيم ووركينغ أون إت ناو."),
                ("Could you send me an update?", "هل يمكنك إرسال تحديث لي؟", "كود يو سيند مي آن أبديت؟"),
                ("Let's have a quick call.", "لنجرِ مكالمة سريعة.", "ليتس هاف آ كويك كول."),
            ],
        ),
        lesson(
            "work-4", "Email and chat phrases", "عبارات البريد والمحادثة",
            "تستطيع أن تكتب رسالة عمل قصيرة واضحة ومهذبة.",
            "في البريد نبدأ بـ Dear ثم الاسم، وننهي بـ Best regards. والطلب يبدأ بـ Could you.",
            [
                ("A", "Dear Sara, could you send the file today?", "عزيزتي سارة، هل يمكنك إرسال الملف اليوم؟", "دير سارة، كود يو سيند ذا فايل توداي؟"),
                ("B", "Sure. I'll send it before noon.", "بالتأكيد. سأرسله قبل الظهر.", "شور. آيل سيند إت بيفور نون."),
                ("A", "Thank you. Best regards, Omar.", "شكرًا. مع أطيب التحيات، عمر.", "ثانك يو. بيست ريغاردز، عُمر."),
                ("B", "Got it, thanks.", "فهمت، شكرًا.", "غات إت، ثانكس."),
            ],
            [
                ("Please find the file attached.", "تجد الملف مرفقًا.", "بليز فايند ذا فايل أتاتشد."),
                ("Let me know if you need anything.", "أخبرني إن احتجت أي شيء.", "ليت مي نو إف يو نيد إني ثينغ."),
                ("Sorry for the late reply.", "آسف على الرد المتأخر.", "سوري فور ذا ليت ريبلاي."),
                ("Looking forward to your reply.", "أنتظر ردك.", "لوكينغ فوروارد تو يور ريبلاي."),
            ],
        ),
    ],
)

# -------------------------------------------------------------- 10 interview
section(
    "interview", "Job Interview", "مقابلة العمل",
    "من التعريف بنفسك إلى السؤال عن الراتب وإنهاء المقابلة بثقة.",
    [
        lesson(
            "interview-1", "Tell me about yourself", "حدّثني عن نفسك",
            "تستطيع أن تعرّف بنفسك في دقيقة واحدة بترتيب واضح.",
            "الترتيب: عملك الحالي، سنوات الخبرة، ثم ما تريده الآن. جملتان أو ثلاث تكفي.",
            [
                ("A", "Tell me about yourself.", "حدّثني عن نفسك.", "تيل مي أباوت يورسيلف."),
                ("B", "I'm an accountant with five years of experience.", "أنا محاسب بخمس سنوات خبرة.", "آيم آن أكاونتن وِث فايف ييرز أوف إكسبيرينس."),
                ("A", "What do you do now?", "ماذا تعمل الآن؟", "وات دو يو دو ناو؟"),
                ("B", "I work in a small company and manage the monthly reports.", "أعمل في شركة صغيرة وأدير التقارير الشهرية.", "آي وورك إن آ سمال كومبني آند مانِج ذا مانثلي ريبورتس."),
            ],
            [
                ("I have five years of experience.", "لدي خمس سنوات خبرة.", "آي هاف فايف ييرز أوف إكسبيرينس."),
                ("I studied accounting at university.", "درست المحاسبة في الجامعة.", "آي ستاديد أكاونتينغ آت يونيڤرسيتي."),
                ("I'm looking for a new challenge.", "أبحث عن تحدٍ جديد.", "آيم لوكينغ فور آ نيو تشالنج."),
                ("I work well in a team.", "أعمل جيدًا ضمن فريق.", "آي وورك ويل إن آ تيم."),
            ],
        ),
        lesson(
            "interview-2", "Strengths and experience", "نقاط القوة والخبرة",
            "تستطيع أن تذكر قوة واحدة بمثال حقيقي وتشرح خبرتك.",
            "لا تقل I'm good at everything. اختر قوة واحدة واذكر مثالًا: for example, last year I...",
            [
                ("A", "What is your strongest skill?", "ما أقوى مهارة لديك؟", "وات إز يور سترونغست سكيل؟"),
                ("B", "I'm good at solving problems under pressure.", "أجيد حل المشاكل تحت الضغط.", "آيم غود آت سولڤينغ بروبلمز أندر بريشَر."),
                ("A", "Can you give an example?", "هل يمكنك إعطاء مثال؟", "كان يو غيف آن إغزامبل؟"),
                ("B", "Last year I fixed a delay that saved the project two weeks.", "العام الماضي عالجت تأخيرًا وفّر للمشروع أسبوعين.", "لاست يير آي فيكست آ ديلاي ذات سيفد ذا بروجكت تو ويكس."),
            ],
            [
                ("I learn quickly.", "أتعلم بسرعة.", "آي ليرن كويكلي."),
                ("I'm careful with details.", "أدقق في التفاصيل.", "آيم كيرفول وِث ديتيلز."),
                ("I can work under pressure.", "أستطيع العمل تحت الضغط.", "آي كان وورك أندر بريشَر."),
                ("My weakness is public speaking.", "نقطة ضعفي هي الحديث أمام الناس.", "ماي ويكنس إز بابليك سبيكينغ."),
            ],
        ),
        lesson(
            "interview-3", "Salary and availability", "الراتب والاستعداد",
            "تستطيع أن تسأل عن الراتب وتحدد موعد بدايتك بأدب.",
            "للسؤال عن الراتب: What is the salary range? ولا تذكر رقمًا أولًا إن أمكن.",
            [
                ("A", "What are your salary expectations?", "ما توقعاتك للراتب؟", "وات آر يور سالري إكسبكتيشنز؟"),
                ("B", "I would like to know the range for this role first.", "أود معرفة النطاق لهذه الوظيفة أولًا.", "آي وود لايك تو نو ذا رينج فور ذِس رول فيرست."),
                ("A", "The range is 2000 to 2500.", "النطاق من 2000 إلى 2500.", "ذا رينج إز تو ثاوزند تو تو ثاوزند فايف هاندرد."),
                ("B", "That works for me. I can start in two weeks.", "هذا مناسب لي. أستطيع البدء بعد أسبوعين.", "ذات ووركس فور مي. آي كان ستارت إن تو ويكس."),
            ],
            [
                ("What is the salary range?", "ما نطاق الراتب؟", "وات إز ذا سالري رينج؟"),
                ("I can start immediately.", "أستطيع البدء فورًا.", "آي كان ستارت إميديتلي."),
                ("I need two weeks' notice.", "أحتاج إشعار أسبوعين.", "آي نيد تو ويكس نوتِس."),
                ("Is there a training period?", "هل هناك فترة تدريب؟", "إز ذير آ ترينينغ بيريَد؟"),
            ],
        ),
        lesson(
            "interview-4", "Closing the interview", "إنهاء المقابلة",
            "تستطيع أن تنهي المقابلة بسؤال جيد وشكر واضح.",
            "اسأل سؤالًا واحدًا عن العمل نفسه: What does a normal day look like? ثم اشكرهم واخرج.",
            [
                ("A", "Do you have any questions for us?", "هل لديك أسئلة لنا؟", "دو يو هاف إني كويستشنز فور أس؟"),
                ("B", "Yes. What does a normal day look like?", "نعم. كيف يبدو يوم عمل عادي؟", "يس. وات داز آ نورمل داي لوك لايك؟"),
                ("A", "Mostly reports and meetings.", "غالبًا تقارير واجتماعات.", "موستلي ريبورتس آند ميتينغز."),
                ("B", "Thank you for your time. I hope to hear from you soon.", "شكرًا على وقتك. أتمنى أن أسمع منكم قريبًا.", "ثانك يو فور يور تايم. آي هوب تو هير فروم يو سون."),
            ],
            [
                ("When will I hear back?", "متى سأعرف النتيجة؟", "وين ويل آي هير باك؟"),
                ("Thank you for the opportunity.", "شكرًا على الفرصة.", "ثانك يو فور ذي أوبورتيونيتي."),
                ("I'm very interested in this role.", "أنا مهتم جدًا بهذه الوظيفة.", "آيم ڤيري إنترستد إن ذِس رول."),
                ("Have a good day.", "أتمنى لك يومًا طيبًا.", "هاف آ غود داي."),
            ],
        ),
    ],
)

# -------------------------------------------------------------- 11 small talk
section(
    "smalltalk", "Small Talk", "المحادثات القصيرة",
    "الحديث الخفيف الذي يبني العلاقات: الطقس، والعائلة، والطعام، والمجاملات.",
    [
        lesson(
            "smalltalk-1", "Weather and weekend", "الطقس ونهاية الأسبوع",
            "تستطيع أن تبدأ حديثًا عن الطقس أو نهاية الأسبوع وتستمر ثلاث جمل.",
            "ابدأ بجملة عن الطقس ثم اسأل سؤالًا: Nice weather today, isn't it? هذه أسهل طريقة لبدء حديث.",
            [
                ("A", "Nice weather today, isn't it?", "الطقس جميل اليوم، أليس كذلك؟", "نايس ويذر توداي، إزنت إت؟"),
                ("B", "Yes, much better than yesterday.", "نعم، أفضل بكثير من أمس.", "يس، ماتش بيتر ذان يسترداي."),
                ("A", "Do you have plans for the weekend?", "هل لديك خطط لنهاية الأسبوع؟", "دو يو هاف بلانز فور ذا ويكند؟"),
                ("B", "I'll visit my family. And you?", "سأزور عائلتي. وأنت؟", "آيل ڤيزِت ماي فاميلي. آند يو؟"),
            ],
            [
                ("It's very hot today.", "الجو حار جدًا اليوم.", "إتس ڤيري هوت توداي."),
                ("It looks like rain.", "يبدو أنها ستمطر.", "إت لوكس لايك رين."),
                ("How was your weekend?", "كيف كانت نهاية أسبوعك؟", "هاو واز يور ويكند؟"),
                ("Have a good week.", "أتمنى لك أسبوعًا طيبًا.", "هاف آ غود ويك."),
            ],
        ),
        lesson(
            "smalltalk-2", "Family and home", "العائلة والمنزل",
            "تستطيع أن تتحدث عن عائلتك ومدينتك بجمل بسيطة.",
            "كلمة married متزوج، single أعزب. نقول I live with my family وليس I live with family.",
            [
                ("A", "Do you live here in Istanbul?", "هل تعيش هنا في إسطنبول؟", "دو يو ليف هير إن إسطنبول؟"),
                ("B", "Yes, with my wife and two children.", "نعم، مع زوجتي وطفلين.", "يس، وِث ماي وايف آند تو تشيلدرن."),
                ("A", "How old are they?", "كم أعمارهم؟", "هاو أولد آر ذي؟"),
                ("B", "Six and nine. They go to school here.", "ستة وتسعة. يذهبون إلى المدرسة هنا.", "سيكس آند ناين. ذي غو تو سكول هير."),
            ],
            [
                ("I'm married.", "أنا متزوج.", "آيم ميريد."),
                ("I live near the office.", "أعيش قرب المكتب.", "آي ليف نير ذي أوفِس."),
                ("I have one brother.", "لدي أخ واحد.", "آي هاف وان برَذر."),
                ("My family lives in my home country.", "عائلتي تعيش في بلدي.", "ماي فاميلي ليفز إن ماي هوم كونتري."),
            ],
        ),
        lesson(
            "smalltalk-3", "Food and hobbies", "الطعام والهوايات",
            "تستطيع أن تسأل عن الطعام والهوايات وتجيب عن السؤال نفسه.",
            "Do you like...? جوابها Yes, I do أو No, I don't. لا تقل Yes, I like فقط.",
            [
                ("A", "Do you like Turkish food?", "هل تحب الطعام التركي؟", "دو يو لايك تيركِش فود؟"),
                ("B", "Yes, I do. I love the soup.", "نعم. أحب الشوربة كثيرًا.", "يس، آي دو. آي لاف ذا سوب."),
                ("A", "What do you do in your free time?", "ماذا تفعل في وقت فراغك؟", "وات دو يو دو إن يور فري تايم؟"),
                ("B", "I play football and read books.", "ألعب كرة القدم وأقرأ الكتب.", "آي بلاي فوتبول آند ريد بوكس."),
            ],
            [
                ("What kind of food do you like?", "أي نوع من الطعام تحب؟", "وات كايند أوف فود دو يو لايك؟"),
                ("I don't drink coffee.", "أنا لا أشرب القهوة.", "آي دونت درينك كوفي."),
                ("I like walking in the evening.", "أحب المشي في المساء.", "آي لايك ووكينغ إن ذي إيفنِنغ."),
                ("Do you play any sport?", "هل تمارس أي رياضة؟", "دو يو بلاي إني سبورت؟"),
            ],
        ),
        lesson(
            "smalltalk-4", "Thanks and compliments", "الشكر والمجاملات",
            "تستطيع أن تشكر وتجامل بردود مناسبة لا تبدو مبالغًا فيها.",
            "إذا قال أحد Thank you، فالجواب You're welcome أو My pleasure. ولا نقول No thank you.",
            [
                ("A", "Thank you for your help today.", "شكرًا على مساعدتك اليوم.", "ثانك يو فور يور هيلب توداي."),
                ("B", "You're welcome. It was my pleasure.", "على الرحب. كان من دواعي سروري.", "يور ويلكم. إت واز ماي بليشَر."),
                ("A", "Your English is very good.", "إنجليزيتك جيدة جدًا.", "يور إنغليش إز ڤيري غود."),
                ("B", "Thank you, I'm still learning.", "شكرًا، ما زلت أتعلم.", "ثانك يو، آيم ستيل ليرنينغ."),
            ],
            [
                ("That's very kind of you.", "هذا لطف منك.", "ذاتس ڤيري كايند أوف يو."),
                ("I really appreciate it.", "أقدّر ذلك حقًا.", "آي ريلي أوبريشيت إت."),
                ("No problem at all.", "لا مشكلة على الإطلاق.", "نو بروبلم آت أول."),
                ("Well done!", "أحسنت!", "ويل دون!"),
            ],
        ),
    ],
)

# ------------------------------------------------------------------ 12 help
section(
    "help", "Emergencies & Help", "الطوارئ والمساعدة",
    "عندما تحتاج مساعدة عاجلة: عبارات قصيرة وواضحة يعمل بعضها في أي بلد.",
    [
        lesson(
            "help-1", "Asking for help", "طلب المساعدة",
            "تستطيع أن تطلب مساعدة عامة وتوضح مشكلتك بجملة واحدة.",
            "قل Excuse me ثم I need help. لا تبدأ بقصة طويلة؛ الجملة القصيرة تُفهم أسرع.",
            [
                ("A", "Excuse me, I need help.", "عفوًا، أحتاج مساعدة.", "إكسكيوز مي، آي نيد هيلب."),
                ("B", "What happened?", "ماذا حدث؟", "وات هابد؟"),
                ("A", "I lost my phone and I don't know this area.", "فقدت هاتفي ولا أعرف هذه المنطقة.", "آي لوست ماي فون آند آي دونت نو ذِس إيريا."),
                ("B", "Don't worry. Let's call your number.", "لا تقلق. لنتصل برقمك.", "دونت وري. ليتس كول يور نمبر."),
            ],
            [
                ("Can you help me, please?", "هل يمكنك مساعدتي، من فضلك؟", "كان يو هيلب مي، بليز؟"),
                ("I don't speak English well.", "لا أتحدث الإنجليزية جيدًا.", "آي دونت سبيك إنغليش ويل."),
                ("Do you speak Arabic?", "هل تتحدث العربية؟", "دو يو سبيك أرابِك؟"),
                ("Please speak slowly.", "تحدث ببطء من فضلك.", "بليز سبيك سلو لي."),
            ],
        ),
        lesson(
            "help-2", "Police and lost items", "الشرطة والأشياء المفقودة",
            "تستطيع أن تبلغ عن شيء مفقود أو سرقة بترتيب واضح.",
            "اذكر ماذا فقدت ومتى وأين: I lost my wallet this morning near the station.",
            [
                ("A", "I need to report a lost wallet.", "أريد الإبلاغ عن محفظة مفقودة.", "آي نيد تو ريبورت آ لوست وولت."),
                ("B", "When and where did you lose it?", "متى وأين فقدتها؟", "وين آند وير دِد يو لوز إت؟"),
                ("A", "This morning, near the station.", "هذا الصباح، قرب المحطة.", "ذِس مورنِنغ، نير ذا ستايشن."),
                ("B", "Fill in this form, please.", "املأ هذا النموذج، من فضلك.", "فيل إن ذِس فورم، بليز."),
            ],
            [
                ("Someone took my bag.", "أخذ أحدهم حقيبتي.", "ساموان توك ماي باغ."),
                ("I lost my passport.", "فقدت جواز سفري.", "آي لوست ماي باسبورت."),
                ("Where is the police station?", "أين مركز الشرطة؟", "وير إز ذا بوليس ستايشن؟"),
                ("I need a police report.", "أحتاج تقرير شرطة.", "آي نيد آ بوليس ريبورت."),
            ],
        ),
        lesson(
            "help-3", "Emergency calls", "مكالمات الطوارئ",
            "تستطيع أن تعطي المعلومات الأساسية في مكالمة طوارئ.",
            "الترتيب: المكان، ثم الحالة، ثم اسمك. ابدأ دائمًا بالمكان ليصلوا بسرعة.",
            [
                ("A", "What is your emergency?", "ما حالتك الطارئة؟", "وات إز يور إميرجنسي؟"),
                ("B", "There is a fire on the second floor.", "هناك حريق في الطابق الثاني.", "ذير إز آ فاير أون ذا سيكند فلور."),
                ("A", "What is the address?", "ما العنوان؟", "وات إز ذي أدريس؟"),
                ("B", "Green Street, number 12.", "شارع غرين، رقم 12.", "غرين ستريت، نمبر تويلف."),
            ],
            [
                ("Please come quickly.", "أرجوكم تعالوا بسرعة.", "بليز كام كويكلي."),
                ("Nobody is hurt.", "لا أحد مصاب.", "نوبادي إز هورت."),
                ("One person is injured.", "شخص واحد مصاب.", "وان بيرسِن إز إنجرد."),
                ("My name is Omar.", "اسمي عمر.", "ماي نيم إز عُمر."),
            ],
        ),
        lesson(
            "help-4", "Apologising and solving", "الاعتذار وحل المشكلة",
            "تستطيع أن تعتذر وتصلح الموقف وتسأل عن حل بديل.",
            "I'm sorry about that ثم الحل: I'll fix it. الاعتذار القصير ثم الفعل أفضل من الشرح الطويل.",
            [
                ("A", "I'm sorry, I'm late.", "أعتذر، لقد تأخرت.", "آيم سوري، آيم ليت."),
                ("B", "It's fine. The meeting just started.", "لا بأس. الاجتماع بدأ للتو.", "إتس فاين. ذا ميتينغ جست ستارتد."),
                ("A", "I'm sorry about the mistake in the report.", "أعتذر عن الخطأ في التقرير.", "آيم سوري أباوت ذا مِستيك إن ذا ريبورت."),
                ("B", "Don't worry. Can you send a new version today?", "لا تقلق. هل يمكنك إرسال نسخة جديدة اليوم؟", "دونت وري. كان يو سيند آ نيو ڤيرژن توداي؟"),
            ],
            [
                ("I'm sorry for the delay.", "أعتذر عن التأخير.", "آيم سوري فور ذا ديلاي."),
                ("It won't happen again.", "لن يتكرر ذلك.", "إت وونت هابن آغين."),
                ("Can we find another way?", "هل يمكننا إيجاد طريقة أخرى؟", "كان وي فايند أنَذر وي؟"),
                ("Thank you for understanding.", "شكرًا على تفهمك.", "ثانك يو فور أندَرستاندينغ."),
            ],
        ),
    ],
)

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   "assets", "content", "course.json")


def build():
    sections = []
    for s in SECTIONS:
        lessons = []
        for l in s["lessons"]:
            items = []
            for i, d in enumerate(l["dialogue"], start=1):
                items.append({
                    "id": f"{l['id']}-d{i}",
                    "kind": "dialogue",
                    "spk": d["spk"],
                    "en": d["en"],
                    "ar": d["ar"],
                    "pron": d["pron"],
                })
            for i, p in enumerate(l["phrases"], start=1):
                items.append({
                    "id": f"{l['id']}-p{i}",
                    "kind": "phrase",
                    "spk": "",
                    "en": p["en"],
                    "ar": p["ar"],
                    "pron": p["pron"],
                })
            lessons.append({
                "id": l["id"],
                "title_en": l["title_en"],
                "title_ar": l["title_ar"],
                "goal_ar": iso(l["goal_ar"]),
                "tip_ar": iso(l["tip_ar"]),
                "items": items,
            })
        sections.append({
            "id": s["id"],
            "title_en": s["title_en"],
            "title_ar": s["title_ar"],
            "desc_ar": iso(s["desc_ar"]),
            "lessons": lessons,
        })
    total_items = sum(len(l["items"]) for s in sections for l in s["lessons"])
    doc = {
        "version": 2,
        "sections": sections,
        "totals": {
            "sections": len(sections),
            "lessons": sum(len(s["lessons"]) for s in sections),
            "items": total_items,
        },
    }
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        json.dump(doc, fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    print(f"wrote {OUT}: {doc['totals']}")


if __name__ == "__main__":
    build()
