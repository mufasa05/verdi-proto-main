import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/mock_app_data.dart';
import '../../../state/cart_state.dart';
import '../../../state/app_state.dart';
import '../../../state/platform_data_state.dart';
import '../../../state/chat_state.dart';
import '../../../widgets/cart_drawer.dart';
import '../../logistics/data/logistics_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../features/auth/state/auth_state.dart';
import 'package:verdi/core/services/verdi_api_service.dart';

class MarketplacePage extends ConsumerStatefulWidget {
  const MarketplacePage({super.key});

  @override
  ConsumerState<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends ConsumerState<MarketplacePage>
    with SingleTickerProviderStateMixin {
  static const green = Color(0xFF16803C);
  static const dark = Color(0xFF18181B);
  static const muted = Color(0xFF6B7280);
  static const bgLight = Color(0xFFF7F6F2);
  static const stoneBg = Color(0xFFECEAE4);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = const [
    'All',
    'Maize',
    'Tomatoes',
    'Potatoes',
    'Onions',
    'Beans',
    'Fruits',
  ];

  String _selectedLocation = 'All regions';
  String _selectedCategoryFilter = 'All categories';
  String _selectedType = 'All types';
  String _selectedPriceRange = 'Any price';
  String _selectedSort = 'Recommended';
  String _currentViewMode = 'grid';
  int _visibleItemCount = 8;

  late List<MarketplaceProduct> _allProducts;

  final List<MarketplaceProduct> _defaultProducts = const [
    MarketplaceProduct(
      name: 'Tomatoes',
      category: 'Tomatoes',
      description: 'Red, fresh tomatoes from irrigated beds.',
      price: '\$0.40 / kg',
      seller: 'Chiredzi Fresh Farms',
      location: 'Chiredzi',
      quantity: '3,000 kg available',
      distance: '4.2 km',
      imageUrl: 'https://images.unsplash.com/photo-1592417817098-8f3d6eb19675?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Maize',
      category: 'Maize',
      description: 'White A-quality clean dried grain.',
      price: '\$0.30 / kg',
      seller: 'Green Valley Farms',
      location: 'Chiredzi',
      quantity: '2,000 kg available',
      distance: '3.2 km',
      imageUrl: 'https://images.unsplash.com/photo-1551754655-cd27e38d2076?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Potatoes',
      category: 'Potatoes',
      description: 'Firm Irish ware potatoes in sacks.',
      price: '\$0.50 / kg',
      seller: 'Mutey Farm Produce',
      location: 'Chiredzi',
      quantity: '500 kg available',
      distance: '11 km',
      imageUrl: 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Onions',
      category: 'Onions',
      description: 'Cured red onions with long shelf life.',
      price: '\$0.20 / kg',
      seller: 'ZimbabweWest Co.',
      location: 'Chiredzi',
      quantity: '1,000 kg available',
      distance: '15 km',
      imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Green Beans',
      category: 'Beans',
      description: 'Fresh crisp green snap beans.',
      price: '\$0.50 / kg',
      seller: 'Yaram Gardens',
      location: 'Chiredzi',
      quantity: '300 kg available',
      distance: '12 km',
      imageUrl: 'https://images.unsplash.com/photo-1567375698348-5d9d5ae99de0?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Cabbage',
      category: 'Vegetables',
      description: 'Fresh green drumhead cabbage.',
      price: '\$0.60 / kg',
      seller: 'Shawa Greens',
      location: 'Chiredzi',
      quantity: '400 kg available',
      distance: '13 km',
      imageUrl: 'https://images.unsplash.com/photo-1598170845058-12ef4a457939?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Avocados',
      category: 'Fruits',
      description: 'Export-grade Hass avocados.',
      price: '\$1.20 / kg',
      seller: 'Tropics Produce',
      location: 'Chiredzi',
      quantity: '200 kg available',
      distance: '20 km',
      imageUrl: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Oranges',
      category: 'Fruits',
      description: 'Sweet navel oranges.',
      price: '\$0.75 / kg',
      seller: 'Gutu Valley',
      location: 'Chiredzi',
      quantity: '300 kg available',
      distance: '22 km',
      imageUrl: 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Carrots',
      category: 'Vegetables',
      description: 'Crisp organic orange carrots.',
      price: '\$0.70 / kg',
      seller: 'Mvurwi Organic Estates',
      location: 'Harare',
      quantity: '1,500 kg available',
      distance: '18 km',
      imageUrl: 'https://images.unsplash.com/photo-1447175008436-08417090ea93?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sweet Potatoes',
      category: 'Potatoes',
      description: 'Orange-fleshed sweet potatoes.',
      price: '\$0.45 / kg',
      seller: 'Bindura Roots Co.',
      location: 'Bindura',
      quantity: '800 kg available',
      distance: '25 km',
      imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Watermelon',
      category: 'Fruits',
      description: 'Fresh juicy sweet watermelon.',
      price: '\$1.50 / unit',
      seller: 'Middle Sabi Orchards',
      location: 'Chiredzi',
      quantity: '600 units available',
      distance: '28 km',
      imageUrl: 'https://images.unsplash.com/photo-1587049352846-4a222e784d38?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Soybeans',
      category: 'Beans',
      description: 'Grade-1 golden soybeans for crushing/feed.',
      price: '\$0.55 / kg',
      seller: 'Mazowe Grains',
      location: 'Mazowe',
      quantity: '5,000 kg available',
      distance: '30 km',
      imageUrl: 'https://images.unsplash.com/photo-1599599810694-b5b37304c041?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Wheat Grain',
      category: 'Maize',
      description: 'Premium milling wheat.',
      price: '\$0.35 / kg',
      seller: 'Highveld Agro',
      location: 'Gweru',
      quantity: '10,000 kg available',
      distance: '35 km',
      imageUrl: 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Garlic',
      category: 'Onions',
      description: 'Fresh purple garlic bulbs.',
      price: '\$2.50 / kg',
      seller: 'Nyanga Highlands',
      location: 'Mutare',
      quantity: '250 kg available',
      distance: '40 km',
      imageUrl: 'https://images.unsplash.com/photo-1540148426945-6cf22a6b2383?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Green Peppers',
      category: 'Vegetables',
      description: 'Crisp green bell peppers.',
      price: '\$0.80 / kg',
      seller: 'Save Valley Greens',
      location: 'Chiredzi',
      quantity: '450 kg available',
      distance: '14 km',
      imageUrl: 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Groundnuts',
      category: 'Beans',
      description: 'Shelled raw groundnuts.',
      price: '\$1.10 / kg',
      seller: 'Gutu Co-op',
      location: 'Masvingo',
      quantity: '1,200 kg available',
      distance: '32 km',
      imageUrl: 'https://images.unsplash.com/photo-1567427017947-545c5f8d16ad?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Hybrid Seed Maize SC719',
      category: 'More',
      description: 'High-yield drought-tolerant certified seed maize.',
      price: '\$45.00 / bag',
      seller: 'Seed Co Zimbabwe',
      location: 'Harare',
      quantity: '150 bags available',
      distance: '12 km',
      imageUrl: 'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Compound D Fertilizer',
      category: 'More',
      description: 'NPK 7:14:7 basal dressing fertilizer (50kg).',
      price: '\$28.00 / bag',
      seller: 'AgriSupply',
      location: 'Chiredzi',
      quantity: '200 bags available',
      distance: '7.5 km',
      imageUrl: 'assets/images/compound_d.jpg',
    ),
    MarketplaceProduct(
      name: 'Ammonium Nitrate (AN)',
      category: 'More',
      description: 'High-nitrogen top-dressing fertilizer (50kg).',
      price: '\$32.00 / bag',
      seller: 'Windmill Agri',
      location: 'Masvingo',
      quantity: '180 bags available',
      distance: '19 km',
      imageUrl: 'https://images.unsplash.com/photo-1628352081506-83c43123ed6d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Organic Vermicompost',
      category: 'More',
      description: 'Enriched worm casting compost for soil health.',
      price: '\$12.00 / bag',
      seller: 'EcoSoil Organics',
      location: 'Mutare',
      quantity: '500 bags available',
      distance: '22 km',
      imageUrl: 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Drip Irrigation Kit (1 Ha)',
      category: 'More',
      description: 'Solar-compatible drip irrigation system complete with valves & headers.',
      price: '\$250.00 / kit',
      seller: 'AgriSupply',
      location: 'Harare',
      quantity: '15 kits available',
      distance: '10 km',
      imageUrl: 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Bio-Pesticide Neem Extract',
      category: 'More',
      description: 'Organic broad-spectrum botanical pest control (1L).',
      price: '\$14.00 / bottle',
      seller: 'Green Guard Zim',
      location: 'Chiredzi',
      quantity: '80 bottles available',
      distance: '8.0 km',
      imageUrl: 'https://images.unsplash.com/photo-1607613009820-a29f7bb81c04?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sorghum Grain',
      category: 'Maize',
      description: 'Red sorghum grain for milling, brewing & stockfeed.',
      price: '\$0.28 / kg',
      seller: 'Lowveld Drylands',
      location: 'Chiredzi',
      quantity: '3,500 kg available',
      distance: '16 km',
      imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sugar Beans',
      category: 'Beans',
      description: 'Grade-A dried red sugar beans.',
      price: '\$1.15 / kg',
      seller: 'Birchenough Farms',
      location: 'Chipinge',
      quantity: '2,200 kg available',
      distance: '26 km',
      imageUrl: 'https://images.unsplash.com/photo-1551462147-37885acc36f1?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Papaya / Pawpaw',
      category: 'Fruits',
      description: 'Fresh red-fleshed sweet papayas.',
      price: '\$0.90 / kg',
      seller: 'Honde Valley Orchards',
      location: 'Mutare',
      quantity: '850 kg available',
      distance: '38 km',
      imageUrl: 'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Macadamia Nuts',
      category: 'Fruits',
      description: 'Raw macadamia nuts in shell for processors.',
      price: '\$3.80 / kg',
      seller: 'Chipinge Agro Estates',
      location: 'Chipinge',
      quantity: '1,100 kg available',
      distance: '45 km',
      imageUrl: 'https://images.unsplash.com/photo-1596560548464-f010549b84d7?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: '75HP Utility Farm Tractor',
      category: 'More',
      description: 'Serviced 4WD diesel tractor with PTO output.',
      price: '\$8,500 / unit',
      seller: 'AgriTech Zimbabwe',
      location: 'Harare',
      quantity: '2 units available',
      distance: '18.6 km',
      imageUrl: 'assets/images/tractor.jpg',
    ),
    MarketplaceProduct(
      name: '2-Row Precision Maize Planter',
      category: 'More',
      description: 'Tractor-towed precision seed & fertilizer planter.',
      price: '\$2,100 / unit',
      seller: 'Farm Tools Hub',
      location: 'Bulawayo',
      quantity: '3 units available',
      distance: '24.3 km',
      imageUrl: 'assets/images/planter.jpg',
    ),
    MarketplaceProduct(
      name: '3-Disc Heavy Duty Plough',
      category: 'More',
      description: 'Reinforced disc plough for deep tilling.',
      price: '\$680 / unit',
      seller: 'Farm Tools Hub',
      location: 'Masvingo',
      quantity: '4 units available',
      distance: '11.2 km',
      imageUrl: 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Solar Grain Moisture Meter',
      category: 'More',
      description: 'Handheld digital moisture analyzer for grains & seeds.',
      price: '\$85.00 / unit',
      seller: 'PrecisionAg Zim',
      location: 'Harare',
      quantity: '25 units available',
      distance: '15 km',
      imageUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Cold Storage Container Bay (20ft)',
      category: 'More',
      description: 'Rental temperature-controlled post-harvest cold room (0°C to 10°C).',
      price: '\$120.00 / day',
      seller: 'Lowveld ColdChain Ltd',
      location: 'Chiredzi',
      quantity: '4 bays available',
      distance: '5.0 km',
      imageUrl: 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Refrigerated Freight Transport',
      category: 'More',
      description: 'Cold-chain refrigerated truck delivery service for perishables.',
      price: '\$0.15 / km/ton',
      seller: 'ZimExpress Freight',
      location: 'Masvingo',
      quantity: 'Fleet on demand',
      distance: '6.2 km',
      imageUrl: 'https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Multi-Crop Hammer Mill',
      category: 'More',
      description: '15HP diesel grain mill & processor for maize meal.',
      price: '\$1,450 / unit',
      seller: 'Harare Machinery Works',
      location: 'Harare',
      quantity: '5 units available',
      distance: '21 km',
      imageUrl: 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Harvest Vent Crates (50L)',
      category: 'More',
      description: 'Stackable food-grade plastic crates for produce transport.',
      price: '\$6.50 / crate',
      seller: 'PolyPack Zim',
      location: 'Bulawayo',
      quantity: '400 crates available',
      distance: '14 km',
      imageUrl: 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Red Chilli Peppers',
      category: 'Vegetables',
      description: 'Pungent red chillies packed for markets & processors.',
      price: '\$2.20 / kg',
      seller: 'Save Valley Spices',
      location: 'Chiredzi',
      quantity: '550 kg available',
      distance: '9.4 km',
      imageUrl: 'https://images.unsplash.com/photo-1588252303782-77d4b4a1b021?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Ginger Bulbs',
      category: 'Vegetables',
      description: 'Aromatically rich fresh ginger roots.',
      price: '\$3.10 / kg',
      seller: 'Eastern Highlands Ginger',
      location: 'Mutare',
      quantity: '320 kg available',
      distance: '27 km',
      imageUrl: 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Turmeric Root',
      category: 'Vegetables',
      description: 'Bright golden turmeric root rich in curcumin.',
      price: '\$3.50 / kg',
      seller: 'Honede Organics',
      location: 'Chipinge',
      quantity: '190 kg available',
      distance: '34 km',
      imageUrl: 'https://images.unsplash.com/photo-1615485290177-3e547372cf93?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Butternut Squash',
      category: 'Vegetables',
      description: 'Sweet orange butternut squash in bulk.',
      price: '\$0.40 / kg',
      seller: 'Lowveld Farms',
      location: 'Chiredzi',
      quantity: '1,800 kg available',
      distance: '6.1 km',
      imageUrl: 'https://images.unsplash.com/photo-1508747703725-719777637510?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Pumpkins',
      category: 'Vegetables',
      description: 'Large firm field pumpkins for food & feed.',
      price: '\$0.35 / kg',
      seller: 'Mzarabani Produce',
      location: 'Masvingo',
      quantity: '900 kg available',
      distance: '17 km',
      imageUrl: 'https://images.unsplash.com/photo-1570586437263-ab629fccc818?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Baby Spinach',
      category: 'Vegetables',
      description: 'Fresh hydro-cooled tender baby spinach leaves.',
      price: '\$1.10 / kg',
      seller: 'Greens Direct',
      location: 'Chiredzi',
      quantity: '250 kg available',
      distance: '3.9 km',
      imageUrl: 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Broccoli',
      category: 'Vegetables',
      description: 'Compact dark-green broccoli florets.',
      price: '\$1.40 / kg',
      seller: 'Nyanga Coolfields',
      location: 'Mutare',
      quantity: '400 kg available',
      distance: '31 km',
      imageUrl: 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Cauliflower Heads',
      category: 'Vegetables',
      description: 'Crisp snow-white cauliflower heads.',
      price: '\$1.30 / kg',
      seller: 'Nyanga Coolfields',
      location: 'Mutare',
      quantity: '350 kg available',
      distance: '31 km',
      imageUrl: 'https://images.unsplash.com/photo-1568584711075-3d021a7c3ca3?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Red Beetroot',
      category: 'Vegetables',
      description: 'Washed sweet red beetroot in bundles.',
      price: '\$0.65 / kg',
      seller: 'Save Valley Greens',
      location: 'Chiredzi',
      quantity: '600 kg available',
      distance: '8.5 km',
      imageUrl: 'https://images.unsplash.com/photo-1593105544559-ecb03bf76f82?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Cucumber',
      category: 'Vegetables',
      description: 'Crisp greenhouse field cucumbers.',
      price: '\$0.70 / kg',
      seller: 'Green Valley Farms',
      location: 'Chiredzi',
      quantity: '750 kg available',
      distance: '5.2 km',
      imageUrl: 'https://images.unsplash.com/photo-1449300079323-02e209d9d3a6?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Yellow Lemons',
      category: 'Fruits',
      description: 'High-acid thin-skinned Eureka yellow lemons.',
      price: '\$0.80 / kg',
      seller: 'Beitbridge Citrus',
      location: 'Beitbridge',
      quantity: '2,500 kg available',
      distance: '48 km',
      imageUrl: 'https://images.unsplash.com/photo-1534531141161-e41d133a8b50?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Bananas',
      category: 'Fruits',
      description: 'Grade-A sweet Cavendish banana hands.',
      price: '\$0.55 / kg',
      seller: 'Burma Valley Estate',
      location: 'Mutare',
      quantity: '4,000 kg available',
      distance: '41 km',
      imageUrl: 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sweet Pineapples',
      category: 'Fruits',
      description: 'Sun-ripened Victoria pineapples.',
      price: '\$1.10 / unit',
      seller: 'Honde Valley Fruits',
      location: 'Chipinge',
      quantity: '1,200 units available',
      distance: '39 km',
      imageUrl: 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Red Apples',
      category: 'Fruits',
      description: 'Crisp Royal Gala red apples.',
      price: '\$1.60 / kg',
      seller: 'Nyanga Apple Orchards',
      location: 'Mutare',
      quantity: '1,500 kg available',
      distance: '52 km',
      imageUrl: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Passion Fruits',
      category: 'Fruits',
      description: 'Aromatic purple passion fruit crates.',
      price: '\$2.10 / kg',
      seller: 'Eastern Highlands Co-op',
      location: 'Mutare',
      quantity: '450 kg available',
      distance: '36 km',
      imageUrl: 'https://images.unsplash.com/photo-1526318896980-cf78c088247c?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Table Grapes',
      category: 'Fruits',
      description: 'Sweet red seedless table grapes.',
      price: '\$2.40 / kg',
      seller: 'Limpopo Vineyards',
      location: 'Beitbridge',
      quantity: '800 kg available',
      distance: '55 km',
      imageUrl: 'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Guavas',
      category: 'Fruits',
      description: 'Fragrant pink-fleshed sweet guavas.',
      price: '\$0.70 / kg',
      seller: 'Lowveld Orchards',
      location: 'Chiredzi',
      quantity: '650 kg available',
      distance: '11 km',
      imageUrl: 'https://images.unsplash.com/photo-1536511135885-364d99c43b9d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Raw Cashew Nuts',
      category: 'Fruits',
      description: 'Dried in-shell cashew nuts.',
      price: '\$3.20 / kg',
      seller: 'Zambezi Cashews',
      location: 'Masvingo',
      quantity: '1,400 kg available',
      distance: '43 km',
      imageUrl: 'https://images.unsplash.com/photo-1509358271058-acd02cc93898?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sunflower Seeds',
      category: 'Beans',
      description: 'High-oil black sunflower seeds for processing.',
      price: '\$0.60 / kg',
      seller: 'Middle Sabi Grain',
      location: 'Chiredzi',
      quantity: '6,000 kg available',
      distance: '24 km',
      imageUrl: 'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sesame Seeds',
      category: 'Beans',
      description: 'Cleaned white sesame seeds for export.',
      price: '\$1.80 / kg',
      seller: 'Lowveld Exports',
      location: 'Chiredzi',
      quantity: '2,000 kg available',
      distance: '29 km',
      imageUrl: 'https://images.unsplash.com/photo-1508061257972-3ac93bfe95a0?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Cowpeas / Nhemba',
      category: 'Beans',
      description: 'Clean dry cowpeas for cooking and fodder.',
      price: '\$0.85 / kg',
      seller: 'Gutu Dryland Produce',
      location: 'Masvingo',
      quantity: '1,800 kg available',
      distance: '33 km',
      imageUrl: 'https://images.unsplash.com/photo-1515543237350-b3eea1ec8082?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Finger Millet (Rapoko)',
      category: 'Maize',
      description: 'Traditional red finger millet grain.',
      price: '\$0.95 / kg',
      seller: 'Buhera Small Grains',
      location: 'Masvingo',
      quantity: '2,500 kg available',
      distance: '37 km',
      imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Pearl Millet (Mhunga)',
      category: 'Maize',
      description: 'Nutritious pearl millet grain.',
      price: '\$0.80 / kg',
      seller: 'Chiredzi Drylands',
      location: 'Chiredzi',
      quantity: '3,000 kg available',
      distance: '19 km',
      imageUrl: 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'White Rice Grain',
      category: 'Maize',
      description: 'Cleaned white long-grain paddy rice.',
      price: '\$0.75 / kg',
      seller: 'Middle Sabi Irrigation',
      location: 'Chiredzi',
      quantity: '4,500 kg available',
      distance: '28 km',
      imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Raw Cotton Bales',
      category: 'More',
      description: 'High-lint seed cotton bales for ginning.',
      price: '\$0.48 / kg',
      seller: 'Gokwe Cotton Growers',
      location: 'Gweru',
      quantity: '12,000 kg available',
      distance: '62 km',
      imageUrl: 'https://images.unsplash.com/photo-1606041008023-472dfb5e530f?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Raw Tobacco Leaves',
      category: 'More',
      description: 'Flue-cured golden Virginia tobacco leaf bales.',
      price: '\$3.40 / kg',
      seller: 'Karoi Tobacco Estates',
      location: 'Harare',
      quantity: '5,000 kg available',
      distance: '58 km',
      imageUrl: 'https://images.unsplash.com/photo-1527153857715-3908f2bae5e8?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Pure Wildflower Honey',
      category: 'More',
      description: '100% pure raw unpasteurized honey (500g glass jar).',
      price: '\$4.50 / jar',
      seller: 'Nyanga Apiaries',
      location: 'Mutare',
      quantity: '350 jars available',
      distance: '35 km',
      imageUrl: 'https://images.unsplash.com/photo-1587049352846-4a222e784d38?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Farm Milk',
      category: 'More',
      description: 'Fresh whole dairy milk (5L container).',
      price: '\$4.20 / unit',
      seller: 'Gweru Dairy Farm',
      location: 'Gweru',
      quantity: '120 units available',
      distance: '45 km',
      imageUrl: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Artisanal Farm Cheese',
      category: 'More',
      description: 'Aged Gouda whole cheese wheel (1kg).',
      price: '\$11.00 / wheel',
      seller: 'Highveld Creamery',
      location: 'Harare',
      quantity: '40 wheels available',
      distance: '50 km',
      imageUrl: 'https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Brahman Breeding Bull',
      category: 'More',
      description: 'Registered 3-year stud Brahman bull.',
      price: '\$1,200.00 / head',
      seller: 'Lowveld Brahman Stud',
      location: 'Chiredzi',
      quantity: '3 heads available',
      distance: '15 km',
      imageUrl: 'https://images.unsplash.com/photo-1527153857715-3908f2bae5e8?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Boer Goats',
      category: 'More',
      description: 'Pedigree Boer goat stud bucks and does.',
      price: '\$140.00 / head',
      seller: 'Gwanda Goat Breeders',
      location: 'Gwanda',
      quantity: '25 heads available',
      distance: '65 km',
      imageUrl: 'https://images.unsplash.com/photo-1524024973431-2ad916746881?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Dorper Sheep',
      category: 'More',
      description: 'Commercial breeding Dorper ewes.',
      price: '\$110.00 / head',
      seller: 'Matopos Sheep Ranch',
      location: 'Bulawayo',
      quantity: '40 heads available',
      distance: '70 km',
      imageUrl: 'https://images.unsplash.com/photo-1484557052118-f32bd25b45b5?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Day-Old Broiler Chicks',
      category: 'More',
      description: 'Vaccinated Cobb 500 day-old broiler chicks (box of 100).',
      price: '\$85.00 / box',
      seller: 'Chiredzi Hatcheries',
      location: 'Chiredzi',
      quantity: '30 boxes available',
      distance: '4.5 km',
      imageUrl: 'https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Fresh Table Eggs (30-egg tray)',
      category: 'More',
      description: 'Grade-L fresh brown eggs (crate of 30).',
      price: '\$4.20 / tray',
      seller: 'Sunrise Poultry',
      location: 'Chiredzi',
      quantity: '150 trays available',
      distance: '3.5 km',
      imageUrl: 'https://images.unsplash.com/photo-1569288052389-dac9b01c5c0a?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Commercial Layer Hens',
      category: 'More',
      description: 'Point-of-lay Lohmann Brown hens (18 weeks).',
      price: '\$8.50 / bird',
      seller: 'Masvingo Layer Farms',
      location: 'Masvingo',
      quantity: '500 birds available',
      distance: '22 km',
      imageUrl: 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Roadrunner Native Chickens',
      category: 'More',
      description: 'Hardy free-range indigenous chickens.',
      price: '\$9.00 / bird',
      seller: 'Save Valley Poultry',
      location: 'Chiredzi',
      quantity: '120 birds available',
      distance: '8.0 km',
      imageUrl: 'https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'High-Yield Soybean Seeds (50kg)',
      category: 'More',
      description: 'Certified high-oil seed soybean bag.',
      price: '\$52.00 / bag',
      seller: 'Seed Co Zimbabwe',
      location: 'Harare',
      quantity: '90 bags available',
      distance: '12 km',
      imageUrl: 'https://images.unsplash.com/photo-1599599810694-b5b37304c041?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Sunflower Hybrid Seed (10kg)',
      category: 'More',
      description: 'High-yielding oilseed sunflower seed bag.',
      price: '\$24.00 / bag',
      seller: 'Pannar Seeds Zim',
      location: 'Harare',
      quantity: '110 bags available',
      distance: '15 km',
      imageUrl: 'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Muriate of Potash (MOP) Fertilizer',
      category: 'More',
      description: 'Potassium fertilizer 60% K2O (50kg bag).',
      price: '\$35.00 / bag',
      seller: 'Omnia Fertilizer',
      location: 'Chiredzi',
      quantity: '140 bags available',
      distance: '7.0 km',
      imageUrl: 'https://images.unsplash.com/photo-1628352081506-83c43123ed6d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Urea 46% Nitrogen Fertilizer',
      category: 'More',
      description: 'High-nitrogen top-dressing prilled Urea (50kg bag).',
      price: '\$31.00 / bag',
      seller: 'Windmill Agri',
      location: 'Masvingo',
      quantity: '220 bags available',
      distance: '19 km',
      imageUrl: 'https://images.unsplash.com/photo-1585314062340-f1a5a7c9328d?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Glyphosate 480 SL Herbicide',
      category: 'More',
      description: 'Systemic non-selective post-emergence weed killer (5L).',
      price: '\$22.00 / bottle',
      seller: 'AgriSupply',
      location: 'Chiredzi',
      quantity: '75 bottles available',
      distance: '6.5 km',
      imageUrl: 'https://images.unsplash.com/photo-1607613009820-a29f7bb81c04?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Copper Oxychloride Fungicide',
      category: 'More',
      description: 'Protective broad-spectrum fungicide for early blight (1kg).',
      price: '\$12.50 / pack',
      seller: 'Green Guard Zim',
      location: 'Chiredzi',
      quantity: '90 packs available',
      distance: '8.0 km',
      imageUrl: 'https://images.unsplash.com/photo-1592417817098-8f3d6eb19675?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Knapsack Crop Sprayer (16L)',
      category: 'More',
      description: 'Ergonomic manual pressure knapsack sprayer with lance.',
      price: '\$25.00 / unit',
      seller: 'Farm Tools Hub',
      location: 'Masvingo',
      quantity: '45 units available',
      distance: '11 km',
      imageUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Solar Water Pump System (3HP)',
      category: 'More',
      description: 'Submersible solar water pump with controller & panels.',
      price: '\$890.00 / system',
      seller: 'SolarAgri Systems',
      location: 'Harare',
      quantity: '8 systems available',
      distance: '14 km',
      imageUrl: 'https://images.unsplash.com/photo-1509391365360-2e959784a276?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Motorized Grain Thresher',
      category: 'More',
      description: '10HP diesel multi-grain threshing machine.',
      price: '\$950.00 / unit',
      seller: 'AgriTech Zimbabwe',
      location: 'Harare',
      quantity: '6 units available',
      distance: '18 km',
      imageUrl: 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Poultry Feeder & Drinker Set',
      category: 'More',
      description: 'Set of 10L bell drinker & 10kg feeder.',
      price: '\$18.00 / set',
      seller: 'Sunrise Poultry',
      location: 'Chiredzi',
      quantity: '60 sets available',
      distance: '3.5 km',
      imageUrl: 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'High-Protein Broiler Feed (50kg)',
      category: 'More',
      description: 'Balanced broiler starter mash feed bag.',
      price: '\$26.00 / bag',
      seller: 'National Foods Agri',
      location: 'Masvingo',
      quantity: '180 bags available',
      distance: '20 km',
      imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Cattle Salt Lick Blocks (20kg)',
      category: 'More',
      description: 'Weather-resistant trace mineral salt block.',
      price: '\$9.50 / block',
      seller: 'AgriSupply',
      location: 'Chiredzi',
      quantity: '200 blocks available',
      distance: '7.5 km',
      imageUrl: 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Flatbed Grain Haulage (30 Ton)',
      category: 'More',
      description: 'Intercity heavy tri-axle truck transport for grain.',
      price: '\$0.12 / km/ton',
      seller: 'ZimExpress Logistics',
      location: 'Masvingo',
      quantity: 'Fleet available',
      distance: '6.0 km',
      imageUrl: 'https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?auto=format&fit=crop&w=900&q=80',
    ),
    MarketplaceProduct(
      name: 'Silo Grain Storage Tank (50 Ton)',
      category: 'More',
      description: 'Galvanized steel grain silo with aeration fan.',
      price: '\$3,800.00 / unit',
      seller: 'Harare Metalworks',
      location: 'Harare',
      quantity: '3 units available',
      distance: '25 km',
      imageUrl: 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=900&q=80',
    ),
  ];

  static const _userListingsPrefKey = 'verdi.marketplace.user_products_v2';

  @override
  void initState() {
    super.initState();
    _allProducts = List.from(_defaultProducts);
    _loadPersistedUserListings();
    _loadBackendListings();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  Future<void> _loadPersistedUserListings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_userListingsPrefKey);
      if (raw != null && raw.isNotEmpty) {
        final List list = jsonDecode(raw);
        final userProducts = list.map((item) => MarketplaceProduct.fromJson(item as Map<String, dynamic>)).toList();
        if (mounted && userProducts.isNotEmpty) {
          setState(() {
            for (final up in userProducts) {
              if (!_allProducts.any((p) => p.name == up.name && p.price == up.price)) {
                _allProducts.insert(0, up);
              }
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading persisted user listings: $e');
    }
  }

  Future<void> _saveUserProduct(MarketplaceProduct product) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_userListingsPrefKey);
      final List list = raw != null && raw.isNotEmpty ? jsonDecode(raw) : [];
      list.insert(0, product.toJson());
      await prefs.setString(_userListingsPrefKey, jsonEncode(list));
    } catch (e) {
      debugPrint('Error saving user listing: $e');
    }
  }

  Future<void> _loadBackendListings() async {
    try {
      final backendData = await VerdiApiService.instance.getMarketplaceListings();
      if (backendData.isNotEmpty) {
        final fetched = backendData.map((map) {
          return MarketplaceProduct(
            name: map['name']?.toString() ?? 'Agri Product',
            category: map['category']?.toString() ?? 'Vegetables',
            description: map['description']?.toString() ?? '',
            price: map['price']?.toString() ?? '\$1.00',
            seller: map['seller']?.toString() ?? 'Verified Producer',
            location: map['location']?.toString() ?? 'Chiredzi',
            quantity: map['quantity']?.toString() ?? '100 kg available',
            distance: map['distance']?.toString() ?? '0.0 km',
            imageUrl: (map['imageUrl']?.toString() != null && map['imageUrl'].toString().isNotEmpty)
                ? map['imageUrl'].toString()
                : 'https://images.unsplash.com/photo-1592417817098-8f3d6eb19675?auto=format&fit=crop&w=900&q=80',
          );
        }).toList();

        if (mounted) {
          setState(() {
            _allProducts = [...fetched, ..._allProducts];
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading backend marketplace listings: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<MarketplaceProduct> get _filteredProducts {
    final isDemo = ref.watch(isDemoModeProvider);
    final search = _searchController.text.trim().toLowerCase();
    final tab = _categories[_tabController.index];

    // Filter out static demo products when in Live mode
    final baseProducts = isDemo
        ? _allProducts
        : _allProducts.where((p) => !_defaultProducts.contains(p)).toList();

    final filtered = baseProducts.where((p) {
      final matchesSearch = search.isEmpty ||
          p.name.toLowerCase().contains(search) ||
          p.description.toLowerCase().contains(search) ||
          p.seller.toLowerCase().contains(search) ||
          p.location.toLowerCase().contains(search);

      final matchesTab = tab == 'All' ||
          p.category.toLowerCase().contains(tab.toLowerCase()) ||
          p.name.toLowerCase().contains(tab.toLowerCase());
      final matchesLocation = _selectedLocation == 'All regions' || p.location == _selectedLocation;
      final matchesCat = _selectedCategoryFilter == 'All categories' || p.category == _selectedCategoryFilter;

      final priceValue = double.tryParse(p.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      final matchesPrice = switch (_selectedPriceRange) {
        'Under \$0.50' => priceValue < 0.50,
        '\$0.50 - \$1.00' => priceValue >= 0.50 && priceValue <= 1.00,
        'Above \$1.00' => priceValue > 1.00,
        _ => true,
      };

      return matchesSearch && matchesTab && matchesLocation && matchesCat && matchesPrice;
    }).toList();

    if (_selectedSort == 'Lowest Price') {
      filtered.sort((a, b) {
        final pa = double.tryParse(a.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        final pb = double.tryParse(b.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        return pa.compareTo(pb);
      });
    } else if (_selectedSort == 'Highest Price') {
      filtered.sort((a, b) {
        final pa = double.tryParse(a.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        final pb = double.tryParse(b.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        return pb.compareTo(pa);
      });
    } else if (_selectedSort == 'Nearest Distance') {
      filtered.sort((a, b) {
        final da = double.tryParse(a.distance.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 999;
        final db = double.tryParse(b.distance.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 999;
        return da.compareTo(db);
      });
    }

    return filtered;
  }

  void _showSellProductDialog() {
    final titleController = TextEditingController();
    final priceController = TextEditingController();
    final quantityController = TextEditingController();
    final locationController = TextEditingController();
    String? selectedCategory;
    String? pickedImageBase64;

    Future<void> pickPhoto(ImageSource source, StateSetter setDialogState) async {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source, imageQuality: 75);
      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setDialogState(() {
          pickedImageBase64 = base64Str;
        });
      }
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            InputDecoration fieldDeco({String? hint, String? prefixText, String? suffixText}) {
              return InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF9CA3AF)),
                prefixText: prefixText,
                prefixStyle: GoogleFonts.inter(fontSize: 14, color: muted, fontWeight: FontWeight.w500),
                suffixText: suffixText,
                suffixStyle: GoogleFonts.inter(fontSize: 13.5, color: muted, fontWeight: FontWeight.w500),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFD4D4D8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: green, width: 1.4),
                ),
              );
            }

            final uploadBox = InkWell(
              onTap: () {
                showModalBottomSheet(
                  context: ctx,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  builder: (pickerCtx) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.photo_library_outlined, color: green),
                          title: const Text('Choose from Gallery'),
                          onTap: () {
                            Navigator.pop(pickerCtx);
                            pickPhoto(ImageSource.gallery, setDialogState);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.camera_alt_outlined, color: green),
                          title: const Text('Take Photo with Camera'),
                          onTap: () {
                            Navigator.pop(pickerCtx);
                            pickPhoto(ImageSource.camera, setDialogState);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 124,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F2EE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: pickedImageBase64 != null ? green : const Color(0xFFD4D4D8),
                    width: pickedImageBase64 != null ? 1.6 : 1.1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: pickedImageBase64 != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(
                            base64Decode(pickedImageBase64!.split(',').last),
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            bottom: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Change',
                                style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.upload_rounded, size: 28, color: Color(0xFF52525B)),
                          const SizedBox(height: 8),
                          Text(
                            'Drag-drop photo',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3F3F46),
                            ),
                          ),
                        ],
                      ),
              ),
            );

            return Dialog(
              backgroundColor: bgLight,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'List Produce',
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: dark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded, color: muted),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Produce Category
                      Text(
                        'Produce Category',
                        style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w500, color: dark),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        hint: Text(
                          'Select Category',
                          style: GoogleFonts.inter(fontSize: 13.5, color: dark),
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: dark),
                        decoration: fieldDeco(),
                        items: const ['Tomatoes', 'Maize', 'Potatoes', 'Onions', 'Beans', 'Vegetables', 'Fruits', 'More']
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setDialogState(() => selectedCategory = v),
                      ),
                      const SizedBox(height: 14),

                      // Title
                      Text(
                        'Title',
                        style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w500, color: dark),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: titleController,
                        decoration: fieldDeco(hint: 'e.g., Fresh Vine Tomatoes'),
                      ),
                      const SizedBox(height: 14),

                      // Price + Available Quantity + Drag-drop photo
                      LayoutBuilder(
                        builder: (context, boxConstraints) {
                          final narrow = boxConstraints.maxWidth < 340;
                          final priceAndQty = Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Price per kg (\$)',
                                style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w500, color: dark),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: priceController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: fieldDeco(prefixText: '\$ ', hint: '0.40'),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Available Quantity (kg)',
                                style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w500, color: dark),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: quantityController,
                                keyboardType: TextInputType.number,
                                decoration: fieldDeco(suffixText: 'kg', hint: '3000'),
                              ),
                            ],
                          );

                          if (narrow) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                priceAndQty,
                                const SizedBox(height: 12),
                                uploadBox,
                              ],
                            );
                          }

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(child: priceAndQty),
                              const SizedBox(width: 14),
                              SizedBox(width: 160, child: uploadBox),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // Farm Location
                      Text(
                        'Farm Location',
                        style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w500, color: dark),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: locationController,
                        decoration: fieldDeco(hint: 'e.g., Chiredzi'),
                      ),
                      const SizedBox(height: 20),

                      // Publish Listing CTA
                      SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            final title = titleController.text.trim();
                            final rawPrice = priceController.text.trim();
                            final rawQty = quantityController.text.trim();
                            final loc = locationController.text.trim().isEmpty
                                ? 'Chiredzi'
                                : locationController.text.trim();
                            final category = selectedCategory ?? 'Tomatoes';

                            if (title.isEmpty || rawPrice.isEmpty) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(content: Text('Please enter a Title and Price per kg.')),
                              );
                              return;
                            }

                            final normalizedPrice = rawPrice.startsWith('\$')
                                ? (rawPrice.contains('/') ? rawPrice : '$rawPrice / kg')
                                : '\$$rawPrice / kg';
                            final normalizedQty = rawQty.isEmpty
                                ? '1,000 kg available'
                                : (rawQty.toLowerCase().contains('kg') ? '$rawQty available' : '$rawQty kg available');
                            final finalImageUrl = (pickedImageBase64 != null && pickedImageBase64!.isNotEmpty)
                                ? pickedImageBase64!
                                : 'https://images.unsplash.com/photo-1592417817098-8f3d6eb19675?auto=format&fit=crop&w=900&q=80';

                            final user = ref.read(authStateProvider).user;
                            final sellerName = (user?.fullName != null && user!.fullName.trim().isNotEmpty)
                                ? user.fullName.trim()
                                : '$loc Fresh Farms';

                            final newProduct = MarketplaceProduct(
                              name: title,
                              category: category,
                              description: 'Fresh $category produce from $loc.',
                              price: normalizedPrice,
                              seller: sellerName,
                              location: loc,
                              quantity: normalizedQty,
                              distance: '1.5 km',
                              imageUrl: finalImageUrl,
                              sellerId: user?.id,
                            );

                            VerdiApiService.instance.createMarketplaceListing({
                              'name': title,
                              'category': category,
                              'description': newProduct.description,
                              'price': normalizedPrice,
                              'seller': sellerName,
                              'location': loc,
                              'quantity': normalizedQty,
                              'imageUrl': finalImageUrl,
                              'status': 'Active',
                            });

                            _saveUserProduct(newProduct);

                            ref.read(platformActivityProvider.notifier).logActivity(
                                  PlatformActivityEvent(
                                    id: 'evt_listing_${DateTime.now().millisecondsSinceEpoch}',
                                    userName: user?.fullName ?? 'Producer',
                                    userId: user?.id ?? 'USR-CURRENT',
                                    userRole: ref.read(appStateProvider).role,
                                    userAvatar: (user?.fullName ?? 'PR').split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join(),
                                    actionTitle: 'Published Produce Listing',
                                    actionDescription: 'Listed $title ($normalizedQty) at $normalizedPrice in $loc',
                                    timestamp: 'Just now',
                                    exactTime: DateTime.now().toIso8601String(),
                                    module: 'Marketplace',
                                    device: 'Verdi Web / Mobile',
                                    status: 'Success',
                                    targetResource: title,
                                    ipAddress: 'Active Node',
                                    metadata: {'name': title, 'price': normalizedPrice, 'quantity': normalizedQty},
                                  ),
                                );

                            setState(() {
                              _allProducts.insert(0, newProduct);
                            });

                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$title published to Marketplace!'),
                                backgroundColor: green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(
                            'Publish Listing',
                            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showNearbyTransportBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const _BookTransportSheet(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  int _gridCount(double width) {
    if (width >= 960) return 4;
    if (width >= 680) return 3;
    return 2;
  }

  void _openCart() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _showProductDetails(BuildContext context, MarketplaceProduct product, VoidCallback onAddToCart) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: product.imageUrl.startsWith('data:image')
                      ? Image.memory(base64Decode(product.imageUrl.split(',').last), fit: BoxFit.cover)
                      : (product.imageUrl.startsWith('assets/')
                          ? Image.asset(product.imageUrl, fit: BoxFit.cover)
                          : CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                              errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
                            )),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(color: green, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    product.distance,
                    style: const TextStyle(color: muted, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                product.name,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.price,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: green,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: Colors.black12),
              const SizedBox(height: 12),
              Text(
                'Description',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: dark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                product.description,
                style: GoogleFonts.inter(fontSize: 14, color: muted, height: 1.4),
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.black12),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 20, color: muted),
                  const SizedBox(width: 8),
                  const Text('Seller: ', style: TextStyle(fontWeight: FontWeight.w600, color: dark)),
                  Text(product.seller, style: const TextStyle(color: muted)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 20, color: muted),
                  const SizedBox(width: 8),
                  const Text('Location: ', style: TextStyle(fontWeight: FontWeight.w600, color: dark)),
                  Text('${product.location} • ${product.quantity}', style: const TextStyle(color: muted)),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _showVerifiedFarmOriginDialog(context, product),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: green.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 16, color: green),
                      const SizedBox(width: 6),
                      Text(
                        'Verified Farm Origin • View Harvest Provenance',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ref.read(chatProvider.notifier).startOrGetThread(
                          product.seller,
                          'Inquiries about ${product.name}',
                          'Hello! I saw your listing for ${product.name} on the marketplace. Is it still available?',
                        );
                    ref.read(appStateProvider.notifier).setNavIndex(2);
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Chat with Seller'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        side: const BorderSide(color: green),
                        foregroundColor: green,
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onAddToCart();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Add to Cart'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider).itemCount;
    final allMatchingProducts = _filteredProducts;
    final displayedProducts = allMatchingProducts.take(_visibleItemCount).toList();
    final isDemo = ref.watch(isDemoModeProvider);
    final trucksCount = isDemo ? 6 : ref.watch(trucksListProvider).length;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const CartDrawer(),
      backgroundColor: bgLight,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktopHeader = constraints.maxWidth >= 900;
            final crossAxisCount = _gridCount(constraints.maxWidth);
            final isMobile = constraints.maxWidth < 700;
            final horizontalPad = isMobile ? 14.0 : 28.0;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top Header Bar
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE7E5DF), width: 1),
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: isMobile ? 10 : 14,
                    ),
                    child: _buildTopHeaderRow(isMobile, isDesktopHeader, cartCount),
                  ),
                ),

                // Category Chips + Filters & Sort Button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 12),
                    child: _buildCategoryAndFilterRow(isMobile),
                  ),
                ),

                // Market Demand & Transport Unified Banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 16),
                    child: _buildUnifiedInsightBanner(isMobile, isDemo, trucksCount),
                  ),
                ),

                // Produce View Section (Grid / List / Map Modes)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 20),
                        sliver: displayedProducts.isEmpty
                            ? SliverToBoxAdapter(
                                child: Container(
                                  padding: const EdgeInsets.all(40),
                                  alignment: Alignment.center,
                                  child: Column(
                                    children: [
                                      const Icon(Icons.storefront_outlined, size: 54, color: muted),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No matching produce found',
                                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: dark),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Be the first to list fresh produce, grains, or livestock on the live marketplace.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(fontSize: 13, color: muted),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: _showSellProductDialog,
                                        icon: const Icon(Icons.add_circle_outline, size: 18),
                                        label: const Text('Sell Produce Now'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: green,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : _currentViewMode == 'map'
                                 ? SliverToBoxAdapter(
                                     child: _MarketplaceMapView(
                                       products: displayedProducts,
                                       onOpenTransport: _showNearbyTransportBottomSheet,
                                       onAddToCart: (p) {
                                         ref.read(cartProvider.notifier).addItem(
                                               CartItem(
                                                 id: '${p.name}-${p.seller}',
                                                 name: p.name,
                                                 price: p.price,
                                                 quantity: 1,
                                                 imageUrl: p.imageUrl,
                                                 supplier: p.seller,
                                               ),
                                             );
                                         ScaffoldMessenger.of(context).showSnackBar(
                                           SnackBar(
                                             content: Text('${p.name} added to cart!'),
                                             action: SnackBarAction(
                                               label: 'Checkout',
                                               textColor: Colors.amber,
                                               onPressed: _openCart,
                                             ),
                                           ),
                                         );
                                       },
                                       onViewDetails: (p) => _showProductDetails(context, p, () {
                                         ref.read(cartProvider.notifier).addItem(
                                               CartItem(
                                                 id: '${p.name}-${p.seller}',
                                                 name: p.name,
                                                 price: p.price,
                                                 quantity: 1,
                                                 imageUrl: p.imageUrl,
                                                 supplier: p.seller,
                                               ),
                                             );
                                       }),
                                     ),
                                   )
                                 : _currentViewMode == 'list'
                                     ? SliverList(
                                         delegate: SliverChildBuilderDelegate(
                                           (context, index) {
                                             final p = displayedProducts[index];
                                             final currentUser = ref.watch(authStateProvider).user;
                                             final currentRole = ref.watch(appStateProvider).role;
                                             final bool canDelete;
                                             if (currentUser == null) {
                                               canDelete = false;
                                             } else if (currentRole == UserRole.admin) {
                                               canDelete = true;
                                             } else if (p.sellerId != null && p.sellerId!.isNotEmpty) {
                                               canDelete = p.sellerId == currentUser.id;
                                             } else {
                                               canDelete = false;
                                             }

                                             return _MarketplaceListTileCard(
                                               product: p,
                                               canDelete: canDelete,
                                               onDelete: () {
                                                 showDialog(
                                                   context: context,
                                                   builder: (context) => AlertDialog(
                                                     title: const Text('Delete Listing'),
                                                     content: Text('Are you sure you want to delete "${p.name}"?'),
                                                     actions: [
                                                       TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                                       ElevatedButton(
                                                         onPressed: () {
                                                           setState(() {
                                                             _allProducts.remove(p);
                                                           });
                                                           Navigator.pop(context);
                                                         },
                                                         style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                                         child: const Text('Delete'),
                                                       ),
                                                     ],
                                                   ),
                                                 );
                                               },
                                               onAddToCart: () {
                                                 ref.read(cartProvider.notifier).addItem(
                                                       CartItem(
                                                         id: '${p.name}-${p.seller}',
                                                         name: p.name,
                                                         price: p.price,
                                                         quantity: 1,
                                                         imageUrl: p.imageUrl,
                                                         supplier: p.seller,
                                                       ),
                                                     );
                                                 ScaffoldMessenger.of(context).showSnackBar(
                                                   SnackBar(
                                                     content: Text('${p.name} added to cart!'),
                                                     action: SnackBarAction(
                                                       label: 'Checkout',
                                                       textColor: Colors.amber,
                                                       onPressed: _openCart,
                                                     ),
                                                   ),
                                                 );
                                               },
                                               onViewDetails: () {
                                                 _showProductDetails(context, p, () {
                                                   ref.read(cartProvider.notifier).addItem(
                                                         CartItem(
                                                           id: '${p.name}-${p.seller}',
                                                           name: p.name,
                                                           price: p.price,
                                                           quantity: 1,
                                                           imageUrl: p.imageUrl,
                                                           supplier: p.seller,
                                                         ),
                                                       );
                                                 });
                                               },
                                             );
                                           },
                                           childCount: displayedProducts.length,
                                         ),
                                       )
                                     : SliverGrid(
                                         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                           crossAxisCount: crossAxisCount,
                                           crossAxisSpacing: isMobile ? 10 : 16,
                                           mainAxisSpacing: isMobile ? 12 : 16,
                                           mainAxisExtent: isMobile ? 270 : 294,
                                         ),
                                         delegate: SliverChildBuilderDelegate(
                                           (context, index) {
                                             final p = displayedProducts[index];
                                             final currentUser = ref.watch(authStateProvider).user;
                                             final currentRole = ref.watch(appStateProvider).role;
                                             final bool canDelete;
                                             if (currentUser == null) {
                                               canDelete = false;
                                             } else if (currentRole == UserRole.admin) {
                                               canDelete = true;
                                             } else if (p.sellerId != null && p.sellerId!.isNotEmpty) {
                                               canDelete = p.sellerId == currentUser.id;
                                             } else {
                                               canDelete = false;
                                             }

                                             return _MarketplaceProductCard(
                                               product: p,
                                               canDelete: canDelete,
                                               onDelete: () {
                                                 showDialog(
                                                   context: context,
                                                   builder: (context) => AlertDialog(
                                                     title: const Text('Delete Listing'),
                                                     content: Text('Are you sure you want to delete "${p.name}"?'),
                                                     actions: [
                                                       TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                                       ElevatedButton(
                                                         onPressed: () {
                                                           setState(() {
                                                             _allProducts.remove(p);
                                                           });
                                                           Navigator.pop(context);
                                                           ScaffoldMessenger.of(context).showSnackBar(
                                                             SnackBar(content: Text('${p.name} deleted.')),
                                                           );
                                                         },
                                                         style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                                         child: const Text('Delete'),
                                                       ),
                                                     ],
                                                   ),
                                                 );
                                               },
                                               onAddToCart: () {
                                                 ref.read(cartProvider.notifier).addItem(
                                                       CartItem(
                                                         id: '${p.name}-${p.seller}',
                                                         name: p.name,
                                                         price: p.price,
                                                         quantity: 1,
                                                         imageUrl: p.imageUrl,
                                                         supplier: p.seller,
                                                       ),
                                                     );
                                                 ScaffoldMessenger.of(context).showSnackBar(
                                                   SnackBar(
                                                     content: Text('${p.name} added to cart!'),
                                                     action: SnackBarAction(
                                                       label: 'Checkout',
                                                       textColor: Colors.amber,
                                                       onPressed: _openCart,
                                                     ),
                                                     duration: const Duration(seconds: 3),
                                                   ),
                                                 );
                                               },
                                               onViewDetails: () {
                                                 _showProductDetails(context, p, () {
                                                   ref.read(cartProvider.notifier).addItem(
                                                         CartItem(
                                                           id: '${p.name}-${p.seller}',
                                                           name: p.name,
                                                           price: p.price,
                                                           quantity: 1,
                                                           imageUrl: p.imageUrl,
                                                           supplier: p.seller,
                                                         ),
                                                       );
                                                   ScaffoldMessenger.of(context).showSnackBar(
                                                     SnackBar(
                                                       content: Text('${p.name} added to cart!'),
                                                       action: SnackBarAction(
                                                         label: 'Checkout',
                                                         textColor: Colors.amber,
                                                         onPressed: _openCart,
                                                       ),
                                                       duration: const Duration(seconds: 3),
                                                     ),
                                                   );
                                                 });
                                               },
                                               isMobile: isMobile,
                                             );
                                           },
                                           childCount: displayedProducts.length,
                                         ),
                                       ),
                      ),

                // Load More Button (shown when additional items exist or expanded)
                if (allMatchingProducts.length > 8)
                  SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 28),
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              if (_visibleItemCount < allMatchingProducts.length) {
                                _visibleItemCount += 8;
                              } else {
                                _visibleItemCount = 8;
                              }
                            });
                          },
                          icon: Icon(
                            _visibleItemCount < allMatchingProducts.length
                                ? Icons.keyboard_arrow_down_rounded
                                : Icons.keyboard_arrow_up_rounded,
                            size: 18,
                          ),
                          label: Text(
                            _visibleItemCount < allMatchingProducts.length
                                ? 'Load More (${allMatchingProducts.length - _visibleItemCount} more)'
                                : 'Show Less',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: dark,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFD4D4D8)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopHeaderRow(bool isMobile, bool isDesktopHeader, int cartCount) {
    if (!isDesktopHeader) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchBox(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _showSellProductDialog,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: dark,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFD4D4D8)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Text(
                    'Sell Produce',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13.5),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: _openCart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Text(
                    'Cart ($cartCount)',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Text(
          'Marketplace',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: dark,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: _buildSearchBox(),
            ),
          ),
        ),
        const SizedBox(width: 24),
        OutlinedButton(
          onPressed: _showSellProductDialog,
          style: OutlinedButton.styleFrom(
            foregroundColor: dark,
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFD4D4D8)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          child: Text(
            'Sell Produce',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13.5),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: _openCart,
          style: ElevatedButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          child: Text(
            'Cart ($cartCount)',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13.5),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBox() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFD4D4D8)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: GoogleFonts.inter(fontSize: 13.5, color: dark),
        decoration: InputDecoration(
          hintText: 'Search produce...',
          hintStyle: GoogleFonts.inter(fontSize: 13.5, color: muted),
          suffixIcon: const Icon(Icons.search_rounded, color: muted, size: 19),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildCategoryAndFilterRow(bool isMobile) {
    final hasActiveFilters = _selectedLocation != 'All regions' ||
        _selectedCategoryFilter != 'All categories' ||
        _selectedType != 'All types' ||
        _selectedPriceRange != 'Any price' ||
        _selectedSort != 'Recommended' ||
        _currentViewMode != 'grid';

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _categories.asMap().entries.map((entry) {
                final index = entry.key;
                final cat = entry.value;
                final isSelected = _tabController.index == index;

                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () {
                      _tabController.animateTo(index);
                      setState(() {});
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 12 : 16,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? stoneBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? dark : const Color(0xFF3F3F46),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: _showFiltersAndSortSheet,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasActiveFilters ? green : const Color(0xFFD4D4D8),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isMobile ? 'Filters' : 'Filters & Sort',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: hasActiveFilters ? green : dark,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: hasActiveFilters ? green : dark,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnifiedInsightBanner(bool isMobile, bool isDemo, int trucksCount) {
    final demandLink = InkWell(
      onTap: () => _showMarketDemandReportDialog(isDemo),
      child: Text(
        '(View Report)',
        style: GoogleFonts.inter(
          fontSize: isMobile ? 12 : 13,
          fontWeight: FontWeight.w500,
          color: dark,
          decoration: TextDecoration.underline,
        ),
      ),
    );

    final bookNowLink = InkWell(
      onTap: _showNearbyTransportBottomSheet,
      child: Text(
        '(Book Now)',
        style: GoogleFonts.inter(
          fontSize: isMobile ? 12 : 13,
          fontWeight: FontWeight.w500,
          color: dark,
          decoration: TextDecoration.underline,
        ),
      ),
    );

    final demandContent = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        Text(
          'Market Demand:',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 12 : 13,
            fontWeight: FontWeight.w700,
            color: dark,
          ),
        ),
        Text(
          isDemo ? 'Maize up 15% this week' : 'Live market baseline active',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 12 : 13,
            color: const Color(0xFF3F3F46),
          ),
        ),
        demandLink,
      ],
    );

    final transportContent = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        Text(
          'Transport:',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 12 : 13,
            fontWeight: FontWeight.w700,
            color: dark,
          ),
        ),
        Text(
          '$trucksCount nearby transporters available',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 12 : 13,
            color: const Color(0xFF3F3F46),
          ),
        ),
        bookNowLink,
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 18,
        vertical: isMobile ? 10 : 11,
      ),
      decoration: BoxDecoration(
        color: stoneBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                demandContent,
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1, color: Color(0xFFD6D3CB)),
                ),
                transportContent,
              ],
            )
          : Row(
              children: [
                Expanded(child: demandContent),
                Container(
                  width: 1,
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  color: const Color(0xFFD0CCC2),
                ),
                Expanded(child: transportContent),
              ],
            ),
    );
  }

  void _showFiltersAndSortSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filters & Sort',
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: dark),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedLocation = 'All regions';
                              _selectedCategoryFilter = 'All categories';
                              _selectedType = 'All types';
                              _selectedPriceRange = 'Any price';
                              _selectedSort = 'Recommended';
                              _currentViewMode = 'grid';
                            });
                            setSheetState(() {});
                          },
                          icon: const Icon(Icons.restart_alt_rounded, size: 16),
                          label: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('View Mode', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700, color: muted)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final mode in [
                          ('grid', 'Grid', Icons.grid_view_rounded),
                          ('list', 'List', Icons.reorder_rounded),
                          ('map', 'Map', Icons.map_outlined),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  setState(() => _currentViewMode = mode.$1);
                                  setSheetState(() {});
                                },
                                icon: Icon(mode.$3, size: 16),
                                label: Text(mode.$2),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: _currentViewMode == mode.$1 ? stoneBg : Colors.white,
                                  foregroundColor: _currentViewMode == mode.$1 ? green : dark,
                                  side: BorderSide(color: _currentViewMode == mode.$1 ? green : const Color(0xFFD4D4D8)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _sheetDropdown(
                      'Location',
                      _selectedLocation,
                      ['All regions', 'Chiredzi', 'Masvingo', 'Mutare', 'Harare', 'Bulawayo'],
                      (v) {
                        setState(() => _selectedLocation = v);
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    _sheetDropdown(
                      'Category',
                      _selectedCategoryFilter,
                      ['All categories', 'Tomatoes', 'Maize', 'Potatoes', 'Onions', 'Beans', 'Vegetables', 'Fruits', 'More'],
                      (v) {
                        setState(() => _selectedCategoryFilter = v);
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    _sheetDropdown(
                      'Produce Type',
                      _selectedType,
                      ['All types', 'Fresh Produce', 'Organic', 'Processed'],
                      (v) {
                        setState(() => _selectedType = v);
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    _sheetDropdown(
                      'Price Range',
                      _selectedPriceRange,
                      ['Any price', 'Under \$0.50', '\$0.50 - \$1.00', 'Above \$1.00'],
                      (v) {
                        setState(() => _selectedPriceRange = v);
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    _sheetDropdown(
                      'Sort By',
                      _selectedSort,
                      ['Recommended', 'Lowest Price', 'Highest Price', 'Nearest Distance'],
                      (v) {
                        setState(() => _selectedSort = v);
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text('Apply Filters', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetDropdown(String label, String value, List<String> options, ValueChanged<String> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  void _showMarketDemandReportDialog(bool isDemo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.trending_up_rounded, color: green),
            const SizedBox(width: 8),
            Text('Market Demand Report', style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: isDemo
              ? [
                  _demandDialogRow('Tomatoes', 'High demand', '+12%', green),
                  const SizedBox(height: 8),
                  _demandDialogRow('Maize', 'High demand', '+15%', green),
                  const SizedBox(height: 8),
                  _demandDialogRow('Potatoes', 'Moderate demand', '+3%', Colors.orange),
                  const SizedBox(height: 8),
                  _demandDialogRow('Onions', 'Stable supply', '-3%', Colors.red),
                ]
              : [
                  Text(
                    'Live auction telemetry baseline normal. No abnormal regional demand volatility detected.',
                    style: GoogleFonts.inter(fontSize: 13, color: muted),
                  ),
                ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(appStateProvider.notifier).setNavIndex(3);
            },
            child: const Text('Full Analytics'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _demandDialogRow(String crop, String status, String change, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(crop, style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: dark, fontSize: 13)),
                Text(status, style: GoogleFonts.inter(color: color, fontWeight: FontWeight.w600, fontSize: 11)),
              ],
            ),
          ),
          Text(change, style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: color, fontSize: 13)),
        ],
      ),
    );
  }
}

class _MarketplaceProductCard extends StatelessWidget {
  final MarketplaceProduct product;
  final VoidCallback onAddToCart;
  final VoidCallback onViewDetails;
  final VoidCallback? onDelete;
  final bool canDelete;
  final bool isMobile;

  const _MarketplaceProductCard({
    required this.product,
    required this.onAddToCart,
    required this.onViewDetails,
    this.onDelete,
    required this.canDelete,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final p = product;
    final priceParts = p.price.split('/');
    final mainPrice = priceParts.first.trim();
    final unitSuffix = priceParts.length > 1 ? '/ ${priceParts.sublist(1).join('/').trim()}' : '';
    final compactQuantity = p.quantity.replaceAll(' available', '').trim();
    final pad = isMobile ? 10.0 : 14.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image with top-right distance pill
            GestureDetector(
              onTap: onViewDetails,
              child: SizedBox(
                height: isMobile ? 112 : 138,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: p.imageUrl.startsWith('data:image')
                          ? Image.memory(
                              base64Decode(p.imageUrl.split(',').last),
                              fit: BoxFit.cover,
                            )
                          : (p.imageUrl.startsWith('assets/')
                              ? Image.asset(
                                  p.imageUrl,
                                  fit: BoxFit.cover,
                                )
                              : CachedNetworkImage(
                                  imageUrl: p.imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey.shade100,
                                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: Colors.grey.shade100,
                                    child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                                  ),
                                )),
                    ),

                    // Distance Pill (Top Right)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: _MarketplacePageState.green,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on, size: 11, color: Colors.white),
                            const SizedBox(width: 3),
                            Text(
                              p.distance,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Delete button for owners/admins
                    if (canDelete && onDelete != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: GestureDetector(
                          onTap: onDelete,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.delete_outline, size: 15, color: Colors.red),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Card Body Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 10, pad, pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Name + Price
                    InkWell(
                      onTap: onViewDetails,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 13 : 14.5,
                                fontWeight: FontWeight.w700,
                                color: _MarketplacePageState.dark,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          RichText(
                            maxLines: 1,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: mainPrice,
                                  style: GoogleFonts.inter(
                                    fontSize: isMobile ? 13 : 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: _MarketplacePageState.green,
                                  ),
                                ),
                                if (unitSuffix.isNotEmpty)
                                  TextSpan(
                                    text: ' $unitSuffix',
                                    style: GoogleFonts.inter(
                                      fontSize: isMobile ? 10.5 : 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF3F3F46),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Row 2: Seller + Verified + Available Quantity
                    Row(
                      children: [
                        const Icon(Icons.check_circle, size: 13, color: Color(0xFF71717A)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  p.seller,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: isMobile ? 10.5 : 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF52525B),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(Icons.verified, size: 12, color: Color(0xFF71717A)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          compactQuantity,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: isMobile ? 10.5 : 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF3F3F46),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _showVerifiedFarmOriginDialog(context, p),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _MarketplacePageState.green.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 11,
                              color: _MarketplacePageState.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Verified Farm Origin',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 9.5 : 10,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF15803D),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Row 3: Full-width + Add button
                    SizedBox(
                      width: double.infinity,
                      height: isMobile ? 34 : 38,
                      child: ElevatedButton(
                        onPressed: onAddToCart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _MarketplacePageState.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          '+ Add',
                          style: GoogleFonts.inter(
                            fontSize: isMobile ? 12.5 : 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showVerifiedFarmOriginDialog(
  BuildContext context,
  MarketplaceProduct product,
) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Verified Farm Origin',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.eco_rounded, color: Color(0xFF16A34A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${product.name} sourced directly from ${product.seller}.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _originDetailRow(Icons.place_outlined, 'Farm Location', product.location),
            _originDetailRow(Icons.schedule_outlined, 'Harvest Window', 'Harvested within last 24 hours'),
            _originDetailRow(Icons.health_and_safety_outlined, 'Safety Inspection', 'Residue & quality grading passed'),
            _originDetailRow(Icons.local_shipping_outlined, 'Cold-Chain Handling', 'Temp-monitored farmgate pickup'),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
          ),
          child: const Text('Got it'),
        ),
      ],
    ),
  );
}

Widget _originDetailRow(IconData icon, String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF16A34A)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.inter(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: const Color(0xFF475569),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MarketplaceListTileCard extends StatelessWidget {
  final MarketplaceProduct product;
  final bool canDelete;
  final VoidCallback onDelete;
  final VoidCallback onAddToCart;
  final VoidCallback onViewDetails;

  const _MarketplaceListTileCard({
    required this.product,
    required this.canDelete,
    required this.onDelete,
    required this.onAddToCart,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);
    const dark = Color(0xFF0F172A);
    const muted = Color(0xFF64748B);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onViewDetails,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.grass_rounded, color: green, size: 36),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.category,
                            style: GoogleFonts.inter(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: green,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (canDelete)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.name,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.storefront_outlined, size: 13, color: muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${product.seller} • ${product.distance}',
                            style: GoogleFonts.inter(fontSize: 12, color: muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.price,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: green,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: onAddToCart,
                          icon: const Icon(Icons.add_shopping_cart_rounded, size: 14),
                          label: const Text('Add'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            textStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketplaceMapView extends StatefulWidget {
  final List<MarketplaceProduct> products;
  final VoidCallback onOpenTransport;
  final Function(MarketplaceProduct) onAddToCart;
  final Function(MarketplaceProduct) onViewDetails;

  const _MarketplaceMapView({
    required this.products,
    required this.onOpenTransport,
    required this.onAddToCart,
    required this.onViewDetails,
  });

  @override
  State<_MarketplaceMapView> createState() => _MarketplaceMapViewState();
}

class _MarketplaceMapViewState extends State<_MarketplaceMapView> {
  MarketplaceProduct? _selectedProduct;
  bool _isSatellite = false;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16A34A);
    const dark = Color(0xFF0F172A);

    final selected = _selectedProduct ?? (widget.products.isNotEmpty ? widget.products.first : null);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: _isSatellite ? const Color(0xFF0B132B) : const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Map Header Controls Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.map_rounded, color: green, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Interactive Produce Location Map',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '50 km Radius • Chiredzi & Regional Hubs',
                        style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _isSatellite = !_isSatellite),
                  icon: Icon(_isSatellite ? Icons.map_outlined : Icons.satellite_alt_rounded, color: Colors.white70),
                  tooltip: _isSatellite ? 'Street Map View' : 'Satellite Imagery',
                ),
                ElevatedButton.icon(
                  onPressed: widget.onOpenTransport,
                  icon: const Icon(Icons.local_shipping_outlined, size: 14),
                  label: const Text('Logistics Route'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Map Canvas with Pinned Markers
          Container(
            height: 280,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _isSatellite ? const Color(0xFF1C2A3A) : const Color(0xFF1E293B),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Stack(
              children: [
                // Map Backdrop Pattern
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Opacity(
                      opacity: 0.35,
                      child: Image.network(
                        _isSatellite
                            ? 'https://images.unsplash.com/photo-1524661135-423995f22d0b?auto=format&fit=crop&w=1200&q=80'
                            : 'https://images.unsplash.com/photo-1569336415962-a4bd9f69cd83?auto=format&fit=crop&w=1200&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: Colors.black26),
                      ),
                    ),
                  ),
                ),

                // Radius Circle Overlay Label
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: green.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: green, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${widget.products.length} Pinned Sellers',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),

                // Map Produce Pin Markers
                ...widget.products.take(6).toList().asMap().entries.map((entry) {
                  final idx = entry.key;
                  final p = entry.value;
                  final isSelected = selected == p;

                  final topPos = 40.0 + (idx * 35.0) % 180.0;
                  final leftPos = 30.0 + (idx * 65.0) % 320.0;

                  return Positioned(
                    top: topPos,
                    left: leftPos,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedProduct = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? green : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected ? green.withValues(alpha: 0.4) : Colors.black26,
                              blurRadius: isSelected ? 12 : 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: isSelected ? Colors.white : green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${p.name} ${p.price.split(' ').first}',
                              style: GoogleFonts.inter(
                                color: isSelected ? Colors.white : dark,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Selected Product Quick Preview Card
          if (selected != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Image.network(
                        selected.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.name,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${selected.seller} • ${selected.distance}',
                          style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 11),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selected.price,
                          style: GoogleFonts.inter(color: green, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => widget.onAddToCart(selected),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Add to Cart'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TransporterOption {
  final String id;
  final String name;
  final double rating;
  final String distanceLabel;
  final int baseFareUsd;
  final double perKgRate;
  final String vehicle;

  const _TransporterOption({
    required this.id,
    required this.name,
    required this.rating,
    required this.distanceLabel,
    required this.baseFareUsd,
    required this.perKgRate,
    required this.vehicle,
  });

  int estimateForWeight(double weightKg) {
    if (weightKg <= 0) return baseFareUsd;
    // Slight tonnage scaling above 500 kg while keeping base estimate clean
    final extraKg = weightKg > 500 ? weightKg - 500 : 0.0;
    return (baseFareUsd + (extraKg * perKgRate)).round();
  }
}

class _BookTransportSheet extends ConsumerStatefulWidget {
  const _BookTransportSheet();

  @override
  ConsumerState<_BookTransportSheet> createState() => _BookTransportSheetState();
}

class _BookTransportSheetState extends ConsumerState<_BookTransportSheet> {
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  final _weightController = TextEditingController();
  String? _selectedTransporterId;

  static const _demoOptions = [
    _TransporterOption(
      id: 'demo-towarda',
      name: 'Towarda Logistics',
      rating: 4.8,
      distanceLabel: '2 km',
      baseFareUsd: 45,
      perKgRate: 0.025,
      vehicle: 'Refrigerated Produce Truck (5T)',
    ),
    _TransporterOption(
      id: 'demo-speedy',
      name: 'Speedy Movers',
      rating: 4.5,
      distanceLabel: '5 km',
      baseFareUsd: 55,
      perKgRate: 0.028,
      vehicle: 'Covered Flatbed Hauler (8T)',
    ),
    _TransporterOption(
      id: 'demo-zimfast',
      name: 'ZimFast Transport',
      rating: 4.9,
      distanceLabel: '1 km',
      baseFareUsd: 40,
      perKgRate: 0.022,
      vehicle: 'Farmgate Utility Van (3T)',
    ),
  ];

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  double get _cargoWeightKg => double.tryParse(_weightController.text.trim()) ?? 0;

  List<_TransporterOption> _buildOptions(bool isDemo, List<TruckItem> liveTrucks) {
    if (isDemo) {
      return _demoOptions;
    }
    return liveTrucks
        .map(
          (t) => _TransporterOption(
            id: t.id,
            name: t.driver,
            rating: t.rating,
            distanceLabel: t.eta.isEmpty ? '5 km' : t.eta,
            baseFareUsd: (t.costPerKm * 120).round().clamp(30, 250),
            perKgRate: 0.025,
            vehicle: '${t.vehicle} (${t.plateNumber})',
          ),
        )
        .toList();
  }

  void _showEstimateDialog(_TransporterOption option, double weightKg) {
    final total = option.estimateForWeight(weightKg);
    final weightSurcharge = total - option.baseFareUsd;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.receipt_long_outlined, color: _MarketplacePageState.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Fare Estimate — ${option.name}',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(option.vehicle, style: GoogleFonts.inter(fontSize: 12.5, color: _MarketplacePageState.muted)),
            const SizedBox(height: 12),
            _estRow('Distance to pickup', option.distanceLabel),
            _estRow('Base dispatch fee', '\$${option.baseFareUsd}'),
            _estRow('Cargo weight (${weightKg > 0 ? weightKg.toStringAsFixed(0) : '0'} kg)', '\$$weightSurcharge'),
            const Divider(height: 18),
            _estRow('Estimated Total', '\$$total', bold: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _selectedTransporterId = option.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _MarketplacePageState.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Select Transporter'),
          ),
        ],
      ),
    );
  }

  Widget _estRow(String label, String val, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? _MarketplacePageState.dark : _MarketplacePageState.muted,
            ),
          ),
          Text(
            val,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? _MarketplacePageState.green : _MarketplacePageState.dark,
            ),
          ),
        ],
      ),
    );
  }

  void _submitTransportRequest(List<_TransporterOption> options) {
    final pickup = _pickupController.text.trim();
    final dropoff = _dropoffController.text.trim();

    if (pickup.isEmpty || dropoff.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both Pickup and Drop-off locations.')),
      );
      return;
    }

    if (options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transporters are currently available.')),
      );
      return;
    }

    final chosen = options.firstWhere(
      (o) => o.id == _selectedTransporterId,
      orElse: () => options.first,
    );
    final weightKg = _cargoWeightKg > 0 ? _cargoWeightKg : 500.0;
    final estimateUsd = chosen.estimateForWeight(weightKg);
    final waybillId = 'TRK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final newDelivery = DeliveryItem(
      id: waybillId,
      customer: ref.read(authStateProvider).user?.fullName ?? 'Verdi Grower',
      product: 'Farm Produce (${weightKg.toStringAsFixed(0)} kg)',
      quantity: '${weightKg.toStringAsFixed(0)} kg',
      from: pickup,
      to: dropoff,
      status: 'Driver Dispatched',
      driver: chosen.name,
      vehicle: chosen.vehicle,
      eta: '1.5 Hours',
      progress: 0.12,
      hub: 'Regional Hub',
      priority: 'Normal',
      riskLevel: 'Low',
      exceptionType: 'None',
      proofStatus: 'Pending Pickup',
      temperature: 'Ambient',
      distanceRemaining: chosen.distanceLabel,
      timeline: ['Pickup scheduled at $pickup', 'Destination: $dropoff'],
    );

    ref.read(deliveriesListProvider.notifier).addDelivery(newDelivery);
    try {
      VerdiApiService.instance.updateDispatchStatus(waybillId, 'Requested & Assigned');
    } catch (_) {}

    final user = ref.read(authStateProvider).user;
    ref.read(platformActivityProvider.notifier).logActivity(
          PlatformActivityEvent(
            id: 'evt_transport_${DateTime.now().millisecondsSinceEpoch}',
            userName: user?.fullName ?? 'Producer',
            userId: user?.id ?? 'USR-CURRENT',
            userRole: ref.read(appStateProvider).role,
            userAvatar: (user?.fullName ?? 'PR').split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join(),
            actionTitle: 'Booked Farm Transport',
            actionDescription: '${chosen.name} dispatched from $pickup to $dropoff (${weightKg.toStringAsFixed(0)} kg • \$$estimateUsd)',
            timestamp: 'Just now',
            exactTime: DateTime.now().toIso8601String(),
            module: 'Logistics',
            device: 'Verdi Web / Mobile',
            status: 'Success',
            targetResource: waybillId,
            ipAddress: 'Active Node',
            metadata: {'waybill': waybillId, 'transporter': chosen.name, 'estimateUsd': estimateUsd},
          ),
        );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Transport booked with ${chosen.name} (\$$estimateUsd) • Ref #$waybillId'),
        backgroundColor: _MarketplacePageState.green,
      ),
    );
  }

  InputDecoration _inputDeco(String hint, {Widget? prefixIcon, String? suffixText}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF9CA3AF)),
      prefixIcon: prefixIcon,
      suffixText: suffixText,
      suffixStyle: GoogleFonts.inter(fontSize: 13.5, color: _MarketplacePageState.muted, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD4D4D8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: _MarketplacePageState.green, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = ref.watch(isDemoModeProvider);
    final liveTrucks = ref.watch(trucksListProvider);
    final options = _buildOptions(isDemo, liveTrucks);
    final weightKg = _cargoWeightKg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Book Transport',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _MarketplacePageState.dark,
                letterSpacing: -0.3,
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, color: _MarketplacePageState.muted),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Route & Cargo Weight Top Panel
              Container(
                color: const Color(0xFFF5F4F0),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.location_on, size: 18, color: Color(0xFF52525B)),
                            Container(width: 1.5, height: 6, margin: const EdgeInsets.symmetric(vertical: 2), color: const Color(0xFFA1A1AA)),
                            Container(width: 1.5, height: 6, margin: const EdgeInsets.symmetric(vertical: 2), color: const Color(0xFFA1A1AA)),
                            Container(width: 1.5, height: 6, margin: const EdgeInsets.symmetric(vertical: 2), color: const Color(0xFFA1A1AA)),
                            const Icon(Icons.adjust_rounded, size: 17, color: Color(0xFF52525B)),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            children: [
                              TextField(
                                controller: _pickupController,
                                decoration: _inputDeco('Pickup Location...'),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _dropoffController,
                                decoration: _inputDeco('Drop-off Location...'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Cargo weight',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: _MarketplacePageState.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDeco(
                        'e.g., 1500',
                        prefixIcon: const Icon(Icons.shopping_bag_rounded, size: 18, color: Color(0xFF71717A)),
                        suffixText: 'kg',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${options.length} nearby transporters',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3F3F46),
                      ),
                    ),
                  ],
                ),
              ),

              // Transporter Options List
              if (options.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.local_shipping_outlined, size: 36, color: _MarketplacePageState.muted),
                      const SizedBox(height: 8),
                      Text(
                        'No registered transporters available right now.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 13, color: _MarketplacePageState.muted),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  itemBuilder: (context, index) {
                    final opt = options[index];
                    final isSelected = _selectedTransporterId == opt.id;
                    final estPrice = opt.estimateForWeight(weightKg);

                    return InkWell(
                      onTap: () => setState(() => _selectedTransporterId = opt.id),
                      child: Container(
                        color: isSelected ? const Color(0xFFF0FDF4) : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: const Color(0xFFE4E4E7),
                              child: const Icon(Icons.person, color: Color(0xFF71717A), size: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: _MarketplacePageState.dark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded, size: 14, color: Color(0xFFEAB308)),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${opt.rating.toStringAsFixed(1)}  |  ${opt.distanceLabel}  |  ',
                                        style: GoogleFonts.inter(fontSize: 12, color: _MarketplacePageState.muted),
                                      ),
                                      Text(
                                        '\$$estPrice',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: _MarketplacePageState.dark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _showEstimateDialog(opt, weightKg),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF4F4F5),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFFE4E4E7)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.work_outline_rounded, size: 12, color: Color(0xFF52525B)),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Estimate',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: _MarketplacePageState.dark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton(
                              onPressed: () => setState(() => _selectedTransporterId = opt.id),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: isSelected ? _MarketplacePageState.green : Colors.white,
                                foregroundColor: isSelected ? Colors.white : _MarketplacePageState.dark,
                                side: BorderSide(
                                  color: isSelected ? _MarketplacePageState.green : const Color(0xFFD4D4D8),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              child: Text(
                                isSelected ? 'Selected' : 'Select',
                                style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              // Bottom CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => _submitTransportRequest(options),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _MarketplacePageState.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      'Request Transport',
                      style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}