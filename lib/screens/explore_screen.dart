import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/token_provider.dart';
import '../models/token.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final tokenProvider = context.read<TokenProvider>();
    tokenProvider.loadInitialTokens();

    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !tokenProvider.isLoading &&
          tokenProvider.hasMore) {
        tokenProvider.loadMoreTokens();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TokenProvider>(
      builder: (context, provider, child) {
        if (provider.tokens.isEmpty && provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          controller: _scrollController,
          itemCount: provider.tokens.length + (provider.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == provider.tokens.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final Token token = provider.tokens[index];
            return ListTile(
              title: Text(token.name),
              subtitle: Text(token.symbol),
              trailing: Text(
                token.priceUsd != null
                    ? '\$${token.priceUsd!.toStringAsFixed(4)}'
                    : 'N/A',
              ),
            );
          },
        );
      },
    );
  }
}
