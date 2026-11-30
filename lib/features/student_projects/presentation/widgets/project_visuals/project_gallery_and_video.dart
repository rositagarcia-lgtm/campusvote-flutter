part of '../project_visuals.dart';

/// Foto grande y, si hay más, una fila de miniaturas.
class ProjectGallery extends StatefulWidget {
  const ProjectGallery({super.key, required this.urls});

  final List<String> urls;

  @override
  State<ProjectGallery> createState() => _ProjectGalleryState();
}

class _ProjectGalleryState extends State<ProjectGallery> {
  final _page = PageController();
  final _thumbs = ScrollController();
  var _index = 0;

  List<String> get _photos => [
        for (final url in widget.urls)
          if (AppEnv.mediaUrl(url) case final src?) src,
      ];

  @override
  void dispose() {
    _page.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  void _go(int index) => _show(index, movePage: true);

  void _show(int index, {required bool movePage}) {
    final count = _photos.length;
    if (count == 0) return;
    final next = index.clamp(0, count - 1);
    setState(() => _index = next);
    if (movePage &&
        _page.hasClients &&
        (_page.page?.round() ?? _index) != next) {
      _page.animateToPage(
        next,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
    if (_thumbs.hasClients) {
      const stride = 92.0;
      final target = (next * stride - 24).clamp(
        0,
        _thumbs.position.maxScrollExtent,
      );
      _thumbs.animateTo(
        target.toDouble(),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _open() async {
    final next = await showDialog<int>(
      context: context,
      barrierColor: const Color(0xF0111111),
      builder: (context) => _PhotoViewer(
        photos: _photos,
        initial: _index,
      ),
    );
    if (!mounted || next == null) return;
    _go(next);
  }

  @override
  Widget build(BuildContext context) {
    final photos = _photos;
    if (photos.isEmpty) return const SizedBox.shrink();
    final index = _index.clamp(0, photos.length - 1);
    final scheme = Theme.of(context).colorScheme;
    final copy = SettingsCopy.of(context);
    final several = photos.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 16 / 10,
          child: Material(
            color: const Color(0xFFF4F6F8),
            borderRadius: AppRadii.rXLarge,
            clipBehavior: Clip.antiAlias,
            child: PageView.builder(
              controller: _page,
              itemCount: photos.length,
              onPageChanged: (page) => _show(page, movePage: false),
              itemBuilder: (context, page) => GestureDetector(
                onTap: _open,
                child: Image.network(
                  photos[page],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0x11000000),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (several) ...[
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 68,
                  child: ListView.separated(
                    controller: _thumbs,
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.s),
                    itemBuilder: (context, page) => _Thumb(
                      url: photos[page],
                      selected: page == index,
                      onTap: () => _go(page),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Text(
                _photoCount(copy, index, photos.length),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.url,
    required this.selected,
    required this.onTap,
  });

  final String url;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 84,
        height: 64,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: AppRadii.rLarge,
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: AppRadii.rMedium,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0x11000000),
            ),
          ),
        ),
      ),
    );
  }
}

String _photoCount(SettingsCopy copy, int index, int total) =>
    copy.isEnglish ? '${index + 1} of $total' : '${index + 1} de $total';

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initial});

  final List<String> photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late var _index = widget.initial;

  @override
  Widget build(BuildContext context) {
    final several = widget.photos.length > 1;
    final copy = SettingsCopy.of(context);
    return Material(
      color: const Color(0xF0111111),
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(_index),
                icon: const Icon(PhosphorIconsRegular.x, color: Colors.white),
                tooltip: copy.t('Cerrar'),
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                child: Image.network(
                  widget.photos[_index],
                  fit: BoxFit.contain,
                ),
              ),
            ),
            if (several)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.photos.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: AppSpacing.s),
                          itemBuilder: (context, page) => _Thumb(
                            url: widget.photos[page],
                            selected: page == _index,
                            onTap: () => setState(() => _index = page),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Text(
                      _photoCount(copy, _index, widget.photos.length),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
