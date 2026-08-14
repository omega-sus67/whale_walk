import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/state/app_state.dart';
import '../../../core/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChallengesPage extends ConsumerStatefulWidget {
  const ChallengesPage({super.key});

  @override
  ConsumerState<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends ConsumerState<ChallengesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: Column(
          children: [
            _buildHeader(context),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _AllianceTab(),
                  _TasksTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF101010).withOpacity(0.8),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => mainScaffoldKey.currentState?.openDrawer(),
                child: const Icon(Icons.sort_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                "CHALLENGES",
                style: GoogleFonts.lexend(
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 10, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF00D09C),
        ),
        labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
        unselectedLabelColor: Colors.white54,
        labelColor: Colors.black,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: "ALLIANCES"),
          Tab(text: "TASKS"),
        ],
      ),
    );
  }
}

class _AllianceTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenges = ref.watch(challengesProvider);
    if (challenges.isEmpty) {
      return const _EmptyState(icon: Icons.flag_rounded, text: "No alliances yet.");
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: challenges.length,
      itemBuilder: (context, index) {
        final bet = challenges[index];
        Color color = Colors.orangeAccent;
        if (bet.accentColor == 'blue') color = Colors.blueAccent;
        if (bet.accentColor == 'red') color = Colors.redAccent;
        if (bet.accentColor == 'green') color = Colors.greenAccent;

        final total = bet.yesPool + bet.noPool;
        final progressYes = total == 0 ? 0.5 : bet.yesPool / total;
        final progressNo = total == 0 ? 0.5 : bet.noPool / total;

        return _buildAllianceCard(
          context: context,
          ref: ref,
          bet: bet,
          progressA: progressYes,
          progressB: progressNo,
          accentColor: color,
        );
      },
    );
  }

  Widget _buildAllianceCard({
    required BuildContext context,
    required WidgetRef ref,
    required Challenge bet,
    required double progressA,
    required double progressB,
    required Color accentColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color.alphaBlend(accentColor.withOpacity(0.03), const Color(0xFF1E1E1E).withOpacity(0.8)),
              gradient: RadialGradient(
                center: Alignment.bottomRight,
                radius: 2.5,
                colors: [accentColor.withOpacity(0.30), Colors.transparent],
                stops: const [0.0, 1.0],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(bet.title, style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accentColor.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer_outlined, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(bet.timeLeft, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(bet.description, style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                const SizedBox(height: 24),
                
                _buildProgressRow("YES", progressA, accentColor),
                const SizedBox(height: 16),
                _buildProgressRow("NO", progressB, Colors.white70),
  
                const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider(color: Colors.white10)),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _iconLabel(Icons.people_alt_rounded, Colors.grey, "${bet.participants} Joining"),
                    _iconLabel(Icons.emoji_events_rounded, Colors.amber, bet.pool),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor.withOpacity(0.2),
                      foregroundColor: accentColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    onPressed: bet.timeLeft == "Closed" ? null : () => _showEnrollDialog(context, ref, bet),
                    child: Text(bet.timeLeft == "Closed" ? "CLOSED" : "JOIN ALLIANCE", style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRow(String label, double value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            Text("${(value * 100).toInt()}%", style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: value,
          backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          borderRadius: BorderRadius.circular(4),
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _iconLabel(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showEnrollDialog(BuildContext context, WidgetRef ref, Challenge bet) {
    String selectedResponse = 'YES';
    final coinController = TextEditingController();
    bool isEnrolling = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Join Alliance", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bet.title, style: TextStyle(color: Colors.grey.shade400, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 20),
              Row(
                children: ['YES', 'NO'].map((opt) {
                  final isSelected = selectedResponse == opt;
                  final optColor = opt == 'YES' ? const Color(0xFF00D09C) : const Color(0xFFEB5B3C);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setDialogState(() => selectedResponse = opt),
                      child: Container(
                        margin: EdgeInsets.only(right: opt == 'YES' ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? optColor.withOpacity(0.2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? optColor : Colors.white24),
                        ),
                        alignment: Alignment.center,
                        child: Text(opt, style: TextStyle(color: isSelected ? optColor : Colors.white54, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: coinController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Campus Coins to stake",
                  labelStyle: TextStyle(color: Colors.grey.shade600),
                  enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white24), borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF00D09C)), borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.monetization_on_rounded, color: Colors.amber),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D09C), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: isEnrolling ? null : () async {
                final coins = int.tryParse(coinController.text.trim());
                if (coins == null || coins <= 0) return;
                setDialogState(() => isEnrolling = true);
                try {
                  await apiService.enrollInBet(betId: bet.betId, response: selectedResponse, campusCoins: coins);
                  ref.read(walletProvider.notifier).refresh();
                  ref.read(challengesProvider.notifier).refresh();
                  Navigator.pop(ctx);
                } catch (e) {
                  setDialogState(() => isEnrolling = false);
                }
              },
              child: isEnrolling ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Text("CONFIRM"),
            ),
          ],
        ),
      ),
    );
  }
}

class _TasksTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenges = ref.watch(timedChallengesProvider);
    if (challenges.isEmpty) {
      return const _EmptyState(icon: Icons.bolt_rounded, text: "No active tasks.");
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(timedChallengesProvider.notifier).refresh(),
      color: const Color(0xFF00D09C),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: challenges.length,
        itemBuilder: (context, index) => _buildTaskCard(context, ref, challenges[index]),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, WidgetRef ref, TaskChallenge challenge) {
    final progressVal = (challenge.progress / challenge.targetValue).clamp(0.0, 1.0);
    final isCompleted = challenge.status == 'COMPLETED';
    final isClaimed = challenge.status == 'CLAIMED';

    Color accentColor;
    IconData icon;
    switch (challenge.metric) {
      case 'STEPS': accentColor = const Color(0xFFFF5722); icon = Icons.directions_run_rounded; break;
      case 'BETS_WON': accentColor = const Color(0xFF2196F3); icon = Icons.emoji_events_rounded; break;
      case 'COINS_EARNED': accentColor = Colors.amber; icon = Icons.monetization_on_rounded; break;
      default: accentColor = const Color(0xFF00D09C); icon = Icons.bolt_rounded;
    }

    final diff = challenge.expiresAt.difference(DateTime.now());
    final timeLeft = diff.isNegative ? "Expired" : "${diff.inHours}h ${diff.inMinutes % 60}m left";

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [accentColor.withOpacity(0.1), Colors.transparent]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: accentColor.withOpacity(0.2), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: accentColor, size: 20)),
                    _rarityBadge(challenge.intensity),
                  ],
                ),
                const SizedBox(height: 16),
                Text(challenge.title, style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text(challenge.description, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, height: 1.4)),
                const SizedBox(height: 24),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${challenge.progress} / ${challenge.targetValue}", style: GoogleFonts.robotoMono(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
                    Text("${(progressVal * 100).toInt()}%", style: GoogleFonts.robotoMono(color: accentColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progressVal, backgroundColor: Colors.white10, valueColor: AlwaysStoppedAnimation<Color>(accentColor), borderRadius: BorderRadius.circular(4), minHeight: 6),
                
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [const Icon(Icons.timer_outlined, color: Colors.grey, size: 14), const SizedBox(width: 4), Text(timeLeft, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600))]),
                    Row(children: [
                      _rewardChip(Icons.monetization_on_rounded, Colors.amber, challenge.rewardCoins.toString()),
                      const SizedBox(width: 8),
                      _rewardChip(Icons.auto_awesome_rounded, Colors.purpleAccent, challenge.rewardOrbs.toString()),
                    ]),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isClaimed ? Colors.white10 : (isCompleted ? const Color(0xFF00D09C) : Colors.white.withOpacity(0.08)),
                      foregroundColor: isClaimed ? Colors.white24 : (isCompleted ? Colors.black : Colors.white70),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: isCompleted && !isClaimed ? () async {
                      await ref.read(timedChallengesProvider.notifier).claimReward(challenge.id);
                      ref.read(walletProvider.notifier).refresh();
                    } : null,
                    child: Text(isClaimed ? "CLAIMED" : (isCompleted ? "CLAIM REWARD" : "IN PROGRESS"), style: GoogleFonts.lexend(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rarityBadge(int intensity) {
    String label; Color color;
    switch (intensity) {
      case 1: label = "Common"; color = Colors.grey; break;
      case 2: label = "Uncommon"; color = Colors.green; break;
      case 3: label = "Rare"; color = Colors.blue; break;
      case 4: label = "Epic"; color = Colors.purple; break;
      case 5: label = "Legendary"; color = Colors.orange; break;
      default: label = "Common"; color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.3))),
      child: Text(label.toUpperCase(), style: GoogleFonts.outfit(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
    );
  }

  Widget _rewardChip(IconData icon, Color color, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(children: [Icon(icon, color: color, size: 12), const SizedBox(width: 4), Text(value, style: GoogleFonts.robotoMono(color: color, fontWeight: FontWeight.bold, fontSize: 11))]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white24, size: 54),
          const SizedBox(height: 16),
          Text(text, style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
