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
  late SportsCubit _sportsCubit;
  late ClassificationsBloc _classificationsBloc;

  late String clubId;

  @override
  void initState() {
    _tennisClassCubit = context.getIt.get<TennisClassCubit>();
    _beachTennisCubit = context.getIt.get<BeachTennisClassCubit>();

    clubId = widget.user.clubId ?? '';

    _sportsCubit = context.getIt.get<SportsCubit>();

    _classificationsBloc = context.getIt.get<ClassificationsBloc>()
      ..add(GetSportsByClubIdEvent(clubId: widget.user.clubId ?? ''));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SportsCubit>(
          create: (context) => context.getIt.get<SportsCubit>(),
        ),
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
              if (state is SuccessSportsByClubIdState) {
                _sportsCubit.setSports(state.sports);

                if (_sportsCubit.state.isNotEmpty) {
                  for (var sport in state.sports) {
                    if (sport.category == 'tenis') {
                      _classificationsBloc.add(
                        GetTennisClassesEvent(sportId: sport.id ?? ''),
                      );
                    } else {
                      _classificationsBloc.add(
                        GetBeachTennisClassesEvent(sportId: sport.id ?? ''),
                      );
                    }
                  }
                }
              }

              if (state is SuccessTennisClassesState) {
                _tennisClassCubit.setAvailableClasses(state.classes);
                if (state.classes.isNotEmpty) {
                  final firstClass = state.classes.first;
                  _tennisClassCubit.changeClass(firstClass);

                  _classificationsBloc.add(
                    GetTennisRankingEvent(
                      classId: firstClass.id ?? '',
                      clubId: clubId,
                    ),
                  );
                }
              }

              if (state is ErrorTennisClassesState) {
                _tennisClassCubit.setAvailableClasses([
                  ClassEntity(
                    id: '',
                    name: state.error ?? 'Erro',
                    sportId: '',
                    clubId: '',
                  ),
                ]);
              }

              if (state is SuccessBeachTennisClassesState) {
                _beachTennisCubit.setAvailableClasses(state.classes);
                if (state.classes.isNotEmpty) {
                  final firstClass = state.classes.first;
                  _beachTennisCubit.changeClass(firstClass);

                  _classificationsBloc.add(
                    GetBeachTennisClassificationEvent(
                      classId: firstClass.id ?? '',
                      clubId: clubId,
                    ),
                  );
                }
              }

              if (state is ErrorBeachTennisClassesState) {
                _beachTennisCubit.setAvailableClasses([
                  ClassEntity(
                    id: '',
                    name: state.error ?? 'Erro',
                    sportId: '',
                    clubId: '',
                  ),
                ]);
              }
            },
          ),
        ],
        child: BlocBuilder<SportsCubit, List<SportEntity>>(
          bloc: _sportsCubit,
          builder: (context, sports) {
            final orderedSports = [...sports];
            orderedSports.sort((a, b) {
              if (a.category == 'tenis') return -1;
              if (b.category == 'tenis') return 1;
              return a.category.compareTo(b.category);
            });

            return DefaultTabController(
              length: orderedSports.length,
              child: Scaffold(
                appBar: AppBar(
                  title: Text(
                    AppLocalizations.of(context)!.classificationsAppBarTitle,
                    style: GestClubTypography.body,
                  ),
                  centerTitle: true,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go(GestClubConstants.pathHome),
                  ),
                  bottom: sports.isEmpty
                      ? null
                      : TabBar(
                          tabs: orderedSports.map((s) {
                            if (s.category == 'tenis') {
                              return Tab(
                                text: AppLocalizations.of(
                                  context,
                                )!
                                    .classificationsTabTenis,
                              );
                            } else {
                              return Tab(
                                text: AppLocalizations.of(
                                  context,
                                )!
                                    .classificationsTabBeachTennis,
                              );
                            }
                          }).toList(),
                          onTap: _onTabPressed,
                        ),
                ),
                body: sports.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(
                            context,
                          )!
                              .classificationsSportEmptyMessage,
                          style: GestClubTypography.body,
                        ),
                      )
                    : TabBarView(
                        children: orderedSports.map((s) {
                          if (s.category == 'tenis') {
                            return _buildTennisTab;
                          } else {
                            return _buildBeachTennisTab;
                          }
                        }).toList(),
                      ),
              ),
            );
          },
        ),
      ),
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
              return DropdownButtonFormField<ClassEntity>(
                value: state.selectedClass,
                onChanged: (value) {
                  if (value != null) {
                    _tennisClassCubit.changeClass(value);
                    _classificationsBloc.add(
                      GetTennisRankingEvent(
                        classId: value.id ?? '',
                        clubId: clubId,
                      ),
                    );
                  }
                },
                items: state.availableClasses.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(
                      c.name,
                      style: GestClubTypography.body.copyWith(
                        fontWeight: GestClubFontWeights.normal,
                      ),
                    ),
                  );
                }).toList(),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(
                    context,
                  )!
                      .classificationsLabelClasse,
                  labelStyle: GestClubTypography.paragraph,
                ),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<ClassificationsBloc, ClassificationsState>(
            bloc: _classificationsBloc,
            buildWhen: (previous, current) {
              // Reconstrói apenas quando for um estado relacionado ao ranking de Tênis
              return current is LoadingTennisRankingState ||
                  current is ErrorTennisRankingState ||
                  current is SuccessTennisRankingState;
            },
            builder: (context, state) {
              if (state is LoadingTennisRankingState) {
                return Column(
                  children: [
                    const GestClubClassificationHeaderShimmer(),
                    Expanded(
                      child: ListView.separated(
                        itemCount: 3,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (_, index) =>
                            const GestClubClassificationTileShimmer(),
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
                return _buildRankingTable(
                  context: context,
                  players: state.players,
                  isRanking: true,
                );
              }

              return SizedBox.shrink();
            },
          ),
        ),
      ],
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
              return DropdownButtonFormField<ClassEntity>(
                value: state.selectedClass,
                onChanged: (value) {
                  if (value != null) {
                    _beachTennisCubit.changeClass(value);
                    _classificationsBloc.add(
                      GetBeachTennisClassificationEvent(
                        classId: value.id ?? '',
                        clubId: clubId,
                      ),
                    );
                  }
                },
                items: state.availableClasses.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(
                      c.name,
                      style: GestClubTypography.body.copyWith(
                        fontWeight: GestClubFontWeights.normal,
                      ),
                    ),
                  );
                }).toList(),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(
                    context,
                  )!
                      .classificationsLabelClasse,
                  labelStyle: GestClubTypography.paragraph,
                ),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<ClassificationsBloc, ClassificationsState>(
            bloc: _classificationsBloc,
            buildWhen: (previous, current) {
              return current is LoadingBeachTennisClassificationState ||
                  current is ErrorBeachTennisClassificationState ||
                  current is SuccessBeachTennisClassificationState;
            },
            builder: (context, state) {
              if (state is LoadingBeachTennisClassificationState) {
                return Column(
                  children: [
                    const GestClubClassificationHeaderShimmer(),
                    Expanded(
                      child: ListView.separated(
                        itemCount: 3,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (_, index) =>
                            const GestClubClassificationTileShimmer(),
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
                  players: players,
                  isRanking: true,
                );
              }

              return SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  void _onTabPressed(int value) {
    switch (value) {
      case 0:
        if (_tennisClassCubit.state.selectedClass != null) {
          _classificationsBloc.add(
            GetTennisRankingEvent(
              classId: _tennisClassCubit.state.selectedClass?.id ?? '',
              clubId: clubId,
            ),
          );
        }
        break;
      case 1:
        if (_beachTennisCubit.state.selectedClass != null) {
          _classificationsBloc.add(
            GetBeachTennisClassificationEvent(
              classId: _beachTennisCubit.state.selectedClass?.id ?? '',
              clubId: clubId,
            ),
          );
        }
        break;
    }
  }

  Widget _buildRankingTable({
    required BuildContext context,
    required List<PlayerEntity> players,
    bool showMedal = true,
    bool isRanking = false,
  }) {
    return Column(
      children: [
        const GestClubClassificationHeader(),
        Expanded(
          child: ListView.separated(
            itemCount: players.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final player = players[index];
              return GestClubClassificationTile(
                rank: player.rank ?? 0,
                name: player.name,
                points: player.points ?? 0,
                showMedal: showMedal,
                isRanking: isRanking,
              );
            },
          ),
        ),
      ],
    );
  }
}
