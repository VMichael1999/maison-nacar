import '../domain/catalog_models.dart';

abstract interface class CatalogRepository {
  List<ServiceCategory> getCategories();
  ServiceCategory getCategoryById(String id);
  List<Service> getServices();
  List<Service> getPopularServices();
  Service getServiceById(String id);
  List<Extra> getExtras();
  Extra getExtraById(String id);
  List<Extra> getExtrasForService(Service service);
  List<Stylist> getStylists();
  Stylist getStylistById(String id);
  List<Stylist> getStylistsForCategory(String categoryId);
  List<Stylist> getStylistsForService(Service service);
  List<StylistReviewSample> getSampleReviews();
}

class InMemoryCatalogRepository implements CatalogRepository {
  const InMemoryCatalogRepository();

  static const List<ServiceCategory> _categories = [
    ServiceCategory(
      id: 'hair',
      name: 'Cabello',
      illustration: 'assets/services/corte.jpg',
    ),
    ServiceCategory(
      id: 'color',
      name: 'Color',
      illustration: 'assets/services/balayage.jpg',
    ),
    ServiceCategory(
      id: 'nails',
      name: 'Uñas',
      illustration: 'assets/services/manicure.jpg',
    ),
    ServiceCategory(
      id: 'lash',
      name: 'Pestañas y cejas',
      illustration: 'assets/services/lifting.jpg',
    ),
    ServiceCategory(
      id: 'spa',
      name: 'Spa',
      illustration: 'assets/services/masaje.jpg',
    ),
  ];

  static const Map<String, Extra> _extras = {
    'olaplex': Extra(
      id: 'olaplex',
      name: 'Tratamiento Olaplex',
      durationMin: 20,
      price: 60,
    ),
    'puntas': Extra(
      id: 'puntas',
      name: 'Corte de puntas',
      durationMin: 20,
      price: 35,
    ),
    'lavado': Extra(
      id: 'lavado',
      name: 'Lavado con masaje capilar',
      durationMin: 15,
      price: 25,
    ),
    'nailart': Extra(
      id: 'nailart',
      name: 'Diseño en 2 uñas',
      durationMin: 15,
      price: 20,
    ),
    'retiro': Extra(
      id: 'retiro',
      name: 'Retiro de semipermanente',
      durationMin: 15,
      price: 15,
    ),
    'tinte': Extra(
      id: 'tinte',
      name: 'Tinte de pestañas',
      durationMin: 15,
      price: 30,
    ),
    'piedras': Extra(
      id: 'piedras',
      name: 'Piedras calientes',
      durationMin: 15,
      price: 40,
    ),
    'mascarilla': Extra(
      id: 'mascarilla',
      name: 'Mascarilla de colágeno',
      durationMin: 15,
      price: 35,
    ),
  };

  static const List<Service> _services = [
    Service(
      id: 'balayage',
      name: 'Balayage',
      category: 'color',
      durationMin: 150,
      basePrice: 380,
      extras: ['olaplex', 'puntas'],
      description:
          'Aclarado a mano alzada para un degradado natural que crece sin marcar raíz. Incluye diagnóstico, matiz y peinado.',
      includes: [
        'Diagnóstico de color y prueba de mechón',
        'Aclarado a mano alzada',
        'Matiz y tratamiento de brillo',
        'Lavado y brushing',
      ],
      illustration: 'assets/services/balayage.jpg',
    ),
    Service(
      id: 'mechas',
      name: 'Mechas completas',
      category: 'color',
      durationMin: 120,
      basePrice: 320,
      extras: ['olaplex', 'puntas'],
      description:
          'Mechas finas en toda la cabeza para dar luz y movimiento, con matiz a tu gusto.',
      includes: [
        'Diagnóstico de color',
        'Mechas con papel en toda la cabeza',
        'Matiz',
        'Lavado y brushing',
      ],
      illustration: 'assets/services/mechas.jpg',
    ),
    Service(
      id: 'corte',
      name: 'Corte y brushing',
      category: 'hair',
      durationMin: 60,
      basePrice: 95,
      extras: ['lavado', 'olaplex'],
      description:
          'Corte según tu rostro y tu rutina, con lavado y brushing para que salgas lista.',
      includes: [
        'Asesoría de corte',
        'Lavado',
        'Corte',
        'Brushing',
      ],
      illustration: 'assets/services/corte.jpg',
    ),
    Service(
      id: 'brushing',
      name: 'Brushing de ondas',
      category: 'hair',
      durationMin: 45,
      basePrice: 60,
      extras: ['lavado'],
      description: 'Ondas suaves y con volumen que duran varios días.',
      includes: [
        'Lavado',
        'Brushing con ondas',
        'Spray de fijación ligera',
      ],
      illustration: 'assets/services/brushing.jpg',
    ),
    Service(
      id: 'keratina',
      name: 'Keratina',
      category: 'hair',
      durationMin: 120,
      basePrice: 290,
      extras: ['puntas'],
      description:
          'Alisado que elimina el frizz y deja el cabello brillante hasta por 4 meses.',
      includes: [
        'Lavado clarificante',
        'Aplicación de keratina',
        'Sellado con plancha',
        'Guía de cuidado en casa',
      ],
      illustration: 'assets/services/keratina.jpg',
    ),
    Service(
      id: 'mani',
      name: 'Manicure semipermanente',
      category: 'nails',
      durationMin: 60,
      basePrice: 70,
      extras: ['nailart', 'retiro'],
      description:
          'Esmaltado que dura hasta 3 semanas sin descascararse, con cuidado de cutícula.',
      includes: [
        'Limado y forma',
        'Cuidado de cutícula',
        'Esmaltado semipermanente',
        'Aceite hidratante',
      ],
      illustration: 'assets/services/manicure.jpg',
    ),
    Service(
      id: 'pedi',
      name: 'Pedicure spa',
      category: 'nails',
      durationMin: 75,
      basePrice: 85,
      extras: ['nailart'],
      description:
          'Baño de pies con sales, exfoliación, masaje y esmaltado.',
      includes: [
        'Baño con sales y pétalos',
        'Exfoliación',
        'Masaje de pies',
        'Esmaltado',
      ],
      illustration: 'assets/services/pedicure.jpg',
    ),
    Service(
      id: 'lifting',
      name: 'Lifting de pestañas',
      category: 'lash',
      durationMin: 60,
      basePrice: 120,
      extras: ['tinte'],
      description:
          'Curvatura natural para tus propias pestañas, que dura de 6 a 8 semanas.',
      includes: [
        'Limpieza',
        'Lifting con keratina',
        'Nutrición de pestañas',
      ],
      illustration: 'assets/services/lifting.jpg',
    ),
    Service(
      id: 'cejas',
      name: 'Diseño de cejas',
      category: 'lash',
      durationMin: 30,
      basePrice: 55,
      extras: ['tinte'],
      description:
          'Diseño según la forma de tu rostro, con depilación con hilo o cera.',
      includes: [
        'Visagismo',
        'Depilación',
        'Peinado de cejas',
      ],
      illustration: 'assets/services/cejas.jpg',
    ),
    Service(
      id: 'masaje',
      name: 'Masaje relajante',
      category: 'spa',
      durationMin: 60,
      basePrice: 150,
      extras: ['piedras'],
      description:
          'Masaje de cuerpo completo con aceites tibios para soltar la tensión.',
      includes: [
        'Aceites esenciales',
        'Masaje de cuerpo completo',
        'Infusión al terminar',
      ],
      illustration: 'assets/services/masaje.jpg',
    ),
    Service(
      id: 'facial',
      name: 'Facial hidratante',
      category: 'spa',
      durationMin: 60,
      basePrice: 140,
      extras: ['mascarilla'],
      description:
          'Limpieza profunda e hidratación intensa para una piel luminosa.',
      includes: [
        'Limpieza y exfoliación',
        'Extracción suave',
        'Sérum y mascarilla',
        'Protector solar',
      ],
      illustration: 'assets/services/facial.jpg',
    ),
  ];

  static const List<String> _popularIds = [
    'balayage',
    'corte',
    'mani',
    'lifting',
    'masaje',
  ];

  static const List<Stylist> _stylists = [
    Stylist(
      id: 'sofia',
      name: 'Sofía Ramos',
      role: 'Directora de color',
      categories: ['color', 'hair'],
      priceFactor: 1.2,
      rating: 4.9,
      reviewCount: 212,
      years: 12,
      bio:
          'Formada en Madrid y Buenos Aires. Le encantan los rubios que se ven naturales y los cambios grandes bien pensados.',
      specialties: ['Balayage', 'Rubios', 'Corrección de color'],
      portfolio: [
        'assets/services/balayage.jpg',
        'assets/services/mechas.jpg',
        'assets/services/brushing.jpg',
        'assets/services/balayage.jpg',
        'assets/services/keratina.jpg',
      ],
      avatar: 'assets/stylists/sofia.jpg',
    ),
    Stylist(
      id: 'elena',
      name: 'Elena Quispe',
      role: 'Estilista senior',
      categories: ['hair', 'color'],
      priceFactor: 1.1,
      rating: 4.8,
      reviewCount: 168,
      years: 9,
      bio:
          'Experta en cortes que se peinan solos. Escucha primero, corta después.',
      specialties: ['Cortes', 'Keratina', 'Ondas'],
      portfolio: [
        'assets/services/corte.jpg',
        'assets/services/brushing.jpg',
        'assets/services/keratina.jpg',
        'assets/services/corte.jpg',
        'assets/services/mechas.jpg',
      ],
      avatar: 'assets/stylists/elena.jpg',
    ),
    Stylist(
      id: 'jimena',
      name: 'Jimena Torres',
      role: 'Estilista',
      categories: ['hair', 'color'],
      priceFactor: 1.0,
      rating: 4.7,
      reviewCount: 94,
      years: 5,
      bio:
          'Brushing, ondas y peinados para eventos. Siempre con una playlist lista.',
      specialties: ['Brushing', 'Peinados', 'Cortes'],
      portfolio: [
        'assets/services/brushing.jpg',
        'assets/services/corte.jpg',
        'assets/services/brushing.jpg',
        'assets/services/mechas.jpg',
        'assets/services/keratina.jpg',
      ],
      avatar: 'assets/stylists/jimena.jpg',
    ),
    Stylist(
      id: 'valeria',
      name: 'Valeria Paz',
      role: 'Manicurista',
      categories: ['nails'],
      priceFactor: 1.0,
      rating: 4.9,
      reviewCount: 301,
      years: 7,
      bio:
          'Detallista con la cutícula y con el diseño. Sus manicures duran semanas.',
      specialties: ['Semipermanente', 'Nail art', 'Pedicure'],
      portfolio: [
        'assets/services/manicure.jpg',
        'assets/services/pedicure.jpg',
        'assets/services/manicure.jpg',
        'assets/services/manicure.jpg',
        'assets/services/pedicure.jpg',
      ],
      avatar: 'assets/stylists/valeria.jpg',
    ),
    Stylist(
      id: 'lucero',
      name: 'Lucero Huamán',
      role: 'Manicurista',
      categories: ['nails'],
      priceFactor: 1.0,
      rating: 4.6,
      reviewCount: 57,
      years: 3,
      bio: 'Rápida y cuidadosa. Ideal para un retoque antes del trabajo.',
      specialties: ['Manicure', 'Pedicure'],
      portfolio: [
        'assets/services/pedicure.jpg',
        'assets/services/manicure.jpg',
        'assets/services/pedicure.jpg',
        'assets/services/manicure.jpg',
        'assets/services/manicure.jpg',
      ],
      avatar: 'assets/stylists/lucero.jpg',
    ),
    Stylist(
      id: 'camila',
      name: 'Camila Rojas',
      role: 'Especialista en pestañas',
      categories: ['lash'],
      priceFactor: 1.0,
      rating: 4.8,
      reviewCount: 143,
      years: 6,
      bio: 'Lifting y cejas que se ven tuyos, solo que mejor.',
      specialties: ['Lifting', 'Cejas', 'Tinte'],
      portfolio: [
        'assets/services/lifting.jpg',
        'assets/services/cejas.jpg',
        'assets/services/lifting.jpg',
        'assets/services/cejas.jpg',
        'assets/services/lifting.jpg',
      ],
      avatar: 'assets/stylists/camila.jpg',
    ),
    Stylist(
      id: 'andrea',
      name: 'Andrea Salas',
      role: 'Terapeuta de spa',
      categories: ['spa'],
      priceFactor: 1.0,
      rating: 4.9,
      reviewCount: 88,
      years: 8,
      bio: 'Masajes descontracturantes y faciales para pieles sensibles.',
      specialties: ['Masajes', 'Faciales'],
      portfolio: [
        'assets/services/masaje.jpg',
        'assets/services/facial.jpg',
        'assets/services/masaje.jpg',
        'assets/services/facial.jpg',
        'assets/services/masaje.jpg',
      ],
      avatar: 'assets/stylists/andrea.jpg',
    ),
  ];

  static const List<StylistReviewSample> _reviews = [
    StylistReviewSample(
      author: 'Mariana C.',
      rating: 5,
      comment:
          'Me entendió a la primera. El color quedó igual a la foto que le mostré.',
      when: 'hace 2 semanas',
    ),
    StylistReviewSample(
      author: 'Paola R.',
      rating: 5,
      comment: 'Puntual, cuidadosa y el resultado duró muchísimo.',
      when: 'hace 1 mes',
    ),
    StylistReviewSample(
      author: 'Daniela V.',
      rating: 4,
      comment: 'Muy buena atención. Volveré para el retoque.',
      when: 'hace 2 meses',
    ),
  ];

  @override
  List<ServiceCategory> getCategories() => _categories;

  @override
  ServiceCategory getCategoryById(String id) =>
      _categories.firstWhere((c) => c.id == id, orElse: () => _categories.first);

  @override
  List<Service> getServices() => _services;

  @override
  List<Service> getPopularServices() =>
      _popularIds.map(getServiceById).toList();

  @override
  Service getServiceById(String id) =>
      _services.firstWhere((s) => s.id == id, orElse: () => _services.first);

  @override
  List<Extra> getExtras() => _extras.values.toList();

  @override
  Extra getExtraById(String id) => _extras[id]!;

  @override
  List<Extra> getExtrasForService(Service service) =>
      service.extras.map((id) => _extras[id]!).toList();

  @override
  List<Stylist> getStylists() => _stylists;

  @override
  Stylist getStylistById(String id) =>
      _stylists.firstWhere((s) => s.id == id, orElse: () => _stylists.first);

  @override
  List<Stylist> getStylistsForCategory(String categoryId) =>
      _stylists.where((s) => s.categories.contains(categoryId)).toList();

  @override
  List<Stylist> getStylistsForService(Service service) =>
      getStylistsForCategory(service.category);

  @override
  List<StylistReviewSample> getSampleReviews() => _reviews;
}
