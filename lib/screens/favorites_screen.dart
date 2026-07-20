import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/reading_session_controller.dart';
import 'reader_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<ReadingSessionController>();

    final favorites = session.favoriteTexts;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF0F172A),

        title: const Text(
          'Favoritos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          if (favorites.isNotEmpty)
            IconButton(
              tooltip: 'Limpar favoritos',
              icon: const Icon(
                Icons.delete_outline,
              ),
              onPressed: () {
                _showClearDialog(
                  context,
                  session,
                );
              },
            ),
        ],
      ),

      body: favorites.isEmpty
          ? const _EmptyFavorites()
          : ListView.builder(
              padding: const EdgeInsets.all(20),

              itemCount: favorites.length,

              itemBuilder: (context, index) {
                final text = favorites[index];

                return _FavoriteCard(
                  text: text,
                  session: session,
                );
              },
            ),
    );
  }


  void _showClearDialog(
    BuildContext context,
    ReadingSessionController session,
  ) {

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text(
            'Limpar favoritos?',
          ),

          content: const Text(
            'Todos os textos favoritos serão removidos.',
          ),

          actions: [

            TextButton(

              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text(
                'Cancelar',
              ),
            ),


            ElevatedButton(

              onPressed: () {

                session.clearFavorites();

                Navigator.pop(context);

              },

              child: const Text(
                'Limpar',
              ),
            ),
          ],
        );
      },
    );
  }
}


// =====================================================
// CARD FAVORITO
// =====================================================


class _FavoriteCard extends StatelessWidget {

  final String text;
  final ReadingSessionController session;


  const _FavoriteCard({
    required this.text,
    required this.session,
  });


  @override
  Widget build(BuildContext context) {

    return Container(

      margin: const EdgeInsets.only(
        bottom: 18,
      ),


      decoration: BoxDecoration(

        boxShadow: [

          BoxShadow(

            color:
                Colors.black.withValues(
              alpha: 0.04,
            ),

            blurRadius: 18,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),


      child: Material(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),


        child: InkWell(

          borderRadius:
              BorderRadius.circular(24),


          onTap: () {

            session.setCurrentText(
              text,
            );


            Navigator.push(

              context,

              MaterialPageRoute(

                builder: (_) =>
                    const ReaderScreen(),

              ),
            );

          },


          child: Padding(

            padding:
                const EdgeInsets.all(22),


            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,


              children: [


                Row(

                  children: [


                    Container(

                      width: 50,

                      height: 50,


                      decoration:
                          BoxDecoration(

                        color:
                            const Color(
                          0xFFFFF4E5,
                        ),

                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),


                      child:
                          const Icon(

                        Icons.bookmark,

                        color:
                            Color(
                          0xFFFFB020,
                        ),

                      ),

                    ),



                    const SizedBox(
                      width: 14,
                    ),



                    const Expanded(

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,


                        children: [


                          Text(

                            'Texto Favoritado',

                            style:
                                TextStyle(

                              fontWeight:
                                  FontWeight.bold,

                              fontSize:
                                  17,

                            ),
                          ),



                          SizedBox(
                            height: 4,
                          ),



                          Text(

                            'Salvo para leitura futura',

                            style:
                                TextStyle(

                              color:
                                  Colors.grey,

                              fontSize:
                                  13,

                            ),
                          ),

                        ],
                      ),
                    ),



                    PopupMenuButton<String>(


                      tooltip:
                          'Opções',


                      itemBuilder:
                          (context) => [


                        const PopupMenuItem(

                          value:
                              'open',

                          child:
                              Row(

                            children: [

                              Icon(
                                Icons.menu_book,
                              ),

                              SizedBox(
                                width: 10,
                              ),

                              Text(
                                'Abrir',
                              ),

                            ],
                          ),
                        ),



                        const PopupMenuItem(

                          value:
                              'remove',

                          child:
                              Row(

                            children: [

                              Icon(
                                Icons.delete_outline,
                              ),

                              SizedBox(
                                width: 10,
                              ),

                              Text(
                                'Remover',
                              ),

                            ],
                          ),
                        ),

                      ],



                      onSelected: (value) {


                        if (value == 'open') {


                          session.setCurrentText(
                            text,
                          );


                          Navigator.push(

                            context,

                            MaterialPageRoute(

                              builder: (_) =>
                                  const ReaderScreen(),

                            ),
                          );


                        }



                        if (value == 'remove') {


                          session.toggleFavorite(
                            text,
                          );


                        }


                      },

                    ),

                  ],
                ),



                const SizedBox(
                  height: 20,
                ),



                Text(

                  text,


                  maxLines: 7,


                  overflow:
                      TextOverflow.ellipsis,


                  style: TextStyle(

                    height: 1.7,

                    fontSize:
                        15,

                    color:
                        Colors.grey.shade800,

                  ),
                ),


              ],
            ),
          ),
        ),
      ),
    );
  }
}



// =====================================================
// EMPTY STATE
// =====================================================


class _EmptyFavorites extends StatelessWidget {

  const _EmptyFavorites();


  @override
  Widget build(BuildContext context) {


    return Center(

      child: Column(

        mainAxisAlignment:
            MainAxisAlignment.center,


        children: [


          Container(

            padding:
                const EdgeInsets.all(30),


            decoration:
                const BoxDecoration(

              color:
                  Color(0xFFFFF4E5),

              shape:
                  BoxShape.circle,

            ),


            child:
                const Icon(

              Icons.bookmark_border,

              size:
                  60,

              color:
                  Color(0xFFFFB020),

            ),

          ),



          const SizedBox(
            height: 30,
          ),



          const Text(

            'Nenhum favorito salvo',

            style:
                TextStyle(

              fontSize:
                  28,

              fontWeight:
                  FontWeight.bold,

            ),
          ),



          const SizedBox(
            height: 10,
          ),



          Text(

            'Salve trechos importantes\npara acessar depois.',

            textAlign:
                TextAlign.center,


            style:
                TextStyle(

              color:
                  Colors.grey,

              fontSize:
                  16,

            ),
          ),

        ],
      ),
    );
  }
}