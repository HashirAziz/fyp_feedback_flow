import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controller/view_feedback_controller.dart';
import 'widget/empty_feedback_widget.dart';
import 'widget/feedback_card_widget.dart';

class ViewFeedbackScreen extends StatefulWidget {
  final String currentUserId;

  const ViewFeedbackScreen({super.key, required this.currentUserId});

  @override
  State<ViewFeedbackScreen> createState() => _ViewFeedbackScreenState();
}

class _ViewFeedbackScreenState extends State<ViewFeedbackScreen> {
  final ViewFeedbackController controller = Get.find<ViewFeedbackController>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Load initial data
    controller.loadInitialFeedbacks(widget.currentUserId);

    // Add scroll listener for infinite scroll
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      // When user reaches bottom, load more data
      if (controller.hasMoreData && !controller.isLoadingMore) {
        controller.loadMoreFeedbacks(widget.currentUserId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Feedback'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isLoading && controller.feedbacks.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.feedbacks.isEmpty) {
        return _buildErrorWidget();
      }

      if (controller.feedbacks.isEmpty) {
        return const EmptyFeedbackWidget();
      }

      return _buildFeedbackList();
    });
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            controller.error,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed:
                () => controller.loadInitialFeedbacks(widget.currentUserId),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackList() {
    return RefreshIndicator(
      onRefresh: () async {
        await controller.refreshFeedbacks(widget.currentUserId);
      },
      child: Column(
        children: [
          // Feedback count
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Feedback: ${controller.feedbacks.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                if (controller.hasMoreData)
                  Text(
                    'Loading ${controller.feedbacks.length}+',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ),

          // Feedback list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount:
                  controller.feedbacks.length + 1, // +1 for loading indicator
              itemBuilder: (context, index) {
                if (index == controller.feedbacks.length) {
                  // Loading more indicator
                  return _buildLoadMoreWidget();
                }

                final feedback = controller.feedbacks[index];
                return FeedbackCard(
                  feedback: feedback,
                  onDelete: () => controller.showDeleteDialog(feedback),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreWidget() {
    if (!controller.hasMoreData) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: Text(
            'No more feedbacks to load',
            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ),
      );
    }

    if (controller.isLoadingMore) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 8),
              Text('Loading more feedbacks...'),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ElevatedButton(
          onPressed: () {
            controller.loadMoreFeedbacks(widget.currentUserId);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text('Load More', style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }
}
