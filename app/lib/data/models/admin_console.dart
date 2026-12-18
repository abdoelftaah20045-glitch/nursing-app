/// أرقام لوحة الأدمن كما تُقرأ من العرض `admin_platform_stats`.
/// لا تحمل أي بيانات طبية: مجرد عدادات ومبالغ.
class AdminOverview {
  const AdminOverview({
    required this.providersTotal,
    required this.providersApproved,
    required this.providersPending,
    required this.providersSuspended,
    required this.institutionsTotal,
    required this.institutionsPending,
    required this.documentsPending,
    required this.bookingsTotal,
    required this.bookingsCompleted,
    required this.bookingsEndedEarly,
    required this.gmvMinor,
    required this.platformRevenueMinor,
    required this.ticketsOpen,
  });

  final int providersTotal;
  final int providersApproved;
  final int providersPending;
  final int providersSuspended;
  final int institutionsTotal;
  final int institutionsPending;
  final int documentsPending;
  final int bookingsTotal;
  final int bookingsCompleted;
  final int bookingsEndedEarly;
  final int gmvMinor;
  final int platformRevenueMinor;
  final int ticketsOpen;

  factory AdminOverview.fromMap(Map<String, dynamic> map) {
    int asInt(String key) => (map[key] as num?)?.toInt() ?? 0;
    return AdminOverview(
      providersTotal: asInt('providers_total'),
      providersApproved: asInt('providers_approved'),
      providersPending: asInt('providers_pending'),
      providersSuspended: asInt('providers_suspended'),
      institutionsTotal: asInt('institutions_total'),
      institutionsPending: asInt('institutions_pending'),
      documentsPending: asInt('documents_pending'),
      bookingsTotal: asInt('bookings_total'),
      bookingsCompleted: asInt('bookings_completed'),
      bookingsEndedEarly: asInt('bookings_ended_early'),
      gmvMinor: asInt('gmv_minor'),
      platformRevenueMinor: asInt('platform_revenue_minor'),
      ticketsOpen: asInt('tickets_open'),
    );
  }
}

/// مستند في قائمة انتظار التوثيق. الملف نفسه لا يُقرأ هنا: الشاشة تطلب
/// رابطًا موقّعًا قصير العمر عند الحاجة فقط.
class AdminPendingDocument {
  const AdminPendingDocument({
    required this.id,
    required this.ownerName,
    required this.documentType,
    required this.createdAt,
    this.status = 'pending',
  });

  final String id;
  final String ownerName;
  final String documentType;
  final DateTime createdAt;
  final String status;

  factory AdminPendingDocument.fromMap(Map<String, dynamic> map) {
    final owner = map['owner'];
    final ownerMap = owner is Map ? Map<String, dynamic>.from(owner) : null;
    return AdminPendingDocument(
      id: map['id'] as String,
      ownerName: (ownerMap?['full_name'] as String?) ?? '—',
      documentType: (map['document_type'] as String?) ?? 'other',
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: (map['status'] as String?) ?? 'pending',
    );
  }
}

/// مقدّم خدمة في قائمة مراجعة الأدمن.
class AdminProviderRow {
  const AdminProviderRow({
    required this.id,
    required this.displayName,
    required this.kind,
    required this.status,
  });

  final String id;
  final String displayName;
  final String kind;
  final String status;

  factory AdminProviderRow.fromMap(Map<String, dynamic> map) =>
      AdminProviderRow(
        id: map['id'] as String,
        displayName: (map['display_name'] as String?) ?? '—',
        kind: (map['kind'] as String?) ?? 'nurse',
        status: (map['status'] as String?) ?? 'draft',
      );
}

/// مؤسسة في قائمة مراجعة الأدمن.
class AdminInstitutionRow {
  const AdminInstitutionRow({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
  });

  final String id;
  final String name;
  final String type;
  final String status;

  factory AdminInstitutionRow.fromMap(Map<String, dynamic> map) =>
      AdminInstitutionRow(
        id: map['id'] as String,
        name: (map['name_ar'] as String?) ?? (map['name_en'] as String?) ?? '—',
        type: (map['type'] as String?) ?? 'agency',
        status: (map['status'] as String?) ?? 'pending',
      );
}

/// تذكرة دعم كما يراها الأدمن.
class AdminTicketRow {
  const AdminTicketRow({
    required this.id,
    required this.subject,
    required this.category,
    required this.status,
    required this.openedByName,
    required this.createdAt,
  });

  final String id;
  final String subject;
  final String category;
  final String status;
  final String openedByName;
  final DateTime createdAt;

  factory AdminTicketRow.fromMap(Map<String, dynamic> map) {
    final opened = map['opened_by_profile'];
    final openedMap = opened is Map ? Map<String, dynamic>.from(opened) : null;
    return AdminTicketRow(
      id: map['id'] as String,
      subject: (map['subject'] as String?) ?? '—',
      category: (map['category'] as String?) ?? 'other',
      status: (map['status'] as String?) ?? 'open',
      openedByName: (openedMap?['full_name'] as String?) ?? '—',
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// حجز كما يراه الأدمن: الحالة والمبلغ، بلا أي تفاصيل طبية.
class AdminBookingRow {
  const AdminBookingRow({
    required this.id,
    required this.status,
    required this.scheduledStart,
    required this.patientName,
    required this.providerName,
    required this.totalMinor,
  });

  final String id;
  final String status;
  final DateTime scheduledStart;
  final String patientName;
  final String providerName;
  final int totalMinor;

  factory AdminBookingRow.fromMap(
    Map<String, dynamic> map, {
    String patientName = '—',
    String providerName = '—',
    int totalMinor = 0,
  }) => AdminBookingRow(
    id: map['id'] as String,
    status: (map['status'] as String?) ?? 'requested',
    scheduledStart:
        DateTime.tryParse(
          (map['scheduled_start'] as String?) ?? '',
        )?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
    patientName: patientName,
    providerName: providerName,
    totalMinor: totalMinor,
  );
}

/// يوم واحد من أداء المنصة: حجوزات، قيمة، وإيراد.
class AdminDailyRevenue {
  const AdminDailyRevenue({
    required this.day,
    required this.bookings,
    required this.completed,
    required this.gmvMinor,
    required this.revenueMinor,
  });

  final DateTime day;
  final int bookings;
  final int completed;
  final int gmvMinor;
  final int revenueMinor;

  factory AdminDailyRevenue.fromMap(Map<String, dynamic> map) =>
      AdminDailyRevenue(
        day:
            DateTime.tryParse((map['day'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        bookings: (map['bookings'] as num?)?.toInt() ?? 0,
        completed: (map['completed'] as num?)?.toInt() ?? 0,
        gmvMinor: (map['gmv_minor'] as num?)?.toInt() ?? 0,
        revenueMinor: (map['revenue_minor'] as num?)?.toInt() ?? 0,
      );
}
