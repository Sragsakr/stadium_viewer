import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/items_local_datasource.dart';
import '../../data/repositories/items_repository_impl.dart';
import '../../domain/usecases/get_items.dart';
import '../bloc/items_bloc.dart';
import '../widgets/info_panel.dart';
import '../widgets/model_3d_viewer_widget.dart';

class Model3DPage extends StatelessWidget {
  final String title;
  final String modelAsset;
  final String dataAsset;

  const Model3DPage({
    super.key,
    required this.title,
    required this.modelAsset,
    required this.dataAsset,
  });

  ItemsBloc _createBloc() {
    final ds = ItemsLocalDataSourceImpl(dataAssetPath: dataAsset);
    final repo = ItemsRepositoryImpl(localDataSource: ds);
    return ItemsBloc(
      getAllItems: GetAllItems(repo),
      getItemByKey: GetItemByKey(repo),
    )..add(const ItemsLoaded());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _createBloc(),
      child: _Model3DScaffold(
        title: title,
        modelAsset: modelAsset,
      ),
    );
  }
}

class _Model3DScaffold extends StatelessWidget {
  final String title;
  final String modelAsset;

  const _Model3DScaffold({
    required this.title,
    required this.modelAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A14),
      body: BlocConsumer<ItemsBloc, ItemsState>(
        listenWhen: (prev, next) {
          if (next is! ItemsReady) return false;
          final n = next;
          if (n.lastNotFoundKey == null) return false;
          if (prev is ItemsReady && prev.lastNotFoundKey == n.lastNotFoundKey) {
            return false;
          }
          return true;
        },
        listener: (context, state) {
          if (state is ItemsReady && state.lastNotFoundKey != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('لا توجد بيانات للجزء: ${state.lastNotFoundKey}'),
                duration: const Duration(seconds: 2),
              ),
            );
            context.read<ItemsBloc>().add(const ItemsNotFoundAck());
          }
        },
        builder: (context, state) {
          return switch (state) {
            ItemsInitial() => const _LoadingView(),
            ItemsLoading() => const _LoadingView(),
            ItemsError(:final message) => _ErrorView(message: message),
            ItemsReady(:final selectedItem) => Stack(
                children: [
                  Model3DViewerWidget(
                    modelAsset: modelAsset,
                    onMeshSelected: (meshName) {
                      context.read<ItemsBloc>().add(ItemTapped(meshName));
                    },
                  ),
                  _TopBar(title: title),
                  if (selectedItem != null)
                    InfoPanel(
                      itemKey: selectedItem.key,
                      data: selectedItem.data,
                      onClose: () => context.read<ItemsBloc>().add(const ItemPanelClosed()),
                    ),
                  if (selectedItem == null) const _HintLabel(),
                ],
              ),
            _ => const _LoadingView(),
          };
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.view_in_ar, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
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

class _HintLabel extends StatelessWidget {
  const _HintLabel();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 32,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_rounded, color: Colors.white70, size: 16),
              SizedBox(width: 6),
              Text(
                'اضغط على أي جزء لعرض التفاصيل',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'جارٍ تحميل النموذج...',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<ItemsBloc>().add(const ItemsLoaded()),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
