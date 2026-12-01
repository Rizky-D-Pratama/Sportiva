import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_icons.dart';
import '../data/court_repository.dart';
import '../models/court.dart';
import '../theme/app_theme.dart';
import '../widgets/category_filter_chip.dart';
import '../widgets/court_card.dart';
import '../widgets/dropdown_chip.dart';
import '../widgets/price_range_bottom_sheet.dart';
import '../widgets/rating_bottom_sheet.dart';
import '../widgets/app_search_bar.dart';
import 'court_detail_screen.dart';
import '../widgets/app_bottom_sheet.dart';
import '../widgets/app_header.dart';
import '../widgets/app_empty_state.dart';

/// Screen for Lapangan (Court) catalog/search tab
class CourtScreen extends StatefulWidget {
  final CourtRepository repository;

  const CourtScreen({
    super.key,
    required this.repository,
  });

  @override
  State<CourtScreen> createState() => CourtScreenState();
}

class CourtScreenState extends State<CourtScreen> {
  late Future<List<Court>> _courtsFuture;
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  // Filter & Sort state
  String _searchQuery = '';
  String? _selectedCategory; // 'Futsal', 'Voli', 'Basket', 'Badminton', or null
  int? _minPrice;
  int? _maxPrice;
  RatingSortType? _ratingSort;

  @override
  void initState() {
    super.initState();
    _loadCourts();
  }

  void _loadCourts() {
    _courtsFuture = widget.repository.getAllCourts();
  }

  void refreshCourts() {
    setState(() {
      _loadCourts();
    });
  }

  void _onCategoryTapped(String category) {
    setState(() {
      if (_selectedCategory?.toLowerCase() == category.toLowerCase()) {
        _selectedCategory = null; // Toggle off on re-tap
      } else {
        _selectedCategory = category;
      }
    });
  }

  void _openPriceRangeBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return PriceRangeBottomSheet(
          initialMinPrice: _minPrice,
          initialMaxPrice: _maxPrice,
          onApply: (min, max) {
            setState(() {
              _minPrice = min;
              _maxPrice = max;
            });
          },
        );
      },
    );
  }

  void _openRatingBottomSheet() {
    showAppBottomSheet(
      context: context,
      builder: (context) => RatingBottomSheet(
        initialSort: _ratingSort,
        onApply: (sortType) => setState(() => _ratingSort = sortType),
      ),
    );
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;

    setState(() {
      _selectedCategory = category;
    });
  }

  void focusSearch() {
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<Court> _filterAndSortCourts(List<Court> allCourts) {
    var result = allCourts.where((court) {
      // 1. Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchName = court.name.toLowerCase().contains(q);
        final matchVenue = court.venue.name.toLowerCase().contains(q);
        final matchLocation = court.venue.location.toLowerCase().contains(q);
        final matchCategory = court.category.toLowerCase().contains(q);
        if (!matchName && !matchVenue && !matchLocation && !matchCategory) {
          return false;
        }
      }

      // 2. Category Filter
      if (_selectedCategory != null) {
        if (court.category.toLowerCase() !=
            _selectedCategory!.toLowerCase()) {
          return false;
        }
      }

      // 3. Price Range Filter
      if (_minPrice != null && court.pricePerHour < _minPrice!) {
        return false;
      }
      if (_maxPrice != null && court.pricePerHour > _maxPrice!) {
        return false;
      }

      return true;
    }).toList();

    // 4. Rating Sorting
    if (_ratingSort != null) {
      if (_ratingSort == RatingSortType.highest) {
        result.sort((a, b) => b.rating.compareTo(a.rating));
      } else if (_ratingSort == RatingSortType.lowest) {
        result.sort((a, b) => a.rating.compareTo(b.rating));
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final textSecondary =
        colors.textSecondary;

    final isPriceFiltered = _minPrice != null || _maxPrice != null;
    final isRatingSorted = _ratingSort != null;

    String ratingLabel = 'Rating';
    if (_ratingSort == RatingSortType.highest) {
      ratingLabel = 'Rating: Tertinggi';
    } else if (_ratingSort == RatingSortType.lowest) {
      ratingLabel = 'Rating: Terendah';
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.paddingXLarge,
        vertical: AppTheme.paddingSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. App Header
          const AppHeader(
            title: 'Temukan Lapangan',
            showNotificationBell: true,
          ),
          const SizedBox(height: 16.0),

          // 2. Search Bar
          AppSearchBar(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (query) {
              setState(() {
                _searchQuery = query;
              });
            },
          ),
          const SizedBox(height: 16.0),

          // 3. Sport Category Filter Chips (Futsal, Voli, Basket, Badminton)
          Row(
            children: [
              Expanded(
                child: CategoryFilterChip(
                  iconPath: AppIcons.soccerBall,
                  label: 'Futsal',
                  isSelected:
                      _selectedCategory?.toLowerCase() == 'futsal',
                  onTap: () => _onCategoryTapped('Futsal'),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: CategoryFilterChip(
                  iconPath: AppIcons.volleyball,
                  label: 'Voli',
                  isSelected:
                      _selectedCategory?.toLowerCase() == 'voli',
                  onTap: () => _onCategoryTapped('Voli'),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: CategoryFilterChip(
                  iconPath: AppIcons.basketBall,
                  label: 'Basket',
                  isSelected:
                      _selectedCategory?.toLowerCase() == 'basket',
                  onTap: () => _onCategoryTapped('Basket'),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: CategoryFilterChip(
                  iconPath: AppIcons.shuttlecock,
                  label: 'Badminton',
                  isSelected:
                      _selectedCategory?.toLowerCase() == 'badminton',
                  onTap: () => _onCategoryTapped('Badminton'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          // 4. Dropdown Filter Chips (Rentang harga & Rating)
          Row(
            children: [
              DropdownChip(
                label: 'Rentang harga',
                isActive: isPriceFiltered,
                onTap: _openPriceRangeBottomSheet,
              ),
              const SizedBox(width: 6.0),
              DropdownChip(
                label: ratingLabel,
                isActive: isRatingSorted,
                onTap: _openRatingBottomSheet,
              ),
            ],
          ),
          const SizedBox(height: 20.0),

          // 5. Courts List
          FutureBuilder<List<Court>>(
            future: _courtsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                final errorMsg = snapshot.error is CourtNetworkException
                    ? 'Gagal memuat lapangan. Periksa jaringan internet Anda.'
                    : 'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';

                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      errorMsg,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              final allCourts = snapshot.data ?? [];
              final filteredCourts = _filterAndSortCourts(allCourts);

              if (allCourts.isEmpty) {
                return const AppEmptyState(
                  illustration: _EmptyStateIllustration(
                    assetPath: AppIcons.soccerFieldX,
                  ),
                  title: 'Lapangan belum tersedia',
                  description:
                  'Saat ini belum ada lapangan yang tersedia. Silakan coba kembali nanti.',
                );
              }

              if (filteredCourts.isEmpty) {
                final isSearching = _searchQuery.trim().isNotEmpty;

                final isFiltering =
                    _selectedCategory != null ||
                        _minPrice != null ||
                        _maxPrice != null;

                final hasSearchAndFilter = isSearching && isFiltering;

                return AppEmptyState(
                  illustration: _EmptyStateIllustration(
                    assetPath: isSearching
                        ? AppIcons.notFoundGlass
                        : AppIcons.filterX,
                  ),
                  title: isSearching
                      ? 'Tidak ditemukan'
                      : 'Lapangan tidak ditemukan',
                  description: hasSearchAndFilter
                      ? 'Kombinasi kata kunci "${_searchQuery.trim()}" dan filter yang dipilih tidak menemukan lapangan yang cocok. Coba ubah kata kunci atau filter.'
                      : isSearching
                      ? 'Tidak ada lapangan, lokasi, atau venue dengan kata kunci "${_searchQuery.trim()}". Coba kata kunci lain.'
                      : 'Tidak ada lapangan yang sesuai dengan filter pilihanmu. Coba ubah filter.',
                );
              }

              return Column(
                children: filteredCourts.map((court) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: CourtCard(
                      court: court,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                CourtDetailScreen(court: court),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyStateIllustration extends StatelessWidget {
  final String assetPath;

  const _EmptyStateIllustration({
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SvgPicture.asset(
      assetPath,
      width: 160,
      height: 160,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(
        colors.successForeground,
        BlendMode.srcIn,
      ),
    );
  }
}
