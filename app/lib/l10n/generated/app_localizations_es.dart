// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Servicios de enfermería';

  @override
  String get commonLoading => 'Cargando…';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonEmpty => 'Todavía no hay nada';

  @override
  String get commonOffline => 'Sin conexión a Internet';

  @override
  String get commonOfflineAction =>
      'Comprueba tu conexión e inténtalo de nuevo';

  @override
  String get authSignInTitle => 'Iniciar sesión';

  @override
  String get authTagline => 'Cuidado de enfermería de confianza en casa';

  @override
  String get demoModeBanner => 'Versión de demostración: solo datos de ejemplo';

  @override
  String get authTermsNote =>
      'Al continuar aceptas los términos de uso y la política de privacidad.';

  @override
  String get authSignInSubtitle => 'Con tu correo y contraseña';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authSignInAction => 'Entrar';

  @override
  String get authSignUpLink => 'Crear una cuenta';

  @override
  String get authForgotPasswordLink => '¿Olvidaste tu contraseña?';

  @override
  String get authSignUpTitle => 'Cuenta nueva';

  @override
  String get authSignUpSubtitle =>
      'Introduce tus datos y elige un tipo de cuenta';

  @override
  String get authFullNameLabel => 'Nombre completo';

  @override
  String get authPhoneLabel => 'Número de teléfono';

  @override
  String get authPhoneHint => 'Ejemplo: +201234567890';

  @override
  String get authPhoneOptional =>
      'Opcional. Solo para contacto, no para iniciar sesión';

  @override
  String get authAccountTypeLabel => 'Tipo de cuenta';

  @override
  String get authAccountTypePatient => 'Paciente o solicitante de cuidados';

  @override
  String get authAccountTypeNurse => 'Enfermero';

  @override
  String get authSignUpAction => 'Crear cuenta';

  @override
  String get authHaveAccount => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get authResetTitle => 'Restablecer la contraseña';

  @override
  String get authResetSubtitle =>
      'Enviaremos un enlace de restablecimiento a tu correo';

  @override
  String get authResetAction => 'Enviar el enlace';

  @override
  String get authResetSent =>
      'Si el correo está registrado, recibirás un enlace en unos minutos';

  @override
  String get authConfirmEmailTitle => 'Confirma tu correo';

  @override
  String get authConfirmEmailBody =>
      'Enviamos un correo de confirmación. Abre el enlace y luego inicia sesión.';

  @override
  String get authPasswordMinHint => 'Al menos 8 caracteres';

  @override
  String get validationRequired => 'Este campo es obligatorio';

  @override
  String get validationInvalidEmail => 'Introduce un correo válido';

  @override
  String get validationPasswordTooShort => 'La contraseña es demasiado corta';

  @override
  String get validationInvalidPhone =>
      'Introduce un número internacional que empiece por + y el prefijo';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos';

  @override
  String get errorEmailNotConfirmed =>
      'Correo no confirmado. Abre primero el enlace.';

  @override
  String get errorEmailInUse => 'Este correo ya está registrado';

  @override
  String get errorWeakPassword =>
      'Contraseña débil. Usa al menos 8 caracteres.';

  @override
  String get errorRateLimited =>
      'Demasiados intentos ahora mismo, la solicitud no se completó. Inténtalo de nuevo en un momento.';

  @override
  String get errorNetwork =>
      'No se pudo contactar con el servidor. Comprueba la conexión.';

  @override
  String get errorUnexpected => 'Algo salió mal';

  @override
  String get errorNoRole => 'Aún no hay un rol vinculado a tu cuenta';

  @override
  String get errorUnsupportedRole =>
      'Este rol no es compatible con esta versión';

  @override
  String get errorConfigMissing =>
      'Falta la configuración del servidor en esta versión';

  @override
  String get rolePatient => 'Paciente';

  @override
  String get roleNurse => 'Enfermero';

  @override
  String get roleAgencyStaff => 'Personal de agencia';

  @override
  String get roleHospitalStaff => 'Personal del hospital';

  @override
  String get roleSuperAdmin => 'Administrador de la plataforma';

  @override
  String get homeTitlePatient => 'Buscar un enfermero';

  @override
  String get homeTitleNurse => 'Mis solicitudes';

  @override
  String get homeTitleAgency => 'Panel de la agencia';

  @override
  String get homeTitleHospital => 'Panel del hospital';

  @override
  String get homeTitleAdmin => 'Administración de la plataforma';

  @override
  String homeWelcome(String name) {
    return 'Bienvenido, $name';
  }

  @override
  String get homePlaceholderNotice =>
      'Esta pantalla es la base de la siguiente fase: la reserva se añadirá aquí.';

  @override
  String get homeEmptyBookings => 'Todavía no hay reservas';

  @override
  String get navHome => 'Inicio';

  @override
  String get homeCtaTitle => '¿Necesitas un enfermero ahora?';

  @override
  String get homeCtaSubtitle =>
      'Un enfermero verificado llega a tu casa, a la hora que elijas y con precio claro antes de reservar.';

  @override
  String get homeCtaAction => 'Pedir un enfermero';

  @override
  String get homeShortcutHomeNursing => 'Enfermería a domicilio';

  @override
  String get homeShortcutInjections => 'Inyecciones';

  @override
  String get homeShortcutInstitutions => 'Instituciones';

  @override
  String get homeShortcutBookings => 'Mis reservas';

  @override
  String get homeNextVisitTitle => 'Tu próxima visita';

  @override
  String get homeNextVisitEmpty =>
      'No hay próxima visita. Reserva cuando lo necesites.';

  @override
  String get homeTrackNote =>
      'El seguimiento de la visita aparece solo durante una visita confirmada.';

  @override
  String get homeViewBooking => 'Detalles de la reserva';

  @override
  String get homeHealthTipTitle => 'Consejo de salud';

  @override
  String get homePopularServices => 'Servicios populares';

  @override
  String get homeAvailableNurses => 'Enfermeros disponibles ahora';

  @override
  String get homeAvailableNursesEmpty =>
      'Ahora mismo no hay enfermeros disponibles. Prueba la búsqueda en un rato.';

  @override
  String get homeRepeatBookings => 'Reservar otra vez una visita anterior';

  @override
  String get homeSeeAll => 'Ver todo';

  @override
  String homeFromPrice(Object price) {
    return 'Desde $price';
  }

  @override
  String get homeTrustedInstitutions => 'Instituciones verificadas';

  @override
  String get homeInstitutionsEmpty =>
      'Aún no hay instituciones verificadas en el directorio.';

  @override
  String homeNursesCount(Object count) {
    return '$count enfermeros';
  }

  @override
  String get homeHealthFileReady => 'Tu historial de salud está listo';

  @override
  String get homeHealthFileReadyHint =>
      'El enfermero ve los datos clave solo tras aceptar la reserva.';

  @override
  String get homeHealthFileMissing => 'Completa tu historial de salud';

  @override
  String get homeHealthFileMissingHint =>
      'El grupo sanguíneo y las alergias ayudan al enfermero a decidir con más seguridad.';

  @override
  String get homeHealthTipBody =>
      'Bebe suficiente agua durante el día, camina 30 minutos y mide tu presión y azúcar siempre a la misma hora para poder comparar bien.';

  @override
  String get profileTitle => 'Mi cuenta';

  @override
  String get profileFullName => 'Nombre completo';

  @override
  String get profilePhone => 'Número de teléfono';

  @override
  String get profileEmail => 'Correo electrónico';

  @override
  String get profileRole => 'Rol';

  @override
  String get profileLanguage => 'Idioma';

  @override
  String get profileTheme => 'Apariencia';

  @override
  String get profileSignOut => 'Cerrar sesión';

  @override
  String get profileSaved => 'Guardado';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get splashLoading => 'Comprobando tu cuenta…';

  @override
  String get unsupportedTitle => 'Cuenta no configurada';

  @override
  String get unsupportedBody =>
      'Contacta con la administración para activar tu rol.';

  @override
  String get onboardingTitle => 'Completa tu perfil';

  @override
  String get onboardingSubtitle =>
      'Necesitamos estos datos para saber a quién contactar y dónde enviar al enfermero.';

  @override
  String get onboardingNurseNote =>
      'Tus datos profesionales (licencia, credenciales, documentos) vienen después en tu cuenta.';

  @override
  String get onboardingAction => 'Guardar y continuar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAccount => 'Datos de la cuenta';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsHelp => 'Ayuda y soporte';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsEmpty => 'No hay notificaciones';

  @override
  String get notificationsMarkAllRead => 'Marcar todo como leído';

  @override
  String get notificationsUnread => 'No leído';

  @override
  String get supportTitle => 'Ayuda y soporte';

  @override
  String get supportIntro =>
      'Describe tu problema y lo recibiremos. No incluyas detalles médicos sensibles.';

  @override
  String get supportSubject => 'Asunto';

  @override
  String get supportDescription => 'Detalles';

  @override
  String get supportCategory => 'Tipo';

  @override
  String get supportSubmit => 'Enviar';

  @override
  String get supportSent => 'Recibimos tu solicitud. Te contactaremos.';

  @override
  String get categoryServiceQuality => 'Calidad del servicio';

  @override
  String get categorySafety => 'Seguridad';

  @override
  String get categoryBilling => 'Facturación';

  @override
  String get categoryConduct => 'Conducta';

  @override
  String get categoryTechnical => 'Problema técnico';

  @override
  String get categoryOther => 'Otro';

  @override
  String get accountBlockedTitle => 'Cuenta suspendida';

  @override
  String get accountBlockedBody =>
      'Contacta con la administración para saber por qué.';

  @override
  String get notificationBookingRequested => 'Nueva solicitud de reserva';

  @override
  String get notificationBookingConfirmed => 'Reserva confirmada';

  @override
  String get notificationBookingCancelled => 'Reserva cancelada';

  @override
  String get notificationBookingCompleted => 'Servicio completado';

  @override
  String get notificationAccountVerified => 'Tu cuenta está verificada';

  @override
  String get patientMedicalTitle => 'Mis datos de salud';

  @override
  String get medicalConsentTitle => 'Compartir información médica';

  @override
  String get medicalConsentBody =>
      'Sin tu consentimiento, el enfermero solo ve tu nombre y tu cita.';

  @override
  String get medicalConsentSwitch =>
      'Acepto compartir mis datos médicos con el enfermero tratante';

  @override
  String get medicalSectionTitle => 'Información médica';

  @override
  String get fieldDateOfBirth => 'Fecha de nacimiento';

  @override
  String get fieldGender => 'Género';

  @override
  String get genderFemale => 'Femenino';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderUnspecified => 'Sin especificar';

  @override
  String get fieldBloodType => 'Grupo sanguíneo';

  @override
  String get fieldAllergies => 'Alergias';

  @override
  String get fieldChronic => 'Enfermedades crónicas';

  @override
  String get fieldMedications => 'Medicamentos actuales';

  @override
  String get fieldMobility => 'Notas de movilidad';

  @override
  String get fieldNotesForProvider => 'Notas para el enfermero';

  @override
  String get fieldEmergencyName => 'Nombre del contacto de emergencia';

  @override
  String get fieldEmergencyPhone => 'Teléfono de emergencia';

  @override
  String get addressesTitle => 'Direcciones de servicio';

  @override
  String get addressEmpty => 'Todavía no hay direcciones';

  @override
  String get addressAdd => 'Añadir dirección';

  @override
  String get addressLabel => 'Etiqueta de la dirección';

  @override
  String get addressLine => 'Dirección';

  @override
  String get addressCity => 'Ciudad';

  @override
  String get addressDistrict => 'Distrito';

  @override
  String get addressAccessNotes => 'Notas de acceso';

  @override
  String get addressDefault => 'Marcar como dirección predeterminada';

  @override
  String get addressDelete => 'Eliminar';

  @override
  String get bookingsTitle => 'Mis reservas';

  @override
  String get bookingsUpcoming => 'Próximas';

  @override
  String get bookingsHistory => 'Historial';

  @override
  String get bookingsEmpty => 'No hay reservas';

  @override
  String get bookingStatusRequested => 'Pendiente de aprobación';

  @override
  String get bookingStatusConfirmed => 'Confirmada';

  @override
  String get bookingStatusInProgress => 'En curso';

  @override
  String get bookingStatusCompleted => 'Completada';

  @override
  String get reviewsAction => 'Valorar la visita';

  @override
  String get reviewsDialogTitle => 'Valorar la visita';

  @override
  String get reviewsComment => 'Comentarios (opcional)';

  @override
  String get reviewsSaved => 'Valoración enviada, gracias';

  @override
  String reviewsYourRating(Object rating) {
    return 'Valoración $rating de 5';
  }

  @override
  String get bookingStatusCancelled => 'Cancelada';

  @override
  String get bookingStatusDeclined => 'Rechazada';

  @override
  String get bookingStatusNoShow => 'No asistió';

  @override
  String get bookingTypeImmediate => 'Inmediato';

  @override
  String get bookingTypeScheduled => 'Programado';

  @override
  String get bookingTypeShift => 'Turno';

  @override
  String get bookingTypeRecurring => 'Recurrente';

  @override
  String get patientHomeRequestService => 'Solicitar cuidados';

  @override
  String get patientHomeRequestServiceBody =>
      'Elige el servicio, la hora y el lugar del catálogo.';

  @override
  String get patientHomeHealthProfile => 'Mis datos de salud';

  @override
  String get nurseProfileTitle => 'Mi perfil profesional';

  @override
  String get nurseVerifiedBadge => 'Verificado';

  @override
  String get nursePendingBadge => 'Verificación pendiente';

  @override
  String get nurseStatYears => 'Años de experiencia';

  @override
  String get nurseStatServices => 'Servicios';

  @override
  String get nurseStatCredentials => 'Credenciales';

  @override
  String get nurseNoProviderTitle => 'Aún no hay perfil profesional';

  @override
  String get nurseNoProviderBody =>
      'Esta cuenta no está vinculada a un enfermero. Contacta con la administración.';

  @override
  String get verificationVerified => 'Verificado';

  @override
  String get verificationPending => 'Verificación pendiente';

  @override
  String get verificationHint =>
      'La administración revisa tus credenciales y documentos.';

  @override
  String get fieldYearsExperience => 'Años de experiencia';

  @override
  String get fieldAbout => 'Sobre ti';

  @override
  String get fieldServiceRadius => 'Radio de cobertura (km)';

  @override
  String get fieldHomeVisits => 'Visitas a domicilio';

  @override
  String get fieldCenterVisits => 'Visitas en centro';

  @override
  String get credentialsTitle => 'Credenciales y licencias';

  @override
  String get credentialsAdd => 'Añadir credencial';

  @override
  String get credentialsEmpty => 'Aún no hay credenciales';

  @override
  String get credentialTitle => 'Nombre de la credencial';

  @override
  String get credentialIssuer => 'Emitido por';

  @override
  String get credentialReference => 'Número de referencia';

  @override
  String get nurseServicesTitle => 'Mis servicios y precios';

  @override
  String get nurseServicesEmpty =>
      'Aún no hay servicios vinculados a tu cuenta';

  @override
  String get serviceApproved => 'Aprobado';

  @override
  String get servicePending => 'Pendiente de aprobación';

  @override
  String get serviceRejected => 'Rechazado';

  @override
  String get serviceSuspended => 'Suspendido';

  @override
  String get priceTitle => 'Precio del servicio';

  @override
  String get priceAmount => 'Precio (EGP)';

  @override
  String get priceEdit => 'Editar precio';

  @override
  String get priceNotSet => 'Sin precio definido';

  @override
  String get nurseEarningsTitle => 'Mis ingresos';

  @override
  String get nurseEarningsBody =>
      'Tu importe neto de los servicios completados, tras la comisión.';

  @override
  String get nurseEarningsEmpty => 'Aún no hay servicios completados';

  @override
  String get bookingAccept => 'Aceptar';

  @override
  String get bookingDecline => 'Rechazar';

  @override
  String get bookingStart => 'Iniciar servicio';

  @override
  String get bookingComplete => 'Completar servicio';

  @override
  String get nurseAvatarChange => 'Cambiar foto';

  @override
  String get nurseAvatarGallery => 'Desde la galería';

  @override
  String get nurseAvatarCamera => 'Desde la cámara';

  @override
  String get nurseAvatarUpdated => 'Tu foto se actualizó';

  @override
  String get nurseAvatarUploadFailed =>
      'No se pudo subir la foto, inténtalo de nuevo';

  @override
  String get availabilityTitle => 'Horario de trabajo';

  @override
  String get availabilityHint =>
      'Los momentos en que aceptas reservas cada semana.';

  @override
  String get availabilityEmpty => 'Aún no hay horario definido';

  @override
  String get availabilityAdd => 'Añadir horario';

  @override
  String get availabilityDelete => 'Eliminar horario';

  @override
  String get availabilityWeekday => 'Día';

  @override
  String get availabilitySaved => 'Horario guardado';

  @override
  String get availabilityDeleted => 'Horario eliminado';

  @override
  String get availabilityInvalidWindow =>
      'La hora de fin debe ser posterior a la de inicio';

  @override
  String get fieldFrom => 'Desde';

  @override
  String get fieldTo => 'Hasta';

  @override
  String get weekdaySunday => 'Domingo';

  @override
  String get weekdayMonday => 'Lunes';

  @override
  String get weekdayTuesday => 'Martes';

  @override
  String get weekdayWednesday => 'Miércoles';

  @override
  String get weekdayThursday => 'Jueves';

  @override
  String get weekdayFriday => 'Viernes';

  @override
  String get weekdaySaturday => 'Sábado';

  @override
  String get credentialDocument => 'Adjuntar foto del documento';

  @override
  String get credentialDocumentReady => 'Foto del documento elegida';

  @override
  String get credentialDocumentFailed => 'No se pudo adjuntar el documento';

  @override
  String get institutionRegisterTitle => 'Registrar una institución';

  @override
  String get institutionRegisterIntro =>
      'Completa los datos de tu institución. Queda pendiente hasta que un administrador la apruebe.';

  @override
  String get institutionName => 'Nombre de la institución';

  @override
  String get institutionType => 'Tipo';

  @override
  String get institutionTypeAgency => 'Agencia de enfermería';

  @override
  String get institutionTypeHospital => 'Hospital';

  @override
  String get institutionContactEmail => 'Correo de contacto';

  @override
  String get institutionContactPhone => 'Teléfono de contacto';

  @override
  String get institutionCity => 'Ciudad';

  @override
  String get institutionAddress => 'Dirección';

  @override
  String get institutionRegistered =>
      'Registro enviado, pendiente de aprobación';

  @override
  String get institutionEntryNone =>
      'Tu cuenta aún no está vinculada a una institución';

  @override
  String get institutionProfileTitle => 'Perfil de la institución';

  @override
  String get institutionStatusPending =>
      'Pendiente de aprobación por la administración';

  @override
  String get institutionStatusActive => 'Aprobada';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get institutionBranches => 'Sucursales';

  @override
  String get institutionBranchesEmpty => 'Aún no hay sucursales';

  @override
  String get institutionAddBranch => 'Añadir sucursal';

  @override
  String get institutionBranchName => 'Nombre de la sucursal';

  @override
  String get institutionTeam => 'Equipo';

  @override
  String get institutionTeamEmpty => 'Aún no hay otros miembros';

  @override
  String get institutionAddStaff => 'Añadir miembro';

  @override
  String get institutionStaffEmail => 'Correo del miembro';

  @override
  String get institutionStaffRole => 'Rol';

  @override
  String get institutionStaffTitle => 'Puesto';

  @override
  String get institutionStaffAdded => 'Miembro añadido';

  @override
  String get institutionStaffRemoved => 'Miembro eliminado';

  @override
  String get institutionStaffEmailUnknown =>
      'No hay ninguna cuenta registrada con este correo';

  @override
  String get institutionLastStaff => 'No se puede eliminar al último miembro';

  @override
  String get institutionRoleOwner => 'Propietario';

  @override
  String get institutionShifts => 'Turnos';

  @override
  String get institutionShiftsEmpty => 'Aún no hay turnos';

  @override
  String get institutionAddShift => 'Añadir turno';

  @override
  String get institutionShiftStaff => 'Miembro del equipo';

  @override
  String get institutionShiftStart => 'Desde';

  @override
  String get institutionShiftEnd => 'Hasta';

  @override
  String get institutionCancelShift => 'Cancelar turno';

  @override
  String get institutionShiftCancelled => 'Cancelado';

  @override
  String get institutionRequests => 'Solicitudes de servicio';

  @override
  String get institutionRequestsEmpty => 'No hay solicitudes de servicio';

  @override
  String get institutionAssignNurse => 'Asignar enfermero';

  @override
  String get institutionNursesEmpty =>
      'No hay enfermeros asignados a esta institución';

  @override
  String get institutionRequestAssigned => 'Solicitud asignada';

  @override
  String get institutionAssignBooking => 'Asignar reserva';

  @override
  String get institutionAssignBookingIntro =>
      'Elige quién de tu equipo sigue esta reserva. Los puntos de seguimiento y el historial médico solo se abren para la persona asignada.';

  @override
  String institutionAssignedTo(Object name) {
    return 'Asignada a $name';
  }

  @override
  String get institutionUnassigned => 'Sin asignar';

  @override
  String get institutionAssignSaved => 'Asignación guardada';

  @override
  String get institutionSuggestNurse => 'Sugerir enfermero';

  @override
  String get institutionSuggestEmpty =>
      'No hay enfermero adecuado para esta solicitud ahora';

  @override
  String get institutionRequestNew => 'Nueva';

  @override
  String get institutionRequestAssignedStatus => 'Asignada';

  @override
  String get institutionRequestScheduled => 'Programada';

  @override
  String get institutionRequestCompleted => 'Completada';

  @override
  String get institutionRequestCancelled => 'Cancelada';

  @override
  String get institutionBookings => 'Reservas de la institución';

  @override
  String get institutionBookingsEmpty =>
      'No hay reservas para esta institución';

  @override
  String get catalogTitle => 'Servicios';

  @override
  String get catalogSearchHint => 'Buscar un servicio';

  @override
  String get catalogEmpty => 'No hay servicios coincidentes';

  @override
  String get catalogAllCategories => 'Todo';

  @override
  String get serviceDuration => 'Duración prevista';

  @override
  String serviceMinutes(Object count) {
    return '$count minutos';
  }

  @override
  String get serviceSupplies => 'Material que aporta el paciente';

  @override
  String get serviceLocations => 'Lugar del servicio';

  @override
  String get serviceRequiresDocument => 'Requiere un documento médico';

  @override
  String get serviceCredential => 'Cualificación requerida';

  @override
  String get serviceNoDescription => 'Sin descripción para este servicio';

  @override
  String get locationHome => 'Domicilio';

  @override
  String get locationCenter => 'Centro';

  @override
  String get locationHospital => 'Hospital';

  @override
  String get searchTitle => 'Buscar un enfermero';

  @override
  String get searchFindNurse => 'Buscar un enfermero para este servicio';

  @override
  String get searchSortLabel => 'Ordenar';

  @override
  String get searchSortBest => 'Mejor coincidencia';

  @override
  String get searchSortPrice => 'Precio más bajo';

  @override
  String get searchSortRating => 'Mejor valoración';

  @override
  String get searchMinRating => 'Valoración mínima';

  @override
  String get searchRatingAny => 'Cualquier valoración';

  @override
  String get searchEmpty => 'Ningún enfermero coincide con estos filtros';

  @override
  String searchRatingValue(Object count, Object rating) {
    return 'Valoración $rating ($count reseñas)';
  }

  @override
  String get reasonVerified => 'Verificado';

  @override
  String get reasonAvailability => 'Tiene horarios disponibles';

  @override
  String get searchBookAction => 'Reservar la visita';

  @override
  String searchResultsCount(Object count) {
    return '$count enfermeros disponibles';
  }

  @override
  String get searchViewProfile => 'Ver perfil completo';

  @override
  String get nursePublicTitle => 'Perfil del enfermero';

  @override
  String get nursePublicBook => 'Reservar una visita';

  @override
  String get nursePublicMissing => 'Este proveedor no está disponible';

  @override
  String get nursePublicAbout => 'Sobre';

  @override
  String get nursePublicCredentials => 'Certificados y cursos';

  @override
  String get nursePublicServices => 'Servicios y precios';

  @override
  String get nursePublicArea => 'Zonas de servicio';

  @override
  String get nursePublicAreaNote =>
      'Solo zonas aproximadas: sin dirección exacta ni ubicación en vivo.';

  @override
  String get nursePublicReviews => 'Opiniones de pacientes';

  @override
  String get nursePublicYears => 'Años de experiencia';

  @override
  String get nursePublicVisits => 'Visitas completadas';

  @override
  String get nursePublicResponse => 'Respuesta media';

  @override
  String nursePublicMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get nursePublicVerified => 'Verificado';

  @override
  String get nursePublicPending => 'Pendiente';

  @override
  String get nursePublicAskPrice => 'Consultar precio';

  @override
  String get earningsTitle => 'Registro de ingresos';

  @override
  String get earningsTotal => 'Total neto';

  @override
  String earningsCompletedCount(Object count) {
    return '$count visitas completadas';
  }

  @override
  String get earningsEmpty => 'Aún no hay visitas completadas';

  @override
  String get bookingCreateTitle => 'Reservar una visita';

  @override
  String get bookingCreateService => 'Servicio';

  @override
  String get bookingCreateTime => 'Hora';

  @override
  String get bookingCreateSlotsHint =>
      'Horarios disponibles del enfermero: elige uno u otro horario';

  @override
  String get bookingCreateAddress => 'Dirección';

  @override
  String get bookingCreateNotes => 'Notas para el enfermero (opcional)';

  @override
  String get bookingCreateSubmit => 'Enviar solicitud de reserva';

  @override
  String get bookingCreateNoServices =>
      'Este proveedor no tiene servicios disponibles ahora';

  @override
  String get bookingCreated =>
      'Solicitud enviada, esperando confirmación del enfermero';

  @override
  String get bookingDetailsTitle => 'Detalles de la reserva';

  @override
  String get bookingNumberLabel => 'Número de reserva';

  @override
  String get bookingProviderLabel => 'Proveedor';

  @override
  String get bookingPriceLabel => 'Precio';

  @override
  String get bookingNursePhone => 'Teléfono del enfermero';

  @override
  String get bookingNursePhoneLocked =>
      'Se muestra cuando se acepta la reserva';

  @override
  String get bookingNursePhoneHint =>
      'El número solo está disponible para el paciente tras la aceptación y durante la visita.';

  @override
  String get reasonRated => 'Tiene reseñas';

  @override
  String get reasonNearby => 'Cerca de ti';

  @override
  String get reasonHasPrice => 'Tiene precio';

  @override
  String get commissionRulesTitle => 'Reglas de comisión';

  @override
  String get commissionRulesEmpty => 'No hay reglas de comisión activas';

  @override
  String get commissionRulesEmptyHint =>
      'Sin regla activa la comisión es cero. Añade una regla para fijar un porcentaje.';

  @override
  String get commissionAddRule => 'Añadir regla';

  @override
  String get commissionCloseRule => 'Cerrar';

  @override
  String get commissionScope => 'Ámbito';

  @override
  String get commissionScopePlatform => 'Toda la plataforma';

  @override
  String get commissionScopeKind => 'Tipo de proveedor';

  @override
  String get commissionScopeInstitution => 'Institución';

  @override
  String get commissionScopeProvider => 'Acuerdo especial';

  @override
  String get commissionProviderKind => 'Tipo de proveedor';

  @override
  String get commissionKindNurse => 'Enfermero';

  @override
  String get commissionKindInstitution => 'Institución';

  @override
  String get commissionRatePercent => 'Porcentaje %';

  @override
  String get commissionRateHint =>
      'Ejemplo: 12,5 — se guarda tal cual, sin porcentaje por defecto';

  @override
  String get commissionFixedFee => 'Tarifa fija (unidades menores)';

  @override
  String get commissionLabel => 'Descripción de la regla';

  @override
  String get commissionRateInvalid => 'El porcentaje debe estar entre 0 y 100';

  @override
  String get commissionRuleSaved => 'Regla de comisión añadida';

  @override
  String get commissionRuleClosed => 'Regla cerrada';

  @override
  String commissionRateValue(Object rate) {
    return 'Porcentaje $rate%';
  }

  @override
  String get commissionAdminOnly =>
      'Las reglas de comisión las gestiona solo el admin de la plataforma';

  @override
  String get directoryTitle => 'Directorio de instituciones';

  @override
  String get directorySearchHint => 'Buscar por nombre o ciudad';

  @override
  String get directoryEmpty => 'Ninguna institución aprobada coincide';

  @override
  String get directorySendRequest => 'Solicitar servicio';

  @override
  String get directoryRequestTitle => 'Enviar una solicitud de servicio';

  @override
  String get directoryRequestNotes => 'Detalles de la solicitud';

  @override
  String get directoryRequestSent => 'Solicitud enviada a la institución';

  @override
  String get directoryMyRequests => 'Mis solicitudes a instituciones';

  @override
  String directoryCounts(Object nurses, Object services) {
    return '$nurses enfermeros · $services servicios';
  }

  @override
  String get areaTitle => 'Mi zona de trabajo';

  @override
  String get areaGovernorate => 'Gobernación';

  @override
  String get areaCity => 'Ciudad o distrito principal';

  @override
  String get areaNeighborhoods => 'Barrios que cubres';

  @override
  String get areaNeighborhoodsHint => 'Separa los barrios con una coma';

  @override
  String get areaSaved => 'Zona de trabajo guardada';

  @override
  String get areaRequired => 'La gobernación y la ciudad son obligatorias';

  @override
  String get areaPrivacyNote =>
      'Tu zona de trabajo es una descripción general visible para los pacientes. Tu dirección exacta nunca se muestra, y tu ubicación actual solo se comparte con tu consentimiento.';

  @override
  String get areaShareLocation => 'Compartir mi ubicación actual';

  @override
  String get areaShareHint =>
      'Se usa solo para estimar una distancia aproximada mientras estás disponible; puedes detenerlo cuando quieras.';

  @override
  String get areaLocationShared => 'Ubicación compartida';

  @override
  String get areaLocationStopped =>
      'Se detuvo el uso compartido de la ubicación';

  @override
  String get areaLocationDenied => 'No se permitió el acceso a la ubicación';

  @override
  String get areaLocationDisabled =>
      'La ubicación está desactivada en este dispositivo';

  @override
  String get areaLocationUnavailable => 'No se pudo leer la ubicación ahora';

  @override
  String get adminCatalogTitle => 'Gestión del catálogo';

  @override
  String get adminAddCategory => 'Añadir categoría';

  @override
  String get adminAddService => 'Añadir servicio';

  @override
  String get adminCategory => 'Categoría';

  @override
  String get adminNameAr => 'Nombre en árabe';

  @override
  String get adminNameEn => 'Nombre en inglés';

  @override
  String get adminDurationMinutes => 'Duración en minutos';

  @override
  String get adminRequiredFields =>
      'Los nombres en árabe e inglés son obligatorios';

  @override
  String get adminCategorySaved => 'Categoría añadida';

  @override
  String get adminServiceSaved => 'Servicio añadido';

  @override
  String get adminServiceUpdated => 'Estado del servicio actualizado';

  @override
  String get adminNeedCategoryFirst => 'Añade primero una categoría';

  @override
  String get institutionServicesTitle => 'Servicios de la institución';

  @override
  String get institutionServicesEmpty => 'Aún no hay servicios añadidos';

  @override
  String get institutionAddService => 'Añadir servicio';

  @override
  String get institutionServicesAllAdded =>
      'Todos los servicios del catálogo ya están añadidos';

  @override
  String get institutionServiceAdded => 'Servicio añadido a la institución';

  @override
  String get institutionServicePrice => 'Precio de la visita';

  @override
  String get institutionServiceSetPrice => 'Fijar precio';

  @override
  String get institutionServiceNoPrice => 'Aún sin precio';

  @override
  String get institutionServicePriceSaved => 'Precio guardado';

  @override
  String get institutionServicePriceInvalid => 'Precio no válido';

  @override
  String get institutionDepartments => 'Departamentos';

  @override
  String get institutionDepartmentsEmpty => 'Aún no hay departamentos';

  @override
  String get institutionAddDepartment => 'Añadir departamento';

  @override
  String get institutionDepartmentName => 'Nombre del departamento';

  @override
  String get catalogFilterEligible => 'Servicios que puedo ofrecer';

  @override
  String get catalogEligible => 'Puedes ofrecer este servicio';

  @override
  String get catalogNeedsCredential =>
      'Requiere una cualificación que no tienes';

  @override
  String get catalogPendingApproval => 'Visible cuando se apruebe tu cuenta';

  @override
  String searchDistanceBand(Object band) {
    return 'Distancia aproximada: $band km';
  }

  @override
  String get areaShareTracking =>
      'Compartir puntos de seguimiento durante una reserva';

  @override
  String get areaShareTrackingHint =>
      'Si está activo, el paciente ve tu ubicación solo durante una reserva confirmada. Los puntos se borran al terminar la reserva.';

  @override
  String get areaTrackingOn => 'Seguimiento compartido activado';

  @override
  String get areaTrackingOff => 'Seguimiento compartido desactivado';

  @override
  String get adminOverviewTitle => 'Panel de administración';

  @override
  String get adminStatProviders => 'Proveedores';

  @override
  String get adminStatPendingVerification => 'Documentos pendientes';

  @override
  String get adminStatBookings => 'Reservas totales';

  @override
  String get adminStatGmv => 'Valor de reservas';

  @override
  String get adminStatRevenue => 'Ingresos de la plataforma';

  @override
  String get adminStatTickets => 'Tickets abiertos';

  @override
  String get adminPendingDocuments => 'Documentos por revisar';

  @override
  String get adminPendingDocumentsEmpty => 'No hay documentos por revisar';

  @override
  String get adminApprove => 'Aprobar';

  @override
  String get adminReject => 'Rechazar';

  @override
  String get adminRejectReason => 'Motivo del rechazo';

  @override
  String get adminApproveDone => 'Documento aprobado';

  @override
  String get adminRejectDone => 'Documento rechazado';

  @override
  String get adminActionFailed => 'No se pudo completar la acción';

  @override
  String get documentTypeNationalId => 'Documento de identidad';

  @override
  String get documentTypeNursingLicense => 'Licencia de enfermería';

  @override
  String get documentTypeMedicalReport => 'Informe médico';

  @override
  String get documentTypePrescription => 'Receta';

  @override
  String get documentTypeOther => 'Otro documento';

  @override
  String get adminCurrencySuffix => 'EGP';

  @override
  String get adminProvidersTitle => 'Proveedores';

  @override
  String get adminProvidersEmpty => 'No hay proveedores en este estado';

  @override
  String get adminProviderStatusApproved => 'Aprobado';

  @override
  String get adminProviderStatusPending => 'Pendiente de revisión';

  @override
  String get adminProviderStatusSuspended => 'Suspendido';

  @override
  String get adminProviderStatusDraft => 'Borrador';

  @override
  String get adminSuspend => 'Suspender';

  @override
  String get adminSuspendReason => 'Motivo de la suspensión';

  @override
  String get adminProviderApproved => 'Proveedor aprobado';

  @override
  String get adminProviderSuspended => 'Proveedor suspendido';

  @override
  String get adminInstitutionsTitle => 'Instituciones';

  @override
  String get adminInstitutionsEmpty => 'No hay instituciones en este estado';

  @override
  String get adminInstitutionStatusPending => 'Pendiente de aprobación';

  @override
  String get adminInstitutionStatusActive => 'Aprobada';

  @override
  String get adminInstitutionStatusSuspended => 'Suspendida';

  @override
  String get adminInstitutionStatusClosed => 'Cerrada';

  @override
  String get adminInstitutionReason => 'Motivo';

  @override
  String get adminInstitutionUpdated => 'Institución actualizada';

  @override
  String get adminTicketsTitle => 'Tickets de soporte';

  @override
  String get adminTicketsEmpty => 'No hay tickets en este estado';

  @override
  String get adminTicketStatusOpen => 'Abierta';

  @override
  String get adminTicketStatusInReview => 'En revisión';

  @override
  String get adminTicketStatusResolved => 'Resuelta';

  @override
  String get adminTicketStatusClosed => 'Cerrada';

  @override
  String get adminReply => 'Responder';

  @override
  String get adminInternalNote => 'Nota interna';

  @override
  String get adminReplySent => 'Respuesta enviada';

  @override
  String get adminCloseTicket => 'Cerrar ticket';

  @override
  String get adminTicketClosed => 'Ticket cerrado';

  @override
  String get adminBookingsTitle => 'Reservas';

  @override
  String get adminBookingsAll => 'Todas';

  @override
  String get adminBookingsEmpty => 'No hay reservas en este estado';

  @override
  String get adminBookingStatusRequested => 'Solicitada';

  @override
  String get adminBookingStatusConfirmed => 'Confirmada';

  @override
  String get adminBookingStatusInProgress => 'En curso';

  @override
  String get adminBookingStatusCompleted => 'Completada';

  @override
  String get adminBookingStatusCancelled => 'Cancelada';

  @override
  String get adminBookingStatusDeclined => 'Rechazada';

  @override
  String get adminBookingStatusNoShow => 'No asistió';

  @override
  String get adminPaymentsTitle => 'Pagos y comisión';

  @override
  String get adminDailyRevenue => 'Ingresos, últimos 30 días';

  @override
  String get adminDailyRevenueEmpty => 'No hay reservas en los últimos 30 días';

  @override
  String adminBookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservas',
      one: '1 reserva',
    );
    return '$_temp0';
  }

  @override
  String get errorEmailInvalid => 'Ese correo no es válido';

  @override
  String get errorPhoneInvalid =>
      'Ese número no es válido. Usa el formato internacional, p. ej. +201012345678';

  @override
  String get errorSignupDisabled =>
      'El registro está desactivado en el servidor';

  @override
  String get errorServer => 'El servidor rechazó la solicitud';

  @override
  String get welcomeTagline => 'Cuidado de enfermería de confianza en casa';

  @override
  String get welcomePointVerified => 'Una enfermera verificada en tu casa';

  @override
  String get welcomePointFast => 'Reserva en un minuto';

  @override
  String get welcomePointTrack => 'Sigue la visita en tiempo real';

  @override
  String get welcomeStart => 'Empecemos';

  @override
  String get welcomeHaveAccount => 'Ya tengo cuenta';

  @override
  String get welcomePointVerifiedDesc =>
      'Cada enfermera se verifica antes de la primera visita';

  @override
  String get welcomePointFastDesc =>
      'Elige el servicio y la hora y confirma en dos pasos';

  @override
  String get welcomePointTrackDesc =>
      'Mira cuándo llega la enfermera y sigue la visita';

  @override
  String get authCallbackWorking => 'Terminando';

  @override
  String get authCallbackWorkingHint =>
      'Un momento mientras verificamos el enlace';

  @override
  String get authCallbackConfirmed => 'Tu cuenta está confirmada';

  @override
  String get authCallbackConfirmedHint =>
      'Ya puedes entrar y reservar tu primera visita';

  @override
  String get authCallbackNewPassword => 'Nueva contraseña';

  @override
  String get authCallbackNewPasswordHint =>
      'Escribe la nueva contraseña dos veces';

  @override
  String get authCallbackPasswordSaved => 'Contraseña cambiada';

  @override
  String get authCallbackPasswordSavedHint =>
      'Puedes entrar con la nueva contraseña';

  @override
  String get authCallbackFailed => 'Este enlace no es válido o caducó';

  @override
  String get authCallbackFailedHint =>
      'Pide un enlace nuevo desde la pantalla de acceso';

  @override
  String get authCallbackBackToSignIn => 'Volver al acceso';

  @override
  String get authCallbackGoHome => 'Continuar';

  @override
  String get authPasswordConfirmLabel => 'Confirmar contraseña';

  @override
  String get authPasswordSave => 'Guardar contraseña';

  @override
  String get authPasswordMismatch => 'Las contraseñas no coinciden';
}
