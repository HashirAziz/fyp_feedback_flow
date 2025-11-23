import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/scan_result_model.dart';

class ScanResultDialog extends StatelessWidget {
  final ScanResultModel result;
  final VoidCallback onScanNext;

  const ScanResultDialog({
    super.key,
    required this.result,
    required this.onScanNext,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Section
            _buildHeaderSection(),
            // Content Section
            Expanded(
              child: SingleChildScrollView(child: _buildContentSection()),
            ),
            // Action Button
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    Color headerColor;
    IconData headerIcon;
    String headerTitle;
    String headerSubtitle;

    if (result.isDuplicate) {
      headerColor = Colors.orange;
      headerIcon = Icons.warning;
      headerTitle = 'DUPLICATE SCAN';
      headerSubtitle = 'Already Scanned Today';
    } else if (result.isValid) {
      headerColor = Colors.green;
      headerIcon = Icons.check_circle;
      headerTitle = 'VALID QR CODE';
      headerSubtitle = 'Scan Successful';
    } else {
      headerColor = Colors.red;
      headerIcon = Icons.error;
      headerTitle = 'INVALID QR CODE';
      headerSubtitle = 'Scan Failed';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: headerColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Icon with background
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(headerIcon, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 12),
          Text(
            headerTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            headerSubtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
            ),
          ),
          // Session info
          if (result.scanType.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${result.scanType.toUpperCase()} SESSION',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContentSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Student Profile Card
          _buildStudentProfileCard(),
          const SizedBox(height: 16),
          // Validation Status Card
          _buildValidationCard(),
          const SizedBox(height: 16),
          // Scan Details
          _buildScanDetails(),
        ],
      ),
    );
  }

  Widget _buildStudentProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          // Profile Row
          Row(
            children: [
              // Profile Avatar
              _buildProfileAvatar(),
              const SizedBox(width: 16),
              // Student Info
              Expanded(child: _buildStudentInfo()),
            ],
          ),
          const SizedBox(height: 16),
          // Details Grid
          _buildDetailsGrid(),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Stack(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.blue.withValues(alpha: 0.3),
              width: 2,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade100, Colors.lightBlue.shade100],
            ),
          ),
          child:
              result.student.profilePicture != null &&
                      result.student.profilePicture!.isNotEmpty
                  ? ClipOval(
                    child: Image.memory(
                      base64.decode(result.student.profilePicture!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultAvatar();
                      },
                    ),
                  )
                  : _buildDefaultAvatar(),
        ),
        // Status Indicator
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: result.isValid ? Colors.green : Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Center(
      child: Icon(
        Icons.person,
        size: 30,
        color: Colors.blue.withValues(alpha: 0.6),
      ),
    );
  }

  Widget _buildStudentInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          result.student.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            result.student.systemId,
            style: TextStyle(
              color: Colors.blue.shade700,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.school, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${result.student.department} • ${result.student.semester}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailsGrid() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildDetailItem(
              icon: Icons.access_time,
              label: 'Shift',
              value: result.student.shift,
            ),
          ),
          Container(width: 1, height: 30, color: Colors.grey[200]),
          Expanded(
            child: _buildDetailItem(
              icon: Icons.directions_bus,
              label: 'Bus Route',
              value: result.student.busNumber,
            ),
          ),
          Container(width: 1, height: 30, color: Colors.grey[200]),
          Expanded(
            child: _buildDetailItem(
              icon: Icons.payment,
              label: 'Fee Status',
              value: result.student.feeStatus,
              valueColor:
                  result.student.feeStatus.toLowerCase() == 'paid'
                      ? Colors.green
                      : Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 2,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : 'N/A',
          style: TextStyle(
            color: valueColor ?? Colors.black87,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildValidationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            result.isValid
                ? Colors.green.withValues(alpha: 0.05)
                : Colors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              result.isValid
                  ? Colors.green.withValues(alpha: 0.3)
                  : Colors.red.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: result.isValid ? Colors.green : Colors.red,
              shape: BoxShape.circle,
            ),
            child: Icon(
              result.isValid ? Icons.check : Icons.close,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.isValid
                      ? 'Validation Successful'
                      : 'Validation Failed',
                  style: TextStyle(
                    color: result.isValid ? Colors.green : Colors.red,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  result.message,
                  style: TextStyle(
                    color:
                        result.isValid
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildScanDetailItem(
            icon: Icons.qr_code_scanner,
            label: 'Scan Time',
            value: _formatTime(result.scannedAt),
          ),
          _buildScanDetailItem(
            icon: Icons.calendar_today,
            label: 'Date',
            value: _formatDate(result.scannedAt),
          ),
        ],
      ),
    );
  }

  Widget _buildScanDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 10),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: onScanNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner, size: 20),
            SizedBox(width: 8),
            Text(
              'SCAN NEXT QR CODE',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
