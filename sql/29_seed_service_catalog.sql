-- ============================================================================
-- 18 — بيانات الكتالوج الأولية
-- فئات وخدمات تمريضية أساسية، بلا أي أسعار (السعر يحدده كل مقدّم خدمة).
-- الاسم العربي والإنجليزي إلزاميان؛ الفرنسية والإسبانية والألمانية تُترك فارغة
-- ويظهر التطبيق العربي أو الإنجليزي بدلًا منها إلى أن تُترجم.
-- لا تُحذف صفوف موجودة ولا تُعدّل: تُضاف المفقودة فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

insert into public.service_categories (code, name_ar, name_en, sort_order)
values
  ('nursing_care',  'رعاية تمريضية',   'Nursing care',    10),
  ('injections',    'حقن ومحاليل',     'Injections and IV', 20),
  ('wound_care',    'العناية بالجروح', 'Wound care',      30),
  ('elderly_care',  'رعاية كبار السن', 'Elderly care',    40),
  ('post_surgery',  'ما بعد العمليات', 'Post-surgery care', 50),
  ('pediatric',     'تمريض أطفال',     'Pediatric nursing', 60),
  ('samples',       'سحب عينات',       'Sample collection', 70)
on conflict (code) do nothing;

insert into public.services
  (category_id, code, name_ar, name_en, description_ar, default_duration_minutes, requires_document, sort_order)
values
  ((select id from public.service_categories where code = 'wound_care'),
   'wound_dressing', 'تغيير ضماد', 'Wound dressing change',
   'تنظيف الجرح وتغيير الضماد بمواد معقمة.', 45, false, 10),

  ((select id from public.service_categories where code = 'injections'),
   'iv_therapy', 'تركيب محلول وريدي', 'IV fluid administration',
   'تركيب كانيولا ومحلول وريدي ومتابعة التسريب.', 60, true, 20),

  ((select id from public.service_categories where code = 'injections'),
   'im_injection', 'حقن عضلي', 'Intramuscular injection',
   'إعطاء حقنة عضلية بوصفة طبية.', 20, true, 30),

  ((select id from public.service_categories where code = 'injections'),
   'sc_injection', 'حقن تحت الجلد', 'Subcutaneous injection',
   'إعطاء حقنة تحت الجلد (مثل الأنسولين).', 20, true, 40),

  ((select id from public.service_categories where code = 'nursing_care'),
   'vitals_monitoring', 'قياس العلامات الحيوية', 'Vital signs monitoring',
   'قياس الضغط والنبض والحرارة والسكر وتسجيلها.', 30, false, 50),

  ((select id from public.service_categories where code = 'nursing_care'),
   'catheter_care', 'العناية بالقسطرة', 'Urinary catheter care',
   'تركيب أو تغيير أو تنظيف قسطرة بولية.', 45, true, 60),

  ((select id from public.service_categories where code = 'nursing_care'),
   'ng_tube', 'تركيب أنبوب تغذية', 'Nasogastric tube insertion',
   'تركيب أنبوب تغذية أنفي معدي والتحقق من موضعه.', 45, true, 70),

  ((select id from public.service_categories where code = 'post_surgery'),
   'post_op_care', 'رعاية بعد عملية', 'Post-operative care',
   'متابعة الجرح والعلامات الحيوية والأدوية بعد العملية.', 120, true, 80),

  ((select id from public.service_categories where code = 'elderly_care'),
   'elderly_daily_care', 'رعاية يومية لكبار السن', 'Daily elderly care',
   'مساعدة في النظافة والحركة والأدوية اليومية.', 240, false, 90),

  ((select id from public.service_categories where code = 'samples'),
   'blood_sample', 'سحب عينة دم', 'Blood sample collection',
   'سحب عينة دم منزلية لتسليمها للمعمل.', 20, true, 100),

  ((select id from public.service_categories where code = 'pediatric'),
   'pediatric_care', 'رعاية تمريضية للأطفال', 'Pediatric nursing care',
   'رعاية تمريضية منزلية للأطفال مع متابعة الوالدين.', 90, false, 110),

  ((select id from public.service_categories where code = 'nursing_care'),
   'medication_administration', 'إعطاء أدوية', 'Medication administration',
   'إعطاء الأدوية في مواعيدها ومتابعة الأعراض.', 30, true, 120)
on conflict (code) do nothing;

-- ---------------------------------------------------------------------------
-- المستلزمات وأماكن التقديم والمؤهل المطلوب لكل خدمة
-- تُملأ فقط إن كانت فارغة، فلا تُلغي أي تعديل لاحق من لوحة الإدارة.
-- ---------------------------------------------------------------------------
update public.services s
set supplies_required = v.supplies,
    service_locations = v.locations,
    required_credential_kind = v.credential
from (values
  ('wound_dressing',            array['قفازات','شاش معقم','محلول مطهر','لاصق طبي'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('iv_therapy',                array['قفازات','كانيولا','محلول وريدي','مطهر'],
                                array['home','center','hospital']::public.service_location[], 'license'::public.qualification_kind),
  ('im_injection',              array['قفازات','سرنجة','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('sc_injection',              array['قفازات','سرنجة','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('vitals_monitoring',         array['جهاز ضغط','ترمومتر'],
                                array['home','center']::public.service_location[], null),
  ('catheter_care',             array['قفازات','قسطرة','كيس تجميع','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('ng_tube',                   array['قفازات','أنبوب تغذية','سرنجة'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('post_op_care',              array['قفازات','شاش','مطهر','ترمومتر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('elderly_daily_care',        array['قفازات'],
                                array['home']::public.service_location[], null),
  ('blood_sample',              array['قفازات','سرنجة','أنابيب عينة','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('pediatric_care',            array['قفازات','ترمومتر'],
                                array['home']::public.service_location[], null),
  ('medication_administration', array['قفازات','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind)
) as v(code, supplies, locations, credential)
where s.code = v.code
  and s.supplies_required = '{}'::text[];
