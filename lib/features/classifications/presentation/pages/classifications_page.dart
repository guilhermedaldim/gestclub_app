import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class ClassificationsPage extends StatefulWidget {
  final UserEntity user;

  const ClassificationsPage({super.key, required this.user});

  @override
  State<ClassificationsPage> createState() => _ClassificationsPageState();
}

class _ClassificationsPageState extends State<ClassificationsPage>
    with SingleTickerProviderStateMixin {
  late BeachTennisClassCubit _beachTennisCubit;
  late TennisClassCubit _tennisClassCubit;
  late ClassificationsBloc _classificationsBloc;

  late TabController _tabController;

  String selectedBeachTennisClass = 'Masculino A';
  String selectedTennisClass = 'A';
  late String clubId;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);

    _tennisClassCubit = context.getIt.get<TennisClassCubit>();

    _beachTennisCubit = context.getIt.get<BeachTennisClassCubit>();

    clubId = widget.user.clubId ?? '';

    _classificationsBloc = context.getIt.get<ClassificationsBloc>()
      ..add(GetTennisClassesEvent(sport: 'tenis'))
      ..add(GetBeachTennisClassesEvent(sport: 'beachTennis'));

    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TennisClassCubit>(
          create: (context) => context.getIt.get<TennisClassCubit>(),
        ),
        BlocProvider<BeachTennisClassCubit>(
          create: (context) => context.getIt.get<BeachTennisClassCubit>(),
        ),
        BlocProvider<ClassificationsBloc>(
          create: (context) => context.getIt.get<ClassificationsBloc>(),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ClassificationsBloc, ClassificationsState>(
            bloc: _classificationsBloc,
            listener: (context, state) {
              if (state is SuccessBeachTennisClassesState) {
                _beachTennisCubit.setAvailableClasses(state.classes);
                if (state.classes.isNotEmpty) {
                  selectedBeachTennisClass = state.classes.first;
                  _classificationsBloc.add(
                    GetBeachTennisClassificationEvent(
                      className: selectedBeachTennisClass,
                      clubId: clubId,
                    ),
                  );
                }
              }
              if (state is ErrorBeachTennisClassesState) {
                _beachTennisCubit.setAvailableClasses([state.error!]);
              }
            },
          ),
          BlocListener<ClassificationsBloc, ClassificationsState>(
            bloc: _classificationsBloc,
            listener: (context, state) {
              if (state is SuccessTennisClassesState) {
                _tennisClassCubit.setAvailableClasses(state.classes);
                if (state.classes.isNotEmpty) {
                  selectedTennisClass = state.classes.first;
                  _classificationsBloc.add(
                    GetTennisRankingEvent(
                      className: selectedTennisClass,
                      clubId: clubId,
                    ),
                  );
                }
              }
              if (state is ErrorTennisClassesState) {
                _tennisClassCubit.setAvailableClasses([state.error!]);
              }
            },
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.classificationsAppBarTitle,
              style: GestClubTypography.body,
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () => context.go(GestClubConstants.pathHome),
            ),
            centerTitle: true,
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(
                  text: AppLocalizations.of(context)!.classificationsTabTenis,
                ),
                Tab(
                  text: AppLocalizations.of(
                    context,
                  )!.classificationsTabBeachTennis,
                ),
              ],
              onTap: _onTabPressed,
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [_buildTennisTab, _buildBeachTennisTab],
          ),
        ),
      ),
    );
  }

  Widget get _buildBeachTennisTab {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(GestClubSizes.sixteen),
          child: BlocBuilder<BeachTennisClassCubit, BeachTennisClassState>(
            bloc: _beachTennisCubit,
            builder: (context, state) {
              return DropdownButtonFormField<String>(
                value: state.selectedClass,
                onChanged: (value) {
                  if (value != null) {
                    _beachTennisCubit.changeClass(value);
                    selectedBeachTennisClass =
                        _beachTennisCubit.state.selectedClass;
                    _classificationsBloc.add(
                      GetBeachTennisClassificationEvent(
                        className: value,
                        clubId: clubId,
                      ),
                    );
                  }
                },
                items: state.availableClasses.map((year) {
                  return DropdownMenuItem(
                    value: year,
                    child: Text(year, style: GestClubTypography.paragraph),
                  );
                }).toList(),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(
                    context,
                  )!.classificationsLabelAno,
                  labelStyle: GestClubTypography.paragraph,
                ),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<ClassificationsBloc, ClassificationsState>(
            bloc: _classificationsBloc,
            builder: (context, state) {
              if (state is LoadingBeachTennisClassificationState) {
                return Column(
                  children: [
                    const GestClubClassificationHeaderShimmer(),
                    Expanded(
                      child: ListView.separated(
                        itemCount: 3,
                        separatorBuilder: (context, index) =>
                            Divider(height: 1),
                        itemBuilder: (_, index) =>
                            GestClubClassificationTileShimmer(),
                      ),
                    ),
                  ],
                );
              }

              if (state is ErrorBeachTennisClassificationState) {
                return Center(
                  child: Text(state.error!, style: GestClubTypography.body),
                );
              }

              if (state is SuccessBeachTennisClassificationState) {
                final players = state.players;
                return _buildRankingTable(
                  context: context,
                  items: players
                      .map(
                        (player) => {
                          'rank': player.rank!,
                          'name': player.name,
                          'points': player.points!,
                        },
                      )
                      .toList(),
                  isRanking: true,
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget get _buildTennisTab {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(GestClubSizes.sixteen),
          child: BlocBuilder<TennisClassCubit, TennisClassState>(
            bloc: _tennisClassCubit,
            builder: (context, state) {
              return DropdownButtonFormField<String>(
                value: state.selectedClass,
                onChanged: (value) {
                  if (value != null) {
                    _tennisClassCubit.changeClass(value);
                    selectedTennisClass = _beachTennisCubit.state.selectedClass;
                    _classificationsBloc.add(
                      GetTennisRankingEvent(className: value, clubId: clubId),
                    );
                  }
                },
                items: state.availableClasses.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c, style: GestClubTypography.paragraph),
                  );
                }).toList(),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(
                    context,
                  )!.classificationsLabelClasse,
                  labelStyle: GestClubTypography.paragraph,
                ),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<ClassificationsBloc, ClassificationsState>(
            bloc: _classificationsBloc,
            builder: (context, state) {
              if (state is LoadingTennisRankingState) {
                return Column(
                  children: [
                    const GestClubClassificationHeaderShimmer(),
                    Expanded(
                      child: ListView.separated(
                        itemCount: 3,
                        separatorBuilder: (context, index) =>
                            Divider(height: 1),
                        itemBuilder: (_, index) =>
                            GestClubClassificationTileShimmer(),
                      ),
                    ),
                  ],
                );
              }

              if (state is ErrorTennisRankingState) {
                return Center(
                  child: Text(state.error!, style: GestClubTypography.body),
                );
              }

              if (state is SuccessTennisRankingState) {
                final players = state.players;
                return _buildRankingTable(
                  context: context,
                  items: players
                      .map(
                        (player) => {
                          'rank': player.rank!,
                          'name': player.name,
                          'points': player.points!,
                        },
                      )
                      .toList(),
                  isRanking: true,
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  void _onTabPressed(int value) {
    switch (value) {
      case 0:
        selectedTennisClass = _tennisClassCubit.state.selectedClass;
        _classificationsBloc.add(
          GetTennisRankingEvent(className: selectedTennisClass, clubId: clubId),
        );
        break;
      case 1:
        selectedBeachTennisClass = _beachTennisCubit.state.selectedClass;
        _classificationsBloc.add(
          GetBeachTennisClassificationEvent(
            className: selectedBeachTennisClass,
            clubId: clubId,
          ),
        );
        break;
    }
  }

  Widget _buildRankingTable({
    required BuildContext context,
    required List<Map<String, dynamic>> items,
    bool showMedal = true,
    bool isRanking = false,
  }) {
    return Column(
      children: [
        const GestClubClassificationHeader(),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => Divider(height: 1),
            itemBuilder: (_, index) => GestClubClassificationTile(
              rank: items[index]['rank'] as int,
              name: items[index]['name'] as String,
              points: items[index]['points'] as int,
              showMedal: showMedal,
              isRanking: isRanking,
            ),
          ),
        ),
      ],
    );
  }
}
