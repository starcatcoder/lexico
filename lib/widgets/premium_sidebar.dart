import 'package:flutter/material.dart';

class PremiumSidebar extends StatelessWidget {
  final int selectedIndex;

  final Function(int) onItemSelected;

  const PremiumSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,

      decoration: const BoxDecoration(
        color: Color(0xFF111827),

        borderRadius: BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),

      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              // =========================
              // LOGO
              // =========================

              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,

                    decoration:
                        BoxDecoration(
                          gradient:
                              const LinearGradient(
                                colors: [
                                  Color(
                                    0xFF6C63FF,
                                  ),
                                  Color(
                                    0xFF4A6FFF,
                                  ),
                                ],
                              ),

                          borderRadius:
                              BorderRadius.circular(
                                18,
                              ),
                        ),

                    child: const Icon(
                      Icons.auto_stories_rounded,
                      color:
                          Colors.white,
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [
                        Text(
                          'Focus Ready',

                          style: TextStyle(
                            color:
                                Colors.white,

                            fontSize: 20,

                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          'Premium Reader',

                          style: TextStyle(
                            color:
                                Colors.white60,

                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // =========================
              // MENU
              // =========================

              _sidebarItem(
                icon:
                    Icons.dashboard_rounded,

                title: 'Dashboard',

                index: 0,
              ),

              _sidebarItem(
                icon:
                    Icons.menu_book_rounded,

                title: 'Leitor',

                index: 1,
              ),

              _sidebarItem(
                icon:
                    Icons.history_rounded,

                title: 'Histórico',

                index: 2,
              ),

              _sidebarItem(
                icon:
                    Icons.favorite_rounded,

                title: 'Favoritos',

                index: 3,
              ),

              _sidebarItem(
                icon:
                    Icons.analytics_rounded,

                title: 'Estatísticas',

                index: 4,
              ),

              _sidebarItem(
                icon:
                    Icons.text_fields_rounded,

                title: 'Fontes',

                index: 5,
              ),

              _sidebarItem(
                icon:
                    Icons.palette_rounded,

                title: 'Temas',

                index: 6,
              ),

              _sidebarItem(
                icon:
                    Icons.settings_rounded,

                title: 'Configurações',

                index: 7,
              ),

              const Spacer(),

              // =========================
              // PREMIUM CARD
              // =========================

              Container(
                padding:
                    const EdgeInsets.all(
                      18,
                    ),

                decoration:
                    BoxDecoration(
                      gradient:
                          const LinearGradient(
                            begin:
                                Alignment
                                    .topLeft,

                            end:
                                Alignment
                                    .bottomRight,

                            colors: [
                              Color(
                                0xFF6C63FF,
                              ),
                              Color(
                                0xFF4A6FFF,
                              ),
                            ],
                          ),

                      borderRadius:
                          BorderRadius.circular(
                            24,
                          ),
                    ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Container(
                      width: 48,
                      height: 48,

                      decoration:
                          BoxDecoration(
                            color: Colors
                                .white
                                .withValues(
                                  alpha:
                                      0.18,
                                ),

                            borderRadius:
                                BorderRadius.circular(
                                  16,
                                ),
                          ),

                      child: const Icon(
                        Icons
                            .workspace_premium_rounded,

                        color:
                            Colors.white,
                      ),
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    const Text(
                      'Modo Premium',

                      style: TextStyle(
                        color:
                            Colors.white,

                        fontWeight:
                            FontWeight
                                .bold,

                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    const Text(
                      'OCR inteligente, foco avançado e métricas completas.',

                      style: TextStyle(
                        color:
                            Colors.white70,

                        height: 1.5,
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.white,

                              foregroundColor:
                                  const Color(
                                    0xFF4A6FFF,
                                  ),

                              elevation: 0,

                              padding:
                                  const EdgeInsets.symmetric(
                                    vertical:
                                        14,
                                  ),

                              shape:
                                  RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                          16,
                                        ),
                                  ),
                            ),

                        onPressed: () {},

                        child: const Text(
                          'Explorar',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // =========================
              // USER CARD
              // =========================

              Container(
                padding:
                    const EdgeInsets.all(
                      14,
                    ),

                decoration:
                    BoxDecoration(
                      color: const Color(
                        0xFF1B2431,
                      ),

                      borderRadius:
                          BorderRadius.circular(
                            18,
                          ),
                    ),

                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,

                      decoration:
                          BoxDecoration(
                            color: const Color(
                              0xFF4A6FFF,
                            ),

                            borderRadius:
                                BorderRadius.circular(
                                  16,
                                ),
                          ),

                      child: const Icon(
                        Icons.person,
                        color:
                            Colors.white,
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          Text(
                            'Usuário',

                            style: TextStyle(
                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          SizedBox(height: 4),

                          Text(
                            'Leitura Inteligente',

                            style: TextStyle(
                              color:
                                  Colors.white60,

                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () {},

                      icon: const Icon(
                        Icons.logout_rounded,

                        color:
                            Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final isSelected =
        selectedIndex == index;

    return Padding(
      padding:
          const EdgeInsets.only(
            bottom: 10,
          ),

      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 220,
        ),

        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? const LinearGradient(
                    colors: [
                      Color(
                        0xFF6C63FF,
                      ),
                      Color(
                        0xFF4A6FFF,
                      ),
                    ],
                  )
                  : null,

          color:
              isSelected
                  ? null
                  : Colors.transparent,

          borderRadius:
              BorderRadius.circular(
                18,
              ),
        ),

        child: Material(
          color: Colors.transparent,

          child: InkWell(
            borderRadius:
                BorderRadius.circular(
                  18,
                ),

            onTap: () {
              onItemSelected(index);
            },

            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),

              child: Row(
                children: [
                  Icon(
                    icon,

                    color:
                        isSelected
                            ? Colors.white
                            : Colors.white70,
                  ),

                  const SizedBox(
                    width: 14,
                  ),

                  Text(
                    title,

                    style: TextStyle(
                      color:
                          isSelected
                              ? Colors.white
                              : Colors.white70,

                      fontWeight:
                          isSelected
                              ? FontWeight
                                  .bold
                              : FontWeight
                                  .w500,

                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}