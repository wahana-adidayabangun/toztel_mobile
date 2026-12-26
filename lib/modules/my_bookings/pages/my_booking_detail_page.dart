import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../models/my_booking_model.dart';

class MyBookingDetailPage extends StatelessWidget {
  final MyBooking booking;

  const MyBookingDetailPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.white : AppColors.ink;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.dark : AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Detail Pemesanan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              if (booking.payoutHold) ...[
                const SizedBox(height: 12),
                _buildPayoutHoldBanner(),
              ],
              if (booking.isCancelled) ...[
                const SizedBox(height: 12),
                _buildCancellationCard(isDark),
              ],
              const SizedBox(height: 12),
              _buildSection(
                icon: Icons.calendar_month_rounded,
                title: 'Tanggal & Durasi',
                isDark: isDark,
                children: [
                  _InfoRow(
                    icon: Icons.login_rounded,
                    label: 'Check-in',
                    value: _formatDateTime(booking.checkIn),
                  ),
                  _InfoRow(
                    icon: Icons.logout_rounded,
                    label: 'Check-out',
                    value: _formatDateTime(booking.checkOut),
                  ),
                  _InfoRow(
                    icon: Icons.checklist_rounded,
                    label: 'Status Check-in',
                    value: booking.checkInStatusLabel,
                  ),
                  if (booking.nights > 0)
                    _InfoRow(
                      icon: Icons.nightlife_rounded,
                      label: 'Durasi',
                      value: '${booking.nights} malam',
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _buildSection(
                icon: Icons.person_outline_rounded,
                title: 'Tamu',
                isDark: isDark,
                children: [
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Nama',
                    value: booking.guestDisplay,
                  ),
                  _InfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: booking.guestEmail.isEmpty
                        ? '-'
                        : booking.guestEmail,
                  ),
                  _InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Telepon',
                    value: booking.guestPhone.isEmpty
                        ? '-'
                        : booking.guestPhone,
                  ),
                  if (booking.guestIdCardNumber != null &&
                      booking.guestIdCardNumber!.isNotEmpty)
                    _InfoRow(
                      icon: Icons.credit_card_outlined,
                      label: 'KTP',
                      value: booking.guestIdCardNumber!,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _buildSection(
                icon: Icons.bed_rounded,
                title: 'Akomodasi',
                isDark: isDark,
                children: [
                  _InfoRow(
                    icon: Icons.meeting_room_rounded,
                    label: 'Tipe / Paket',
                    value: booking.accommodationLabel,
                  ),
                  if (booking.roomsCount != null)
                    _InfoRow(
                      icon: Icons.checkroom_rounded,
                      label: 'Jumlah Kamar',
                      value: '${booking.roomsCount}',
                    ),
                  if (booking.unitsCount != null)
                    _InfoRow(
                      icon: Icons.chair_rounded,
                      label: 'Jumlah Unit',
                      value: '${booking.unitsCount}',
                    ),
                  _InfoRow(
                    icon: Icons.account_balance_rounded,
                    label: 'Mode Booking',
                    value: booking.bookingModeLabel,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildSection(
                icon: Icons.payment_rounded,
                title: 'Pembayaran',
                isDark: isDark,
                children: booking.payments.isEmpty
                    ? [
                        Text(
                          'Belum ada data pembayaran.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ]
                    : [
                        for (final payment in booking.payments)
                          _PaymentTile(payment: payment),
                      ],
              ),
              const SizedBox(height: 12),
              _buildSection(
                icon: Icons.receipt_long_rounded,
                title: 'Rincian Harga',
                isDark: isDark,
                children: [
                  _PriceLine(
                    label: 'Harga dasar',
                    value: formatIdr(booking.basePrice.toDouble()),
                  ),
                  if (booking.discountAmount > 0)
                    _PriceLine(
                      label: 'Diskon',
                      value: '-${formatIdr(booking.discountAmount.toDouble())}',
                      color: AppColors.success,
                    ),
                  if (booking.serviceFeeAmount > 0)
                    _PriceLine(
                      label: 'Biaya layanan',
                      value: formatIdr(booking.serviceFeeAmount.toDouble()),
                    ),
                  if (booking.totalTax > 0)
                    _PriceLine(
                      label: 'Pajak',
                      value: formatIdr(booking.totalTax.toDouble()),
                    ),
                  if (booking.promoCode != null &&
                      booking.promoCode!.isNotEmpty)
                    _PriceLine(label: 'Kode promo', value: booking.promoCode!),
                  const Divider(height: 20),
                  _PriceLine(
                    label: 'Total',
                    value: formatIdr(booking.totalPrice.toDouble()),
                    isTotal: true,
                  ),
                ],
              ),
              if (booking.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildSection(
                  icon: Icons.note_outlined,
                  title: 'Catatan',
                  isDark: isDark,
                  children: [
                    Text(
                      booking.notes,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: isDark ? AppColors.white : AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _buildSection(
                icon: Icons.info_outline_rounded,
                title: 'Info Booking',
                isDark: isDark,
                children: [
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Dibuat',
                    value: _formatDateTime(booking.createdAt),
                  ),
                  _InfoRow(
                    icon: Icons.update_rounded,
                    label: 'Diperbarui',
                    value: _formatDateTime(booking.updatedAt),
                  ),
                  _InfoRow(
                    icon: Icons.source_rounded,
                    label: 'Sumber',
                    value: _formatSource(booking.source),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detail Pemesanan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.bookingCode,
                      style: AppTheme.mono(
                        fontSize: 18,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  booking.statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.branch.name.isEmpty
                          ? 'Branch'
                          : booking.branch.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (booking.branch.city != null &&
                        booking.branch.city!.isNotEmpty)
                      Text(
                        booking.branch.city!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeaderBadge(
                icon: Icons.hotel_rounded,
                label: booking.bookingTypeLabel,
              ),
              _HeaderBadge(
                icon: Icons.lock_outline_rounded,
                label: booking.bookingModeLabel,
              ),
              _HeaderBadge(
                icon: Icons.login_rounded,
                label: 'Check-in: ${booking.checkInStatusLabel}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutHoldBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lock_clock_rounded,
            size: 20,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pembayaran ditahan'
              '${booking.payoutHoldReason != null && booking.payoutHoldReason!.isNotEmpty ? ': ${booking.payoutHoldReason}' : ''}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.warning,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancellationCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cancel_outlined,
                size: 20,
                color: AppColors.danger,
              ),
              const SizedBox(width: 8),
              Text(
                'Pemesanan Dibatalkan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (booking.cancelledAt != null)
            _DetailLine(
              label: 'Dibatalkan',
              value: _formatDateTime(booking.cancelledAt),
              isDark: isDark,
            ),
          if (booking.cancellationReason != null &&
              booking.cancellationReason!.isNotEmpty)
            _DetailLine(
              label: 'Alasan',
              value: booking.cancellationReason!,
              isDark: isDark,
            ),
          if (booking.cancellationSource != null &&
              booking.cancellationSource!.isNotEmpty)
            _DetailLine(
              label: 'Sumber',
              value: _formatSource(booking.cancellationSource!),
              isDark: isDark,
            ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
    required bool isDark,
  }) {
    final surface = isDark ? AppColors.cardDark : AppColors.surface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.white : AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  String _formatDateTime(DateTime? date) {
    if (date == null) return '-';
    return formatDateTime(date);
  }

  String _formatSource(String source) {
    final value = source.toLowerCase();
    return switch (value) {
      'online' => 'Online',
      'admin' => 'Admin',
      'mobile' => 'Mobile',
      _ => source.isEmpty ? '-' : source,
    };
  }
}

class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeaderBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.white : AppColors.ink,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _DetailLine({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final Payment payment;

  const _PaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.dark : AppColors.background;
    final textColor = isDark ? AppColors.white : AppColors.ink;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.methodLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      payment.paidAtLabel,
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: payment.statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  payment.statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: payment.statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                formatIdr(payment.amount.toDouble()),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              if (payment.transferInfo != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    payment.transferInfo!,
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ],
          ),
          if (payment.paymentUrl != null &&
              payment.paymentUrl!.isNotEmpty &&
              !payment.isPaid) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _openPaymentUrl(context, payment.paymentUrl!),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Buka Pembayaran'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openPaymentUrl(BuildContext context, String url) async {
    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak bisa membuka pembayaran.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak bisa membuka pembayaran.')),
        );
      }
    }
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool isTotal;

  const _PriceLine({
    required this.label,
    required this.value,
    this.color,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 14 : 13,
                fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
                color: isTotal
                    ? (isDark ? AppColors.white : AppColors.ink)
                    : AppColors.muted,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
              color: isTotal
                  ? AppColors.primary
                  : (color ?? (isDark ? AppColors.white : AppColors.ink)),
            ),
          ),
        ],
      ),
    );
  }
}
