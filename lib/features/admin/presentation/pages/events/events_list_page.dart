import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class EventsListPage extends StatefulWidget {
  final ClubEntity club;

  const EventsListPage({super.key, required this.club});

  @override
  State<EventsListPage> createState() => _EventsListPageState();
}

class _EventsListPageState extends State<EventsListPage> {
  late EventsBloc _eventsBloc;

  @override
  void initState() {
    super.initState();
    _eventsBloc = context.getIt.get<EventsBloc>()
      ..add(GetEvents(clubId: widget.club.id!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.adminGerenciarEventoTitle,
          style: GestClubTypography.body,
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<EventsBloc, EventsState>(
        bloc: _eventsBloc,
        builder: (context, state) {
          if (state is LoadingEventsState) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: GestClubSizes.sixteen,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: const [
                    GestClubListTileShimmer(showLeading: true),
                    SizedBox(height: GestClubSizes.eight),
                    GestClubListTileShimmer(showLeading: true),
                    SizedBox(height: GestClubSizes.eight),
                    GestClubListTileShimmer(showLeading: true),
                  ],
                ),
              ),
            );
          }

          if (state is ErrorEventsState) {
            return Center(
              child: Text(state.error!, style: GestClubTypography.body),
            );
          }

          if (state is SuccessEventsState) {
            final events = state.events;

            return ListView.separated(
              itemCount: events.length,
              padding: const EdgeInsets.symmetric(
                vertical: GestClubSizes.sixteen,
              ),
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final event = events[index];
                return GestClubListTile(
                  title: Text(event.title, style: GestClubTypography.paragraph),
                  leading: event.image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(
                            GestClubSizes.twentyFour,
                          ),
                          child: Image.network(
                            event.image!,
                            width: GestClubSizes.fortyEight,
                            height: GestClubSizes.fortyEight,
                            fit: BoxFit.cover,
                          ),
                        )
                      : null,
                  subtitle: event.date != null
                      ? Text(
                          event.date!.formatDate(),
                          style: GestClubTypography.body,
                        )
                      : null,
                  onTap: () {
                    context
                        .pushNamed(
                          GestClubConstants.adminEditEvent,
                          extra: {'event': event, 'club': widget.club},
                        )
                        .then((_) {
                          // Recarrega lista após edição
                          _eventsBloc.add(GetEvents(clubId: widget.club.id!));
                        });
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
