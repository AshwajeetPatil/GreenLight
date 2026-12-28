import 'package:hive_flutter/hive_flutter.dart';

class LocalDbService {
  static const String userBoxName = 'user_box';
  static const String newsBoxName = 'news_box';
  static const String trendingBoxName = 'trending_box';
  static const String schemesBoxName = 'schemes_box';
  static const String eventsBoxName = 'events_box';
  static const String myCropsBoxName = 'my_crops_box';
  static const String cropsBoxName = 'crops_box';
  static const String learnBoxName = 'learn_box';
  static const String recommendationsBoxName = 'recommendations_box';
  static const String expertHelpBoxName = 'expert_help_box';
  static const String communityBoxName = 'community_box';
  static const String mandiBoxName = 'mandi_box';
  static const String marketBoxName = 'market_box';
  static const String feedbackBoxName = 'feedback_box';

  static Future<void> init({String? testPath}) async {
    if (testPath != null) {
      Hive.init(testPath);
    } else {
      await Hive.initFlutter();
    }

    await Hive.openBox(userBoxName);
    final newsBox = await Hive.openBox(newsBoxName);
    final trendingBox = await Hive.openBox(trendingBoxName);
    final schemesBox = await Hive.openBox(schemesBoxName);
    final eventsBox = await Hive.openBox(eventsBoxName);
    await Hive.openBox(myCropsBoxName);
    final cropsBox = await Hive.openBox(cropsBoxName);
    final learnBox = await Hive.openBox(learnBoxName);
    final recBox = await Hive.openBox(recommendationsBoxName);
    final expertBox = await Hive.openBox(expertHelpBoxName);
    final communityBox = await Hive.openBox(communityBoxName);
    final mandiBox = await Hive.openBox(mandiBoxName);
    final marketBox = await Hive.openBox(marketBoxName);
    await Hive.openBox(feedbackBoxName);

    // 1. News in Farming (5 Items)
    if (newsBox.isEmpty) {
      await newsBox.addAll([
        {
          'tag': 'LATEST',
          'title': 'Government Making Changes in MSP Calculation Formula',
          'source': 'Source: AIR News',
          'imageUrl': 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?w=600',
          'link': 'https://pmfby.gov.in/',
        },
        {
          'tag': 'LATEST',
          'title': 'Wheat Procurement Targets Revised Upward for 2026 Rabi Season',
          'source': 'Source: Krishi Jagran',
          'imageUrl': 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'tag': 'POLICY',
          'title': 'Zero-Interest Crop Loans Extended for Organic Certified Farmers',
          'source': 'Source: AgriWatch India',
          'imageUrl': 'https://images.unsplash.com/photo-1625246333195-78d9c38ad449?w=600',
          'link': 'https://agricoop.nic.in/',
        },
        {
          'tag': 'WEATHER',
          'title': 'IMD Forecasts Early Pre-Monsoon Showers Across Central Maharashtra',
          'source': 'Source: The Hindu Agri',
          'imageUrl': 'https://images.unsplash.com/photo-1534088568595-a066f410bcda?w=600',
          'link': 'https://mausam.imd.gov.in/',
        },
        {
          'tag': 'EXPORT',
          'title': 'Organic Basmati & Non-Basmati Export Quotas Boosted by 20%',
          'source': 'Source: APEDA Bulletin',
          'imageUrl': 'https://images.unsplash.com/photo-1586771107445-d3ca888129ff?w=600',
          'link': 'https://apeda.gov.in/',
        },
      ]);
    }

    // 2. Trending in Farming (5 Items)
    if (trendingBox.isEmpty) {
      await trendingBox.addAll([
        {
          'tag': 'TRENDING',
          'title': 'Farming Drones Cuts Cost upto 50% in Spraying and Monitoring',
          'source': 'Source: Krishi Bharat',
          'imageUrl': 'https://images.unsplash.com/photo-1508614589041-895b88991e3e?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'tag': 'TRENDING',
          'title': 'Solar Pump Adoption Doubles in Maharashtra, MP and Gujarat',
          'source': 'Source: AgriTech Today',
          'imageUrl': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=600',
          'link': 'https://pmkusum.mnre.gov.in/',
        },
        {
          'tag': 'ORGANIC',
          'title': 'Subhash Palekar Natural Farming (SPNF) Gains Ground in Vidarbha',
          'source': 'Source: Green Soil Journal',
          'imageUrl': 'https://images.unsplash.com/photo-1581578017093-cd30fce4eeb7?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'tag': 'WATER',
          'title': 'Subsurface Drip Irrigation Shows 70% Water Savings in Sugarcane',
          'source': 'Source: Jal Shakti Portal',
          'imageUrl': 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'tag': 'TECH',
          'title': 'IoT Soil Moisture Sensors Help Save ₹15,000 Per Acre in Power Bills',
          'source': 'Source: Krishi Jagran',
          'imageUrl': 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=600',
          'link': 'https://icar.org.in/',
        },
      ]);
    }

    // 3. Current Schemes (3 Items)
    if (schemesBox.isEmpty) {
      await schemesBox.addAll([
        {
          'tag': 'SCHEME',
          'title': 'PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)',
          'description':
              'Gives eligible landholding farmer families ₹6,000 per year in three equal installments of ₹2,000 via Direct Benefit Transfer (DBT).',
          'howToAvail': 'Apply online via pmkisan.gov.in or nearest CSC center.',
          'eligibility': [
            'All landholder farmer families with cultivable land in their names.',
            'Citizenship of India with valid land registry records.',
            'Institutional landholders and income-tax paying individuals are excluded.',
          ],
          'documents': [
            'Aadhaar Card linked with mobile number.',
            'Landholding ownership papers (7/12 extract or Khatiyan).',
            'Active Bank Account details (IFSC code & Account Number).',
            'Completed e-KYC on PM-Kisan portal.',
          ],
          'imageUrl': 'https://images.unsplash.com/photo-1625246333195-78d9c38ad449?w=600',
          'link': 'https://pmkisan.gov.in/',
        },
        {
          'tag': 'SCHEME',
          'title': 'PM Fasal Bima Yojana (PMFBY)',
          'description':
              'Comprehensive crop insurance against non-preventable natural risks from pre-sowing to post-harvest yield losses.',
          'howToAvail': 'Enroll through commercial banks, PACS, or pmfby.gov.in portal.',
          'eligibility': [
            'All farmers growing notified crops in notified areas (loanee and non-loanee).',
            'Sharecroppers and tenant farmers with valid tenancy agreements.',
          ],
          'documents': [
            'Aadhaar Card.',
            'Land possession certificate / 7/12 extract.',
            'Crop Sowing Certificate issued by Patwari / Gram Panchayat.',
            'Bank passbook copy.',
          ],
          'imageUrl': 'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=600',
          'link': 'https://pmfby.gov.in/',
        },
        {
          'tag': 'SCHEME',
          'title': 'Paramparagat Krishi Vikas Yojana (PKVY)',
          'description':
              'Financial assistance of ₹50,000 per hectare for 3 years to promote cluster-based organic farming and certification.',
          'howToAvail': 'Register through local Krishi Vigyan Kendra (KVK) or State Agri Dept.',
          'eligibility': [
            'Farmers forming an organic cluster of at least 20-50 farmers.',
            'Contiguous area of 50 acres for community organic certification.',
          ],
          'documents': [
            'Group member Aadhaar cards.',
            'Farm location GPS coordinates & land papers.',
            'Soil testing lab baseline report.',
            'Cluster bank account registration.',
          ],
          'imageUrl': 'https://images.unsplash.com/photo-1581578017093-cd30fce4eeb7?w=600',
          'link': 'https://pgsindia-ncof.gov.in/',
        },
      ]);
    }

    // 4. Upcoming Events (3 items)
    if (eventsBox.isEmpty) {
      await eventsBox.addAll([
        {
          'date': 'OCT 24 2026',
          'status': 'CURRENT',
          'title': 'National Organic Expo & Bio-Input Fair',
          'venue': 'Venue: Pragati Maidan, Hall 5, New Delhi',
          'timing': 'Timing: 10:00 AM - 6:00 PM',
          'attendees': 'Attendees: Organic farmers, bio-fertilizer suppliers, ICAR scientists',
        },
        {
          'date': 'OCT 28 2026',
          'status': 'UPCOMING',
          'title': 'Precision Drip & Sensor Irrigation Workshop',
          'venue': 'Venue: IARI Campus, Pusa Road, New Delhi',
          'timing': 'Timing: 11:00 AM - 2:00 PM',
          'attendees': 'Attendees: Smallholder cotton and sugarcane growers',
        },
        {
          'date': 'NOV 05 2026',
          'status': 'UPCOMING',
          'title': 'Kisan Mela & Direct Seed Sowing Demonstration',
          'venue': 'Venue: Krishi Vigyan Kendra Grounds, Nagpur',
          'timing': 'Timing: 9:30 AM - 4:30 PM',
          'attendees': 'Attendees: Local farmers, farm machinery makers, insurers',
        },
      ]);
    }

    // 5. Crops Encyclopedia (15 Crops)
    if (cropsBox.isEmpty) {
      await cropsBox.addAll([
        {
          'id': 'crop_cotton',
          'name': 'Cotton',
          'season': 'Kharif',
          'category': 'Cash Crops',
          'duration': '150 - 180 Days',
          'soil': 'Deep Black Soil (Regur)',
          'water': '600 - 800 mm',
          'temp': '21°C - 30°C',
          'imageUrl': 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?w=600',
          'sowing': 'June - July',
          'fertilizer': 'NPK 100:50:50 kg/ha or 10 tonnes vermicompost/ha.',
          'diseases': 'Pink bollworm, Aphids, Leaf curl.',
          'management': 'Pheromone traps (5/acre) and neem oil 5% foliar spray.',
          'defaultTasks': [
            {'title': 'Deep ploughing & apply FYM compost before sowing', 'done': false},
            {'title': 'Sow treated seeds at 4-5 cm depth', 'done': false, 'isSowing': true},
            {'title': 'First weeding & thinning at 20-25 days after sowing', 'done': false},
            {'title': 'Install pheromone traps to monitor Pink Bollworm', 'done': false},
            {'title': 'Foliar spray of neem seed extract at flowering', 'done': false},
          ],
        },
        {
          'id': 'crop_soybean',
          'name': 'Soybean',
          'season': 'Kharif',
          'category': 'Oilseeds',
          'duration': '90 - 105 Days',
          'soil': 'Well-drained Black & Loamy Soil',
          'water': '500 - 650 mm',
          'temp': '20°C - 32°C',
          'imageUrl': 'https://images.unsplash.com/photo-1543257580-7269da773bf5?w=600',
          'sowing': 'Late June to Mid July',
          'fertilizer': 'NPK 20:60:40:20 (S) kg/ha with Rhizobium inoculation.',
          'diseases': 'Yellow mosaic virus, Pod borer.',
          'management': 'Yellow sticky traps (8/acre) and Trichoderma bio-seed treatment.',
          'defaultTasks': [
            {'title': 'Inoculate seed with Rhizobium and PSB cultures', 'done': false},
            {'title': 'Sow seeds with basal organic compost', 'done': false, 'isSowing': true},
            {'title': 'Pre-emergence hoeing within 20 days of sowing', 'done': false},
            {'title': 'Inspect underside of leaves for Yellow Mosaic & Whitefly', 'done': false},
          ],
        },
        {
          'id': 'crop_wheat',
          'name': 'Wheat',
          'season': 'Rabi',
          'category': 'Cereals',
          'duration': '110 - 130 Days',
          'soil': 'Clay Loam to Alluvial Soil',
          'water': '400 - 500 mm',
          'temp': '15°C - 24°C',
          'imageUrl': 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=600',
          'sowing': 'November 1 - November 25',
          'fertilizer': 'NPK 120:60:40 kg/ha split across tillering.',
          'diseases': 'Rust, Karnal bunt, Loose smut.',
          'management': 'Resistant certified seeds & balanced potash nutrition.',
          'defaultTasks': [
            {'title': 'Sow seeds in moist loam seedbed', 'done': false, 'isSowing': true},
            {'title': 'First critical irrigation at CRI stage (21 DAS)', 'done': false},
            {'title': 'Second irrigation and weeding at Tillering stage', 'done': false},
            {'title': 'Check flag leaves for rust pustules', 'done': false},
          ],
        },
        {
          'id': 'crop_sugarcane',
          'name': 'Sugarcane',
          'season': 'Annual',
          'category': 'Cash Crops',
          'duration': '12 - 14 Months',
          'soil': 'Deep Fertile Loamy Soil',
          'water': '1500 - 2500 mm',
          'temp': '24°C - 35°C',
          'imageUrl': 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=600',
          'sowing': 'Oct-Nov or Jan-Feb',
          'fertilizer': 'NPK 250:115:115 kg/ha with organic press-mud cake.',
          'diseases': 'Red rot, Early shoot borer.',
          'management': 'Trash mulching between furrows and Trichogramma egg parasitoids.',
          'defaultTasks': [
            {'title': 'Prepare 90cm furrows and apply decomposed manure', 'done': false},
            {'title': 'Plant two-budded setts treated with Trichoderma', 'done': false, 'isSowing': true},
            {'title': 'Trash mulching after first earthing up', 'done': false},
            {'title': 'Drip irrigation scheduling every 3-4 days', 'done': false},
          ],
        },
        {
          'id': 'crop_tomato',
          'name': 'Tomato',
          'season': 'All Seasons',
          'category': 'Vegetables',
          'duration': '90 - 120 Days',
          'soil': 'Sandy Loam with High Organic Matter',
          'water': 'Regular light drip',
          'temp': '18°C - 27°C',
          'imageUrl': 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=600',
          'sowing': 'Transplanting: June, Oct, or Jan',
          'fertilizer': 'NPK 100:50:50 kg/ha + 25 tonnes FYM compost.',
          'diseases': 'Early blight, Leaf curl, Fruit borer.',
          'management': 'Yellow sticky traps and neem oil 3ml/L spray.',
          'defaultTasks': [
            {'title': 'Prepare raised nursery beds with vermicompost', 'done': false},
            {'title': 'Transplant 25-day old seedlings in the evening', 'done': false, 'isSowing': true},
            {'title': 'Stake plants with bamboo supports after 20 days', 'done': false},
            {'title': 'Foliar spray of micronutrients at flowering', 'done': false},
          ],
        },
        {
          'id': 'crop_paddy',
          'name': 'Rice / Paddy',
          'season': 'Kharif',
          'category': 'Cereals',
          'duration': '120 - 145 Days',
          'soil': 'Clayey to Heavy Loam Soil',
          'water': '1200 - 1600 mm',
          'temp': '22°C - 34°C',
          'imageUrl': 'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=600',
          'sowing': 'June (Nursery), July (Transplanting)',
          'fertilizer': 'NPK 100:50:50 kg/ha + Azospirillum biofertilizer.',
          'diseases': 'Blast, Brown plant hopper, Stem borer.',
          'management': 'Maintain water level at 2-5 cm; install light traps for stem borer.',
          'defaultTasks': [
            {'title': 'Puddle the main field and level properly', 'done': false},
            {'title': 'Transplant 2-3 seedlings per hill at 20x15 cm', 'done': false, 'isSowing': true},
            {'title': 'First hand-weeding or cono-weeder at 20 DAT', 'done': false},
            {'title': 'Drain water 10 days before expected harvest', 'done': false},
          ],
        },
        {
          'id': 'crop_maize',
          'name': 'Maize (Corn)',
          'season': 'Kharif',
          'category': 'Cereals',
          'duration': '85 - 105 Days',
          'soil': 'Well-drained Fertile Sandy Loam',
          'water': '500 - 700 mm',
          'temp': '21°C - 30°C',
          'imageUrl': 'https://images.unsplash.com/photo-1551754655-cd27e38d2076?w=600',
          'sowing': 'Mid June to Mid July',
          'fertilizer': 'NPK 120:60:40 kg/ha.',
          'diseases': 'Fall armyworm, Downy mildew.',
          'management': 'Apply neem cake into leaf whorls for Fall Armyworm management.',
          'defaultTasks': [
            {'title': 'Sow seeds at 60x20 cm spacing', 'done': false, 'isSowing': true},
            {'title': 'Thinning to single seedling per hill at 12 DAS', 'done': false},
            {'title': 'Earthing up operation at knee-high stage (30 DAS)', 'done': false},
            {'title': 'Inspect whorls for fall armyworm frass', 'done': false},
          ],
        },
        {
          'id': 'crop_groundnut',
          'name': 'Groundnut (Peanut)',
          'season': 'Kharif',
          'category': 'Oilseeds',
          'duration': '105 - 120 Days',
          'soil': 'Sandy Loam with Good Calcium Content',
          'water': '450 - 600 mm',
          'temp': '22°C - 30°C',
          'imageUrl': 'https://images.unsplash.com/photo-1567892329391-454054a3b092?w=600',
          'sowing': 'June - July',
          'fertilizer': 'NPK 25:50:50 kg/ha + 200 kg Gypsum at pegging.',
          'diseases': 'Tikka leaf spot, Collar rot.',
          'management': 'Seed treatment with Trichoderma viride (10g/kg seed).',
          'defaultTasks': [
            {'title': 'Seed treatment with Rhizobium and Trichoderma', 'done': false},
            {'title': 'Sow pods at 30x10 cm depth', 'done': false, 'isSowing': true},
            {'title': 'Apply gypsum around plants at pegging stage', 'done': false},
            {'title': 'Avoid intercultural operations after peg penetration', 'done': false},
          ],
        },
        {
          'id': 'crop_mustard',
          'name': 'Mustard',
          'season': 'Rabi',
          'category': 'Oilseeds',
          'duration': '110 - 130 Days',
          'soil': 'Light to Medium Loam Soil',
          'water': '250 - 350 mm',
          'temp': '10°C - 25°C',
          'imageUrl': 'https://images.unsplash.com/photo-1530595467537-0b5996c41f2d?w=600',
          'sowing': 'October 1 - October 25',
          'fertilizer': 'NPK 80:40:40 kg/ha + 20 kg Sulphur.',
          'diseases': 'White rust, Mustard aphid.',
          'management': 'Sow early before Oct 20 to escape aphid attack.',
          'defaultTasks': [
            {'title': 'Line sowing at 30 cm row spacing', 'done': false, 'isSowing': true},
            {'title': 'Thinning out crowded seedlings at 15 DAS', 'done': false},
            {'title': 'Spray bio-repellent if aphids appear on flower heads', 'done': false},
          ],
        },
        {
          'id': 'crop_gram',
          'name': 'Chickpea / Gram (चना)',
          'season': 'Rabi',
          'category': 'Pulses',
          'duration': '95 - 110 Days',
          'soil': 'Deep Black & Loamy Soils',
          'water': '250 - 300 mm (Drought tolerant)',
          'temp': '15°C - 25°C',
          'imageUrl': 'https://images.unsplash.com/photo-1515543237350-b3eea1ec8082?w=600',
          'sowing': 'Mid October to Early November',
          'fertilizer': 'NPK 20:50:20 kg/ha with PSB seed treatment.',
          'diseases': 'Fusarium wilt, Helicoverpa pod borer.',
          'management': 'Nipping / topping of shoots at 35-40 DAS to induce branching.',
          'defaultTasks': [
            {'title': 'Seed treatment with bio-fungicide against wilt', 'done': false},
            {'title': 'Sow in residual moisture after kharif harvest', 'done': false, 'isSowing': true},
            {'title': 'Nip terminal shoots at 35 DAS to maximize pods', 'done': false},
            {'title': 'Install bird perches (15/acre) to control caterpillars', 'done': false},
          ],
        },
        {
          'id': 'crop_onion',
          'name': 'Onion',
          'season': 'Rabi',
          'category': 'Vegetables',
          'duration': '120 - 150 Days',
          'soil': 'Friable Sandy Loam rich in Humus',
          'water': '350 - 550 mm',
          'temp': '13°C - 24°C',
          'imageUrl': 'https://images.unsplash.com/photo-1508747703725-719777637510?w=600',
          'sowing': 'Nursery: Oct-Nov, Transplant: Dec-Jan',
          'fertilizer': 'NPK 100:50:80 kg/ha + 20 tonnes compost.',
          'diseases': 'Purple blotch, Thrips.',
          'management': 'Foliar spray of blue sticky traps & botanical garlic-chilli extract.',
          'defaultTasks': [
            {'title': 'Raise sturdy nursery seedlings for 6-7 weeks', 'done': false},
            {'title': 'Transplant seedlings at 15x10 cm flat beds', 'done': false, 'isSowing': true},
            {'title': 'Keep field completely weed-free during first 60 days', 'done': false},
            {'title': 'Stop watering 15 days before bulb lifting', 'done': false},
          ],
        },
        {
          'id': 'crop_chilli',
          'name': 'Chilli (Mirchi)',
          'season': 'All Seasons',
          'category': 'Vegetables',
          'duration': '120 - 150 Days',
          'soil': 'Well-aerated Black Soil or Sandy Loam',
          'water': '400 - 600 mm',
          'temp': '20°C - 30°C',
          'imageUrl': 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=600',
          'sowing': 'Transplanting: June-July or Jan-Feb',
          'fertilizer': 'NPK 120:60:60 kg/ha.',
          'diseases': 'Leaf curl (Murda disease), Anthracnose dieback.',
          'management': 'Prevent whitefly & thrips vectors using neem oil and silver mulch.',
          'defaultTasks': [
            {'title': 'Transplant 35-day healthy seedlings into ridges', 'done': false, 'isSowing': true},
            {'title': 'Silver-black reflective mulching to deter thrips', 'done': false},
            {'title': 'Spray neem-based biopesticide on flower flushes', 'done': false},
            {'title': 'Pick green chillies at 10-14 day intervals', 'done': false},
          ],
        },
        {
          'id': 'crop_potato',
          'name': 'Potato',
          'season': 'Rabi',
          'category': 'Vegetables',
          'duration': '90 - 110 Days',
          'soil': 'Loose, Deep Sandy Loam',
          'water': '400 - 500 mm',
          'temp': '15°C - 22°C',
          'imageUrl': 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=600',
          'sowing': 'October 15 - November 10',
          'fertilizer': 'NPK 150:100:120 kg/ha.',
          'diseases': 'Late blight, Early blight.',
          'management': 'Earth up ridges properly so tubers are not exposed to sunlight.',
          'defaultTasks': [
            {'title': 'Sprout seed tubers in shaded cool conditions', 'done': false},
            {'title': 'Plant cut tubers in ridges 60 cm apart', 'done': false, 'isSowing': true},
            {'title': 'Earthing up operation at 30 and 45 DAS', 'done': false},
            {'title': 'Cut haulms (green foliage) 10 days prior to digging', 'done': false},
          ],
        },
        {
          'id': 'crop_turmeric',
          'name': 'Turmeric (हळद)',
          'season': 'Annual',
          'category': 'Cash Crops',
          'duration': '210 - 240 Days',
          'soil': 'Well-drained Rich Friable Loam',
          'water': '1200 - 1500 mm',
          'temp': '20°C - 35°C',
          'imageUrl': 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?w=600',
          'sowing': 'May - June (Pre-monsoon)',
          'fertilizer': 'NPK 60:50:120 kg/ha + 30 tonnes FYM.',
          'diseases': 'Rhizome rot, Leaf spot.',
          'management': 'Soil drenching with Trichoderma harzianum; heavy green leaf mulching.',
          'defaultTasks': [
            {'title': 'Treat mother rhizomes with organic bio-fungicide', 'done': false},
            {'title': 'Plant on raised broad beds (120 cm wide)', 'done': false, 'isSowing': true},
            {'title': 'Heavy green leaf mulching immediately after planting', 'done': false},
            {'title': 'Second mulching at 45 days after planting', 'done': false},
          ],
        },
        {
          'id': 'crop_banana',
          'name': 'Banana',
          'season': 'Annual',
          'category': 'Fruit Crops',
          'duration': '11 - 13 Months',
          'soil': 'Deep Rich Loamy Soil, pH 6.5 - 7.5',
          'water': 'High (1800 - 2200 mm, Drip)',
          'temp': '20°C - 35°C',
          'imageUrl': 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=600',
          'sowing': 'June-July or Sept-Oct',
          'fertilizer': 'NPK 200:40:200 g/plant in 4 split doses.',
          'diseases': 'Panama wilt, Sigatoka leaf spot, Rhizome weevil.',
          'management': 'Use disease-free tissue culture plantlets & pseudostem trapping.',
          'defaultTasks': [
            {'title': 'Dig 60x60 cm pits filled with FYM, neem cake & topsoil', 'done': false},
            {'title': 'Plant certified tissue-cultured plantlets', 'done': false, 'isSowing': true},
            {'title': 'Desuckering: remove unwanted side suckers periodically', 'done': false},
            {'title': 'Propping: support fruiting pseudostem with bamboo poles', 'done': false},
          ],
        },
      ]);
    }

    // 6. Learn Library (5 English & 5 Hindi)
    if (learnBox.isEmpty) {
      await learnBox.addAll([
        {
          'category': 'Organic Farming',
          'language': 'EN',
          'title': 'How to Prepare Jeevamrut & Microbial Soil Tonic',
          'duration': '14 mins',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1581578017093-cd30fce4eeb7?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Organic Farming',
          'language': 'EN',
          'title': 'Composting with Earthworms: Commercial Vermiculture',
          'duration': '11 mins',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Hydroponics',
          'language': 'EN',
          'title': 'DIY Low-Cost PVC Pipe Hydroponics for Leafy Greens',
          'duration': '18 mins',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1558449028-b53a39d100fc?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Hydroponics',
          'language': 'EN',
          'title': 'EC & pH Balance in Commercial Dutch Bucket Systems',
          'duration': '16 mins',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Polyhouse',
          'language': 'EN',
          'title': 'Naturally Ventilated Polyhouse: Temperature & Humidity Guide',
          'duration': '15 mins',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Organic Farming',
          'language': 'HI',
          'title': 'जीवामृत और घनजीवामृत बनाने की प्रामाणिक विधि',
          'duration': '15 मिनट',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1581578017093-cd30fce4eeb7?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Organic Farming',
          'language': 'HI',
          'title': 'नीम अस्त्र, ब्रह्मास्त्र और दसपर्णी अर्क से कीट नियंत्रण',
          'duration': '13 मिनट',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Hydroponics',
          'language': 'HI',
          'title': 'बिना मिट्टी के खेती: हाइड्रोपोनिक्स सेटअप कैसे लगाएं',
          'duration': '19 मिनट',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1558449028-b53a39d100fc?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Hydroponics',
          'language': 'HI',
          'title': 'पानी में घुलनशील पोषक तत्व (NPK Solution) तैयार करना',
          'duration': '14 मिनट',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=600',
          'link': 'https://icar.org.in/',
        },
        {
          'category': 'Polyhouse',
          'language': 'HI',
          'title': 'पॉलीहाउस में शिमला मिर्च और खीरे की बंपर पैदावार',
          'duration': '17 मिनट',
          'thumbnailUrl': 'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=600',
          'link': 'https://icar.org.in/',
        },
      ]);
    }

    // 7. Organic Recommendations (10 Products)
    if (recBox.isEmpty) {
      await recBox.addAll([
        {
          'id': 'rec_1',
          'category': 'Organic Bio-Pesticide',
          'name': 'Cold-Pressed Pure Neem Oil (10,000 PPM, 1L)',
          'rating': 4.9,
          'reviewCount': 68,
          'purchasedCount': 340,
          'imageUrl': 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600',
          'description': '100% natural organic repellent for whiteflies, aphids, thrips, and mites.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Ramesh P.', 'rating': 5, 'comment': 'Cleared leaf-curl pest in 2 sprays without chemicals.'},
          ],
        },
        {
          'id': 'rec_2',
          'category': 'Organic Fertilizer',
          'name': 'Enriched Vermicompost with Trichoderma (40 kg)',
          'rating': 4.8,
          'reviewCount': 52,
          'purchasedCount': 290,
          'imageUrl': 'https://images.unsplash.com/photo-1581578017093-cd30fce4eeb7?w=600',
          'description': 'Pure Eisenia fetida worm castings rich in nitrogen, beneficial mycorrhiza and humic acid.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Sunil W.', 'rating': 5, 'comment': 'Soil aeration improved significantly in 3 weeks.'},
          ],
        },
        {
          'id': 'rec_3',
          'category': 'Bio-Fungicide',
          'name': 'Trichoderma Viride Bio-Fungicide Powder (1 kg)',
          'rating': 4.9,
          'reviewCount': 89,
          'purchasedCount': 510,
          'imageUrl': 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=600',
          'description': 'Antagonistic fungal culture protecting against root rot, collar rot, wilt, and damping-off.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Kiran B.', 'rating': 5, 'comment': 'Saved my chickpea crop from fusarium wilt.'},
          ],
        },
        {
          'id': 'rec_4',
          'category': 'Bio-Inoculant',
          'name': 'Liquid Rhizobium + PSB Biofertilizer Combo (1L)',
          'rating': 4.7,
          'reviewCount': 41,
          'purchasedCount': 195,
          'imageUrl': 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=600',
          'description': 'Atmospheric nitrogen fixer & phosphate solubilizer for soybean, pulses, and groundnut.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Anil D.', 'rating': 5, 'comment': 'Good nodulation observed in soybean roots.'},
          ],
        },
        {
          'id': 'rec_5',
          'category': 'Pest Management',
          'name': 'Funnel Pheromone Traps for Pink Bollworm (Pack of 5)',
          'rating': 4.8,
          'reviewCount': 37,
          'purchasedCount': 220,
          'imageUrl': 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?w=600',
          'description': 'Lure-based female pheromone trap to eliminate male moths without pesticide spray.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Vikas G.', 'rating': 4, 'comment': 'Monitors pest levels accurately in cotton.'},
          ],
        },
        {
          'id': 'rec_6',
          'category': 'Pest Management',
          'name': 'Yellow & Blue Sticky Insect Traps (Pack of 20)',
          'rating': 4.8,
          'reviewCount': 63,
          'purchasedCount': 410,
          'imageUrl': 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=600',
          'description': 'Waterproof sticky traps catching whiteflies, thrips, winged aphids, and leaf miners.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Mahesh S.', 'rating': 5, 'comment': 'Drastically reduced sucking pests in tomato field.'},
          ],
        },
        {
          'id': 'rec_7',
          'category': 'Organic Growth Promoter',
          'name': 'Concentrated Seaweed Ascophyllum Extract (500 ml)',
          'rating': 4.9,
          'reviewCount': 55,
          'purchasedCount': 310,
          'imageUrl': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=600',
          'description': 'Cold marine kelp extract delivering cytokinins, auxins, and trace minerals for stress tolerance.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Santosh T.', 'rating': 5, 'comment': 'Helped crops bounce back after heat stress.'},
          ],
        },
        {
          'id': 'rec_8',
          'category': 'Organic Soil Amendment',
          'name': 'Pure Neem Cake Powder for Soil De-worming (25 kg)',
          'rating': 4.7,
          'reviewCount': 34,
          'purchasedCount': 180,
          'imageUrl': 'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=600',
          'description': 'Residue of neem seeds destroying root nematodes and acting as a slow-release natural nitrogen source.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Pravin M.', 'rating': 5, 'comment': 'Best soil conditioner for turmeric and sugarcane.'},
          ],
        },
        {
          'id': 'rec_9',
          'category': 'Bio-Pesticide',
          'name': 'Beauveria Bassiana Entomopathogenic Fungi (1 kg)',
          'rating': 4.6,
          'reviewCount': 29,
          'purchasedCount': 145,
          'imageUrl': 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=600',
          'description': 'Spore suspension killing caterpillars, mealybugs, and white grubs from inside out.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Ganesh K.', 'rating': 4, 'comment': 'Controlled white grub problem in sugarcane.'},
          ],
        },
        {
          'id': 'rec_10',
          'category': 'Organic Seeds',
          'name': 'Desi Heirloom Open-Pollinated Vegetable Seed Kit (12 Varieties)',
          'rating': 4.9,
          'reviewCount': 78,
          'purchasedCount': 480,
          'imageUrl': 'https://images.unsplash.com/photo-1530595467537-0b5996c41f2d?w=600',
          'description': 'Non-hybrid, traditional heirloom seeds that can be saved and replanted season after season.',
          'buyUrl': 'https://bighaat.com/',
          'reviews': [
            {'user': 'Anand P.', 'rating': 5, 'comment': 'Outstanding taste and germination rate.'},
          ],
        },
      ]);
    }

    // 8. Expert Help Queries
    if (expertBox.isEmpty) {
      await expertBox.addAll([
        {
          'id': 'q_1',
          'initials': 'RP',
          'author': 'Ravi Patil',
          'isMine': true,
          'location': 'Nashik, Maharashtra',
          'timeAgo': '1 day ago',
          'topic': 'Soil health',
          'hasExpertReply': true,
          'title': 'How do I turn soil used for chemical farming into organic soil?',
          'description':
              "I've used chemical fertilizers for 8 years on my 2-acre farm. I want to move to organic methods before the next season. Where should I start?",
          'attachments': [
            {'name': 'Soil Report.jpg', 'meta': 'JPG • 1.2 MB', 'type': 'image'},
            {
              'name': "User's video.mp4",
              'meta': 'Video • 0:24 • 8.4 MB',
              'type': 'video',
              'thumb': 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?w=300'
            },
            {'name': 'Field Blueprint.jpg', 'meta': 'JPG • 840 KB', 'type': 'image'},
          ],
          'replies': [
            {
              'author': 'Dr. Meera Joshi',
              'role': 'Soil scientist',
              'isExpert': true,
              'timeAgo': '6h ago',
              'avatarUrl': 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200',
              'headline': 'Start with a baseline soil test.',
              'text':
                  'Check pH, organic carbon and nutrients before deciding what to add. Use well-decomposed compost and plan a legume cover crop to build organic matter gradually.\n\nWhat did you grow last season, and when did you last apply fertilizer? Your soil report will help us plan the next step.',
            },
            {
              'author': 'Ravi Patil • You',
              'role': 'Farmer',
              'isExpert': false,
              'timeAgo': '2h ago',
              'text':
                  'I grew onions and last applied urea in June. Can I sow a green manure crop before the next planting?',
            },
          ],
        },
        {
          'id': 'q_2',
          'initials': 'SD',
          'author': 'Sunita Deshmukh',
          'isMine': false,
          'location': 'Akola, Maharashtra',
          'timeAgo': '2 days ago',
          'topic': 'Pest Control',
          'hasExpertReply': true,
          'title':
              'Pink bollworm spotted in Bt Cotton at 55 days after sowing. Best organic control?',
          'description':
              'Seeing rosette flowers and boll damage in 3 acres of cotton. Want to avoid harsh synthetic pyrethroids.',
          'attachments': [],
          'replies': [
            {
              'author': 'Prof. Sunita Kulkarni',
              'role': 'Entomologist',
              'isExpert': true,
              'timeAgo': '1 day ago',
              'headline': '7-Day Pink Bollworm IPM Protocol',
              'text':
                  'Remove and destroy rosette flowers immediately. Install funnel pheromone traps at 5 per acre and spray 5% Neem Seed Kernel Extract (NSKE) in the evening.',
              'prescribedTitle': 'Cotton Pink Bollworm 7-Day IPM Plan',
              'prescribedSteps': [
                'Day 1 (Morning): Scout & pluck all rosette-shaped infected cotton flowers',
                'Day 2: Install 5 funnel pheromone traps per acre 1 foot above crop canopy',
                'Day 4 (5:00 PM): Foliar spray of 5% Neem Seed Kernel Extract (NSKE) + sticky soap',
                'Day 7: Release Trichogramma bactrae egg parasitoid cards (50,000/acre)',
              ],
            },
          ],
        },
      ]);
    }

    // 9. Community Messages
    if (communityBox.isEmpty) {
      await communityBox.addAll([
        {
          'day': 'Yesterday',
          'username': 'SanjayK',
          'time': '4:15 PM',
          'message': 'Has anyone started sowing Bengal gram in black soil yet? Soil moisture seems optimal.',
          'likes': 1,
          'isLiked': false,
        },
        {
          'day': 'Yesterday',
          'username': 'DeepakAgri',
          'time': '5:20 PM',
          'message': 'Yes, completed 3 acres yesterday. Be sure to treat seeds with Trichoderma before sowing.',
          'likes': 2,
          'isLiked': true,
        },
        {
          'day': 'Today',
          'username': 'RidgeFarm',
          'time': '9:05 AM',
          'message': 'Anyone have a spare irrigation timer? Need one for the north block.',
          'likes': 0,
          'isLiked': false,
        },
        {
          'day': 'Today',
          'username': 'Greenhouse',
          'time': '9:07 AM',
          'message': 'I’ve got one. Grab it from the shed after lunch?',
          'likes': 0,
          'isLiked': false,
        },
        {
          'day': 'Today',
          'username': 'Farmhand22',
          'time': '9:12 AM',
          'message': 'Anyone got the latest soil pH results?',
          'likes': 0,
          'isLiked': false,
        },
        {
          'day': 'Today',
          'username': 'SoilLab',
          'time': '9:14 AM',
          'message': 'North is 6.4, south is 6.1. Ideal range for the upcoming sowing.',
          'likes': 0,
          'isLiked': false,
        },
        {
          'day': 'Today',
          'username': 'HarvestHelp',
          'time': '9:30 AM',
          'message': 'Need 4 people for Friday’s harvest. Who’s free for the morning shift?',
          'likes': 0,
          'isLiked': false,
        },
        {
          'day': 'Today',
          'username': 'TractorTom',
          'time': '9:34 AM',
          'message': 'Count me in too. Meet at the shed at 7?',
          'likes': 2,
          'isLiked': true,
        },
      ]);
    }

    // 10. APMC Mandi Wholesale Rates (Vidarbha & Maharashtra Hubs)
    if (mandiBox.isEmpty) {
      await mandiBox.addAll([
        {
          'crop': 'Cotton (कापूस)',
          'variety': 'Medium Staple',
          'mandi': 'Chandrapur APMC',
          'district': 'Chandrapur',
          'modalPrice': 7450,
          'minPrice': 7100,
          'maxPrice': 7680,
          'change': 120,
          'trend': 'rising',
          'advisory': 'Price Rising • Consider holding for peak',
          'date': 'Today',
        },
        {
          'crop': 'Soybean (सोयाबीन)',
          'variety': 'Yellow (Grade-A)',
          'mandi': 'Akola APMC',
          'district': 'Akola',
          'modalPrice': 4680,
          'minPrice': 4450,
          'maxPrice': 4820,
          'change': 40,
          'trend': 'stable',
          'advisory': 'Stable • Favorable selling window',
          'date': 'Today',
        },
        {
          'crop': 'Pigeon Pea / Tur (तूर)',
          'variety': 'Red / Desi',
          'mandi': 'Amravati APMC',
          'district': 'Amravati',
          'modalPrice': 9850,
          'minPrice': 9300,
          'maxPrice': 10200,
          'change': 210,
          'trend': 'rising',
          'advisory': 'High Demand • Selling actively',
          'date': 'Today',
        },
        {
          'crop': 'Bengal Gram / Chana (चना)',
          'variety': 'Desi Chana',
          'mandi': 'Nagpur (Kalamna) APMC',
          'district': 'Nagpur',
          'modalPrice': 5950,
          'minPrice': 5700,
          'maxPrice': 6150,
          'change': -30,
          'trend': 'falling',
          'advisory': 'Slight Dip • Steady mill demand',
          'date': 'Today',
        },
        {
          'crop': 'Wheat (गहू)',
          'variety': 'Lokwan',
          'mandi': 'Nagpur (Kalamna) APMC',
          'district': 'Nagpur',
          'modalPrice': 2860,
          'minPrice': 2680,
          'maxPrice': 3040,
          'change': 0,
          'trend': 'stable',
          'advisory': 'Price Steady • Normal arrivals',
          'date': 'Today',
        },
      ]);
    }

    // 11. Direct Farm Market Listings (3 Items)
    if (marketBox.isEmpty) {
      await marketBox.addAll([
        {
          'crop': 'गावरानी तूर डाळ / Organic Tur Dal (Unpolished)',
          'farmer': 'Ashwajeet Patil (अश्वजीत पाटील)',
          'pincode': '442701',
          'price': '₹115 / kg',
          'qty': '400 kg (8 Bags)',
          'address': 'Near Main Chowk, Ballarpur',
          'phone': '+91 98230 11223',
          'image':
              'https://images.unsplash.com/photo-1515543237350-b3eea1ec8082?w=600',
          'tag': '100% CHEMICAL FREE',
        },
        {
          'crop': 'ताजा सेंद्रिय कांदा / Fresh Red Onions (Grade-A)',
          'farmer': 'Ramesh Deshmukh (रमेश देशमुख)',
          'pincode': '442401',
          'price': '₹28 / kg (₹2,700 / qtl)',
          'qty': '15 Quintals',
          'address': 'Mul Road, Chandrapur',
          'phone': '+91 94221 44556',
          'image':
              'https://images.unsplash.com/photo-1508747703725-719777637510?w=600',
          'tag': 'FARM GATE PICKUP',
        },
        {
          'crop': 'शरबती व लोकवन गहू / Clean Lokwan Wheat',
          'farmer': 'Santosh Wankhede (संतोष वानखेडे)',
          'pincode': '444001',
          'price': '₹32 / kg (₹3,100 / qtl)',
          'qty': '12 Quintals',
          'address': 'Warora Road, Dist. Chandrapur',
          'phone': '+91 97654 88990',
          'image':
              'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=600',
          'tag': 'NEW HARVEST',
        },
      ]);
    }
  }

  static Future<void> resetAllDemoData() async {
    final boxes = [
      userBoxName,
      newsBoxName,
      trendingBoxName,
      schemesBoxName,
      eventsBoxName,
      myCropsBoxName,
      cropsBoxName,
      learnBoxName,
      recommendationsBoxName,
      expertHelpBoxName,
      communityBoxName,
      mandiBoxName,
      marketBoxName,
      feedbackBoxName,
    ];
    for (final name in boxes) {
      if (Hive.isBoxOpen(name)) {
        await Hive.box(name).clear();
      }
    }
    await init();
  }
}