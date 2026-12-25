import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/core/util/widgets/training_card_widget/training_card_widget.dart';
import 'package:bookit/features/home/view_model/home_cubit.dart';
import 'package:bookit/features/profile/view/widgets/header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

class AllTrainingScreen extends StatefulWidget {
  const AllTrainingScreen({super.key});

  @override
  State<AllTrainingScreen> createState() => _AllTrainingScreenState();
}

class _AllTrainingScreenState extends State<AllTrainingScreen> {
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() {
    HomeCubit.get(context)
      ..allTraining = []
      ..page = 1
      ..totalPages = 0;
    return _loadPage();
  }

  Future<void> _loadPage() {
    _loading = true;
    _failed = false;
    return HomeCubit.get(context).getAllTraining(context: context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              HeaderWidget(
                  title: AppStrings.allTraining,
                  backOnPressed: () => Navigator.pop(context)),
              Expanded(
                child: BlocConsumer<HomeCubit, HomeState>(
                  listenWhen: (_, state) =>
                      state is GetAllTrainingSuccessState ||
                      state is GetAllTrainingErrorState,
                  listener: (_, state) => setState(() {
                    _loading = false;
                    _failed = state is GetAllTrainingErrorState;
                  }),
                  builder: (context, _) {
                    final cubit = HomeCubit.get(context);
                    final items = cubit.allTraining ?? const [];
                    if (items.isEmpty) {
                      if (_loading) return const LoadingList();
                      if (_failed) return StatusView.error(context, _reload);
                      return StatusView(
                          icon: Symbols.sports,
                          title: context.t('explore.noTrainings'));
                    }
                    return RefreshIndicator(
                      onRefresh: _reload,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (scroll) {
                          if (!_loading &&
                              !_failed &&
                              scroll.metrics.extentAfter < 300 &&
                              cubit.totalPages >= cubit.page) {
                            _loadPage();
                          }
                          return false;
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          itemCount: items.length + (_loading ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, index) => index < items.length
                              ? TrainingCardWidget(
                                  isVertical: true,
                                  isPast: false,
                                  trainingItem: items[index])
                              : const LoadingBlock(height: 84),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
}
