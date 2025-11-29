import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../theme/colors.dart';
import '../../signup/models/user_model.dart';

class ExistingChallanWidget extends StatelessWidget {
  final StudentModel user;
  final VoidCallback onRemove;
  final bool isRemoving;
  final bool canModify;

  const ExistingChallanWidget({
    super.key,
    required this.user,
    required this.onRemove,
    required this.isRemoving,
    required this.canModify,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor().withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Fee Challan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _getStatusColor()),
                ),
                child: Text(
                  user.feeStatus.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Image Preview
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.greyColor.withValues(alpha: 0.3),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child:
                  user.feeImage != null
                      ? Image.memory(
                        base64Decode(user.feeImage!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildErrorState();
                        },
                      )
                      : _buildErrorState(),
            ),
          ),
          const SizedBox(height: 12),

          // File info
          if (user.feeFileName != null) ...[
            Text(
              'File: ${user.feeFileName}',
              style: TextStyle(fontSize: 14, color: AppColors.greyColor),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
          ],

          // Upload date
          if (user.feeUploadDate != null) ...[
            Text(
              'Uploaded: ${DateFormat('MMM dd, yyyy - HH:mm').format(user.feeUploadDate!)}',
              style: TextStyle(fontSize: 12, color: AppColors.greyColor),
            ),
            const SizedBox(height: 12),
          ],

          // Remove button (only if not verified and can modify)
          if (canModify) ...[
            const Divider(),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isRemoving ? null : onRemove,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.errorColor,
                  side: BorderSide(color: AppColors.errorColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon:
                    isRemoving
                        ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.errorColor,
                            ),
                          ),
                        )
                        : const Icon(Icons.delete, size: 20),
                label: Text(
                  isRemoving ? 'Removing...' : 'Remove Challan',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],

          // Verified message
          if (user.isFeeVerified) ...[
            const Divider(),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.successColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified, color: AppColors.successColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your fee challan has been verified and cannot be modified.',
                      style: TextStyle(
                        color: AppColors.successColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (user.feeStatus.toLowerCase()) {
      case 'verified':
        return AppColors.successColor;
      case 'pending verification':
        return AppColors.primaryColor;
      case 'rejected':
        return AppColors.errorColor;
      default:
        return AppColors.greyColor;
    }
  }

  Widget _buildErrorState() {
    return Container(
      color: AppColors.greyColor.withValues(alpha: 0.1),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: AppColors.greyColor, size: 48),
          SizedBox(height: 8),
          Text(
            'Image not available',
            style: TextStyle(color: AppColors.greyColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
