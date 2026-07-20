import 'package:flutter/material.dart';

import '../services/history_service.dart';
import '../models/history_item.dart';
import 'reader_screen.dart';


class HistoryScreen extends StatelessWidget {

  const HistoryScreen({
    super.key,
  });



  @override
  Widget build(BuildContext context) {


    return Scaffold(


      backgroundColor:
          const Color(0xFFF5F7FB),



      appBar: AppBar(

        elevation: 0,

        backgroundColor:
            Colors.transparent,

        foregroundColor:
            const Color(0xFF111827),


        title: const Text(

          "Histórico",

          style: TextStyle(

            fontWeight:
                FontWeight.bold,

          ),

        ),

      ),





      body: FutureBuilder<List<HistoryItem>>(


        future:
            HistoryService.getHistory(),



        builder:
            (context, snapshot) {



          if(snapshot.connectionState ==
              ConnectionState.waiting) {


            return const Center(

              child:
                  CircularProgressIndicator(),

            );


          }





          if(snapshot.hasError) {


            return _error(
              snapshot.error.toString(),
            );


          }





          if(!snapshot.hasData ||
              snapshot.data!.isEmpty) {


            return _empty();


          }




          final items =
              snapshot.data!;



          return ListView.builder(


            padding:
                const EdgeInsets.all(20),



            itemCount:
                items.length,



            itemBuilder:
                (context, index) {



              final item =
                  items[index];



              return _historyCard(

                context,

                item,

              );


            },


          );



        },


      ),



    );


  }









  Widget _historyCard(

    BuildContext context,

    HistoryItem item,

  ) {



    return Container(


      margin:
          const EdgeInsets.only(
            bottom:16,
          ),



      decoration:
          BoxDecoration(

            color:
                Colors.white,


            borderRadius:
                BorderRadius.circular(20),


            boxShadow:[


              BoxShadow(

                color:
                    Colors.black.withValues(
                      alpha:0.05,
                    ),

                blurRadius:
                    15,

                offset:
                    const Offset(
                      0,
                      5,
                    ),

              ),

            ],


          ),






      child:
          ListTile(


            contentPadding:
                const EdgeInsets.all(18),





            leading:
                Container(

                  width:50,

                  height:50,


                  decoration:
                      BoxDecoration(

                        color:
                            const Color(
                              0xFFEDE9FE,
                            ),

                        borderRadius:
                            BorderRadius.circular(
                              15,
                            ),

                      ),


                  child:
                      const Icon(

                        Icons.history,

                        color:
                            Color(
                              0xFF6C63FF,
                            ),

                      ),

                ),






            title:
                Text(


                  item.title.isEmpty
                      ? "Documento sem título"
                      : item.title,


                  maxLines:
                      1,


                  overflow:
                      TextOverflow.ellipsis,


                  style:
                      const TextStyle(

                        fontWeight:
                            FontWeight.bold,

                      ),


                ),






            subtitle:
                Padding(

                  padding:
                      const EdgeInsets.only(
                        top:8,
                      ),


                  child:
                      Text(

                        item.date.toString(),


                        style:
                            TextStyle(

                              color:
                                  Colors.grey.shade600,

                            ),

                      ),

                ),






            trailing:
                const Icon(

                  Icons.chevron_right,

                ),






            onTap: () {


              Navigator.push(


                context,


                MaterialPageRoute(


                  builder: (_) =>
                      const ReaderScreen(),


                ),


              );


            },


          ),


    );


  }









  Widget _empty() {


    return Center(


      child:
          Column(


        mainAxisAlignment:
            MainAxisAlignment.center,


        children:[



          const Icon(

            Icons.history,

            size:
                80,

            color:
                Colors.grey,

          ),





          const SizedBox(

            height:
                20,

          ),





          const Text(


            "Nenhuma leitura recente",


            style:
                TextStyle(


                  fontSize:
                      22,


                  fontWeight:
                      FontWeight.bold,


                ),


          ),





          const SizedBox(

            height:
                8,

          ),





          Text(


            "Seus documentos lidos aparecerão aqui",


            style:
                TextStyle(


                  color:
                      Colors.grey,


                ),


          ),



        ],


      ),


    );


  }









  Widget _error(String error) {


    return Center(


      child:
          Padding(


            padding:
                const EdgeInsets.all(30),



            child:
                Text(


                  "Erro ao carregar histórico:\n$error",


                  textAlign:
                      TextAlign.center,


                ),


          ),


    );


  }


}