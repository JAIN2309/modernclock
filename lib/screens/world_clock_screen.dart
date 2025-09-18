import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/world_clock_controller.dart';
import '../models/world_clock_model.dart';
import '../widgets/world_clock_card.dart';

class WorldClockScreen extends StatelessWidget {
  const WorldClockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WorldClockController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('World Clock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshWorldClocks(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.refreshWorldClocks(),
          child: Column(
            children: [
              _buildLocalTimeCard(context, controller),
              Expanded(
                child: controller.worldClocks.length <= 1
                    ? _buildEmptyState(context)
                    : _buildWorldClocksList(controller),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddClockDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLocalTimeCard(BuildContext context, WorldClockController controller) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Local Time',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(() => Text(
                controller.currentTime.value,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w300,
                ),
              )),
              const SizedBox(height: 8),
              Text(
                controller.localDateFormatted,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorldClocksList(WorldClockController controller) {
    final clocks = controller.sortedWorldClocks
        .where((clock) => clock.id != 'local')
        .toList();

    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: clocks.length,
      onReorder: (oldIndex, newIndex) {
        controller.reorderWorldClocks(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final clock = clocks[index];
        return Padding(
          key: ValueKey(clock.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: WorldClockCard(
            clock: clock,
            onDelete: () => _deleteWorldClock(context, clock),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.public_off,
            size: 120,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 24),
          Text(
            'No world clocks added',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add clocks to see time around the world',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () => _showAddClockDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Clock'),
          ),
        ],
      ),
    );
  }

  void _showAddClockDialog(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    final RxList<WorldClockModel> searchResults = <WorldClockModel>[].obs;
    final RxBool isSearching = false.obs;

    Get.dialog(
      Dialog(
        child: Container(
          width: double.maxFinite,
          height: 500,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Add World Clock',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Search for a city...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (query) async {
                  if (query.length >= 2) {
                    isSearching.value = true;
                    final results = await Get.find<WorldClockController>().searchCities(query);
                    searchResults.assignAll(results);
                    isSearching.value = false;
                  } else {
                    searchResults.clear();
                  }
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  if (isSearching.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (searchResults.isEmpty) {
                    return _buildPopularCities(context);
                  }

                  return ListView.builder(
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final clock = searchResults[index];
                      return ListTile(
                        title: Text(clock.cityName),
                        subtitle: Text(clock.countryName),
                        trailing: Text(clock.formattedTime),
                        onTap: () {
                          Get.back();
                          Get.find<WorldClockController>().addWorldClock(clock);
                        },
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularCities(BuildContext context) {
    final popularCities = [
      WorldClockModel(
        id: 'paris',
        cityName: 'Paris',
        countryName: 'France',
        timezone: 'Europe/Paris',
        latitude: 48.8566,
        longitude: 2.3522,
        utcOffset: 3600, // UTC+1
      ),
      WorldClockModel(
        id: 'dubai',
        cityName: 'Dubai',
        countryName: 'UAE',
        timezone: 'Asia/Dubai',
        latitude: 25.2048,
        longitude: 55.2708,
        utcOffset: 14400, // UTC+4
      ),
      WorldClockModel(
        id: 'singapore',
        cityName: 'Singapore',
        countryName: 'Singapore',
        timezone: 'Asia/Singapore',
        latitude: 1.3521,
        longitude: 103.8198,
        utcOffset: 28800, // UTC+8
      ),
      WorldClockModel(
        id: 'los_angeles',
        cityName: 'Los Angeles',
        countryName: 'United States',
        timezone: 'America/Los_Angeles',
        latitude: 34.0522,
        longitude: -118.2437,
        utcOffset: -28800, // UTC-8
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular Cities',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: popularCities.length,
            itemBuilder: (context, index) {
              final clock = popularCities[index];
              return ListTile(
                title: Text(clock.cityName),
                subtitle: Text(clock.countryName),
                trailing: Text(clock.formattedTime),
                onTap: () {
                  Get.back();
                  Get.find<WorldClockController>().addWorldClock(clock);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _deleteWorldClock(BuildContext context, WorldClockModel clock) {
    Get.dialog(
      AlertDialog(
        title: const Text('Remove Clock'),
        content: Text('Remove ${clock.displayName} from world clocks?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              Get.find<WorldClockController>().removeWorldClock(clock.id);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
