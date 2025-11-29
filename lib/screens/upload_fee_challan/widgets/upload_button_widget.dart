import 'package:flutter/material.dart';

import '../../../theme/colors.dart';

class UploadButtonWidget extends StatelessWidget {
  final bool isUploading;
  final bool hasImage;
  final VoidCallback onUpload;
  final String uploadStatus;

  const UploadButtonWidget({
    super.key,
    required this.isUploading,
    required this.hasImage,
    required this.onUpload,
    required this.uploadStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: hasImage && !isUploading ? onUpload : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                disabledBackgroundColor: AppColors.greyColor.withValues(
                  alpha: 0.3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child:
                  isUploading
                      ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Uploading...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                      : const Text(
                        'Upload Fee Challan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
            ),
          ),
          if (uploadStatus.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              uploadStatus,
              style: TextStyle(
                color:
                    uploadStatus.contains('failed')
                        ? AppColors.errorColor
                        : AppColors.successColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
