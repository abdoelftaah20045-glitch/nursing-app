import '../models/nurse_public_profile.dart';
import '../repositories/public_profile_repository.dart';
import 'demo_backend.dart';

/// بروفايل الممرض في الوضع التجريبي: بيانات واقعية لكل ممرض من الثمانية.
class DemoPublicProfileRepository implements PublicProfileRepository {
  const DemoPublicProfileRepository();

  static const Map<String, _DemoDetails> _details = {
    'p1': _DemoDetails(
      about:
          'ممرضة معتمدة بخبرة ٨ سنوات في التمريض المنزلي والعناية بالجروح '
          'والحالات المزمنة. متابعة دقيقة مع شرح واضح لكل خطوة.',
      completedVisits: 264,
      responseMinutes: 12,
      credentials: [
        PublicCredential(
          title: 'ترخيص تمريض',
          issuer: 'وزارة الصحة والسكان',
          year: 2018,
          verified: true,
        ),
        PublicCredential(
          title: 'دورة العناية بالجروح المزمنة',
          issuer: 'نقابة التمريض',
          year: 2021,
          verified: true,
        ),
        PublicCredential(
          title: 'إسعافات أولية متقدمة',
          issuer: 'الهلال الأحمر',
          year: 2022,
          verified: true,
        ),
      ],
      services: [
        PublicService(
          providerServiceId: 'ps1',
          name: 'تغيير ضماد',
          priceMinor: 25000,
        ),
        PublicService(
          providerServiceId: 'ps2',
          name: 'حقن عضلي',
          priceMinor: 18000,
        ),
        PublicService(
          providerServiceId: 'ps3',
          name: 'قياس ضغط وسكر',
          priceMinor: 12000,
        ),
      ],
      area: PublicServiceArea(
        governorate: 'الإسكندرية',
        city: 'الإسكندرية',
        neighborhoods: ['سموحة', 'سيدي جابر', 'كليوباترا'],
      ),
      reviews: [
        PublicReview(
          authorName: 'منى',
          rating: 5,
          comment: 'دقيقة في المواعيد ومطمّنة جدًا، شرحت كل خطوة.',
        ),
        PublicReview(
          authorName: 'أحمد',
          rating: 5,
          comment: 'غيّرت الضماد لوالدتي بسرعة ونضافة.',
        ),
        PublicReview(
          authorName: 'هدى',
          rating: 4,
          comment: 'شغل ممتاز، بس اتأخرت ربع ساعة.',
        ),
        PublicReview(
          authorName: 'سامي',
          rating: 5,
          comment: 'تعامل راقي ومحترم.',
        ),
        PublicReview(
          authorName: 'نورهان',
          rating: 5,
          comment: 'أفضل ممرضة جربتها، هطلبها تاني.',
        ),
      ],
    ),
    'p2': _DemoDetails(
      about:
          'ممرض متخصص في رعاية كبار السن والحالات المزمنة، بخبرة في التعامل '
          'مع أجهزة الضغط والسكر ومساندة الحركة.',
      completedVisits: 148,
      responseMinutes: 20,
      credentials: [
        PublicCredential(
          title: 'ترخيص تمريض',
          issuer: 'وزارة الصحة والسكان',
          year: 2019,
          verified: true,
        ),
        PublicCredential(
          title: 'رعاية كبار السن',
          issuer: 'مركز تدريب معتمد',
          year: 2023,
          verified: true,
        ),
      ],
      services: [
        PublicService(
          providerServiceId: 'ps4',
          name: 'رعاية مسنين بالوردية',
          priceMinor: 60000,
        ),
        PublicService(
          providerServiceId: 'ps3',
          name: 'قياس ضغط وسكر',
          priceMinor: 12000,
        ),
      ],
      area: PublicServiceArea(
        governorate: 'الإسكندرية',
        city: 'الإسكندرية',
        neighborhoods: ['العطارين', 'المنشية', 'محرم بك'],
      ),
      reviews: [
        PublicReview(
          authorName: 'كريم',
          rating: 5,
          comment: 'صبور جدًا مع والدي وبيشرح كل حاجة.',
        ),
        PublicReview(authorName: 'سلمى', rating: 4, comment: 'محترم ومتعاون.'),
        PublicReview(
          authorName: 'مصطفى',
          rating: 5,
          comment: 'اعتمدت عليه في متابعة الضغط والسكر.',
        ),
      ],
    ),
    'p3': _DemoDetails(
      about:
          'ممرضة حقن ومحاليل وتركيب كانيولا، معتمدة وحديثة الترخيص، '
          'بمعدل استجابة سريع في الحالات الطارئة.',
      completedVisits: 312,
      responseMinutes: 8,
      credentials: [
        PublicCredential(
          title: 'ترخيص تمريض',
          issuer: 'وزارة الصحة والسكان',
          year: 2017,
          verified: true,
        ),
        PublicCredential(
          title: 'دورة الحقن والمحاليل',
          issuer: 'مستشفى تعليمي',
          year: 2020,
          verified: true,
        ),
      ],
      services: [
        PublicService(
          providerServiceId: 'ps2',
          name: 'حقن عضلي',
          priceMinor: 18000,
        ),
        PublicService(
          providerServiceId: 'ps5',
          name: 'محلول وريدي',
          priceMinor: 45000,
        ),
      ],
      area: PublicServiceArea(
        governorate: 'الإسكندرية',
        city: 'الإسكندرية',
        neighborhoods: ['سموحة', 'مصطفى كامل', 'السيوف'],
      ),
      reviews: [
        PublicReview(
          authorName: 'ريم',
          rating: 5,
          comment: 'جت في نص ساعة ويدها خفيفة جدًا.',
        ),
        PublicReview(
          authorName: 'طارق',
          rating: 5,
          comment: 'تركيب الكانيولا كان بلا ألم تقريبًا.',
        ),
      ],
    ),
  };

  @override
  Future<NursePublicProfile?> fetch(String providerId) async {
    final demo = DemoBackend.instance;
    final match = demo.matching.matches
        .where((item) => item.providerId == providerId)
        .firstOrNull;
    if (match == null) return null;

    final details = _details[providerId] ?? _fallbackFor(match.displayName);

    return NursePublicProfile(
      providerId: providerId,
      name: match.displayName,
      headline: match.headline,
      about: details.about,
      isVerified: match.isVerified,
      rating: match.rating,
      reviewsCount: match.reviewsCount,
      yearsExperience: details.completedVisits ~/ 30,
      completedVisits: details.completedVisits,
      responseMinutes: details.responseMinutes,
      credentials: details.credentials,
      services: details.services,
      area: details.area,
      reviews: details.reviews,
    );
  }

  /// ممرض بلا تفاصيل مخصّصة: نفس الروح بأسعار الممرض نفسه.
  _DemoDetails _fallbackFor(String name) => _DemoDetails(
    about:
        'ممرض منزلي معتمد يقدّم الحقن والمتابعة والعناية اليومية، '
        'بمواعيد مرنة وشرح واضح قبل الزيارة.',
    completedVisits: 64,
    responseMinutes: 25,
    credentials: const [
      PublicCredential(
        title: 'ترخيص تمريض',
        issuer: 'وزارة الصحة والسكان',
        year: 2020,
        verified: true,
      ),
    ],
    services: const [
      PublicService(
        providerServiceId: 'ps1',
        name: 'تغيير ضماد',
        priceMinor: 22000,
      ),
      PublicService(
        providerServiceId: 'ps3',
        name: 'قياس ضغط وسكر',
        priceMinor: 12000,
      ),
    ],
    area: const PublicServiceArea(
      governorate: 'الإسكندرية',
      city: 'الإسكندرية',
      neighborhoods: ['سموحة', 'سيدي جابر'],
    ),
    reviews: const [
      PublicReview(
        authorName: 'عميل',
        rating: 5,
        comment: 'خدمة منظمة والمواعيد محترمة.',
      ),
    ],
  );
}

class _DemoDetails {
  const _DemoDetails({
    required this.about,
    required this.completedVisits,
    required this.responseMinutes,
    required this.credentials,
    required this.services,
    required this.area,
    required this.reviews,
  });

  final String about;
  final int completedVisits;
  final int responseMinutes;
  final List<PublicCredential> credentials;
  final List<PublicService> services;
  final PublicServiceArea area;
  final List<PublicReview> reviews;
}
