import 'package:flutter/material.dart';

import '../../../config/theme_config.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final List<Map<String, dynamic>> _mockFeedItems = [
    {
      'id': '1',
      'title': 'Breaking: Major Tech Company Announces New AI Initiative',
      'description':
          'A leading technology company has unveiled its latest artificial intelligence project, promising to revolutionize how we interact with digital systems.',
      'source': 'Tech Daily',
      'time': '2 hours ago',
      'hasImage': true,
    },
    {
      'id': '2',
      'title': 'Global Markets Rally Amid Economic Optimism',
      'description':
          'Stock markets around the world saw significant gains today as investors responded positively to new economic data.',
      'source': 'Financial Times',
      'time': '3 hours ago',
      'hasImage': false,
    },
    {
      'id': '3',
      'title': 'Scientists Discover New Species in Deep Ocean',
      'description':
          'Marine biologists have identified a previously unknown species living in the deepest parts of the Pacific Ocean.',
      'source': 'Science Weekly',
      'time': '5 hours ago',
      'hasImage': true,
    },
    {
      'id': '4',
      'title': 'Local Community Launches Green Energy Project',
      'description':
          'Residents of a small town have come together to fund and build a community solar farm.',
      'source': 'Local News',
      'time': '6 hours ago',
      'hasImage': true,
    },
    {
      'id': '5',
      'title': 'Sports Update: Championship Finals Set',
      'description':
          'After an exciting semifinal round, the teams that will compete in the championship have been determined.',
      'source': 'Sports Network',
      'time': '8 hours ago',
      'hasImage': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              // TODO: Navigate to profile
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // TODO: Implement refresh logic
          await Future.delayed(const Duration(seconds: 1));
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(ThemeConfig.spacingMd),
          itemCount: _mockFeedItems.length,
          itemBuilder: (context, index) {
            final item = _mockFeedItems[index];
            return _buildFeedCard(item);
          },
        ),
      ),
    );
  }

  Widget _buildFeedCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: ThemeConfig.spacingMd),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to article detail
        },
        borderRadius: BorderRadius.circular(ThemeConfig.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(ThemeConfig.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              if (item['hasImage'] == true)
                Container(
                  height: 180,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: ThemeConfig.spacingMd),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(ThemeConfig.radiusSm),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                        Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),

              // Title
              Text(
                item['title'] as String,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: ThemeConfig.spacingSm),

              // Description
              Text(
                item['description'] as String,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ThemeConfig.hintColor,
                    ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: ThemeConfig.spacingMd),

              // Source and time
              Row(
                children: [
                  Text(
                    item['source'] as String,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(width: ThemeConfig.spacingSm),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ThemeConfig.hintColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: ThemeConfig.spacingSm),
                  Text(
                    item['time'] as String,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: ThemeConfig.hintColor,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.bookmark_outline, size: 20),
                    onPressed: () {
                      // TODO: Implement bookmark
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: ThemeConfig.spacingMd),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 20),
                    onPressed: () {
                      // TODO: Implement share
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
