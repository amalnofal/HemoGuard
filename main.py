from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, field_validator
import joblib
import pandas as pd

# ============================================================
# تحميل الموديل
# ============================================================
model = joblib.load('smart_anemia_model.pkl')

app = FastAPI(title="HemoGuard API", version="3.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============================================================
# قاموس لترجمة أكواد التشخيص العددية الناتجة من الموديل إلى مسميات طبية نصية
# Mapping dictionary to translate numerical model output into medical diagnosis names
# ============================================================
DIAGNOSIS_MAPPING = {
    0: "Healthy",
    1: "Iron deficiency anemia",
    2: "Leukemia",
    3: "Leukemia with thrombocytopenia",
    4: "Macrocytic anemia",
    5: "Normocytic hypochromic anemia",
    6: "Normocytic normochromic anemia",
    7: "Other microcytic anemia",
    8: "Thrombocytopenia"
}

# ============================================================
# حدود Red Flags (قيم الطوارئ فقط)
# ============================================================
RED_FLAGS = {
    "WBC":  {"low": 2.5,   "high": 35.0,  "unit": "×10³/μL"}, # خطر عدوى حاد أو اشتباه لوكيميا
    "HGB":  {"low": 7.0,   "high": 19.0,  "unit": "g/dL"},    # خطر أنيميا حادة (فشل في عضلة القلب)
    "PLT":  {"low": 50.0,  "high": 900.0, "unit": "×10³/μL"}, # خطر نزيف تلقائي
    "RBC":  {"low": 2.5,   "high": 6.5,   "unit": "×10⁶/μL"}, # نقص حاد في الأكسجين
    "MCV":  {"low": 65.0,  "high": 115.0, "unit": "fL"},      # تشوه حاد في حجم الخلايا
}

# ============================================================
# نصائح مخصصة لكل تشخيص
# ============================================================
DIAGNOSIS_INFO = {
    "Healthy": {
        "risk_level": "Low Risk",
        "advice": "مؤشرات الدم ممتازة، لا يوجد أي نوع من الأنيميا.",
        "action_plan": [
            "حافظ على نظامك الغذائي المتوازن الغني بالفيتامينات والمعادن.",
            "اشرب كميات كافية من الماء يومياً (8-10 أكواب).",
            "يُنصح بعمل تحليل CBC كل سنة للمتابعة الدورية.",
        ],
    },
    "Iron deficiency anemia": {
        "risk_level": "Moderate Risk",
        "advice": "نقص الحديد هو أكثر أنواع الأنيميا شيوعاً وقابل للعلاج.",
        "action_plan": [
            "استشر طبيباً لوصف مكملات الحديد بالجرعة المناسبة.",
            "أكثر من الأطعمة الغنية بالحديد: اللحوم الحمراء، الكبدة، السبانخ، العدس.",
            "تناول فيتامين C مع وجبات الحديد لزيادة الامتصاص بنسبة تصل لـ 30%.",
            "تجنب الشاي والقهوة مع وجبات الحديد لأنها تقلل الامتصاص.",
        ],
    },
    "Other microcytic anemia": {
        "risk_level": "Moderate Risk",
        "advice": "صغر خلايا الدم الحمراء يحتاج تحقيقاً إضافياً لتحديد السبب الدقيق.",
        "action_plan": [
            "اطلب من طبيبك عمل تحليل Ferritin ومخزون الحديد.",
            "قد يحتاج طبيبك لتحليل الهيموجلوبين الكهربائي لاستبعاد الثلاسيميا.",
            "تابع مع طبيب أمراض الدم (هيماتولوجي).",
        ],
    },
    "Macrocytic anemia": {
        "risk_level": "Moderate Risk",
        "advice": "كبر حجم خلايا الدم الحمراء غالباً بسبب نقص فيتامين B12 أو حمض الفوليك.",
        "action_plan": [
            "اطلب من طبيبك قياس مستوى فيتامين B12 وحمض الفوليك في الدم.",
            "أكثر من الأطعمة الغنية بـ B12: اللحوم، الأسماك، البيض، الألبان.",
            "قد يُوصف لك حقن B12 لو كان الامتصاص مشكلة (مرضى المعدة).",
        ],
    },
    "Normocytic hypochromic anemia": {
        "risk_level": "Moderate Risk",
        "advice": "يوجد نقص في تركيز الهيموجلوبين مع حجم طبيعي للخلايا، يحتاج كشفاً دقيقاً.",
        "action_plan": [
            "راجع طبيباً لمعرفة السبب (نقص حديد مبكر، أمراض مزمنة، أو أسباب أخرى).",
            "قد يطلب طبيبك تحاليل إضافية كـ Ferritin وCRP.",
        ],
    },
    "Normocytic normochromic anemia": {
        "risk_level": "Moderate Risk",
        "advice": "نقص عام في كرات الدم الحمراء مع مقاسات طبيعية — ممكن يكون سببه أمراض مزمنة أو فشل كلوي.",
        "action_plan": [
            "استشر طبيباً لإجراء تحاليل شاملة (وظائف كلى، وظائف كبد، مؤشرات التهاب).",
            "إذا كانت لديك أمراض مزمنة، فالتحكم فيها يُحسن مستوى الدم.",
        ],
    },
    "Thrombocytopenia": {
        "risk_level": "High Risk",
        "advice": "نقص الصفائح الدموية يزيد من خطر النزيف وكدمات غير طبيعية.",
        "action_plan": [
            "تجنب الأسبرين والمسكنات المضادة للالتهابات (إيبوبروفين) دون استشارة طبيب.",
            "راجع طبيب أمراض دم عاجلاً لمعرفة السبب (مناعي، دوائي، إلخ).",
            "تجنب الأنشطة عالية الخطورة التي قد تسبب نزيفاً.",
        ],
    },
    "Leukemia": {
        "risk_level": "Critical Risk",
        "advice": "هناك مؤشرات غير طبيعية في خلايا الدم البيضاء تستوجب تقييماً طبياً فورياً.",
        "action_plan": [
            "توجه فوراً لطبيب أمراض دم (هيماتولوجي أونكولوجي).",
            "لا تتأخر — التشخيص المبكر يُحدث فارقاً كبيراً في نتائج العلاج.",
            "قد يطلب الطبيب نخاع عظام (Bone Marrow Biopsy) للتأكد.",
        ],
    },
    "Leukemia with thrombocytopenia": {
        "risk_level": "Critical Risk",
        "advice": "مؤشرات خطيرة تجمع بين اضطراب WBC ونقص الصفائح. يستلزم تدخلاً طبياً عاجلاً جداً.",
        "action_plan": [
            "اذهب لأقرب مستشفى أو طوارئ أمراض دم الآن.",
            "احضر معك هذه النتائج والتحاليل السابقة.",
            "لا تتأخر ولو يوماً واحداً في هذه الحالة.",
        ],
    },
}

# ============================================================
# نموذج الداتا — 12 قيمة بس (بدون PDW و PCT)
# ============================================================
class CBCData(BaseModel):
    WBC: float
    LYMp: float
    NEUTp: float
    LYMn: float
    NEUTn: float
    RBC: float
    HGB: float
    HCT: float
    MCV: float
    MCH: float
    MCHC: float
    PLT: float

    @field_validator('*', mode='before')
    @classmethod
    def must_be_positive(cls, v):
        if isinstance(v, (int, float)) and v < 0:
            raise ValueError('All CBC values must be non-negative.')
        return v


# ============================================================
# دالة Red Flag
# ============================================================
def check_red_flags(data: dict) -> list[str]:
    warnings = []
    for key, limits in RED_FLAGS.items():
        value = data.get(key, 0)
        if value > 0:
            if value < limits["low"]:
                warnings.append(f"انخفاض حاد في {key} ({value})")
            elif value > limits["high"]:
                warnings.append(f"ارتفاع حاد في {key} ({value})")
    return warnings


# ============================================================
# Post-processing لمنع تشخيص Leukemia الخاطئ
# ============================================================
def apply_medical_rules(prediction, probabilities, input_dict):
    wbc = input_dict.get("WBC", 0)
    leukemia_classes = ["Leukemia", "Leukemia with thrombocytopenia"]

    if prediction in leukemia_classes:
        if 2.0 <= wbc <= 30.0:
            alternatives = [
                (prob, cls)
                for prob, cls in zip(probabilities, model.classes_)
                if cls not in leukemia_classes
            ]
            alternatives.sort(reverse=True)
            return alternatives[0][1], round(float(alternatives[0][0]) * 100, 1)

    return prediction, round(float(max(probabilities)) * 100, 1)


# ============================================================
# Endpoint الرئيسي
# ============================================================
@app.post("/predict")
def predict_anemia(data: CBCData):
    input_dict = data.model_dump()
    input_df = pd.DataFrame([input_dict])

    # 1. التوقع (الموديل هيدينا رقم، مثلاً 6)
    prediction_raw = int(model.predict(input_df)[0])
    
    # 2. تحويل الرقم لاسم (لو الموديل مخرج رقم فعلاً)
    if isinstance(prediction_raw, (int, float, complex)):
        prediction = DIAGNOSIS_MAPPING.get(int(prediction_raw), "Unknown Case")
    else:
        prediction = prediction_raw # لو الموديل مخرج نص أصلاً

    probabilities = model.predict_proba(input_df)[0]

    # 3. تطبيق القواعد الطبية باستخدام الاسم الجديد
    prediction, confidence = apply_medical_rules(prediction, probabilities, input_dict)

    info = DIAGNOSIS_INFO.get(prediction, {
        "risk_level": "High Risk",
        "advice": f"النتيجة تشير إلى وجود: {prediction}. يرجى استشارة طبيب.",
        "action_plan": ["يرجى زيارة طبيب أمراض دم لمزيد من التقييم."],
    })

    red_flags = check_red_flags(input_dict)

    return {
        "diagnosis": prediction,
        "confidence": confidence,
        "risk_level": info["risk_level"],
        "medical_advice": info["advice"],
        "action_plan": info["action_plan"],
        "red_flags": red_flags,
    }


@app.get("/health")
def health_check():
    return {"status": "ok", "model_version": "v3"}