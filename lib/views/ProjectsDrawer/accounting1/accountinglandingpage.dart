// import 'package:flutter/material.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/accounting_records_page.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/accounts_page.dart';

// class AccountingLandingPage extends StatelessWidget {
//   final String organizationId;

//   const AccountingLandingPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgSurface,
//         elevation: 0,
//         surfaceTintColor: Colors.transparent,
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(
//             height: 1,
//             color: AppColors.borderColor.withOpacity(0.15),
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios_new,
//             color: AppColors.textPrimary,
//             size: 18,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(6),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(
//                 Icons.account_balance_wallet,
//                 color: Colors.white,
//                 size: 18,
//               ),
//             ),
//             const SizedBox(width: 10),
//             const Text(
//               'Accounting Department',
//               style: TextStyle(
//                 color: AppColors.textPrimary,
//                                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Manage your Bills, Payments and Accounting records here',
//                 style: TextStyle(
//                   color: AppColors.textSecond,
//                   fontSize: 14,
//                   height: 1.5,
//                 ),
//               ),
//               const SizedBox(height: 28),

//               _AccountingCard(
//                 icon: Icons.description_outlined,
//                 title: 'Billing Section',
//                 description:
//                     'Manage Bills, vendor invoices, and expenses across projects.',
//                 subItems: const [
//                   _SubItem(icon: Icons.receipt_long_outlined, label: 'Bills'),
//                   _SubItem(icon: Icons.sell_outlined, label: 'Invoices'),
//                   _SubItem(icon: Icons.store_outlined, label: 'Vendors'),
//                   _SubItem(icon: Icons.people_outline, label: 'Customers'),
//                 ],
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) =>
//                         AccountingPage(organizationId: organizationId),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               _AccountingCard(
//                 icon: Icons.credit_card_outlined,
//                 title: 'Payment Section',
//                 description:
//                     'Track payment transactions and payment gateway statuses.',
//                 subItems: const [
//                   _SubItem(
//                     icon: Icons.payments_outlined,
//                     label: 'Vendor Payments',
//                   ),
//                   _SubItem(
//                     icon: Icons.account_balance_outlined,
//                     label: 'Transactions',
//                   ),
//                 ],
//                 onTap: null, // coming soon
//                 comingSoon: true,
//               ),
//               const SizedBox(height: 16),

//               _AccountingCard(
//                 icon: Icons.menu_book_outlined,
//                 title: 'Records Section',
//                 description:
//                     'View comprehensive ledgers, balance sheets, and accounting records.',
//                 subItems: const [
//                   _SubItem(icon: Icons.list_alt_outlined, label: 'All Records'),
//                   _SubItem(icon: Icons.summarize_outlined, label: 'Summary'),
//                 ],
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) =>
//                         AccountingRecordsPage(organizationId: organizationId),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _SubItem {
//   final IconData icon;
//   final String label;
//   const _SubItem({required this.icon, required this.label});
// }

// class _AccountingCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String description;
//   final List<_SubItem> subItems;
//   final VoidCallback? onTap;
//   final bool comingSoon;

//   const _AccountingCard({
//     required this.icon,
//     required this.title,
//     required this.description,
//     required this.subItems,
//     required this.onTap,
//     this.comingSoon = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: comingSoon
//               ? AppColors.borderColor.withOpacity(0.15)
//               : AppColors.bgItem,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(comingSoon ? 0.02 : 0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 52,
//                 height: 52,
//                 decoration: BoxDecoration(
//                   color: comingSoon
//                       ? AppColors.bgItem.withOpacity(0.5)
//                       : AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Icon(
//                   icon,
//                   color: comingSoon
//                       ? AppColors.textMuted
//                       : AppColors.accentBlue,
//                   size: 26,
//                 ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             title,
//                             style: TextStyle(
//                               color: comingSoon
//                                   ? AppColors.textMuted
//                                   : AppColors.textPrimary,
//                               fontSize: 17,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                         if (comingSoon)
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 3,
//                             ),
//                             decoration: BoxDecoration(
//                               color: AppColors.bgItem,
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(
//                                 color: AppColors.borderColor.withOpacity(0.3),
//                               ),
//                             ),
//                             child: const Text(
//                               'Soon',
//                               style: TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textMuted,
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       description,
//                       style: TextStyle(
//                         color: comingSoon
//                             ? AppColors.textMuted
//                             : AppColors.textSecond,
//                         fontSize: 12,
//                         height: 1.4,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),

//           // Sub items chips
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: subItems
//                 .map(
//                   (s) => Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: comingSoon
//                           ? AppColors.bgItem.withOpacity(0.5)
//                           : AppColors.accentBlue.withOpacity(0.07),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: comingSoon
//                             ? AppColors.borderColor.withOpacity(0.15)
//                             : AppColors.accentBlue.withOpacity(0.2),
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           s.icon,
//                           size: 12,
//                           color: comingSoon
//                               ? AppColors.textMuted
//                               : AppColors.accentBlue,
//                         ),
//                         const SizedBox(width: 5),
//                         Text(
//                           s.label,
//                           style: TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: comingSoon
//                                 ? AppColors.textMuted
//                                 : AppColors.accentBlue,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//                 .toList(),
//           ),
//           const SizedBox(height: 20),

//           // Button
//           comingSoon
//               ? Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 12,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.bgItem,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: const [
//                       Icon(
//                         Icons.lock_outline,
//                         size: 14,
//                         color: AppColors.textMuted,
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         'COMING SOON',
//                         style: TextStyle(
//                           color: AppColors.textMuted,
//                           fontSize: 12,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 1.2,
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               : GestureDetector(
//                   onTap: onTap,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 20,
//                       vertical: 12,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(10),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppColors.accentBlue.withOpacity(0.3),
//                           blurRadius: 8,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: const [
//                         Text(
//                           'EXPLORE MODULE',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             letterSpacing: 1.2,
//                           ),
//                         ),
//                         SizedBox(width: 8),
//                         Icon(
//                           Icons.arrow_forward,
//                           color: Colors.white,
//                           size: 16,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/accounting_records_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/accounts_page.dart';

class AccountingLandingPage extends StatelessWidget {
  final String organizationId;

  const AccountingLandingPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: AppColors.bgSurface,
        elevation: 0,
        titleSpacing: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),

          child: Container(
            height: 1,
            color: AppColors.borderColor.withOpacity(0.15),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            // FIX: Expanded prevents the text from overflowing the AppBar
            Expanded(
              child: Text(
                'Accounting Department',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                  fontSize: responsive.getFontSize(17),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manage your Bills, Payments and Accounting records here',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: 13, // uniform: body text
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              _AccountingCard(
                icon: Icons.description_outlined,
                title: 'Billing Section',
                description:
                    'Manage Bills, vendor invoices, and expenses across projects.',
                subItems: const [
                  _SubItem(icon: Icons.receipt_long_outlined, label: 'Bills'),
                  _SubItem(icon: Icons.sell_outlined, label: 'Invoices'),
                  _SubItem(icon: Icons.store_outlined, label: 'Vendors'),
                  _SubItem(icon: Icons.people_outline, label: 'Customers'),
                ],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AccountingPage(organizationId: organizationId),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _AccountingCard(
                icon: Icons.credit_card_outlined,
                title: 'Payment Section',
                description:
                    'Track payment transactions and payment gateway statuses.',
                subItems: const [
                  _SubItem(
                    icon: Icons.payments_outlined,
                    label: 'Vendor Payments',
                  ),
                  _SubItem(
                    icon: Icons.account_balance_outlined,
                    label: 'Transactions',
                  ),
                ],
                onTap: null,
                comingSoon: true,
              ),
              const SizedBox(height: 16),

              _AccountingCard(
                icon: Icons.menu_book_outlined,
                title: 'Records Section',
                description:
                    'View comprehensive ledgers, balance sheets, and accounting records.',
                subItems: const [
                  _SubItem(icon: Icons.list_alt_outlined, label: 'All Records'),
                  _SubItem(icon: Icons.summarize_outlined, label: 'Summary'),
                ],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AccountingRecordsPage(organizationId: organizationId),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubItem {
  final IconData icon;
  final String label;
  const _SubItem({required this.icon, required this.label});
}

class _AccountingCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<_SubItem> subItems;
  final VoidCallback? onTap;
  final bool comingSoon;

  const _AccountingCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.subItems,
    required this.onTap,
    this.comingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: comingSoon
              ? AppColors.borderColor.withOpacity(0.15)
              : AppColors.bgItem,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(comingSoon ? 0.02 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row: icon + title + description ──────────────────────
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: comingSoon
                      ? AppColors.bgItem.withOpacity(0.5)
                      : AppColors.bgItem,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: comingSoon
                      ? AppColors.textMuted
                      : AppColors.accentBlue,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: comingSoon
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                              fontSize: 14, // uniform: card title scale
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (comingSoon)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bgItem,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.borderColor.withOpacity(0.3),
                              ),
                            ),
                            child: const Text(
                              'Soon',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11, // uniform: badge/chip scale
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: comingSoon
                            ? AppColors.textMuted
                            : AppColors.textSecond,
                        fontSize: 12, // uniform: secondary/muted text
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Sub-item chips ───────────────────────────────────────────────
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: subItems
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: comingSoon
                          ? AppColors.bgItem.withOpacity(0.5)
                          : AppColors.accentBlue.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: comingSoon
                            ? AppColors.borderColor.withOpacity(0.15)
                            : AppColors.accentBlue.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          s.icon,
                          size: 12,
                          color: comingSoon
                              ? AppColors.textMuted
                              : AppColors.accentBlue,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          s.label,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12, // uniform: chip label scale
                            fontWeight: FontWeight.w500,
                            color: comingSoon
                                ? AppColors.textMuted
                                : AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),

          // ── Action button ────────────────────────────────────────────────
          comingSoon
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'COMING SOON',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textMuted,
                          fontSize: 12, // uniform: label text
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                )
              : GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'EXPLORE MODULE',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 13, // uniform: button text
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
