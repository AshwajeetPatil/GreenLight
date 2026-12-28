import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';

class LocalMarketPage extends StatefulWidget {
  const LocalMarketPage({super.key});

  @override
  State<LocalMarketPage> createState() => _LocalMarketPageState();
}

class _LocalMarketPageState extends State<LocalMarketPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _marketBox;
  String _selectedPincodeFilter = 'All';
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _presetPhotos = [
    'https://images.unsplash.com/photo-1515543237350-b3eea1ec8082?w=600', // Pulses / Dal
    'https://images.unsplash.com/photo-1508747703725-719777637510?w=600', // Onions
    'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=600', // Wheat / Grains
    'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=600', // Tomatoes
    'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=600', // Chillies
    'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=600', // Bananas
  ];

  @override
  void initState() {
    super.initState();
    _marketBox = Hive.box(LocalDbService.marketBoxName);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _callOrWhatsapp(String phone, {bool isWhatsapp = false}) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = isWhatsapp
        ? Uri.parse('https://wa.me/${cleanPhone.replaceAll('+', '')}')
        : Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showAddListingSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _AddListingSheet(
        isDark: isDark,
        presetPhotos: _presetPhotos,
        onPost: (listing) {
          _marketBox.add(listing);
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        return ValueListenableBuilder<String>(
          valueListenable: appRoleNotifier,
          builder: (context, role, _) {
            final query = _searchCtrl.text.trim().toLowerCase();
            final listings = _marketBox.values
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList()
                .reversed
                .toList();
            final filtered = listings.where((item) {
              final pin = (item['pincode'] ?? '').toString();
              final crop = (item['crop'] ?? '').toString().toLowerCase();
              final addr = (item['address'] ?? '').toString().toLowerCase();
              final localizedCrop = AppStrings.trData(
                (item['crop'] ?? '').toString(),
              ).toLowerCase();
              final localizedAddress = AppStrings.trData(
                (item['address'] ?? '').toString(),
              ).toLowerCase();

              final matchesPincodeChip =
                  _selectedPincodeFilter == 'All' ||
                  pin == _selectedPincodeFilter;
              final matchesQuery =
                  query.isEmpty ||
                  pin.contains(query) ||
                  crop.contains(query) ||
                  localizedCrop.contains(query) ||
                  addr.contains(query) ||
                  localizedAddress.contains(query);

              return matchesPincodeChip && matchesQuery;
            }).toList();

            return BackToHomeWrapper(
              scaffoldKey: _scaffoldKey,
              child: Scaffold(
                key: _scaffoldKey,
                backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
              appBar: AppBar(
                backgroundColor: const Color(0xFF38B6FF),
                elevation: 0,
                iconTheme: IconThemeData(
                  color: isDark ? Colors.black : Colors.white,
                ),
                title: Text(
                  AppStrings.tr('direct_market'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.black : Colors.white,
                  ),
                ),
              ),
              drawer: const MyAppDrawer(selectedItem: 'Direct Market'),
              floatingActionButton: role == 'Farmer'
                  ? FloatingActionButton.extended(
                      backgroundColor: AppTheme.primaryGreen,
                      icon: const Icon(
                        Icons.add_business_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        AppStrings.tr('sell_produce_btn'),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () => _showAddListingSheet(isDark),
                    )
                  : null,
              body: Column(
                children: [
                  // Sub-header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.handshake_outlined,
                          color: AppTheme.primaryGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppStrings.tr('market_sub'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              height: 1.35,
                              color: isDark
                                  ? AppTheme.darkSubtext
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Pincode Search Field
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                        decoration: InputDecoration(
                          hintText: AppStrings.tr('filter_pincode'),
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade500,
                          ),
                          prefixIcon: const Icon(
                            Icons.pin_drop_outlined,
                            color: AppTheme.primaryGreen,
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Quick Pincode Filter Chips
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      children: ['All', '442701', '442401', '444001'].map((
                        pin,
                      ) {
                        final isSel = _selectedPincodeFilter == pin;
                        final label = pin == 'All'
                            ? AppStrings.tr('all')
                            : AppStrings.num(pin);
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: Text(
                              label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: isSel
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSel
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white70
                                          : Colors.black87),
                              ),
                            ),
                            selected: isSel,
                            selectedColor: AppTheme.primaryGreen,
                            backgroundColor: isDark
                                ? AppTheme.darkCard
                                : Colors.white,
                            onSelected: (val) {
                              if (val) {
                                setState(() => _selectedPincodeFilter = pin);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Produce Listings Feed (Zero Overflow)
                  Expanded(
                    child: ListView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final item = filtered[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(18),
                                    ),
                                    child: Image.network(
                                      item['image'] ?? '',
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        height: 150,
                                        color: isDark
                                            ? AppTheme.darkInput
                                            : Colors.grey.shade200,
                                        child: const Icon(
                                          Icons.storefront,
                                          size: 42,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryGreen,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        AppStrings.trData(item['tag'] ?? ''),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        AppStrings.trData(item['price'] ?? ''),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.trData(item['crop'] ?? ''),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? AppTheme.darkText
                                            : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    // Wrap solves the 99px overflow completely
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.person_outline,
                                              size: 14,
                                              color: AppTheme.primaryGreen,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              AppStrings.trData(
                                                item['farmer'] ?? '',
                                              ),
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: isDark
                                                        ? AppTheme.darkText
                                                        : Colors.black87,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        const Text(
                                          '•',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                        Text(
                                          '${AppStrings.tr('available_qty')}: ${AppStrings.trData(item['qty'] ?? '')}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: isDark
                                                ? AppTheme.darkSubtext
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Location and Pincode
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 15,
                                          color: AppTheme.accentBlue,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${AppStrings.trData(item['address'] ?? '')} (${AppStrings.tr('pincode')}: ${AppStrings.num(item['pincode'] ?? '')})',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: isDark
                                                  ? AppTheme.darkSubtext
                                                  : Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // Action buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  AppTheme.primaryGreen,
                                              side: const BorderSide(
                                                color: AppTheme.primaryGreen,
                                              ),
                                              shape: const StadiumBorder(),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 8,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              Icons.call_outlined,
                                              size: 15,
                                            ),
                                            label: Text(
                                              AppStrings.tr('call_farmer'),
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            onPressed: () => _callOrWhatsapp(
                                              item['phone'] ?? '',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppTheme.primaryGreen,
                                            foregroundColor: Colors.white,
                                            shape: const StadiumBorder(),
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.chat_outlined,
                                            size: 15,
                                          ),
                                          label: Text(
                                            AppStrings.tr('whatsapp_farmer'),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onPressed: () => _callOrWhatsapp(
                                            item['phone'] ?? '',
                                            isWhatsapp: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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
}

class _AddListingSheet extends StatefulWidget {
  final bool isDark;
  final List<String> presetPhotos;
  final void Function(Map<String, String>) onPost;

  const _AddListingSheet({
    required this.isDark,
    required this.presetPhotos,
    required this.onPost,
  });

  @override
  State<_AddListingSheet> createState() => _AddListingSheetState();
}

class _AddListingSheetState extends State<_AddListingSheet> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _addressCtrl = TextEditingController(text: 'Ballarpur, Maharashtra');
  final _pincodeCtrl = TextEditingController(text: '442701');
  final _phoneCtrl = TextEditingController();
  int _selectedPhotoIdx = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _addressCtrl.dispose();
    _pincodeCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Widget _sheetField(
    TextEditingController ctrl,
    String hint,
    IconData icon,
    bool isDark, {
    bool isNum = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      style: GoogleFonts.plusJakartaSans(
        color: isDark ? AppTheme.darkText : AppTheme.lightText,
        fontSize: 13.5,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: Colors.grey,
        ),
        prefixIcon: Icon(icon, color: AppTheme.primaryGreen, size: 19),
        filled: true,
        fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
                  color: isDark ? Colors.white24 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.tr('list_produce_title'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              AppStrings.tr('photo_label'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 64,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.presetPhotos.length,
                itemBuilder: (context, idx) {
                  final isPicked = _selectedPhotoIdx == idx;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedPhotoIdx = idx),
                    child: Container(
                      width: 64,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isPicked
                              ? AppTheme.primaryGreen
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          widget.presetPhotos[idx],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            _sheetField(
              _nameCtrl,
              AppStrings.tr('produce_name_hint'),
              Icons.eco_outlined,
              isDark,
            ),
            const SizedBox(height: 10),
            _sheetField(
              _priceCtrl,
              AppStrings.tr('price_hint'),
              Icons.currency_rupee_rounded,
              isDark,
            ),
            const SizedBox(height: 10),
            _sheetField(
              _qtyCtrl,
              AppStrings.tr('qty_hint'),
              Icons.scale_outlined,
              isDark,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _sheetField(
                    _addressCtrl,
                    AppStrings.tr('address_hint'),
                    Icons.location_on_outlined,
                    isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: _sheetField(
                    _pincodeCtrl,
                    AppStrings.tr('pincode_label'),
                    Icons.pin_drop_outlined,
                    isDark,
                    isNum: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _sheetField(
              _phoneCtrl,
              AppStrings.tr('phone_hint'),
              Icons.phone_outlined,
              isDark,
              isNum: true,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  if (_nameCtrl.text.trim().isNotEmpty &&
                      _priceCtrl.text.trim().isNotEmpty) {
                    widget.onPost({
                      'crop': _nameCtrl.text.trim(),
                      'farmer': 'You (Verified Farmer)',
                      'pincode': _pincodeCtrl.text.trim().isEmpty
                          ? '442701'
                          : _pincodeCtrl.text.trim(),
                      'price': _priceCtrl.text.trim(),
                      'qty': _qtyCtrl.text.trim().isEmpty
                          ? 'Available'
                          : _qtyCtrl.text.trim(),
                      'address': _addressCtrl.text.trim().isEmpty
                          ? 'Local Farm Pickup'
                          : _addressCtrl.text.trim(),
                      'phone': _phoneCtrl.text.trim().isEmpty
                          ? '+91 98230 00000'
                          : _phoneCtrl.text.trim(),
                      'image': widget.presetPhotos[_selectedPhotoIdx],
                      'tag': 'DIRECT SALE',
                    });
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  AppStrings.tr('post_listing_btn'),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
