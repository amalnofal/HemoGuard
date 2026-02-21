class CBCFeatures {
  static const List<String> list = [
    'HGB',
    'HCT',
    'RBC',
    'MCV',
    'MCH',
    'MCHC',
    'RDW-CV',
    'PLT',
    'WBC',
    'NEUT%',
    'LYM%',
    'MONO%',
    'EOS%',
    'BASO%',
  ];

  // الأسماء اللي هتظهر للمستخدم في الشاشة
  static const Map<String, String> displayNames = {
    'HGB': 'HGB', // Haemoglobin
    'HCT': 'PCV', // Haematocrit
    'RBC': 'RBCs', // RBCs Count
    'MCV': 'MCV',
    'MCH': 'MCH',
    'MCHC': 'MCHC',
    'RDW-CV': 'RDW', // RDW-CV
    'PLT': 'PLT', // Platelets
    'WBC': 'WBCs', // Total Count
    'NEUT%': 'Neut %', // Neutrophils
    'LYM%': 'Lym %', // Lymphocytes
    'MONO%': 'Mono %', // Monocytes
    'EOS%': 'Eos %', // Eosinophils
    'BASO%': 'Baso %', // Basophils
  };

  // المرادفات للـ OCR عشان يقرأ الورقة صح
  static const Map<String, List<String>> aliases = {
    'WBC': [
      'Total Leucocytic Count (EDTA Blood)',
      'Total Leucocytic Count',
      'Total leucocyte count',
      'WBC',
      'WBCs',
      'WBCs (Leukocytes)',
      'W.B.C',
      'White Blood Cells',
      'LEUKOCYTES',
      'Leukocyte Count',
      'WBC COUNT',
      'TOTAL WBC',
      'TLC',
    ],
    'RBC': [
      'RBCs Count (EDTA Blood)',
      'RBCs (Red Blood Cells)',
      'RBCs Count',
      'RBC',
      'R.B.C',
      'Red Blood Cells',
      'ERYTHROCYTES',
      'Erythrocyte Count',
      'TOTAL RBC COUNT',
    ],
    'HGB': [
      'haemoglobin (EDTA Blood)',
      'haemoglobin',
      'Hgb (Hemoglobin)',
      'HGB',
      'HB',
      'Hb',
      'HG',
      'Hemoglobin',
      'HAEMOGLOBIN',
    ],
    'HCT': [
      'Haematrocrit (PCV)',
      'Haematrocrit',
      'Hct (Hematocrit)',
      'HCT',
      'Hematocrit',
      'PCV',
      'Packed Cell Volume',
      'EVF',
    ],
    'MCV': ['MCV', 'M.C.V', 'Mean Corpuscular Volume', 'Mean Cell Volume'],
    'MCH': [
      'MCH',
      'M.C.H',
      'Mean Corpuscular Hemoglobin',
      'Mean Cell Hemoglobin',
    ],
    'MCHC': [
      'MCHC',
      'M.C.H.C',
      'Mean Corpuscular Hemoglobin Concentration',
      'Mean Cell Hgb Conc',
    ],
    'RDW-CV': ['RDW-CV', 'RDW', 'R.D.W', 'Red Cell Distribution Width'],
    'PLT': [
      'Platelet Count',
      'Platelete Count',
      'PLT',
      'Platelets',
      'PLATELET COUNT',
      'Thrombocytes',
      'PLT COUNT',
      'Platelete',
      'Plt (Platelet)',
    ],
    'NEUT%': [
      'Neutrophils seg.',
      'Neutrophils seg',
      'Neutrophils %',
      'Neutrophils',
      'NEUT%',
      'NEUTP',
      'NEU%',
      'Neutrophil%',
      'Neutrophils %',
      'GR%',
      'GRAN%',
      'NEUTROPHIL',
      'NEUROPJILS%',
      'NEUROPJILS',
    ],
    'LYM%': [
      'Lymphocytes',
      'LYM%',
      'LYMP',
      'LYM',
      'Lymphocyte%',
      'Lymphocytes %',
      'LY%',
      'LYMPHOCYTE',
    ],
    'MONO%': ['Monocytes', 'MONO%', 'MONO', 'Monocyte%', 'Monocytes %'],
    'EOS%': ['Eosinophils', 'EOS%', 'EOS', 'Eosinophil%', 'Eosinophils %'],
    'BASO%': ['Basophils', 'BASO%', 'BASO', 'Basophil%', 'Basophils %', '0.0'],
  };

  // الوصف الطبي لكل ميزة (لما المستخدم يضغط على علامة الاستفهام)
  static const Map<String, String> medicalDescriptions = {
    'HGB':
        'الهيموجلوبين: هو البروتين اللي بينقل الأكسجين من الرئة لكل خلية في جسمك؛ نقصه يعني "أنيميا" وإحساس بالنهجان والضعف.',
    'HCT':
        'نسبة كرات الدم: بتقيس حجم كرات الدم الحمراء بالنسبة للدم كله؛ لو قليلة يعني الدم "خفيف" وممكن يكون فيه فقر دم.',
    'RBC':
        'عدد كرات الدم الحمراء: دي "الأتوبيسات" اللي شايلة الأكسجين والطاقة لكل حتة في جسمك عشان تقدر تتحرك وتقوم بمهامك.',
    'MCV':
        'حجم الخلية: بيعرفنا مقاس كرة الدم الحمراء (صغير ولا كبير)؛ وده اللي بيحدد للدكتور نوع الأنيميا اللي عندك بالضبط.',
    'MCH':
        'وزن الهيموجلوبين: بيقيس كمية الأكسجين اللي شايلاها كل خلية لوحدها؛ بيعرفنا هل الخلية "مليانة" طاقة ولا "فاضية".',
    'MCHC':
        'تركيز الهيموجلوبين: بيعرفنا هل "لون" كرات الدم أحمر طبيعي ولا باهت؛ وده مؤشر مهم جداً لنقص الحديد.',
    'RDW-CV':
        'اختلاف الأحجام: بيعرفنا هل كرات الدم كلها مقاس واحد ولا فيه لخبطة في أحجامها؛ وده بيكشف أنواع معينة من أنيميا البحر المتوسط.',
    'PLT':
        'الصفائح الدموية: دي "فريق الترميم"؛ لو اتجرحت هي اللي بتجري تسد الجرح وتعمل جلطة عشان تمنع النزيف.',
    'WBC':
        'كرات الدم البيضاء: دي "جيش الدفاع"؛ خلايا مسؤولة عن حمايتك من أي ميكروب، فيروس، أو عدوى تحاول تدخل جسمك.',
    'NEUT%':
        'الخلايا المتعادلة: نوع من الجيش بيزيد جداً لما يكون فيه "عدوى بكتيرية" أو التهاب حاد ومفاجئ.',
    'LYM%':
        'الخلايا الليمفاوية: خلايا مناعية متخصصة بتزيد في "العدوى الفيروسية" (زي البرد) ومهمة جداً لإنتاج الأجسام المضادة.',
    'MONO%':
        'الخلايا الوحيدة: دي "مكنسة" الجسم؛ بتنضف الدم من الخلايا الميتة والميكروبات الكبيرة وتقوي المناعة.',
    'EOS%':
        'الخلايا الحامضية: نوع من المناعة بيزيد لو عندك "حساسية" (زي حساسية الصدر) أو لو فيه إصابة بطفيليات أو ديدان.',
    'BASO%':
        'الخلايا القاعدية: نوع نادر بيظهر في حالات الحساسية الشديدة جداً أو الالتهابات المزمنة في الجسم.',
  };

  static String getKeyFromText(String text) {
    for (String key in medicalDescriptions.keys) {
      if (text.contains(key)) {
        return key;
      }
    }
    return "";
  }

  // النطاقات الطبيعية (لعرض Feedback للمستخدم)
  static const Map<String, List<double>> ranges = {
    'WBC': [4.0, 11.0],
    'RBC': [4.2, 5.9],
    'HGB': [12.0, 17.5],
    'HCT': [36.0, 50.0],
    'MCV': [80.0, 100.0],
    'MCH': [27.0, 33.0],
    'MCHC': [32.0, 36.0],
    'RDW-CV': [11.5, 14.5],
    'PLT': [150.0, 450.0],
    'NEUT%': [40.0, 75.0],
    'LYM%': [20.0, 40.0],
    'MONO%': [2.0, 10.0],
    'EOS%': [1.0, 6.0],
    'BASO%': [0.0, 2.0],
  };
}
