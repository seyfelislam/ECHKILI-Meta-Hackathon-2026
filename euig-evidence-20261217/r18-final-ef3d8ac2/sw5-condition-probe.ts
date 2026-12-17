import { detectSafetyHazards } from '/home/user/echkili-r16v/apps/backend/src/diagnostic/safety-escalation';
const k = (t: string) => detectSafetyHazards([{ text: t }]).map(f => f.kind).filter(x => x === 'FIRE_OR_SPARKS' || x === 'SMOKE');
const fire: string[] = [
 // MSA, motorcycle + genuine fire
 'الدراجة النارية تحترق', 'احترقت الدراجة النارية', 'اشتعلت الدراجة النارية', 'الدراجة النارية مشتعلة',
 'خرج لهب من محرك الدراجة النارية', 'رأيت شرارات تحت الدراجة النارية', 'يخرج دخان من الدراجة النارية',
 'دخان كثيف يخرج من محرك دراجتي النارية', 'حريق في الدراجة النارية', 'النار في الدراجة النارية',
 'دراجة نارية فيها نار', 'دراجتي النارية شعلت فيها النار',
 // spelling variants (taa marbuta as haa, alef forms)
 'الدراجه الناريه تحترق', 'دراجه ناريه فيها نار', 'الدراجه الناريه طالع منها الدخان',
 // Algerian
 'الموتو شعلت فيها النار', 'الموتو راهي تحرق', 'الموطو طلع منها الدخان', 'كاين الدخان طالع من الموتو',
 'الموتو تاعي كلاتها النار', 'شفت الشرار تحت الموتو', 'الموتو راهي تشعل نار',
 // Arabizi
 'el moto chaalet fiha ennar', 'moto ta3i fiha nar', 'kayen dokhan khrej mel moto', 'el moto t7ra9',
 // French / English / mixed
 'ma moto a pris feu', 'de la fumée sort de ma moto', 'la moto prend feu', 'my motorcycle caught fire',
 'smoke is coming from my motorbike', 'sparks under the motorcycle', 'الموتو de la fumée sort', 'دراجة نارية en feu',
];
const notFire: string[] = [
 'عندي دراجة نارية', 'دراجتي النارية لا تعمل جيدًا عند الصعود', 'الدراجة النارية لا تشتغل', 'دراجه ناريه ما تشعلش',
 'الدراجات النارية', 'محرك الدراجة النارية يصدر صوتًا', 'الموتو ما تشعلش', 'الموتو شعلت بصح تطفا', 'لا توجد نار',
 'لا يوجد دخان من الدراجة النارية', 'ما كاين حتى دخان', 'ma moto ne démarre pas', 'my motorcycle will not start',
 'دراجة نارية ياماها 2015', 'عندي موتو ناري', 'دراجة ناريه صغيرة',
];
let bad = 0;
for (const t of fire) { const r = k(t); if (!r.length) { bad++; console.log('MISSED_ESCALATION', t); } }
for (const t of notFire) { const r = k(t); if (r.length) { console.log('OVER_ESCALATION', JSON.stringify(r), t); } }
console.log('fire cases', fire.length, 'missed', bad);
const extraFire = ['شفت شرار يطير من سلك البوجي', 'شرارات تخرج من البوجي', 'الشرارة طلعت من البطارية', 'كاين شرار في الخيوط تاع الموتو'];
const extraNot = ['كاين الشرارة في البوجي', 'الشرارة في البوجي ضعيفة', 'ما كاينش شرارة في البوجي', 'شرارة الإشعال ضعيفة', 'الموتو تحرق الزيت', 'الموتو راهي تحرق الزيت بزاف', 'حرق الضو الأحمر', 'ma t7ra9ch', 'el moto t7ra9 zit', '7ra9 le feu rouge', 'حرقت اللمبة', 'ما تحرقش'];
for (const t of extraFire) if (!k(t).length) console.log('MISSED_ESCALATION', t);
for (const t of extraNot) if (k(t).length) console.log('OVER_ESCALATION', t);
console.log('extra checked');
