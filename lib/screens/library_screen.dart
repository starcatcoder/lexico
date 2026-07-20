import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/library_controller.dart';
import '../models/library_item.dart';
import 'reader_screen.dart';


class LibraryScreen extends StatefulWidget {

  const LibraryScreen({
    super.key,
  });


  @override
  State<LibraryScreen> createState() =>
      _LibraryScreenState();

}



class _LibraryScreenState
    extends State<LibraryScreen> {


  @override
  void initState() {

    super.initState();


    WidgetsBinding.instance.addPostFrameCallback((_) {


      if (!mounted) return;


      context
          .read<LibraryController>()
          .loadLibrary();


    });

  }





  @override
  Widget build(BuildContext context) {


    final controller =
        context.watch<LibraryController>();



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

          "Biblioteca",

          style: TextStyle(

            fontWeight:
                FontWeight.bold,

          ),

        ),

      ),





      body:


      controller.loading

          ? const Center(

              child:
                  CircularProgressIndicator(),

            )



          : controller.error != null


              ? _error(
                  controller.error!,
                )



              : controller.documents.isEmpty


                  ? _emptyState()



                  : RefreshIndicator(


                      onRefresh:
                          controller.loadLibrary,



                      child:
                          ListView.builder(


                        padding:
                            const EdgeInsets.all(20),



                        itemCount:
                            controller.documents.length,



                        itemBuilder:
                            (context,index){


                          final item =
                              controller.documents[index];


                          return _documentCard(

                            context,

                            item,

                            controller,

                          );


                        },

                      ),

                    ),


    );


  }







  Widget _documentCard(

    BuildContext context,

    LibraryItem item,

    LibraryController controller,

  ){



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
                BorderRadius.circular(22),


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
          InkWell(


            borderRadius:
                BorderRadius.circular(22),



            onTap: () async {



              final document =
                  await controller.openDocument(
                    item.id,
                  );



              if(document == null){
                return;
              }



              if (!context.mounted) return;



              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (_) =>
                      const ReaderScreen(),

                ),

              );


            },



            child:
                Padding(

              padding:
                  const EdgeInsets.all(20),



              child:
                  Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,


                children:[


                  Row(

                    children:[


                      Container(

                        width:52,

                        height:52,


                        decoration:
                            BoxDecoration(

                              color:
                                  const Color(
                                    0xFFEDE9FE,
                                  ),

                              borderRadius:
                                  BorderRadius.circular(
                                    16,
                                  ),

                            ),


                        child:
                            const Icon(

                              Icons.picture_as_pdf,

                              color:
                                  Color(
                                    0xFF6C63FF,
                                  ),

                            ),

                      ),



                      const SizedBox(
                        width:14,
                      ),



                      Expanded(

                        child:
                            Column(

                          crossAxisAlignment:
                              CrossAxisAlignment.start,


                          children:[


                            Text(

                              item.title,

                              maxLines:1,

                              overflow:
                                  TextOverflow.ellipsis,


                              style:
                                  const TextStyle(

                                    fontSize:17,

                                    fontWeight:
                                        FontWeight.bold,

                                  ),

                            ),



                            const SizedBox(
                              height:5,
                            ),



                            Text(

                              item.documentType,

                              style:
                                  TextStyle(

                                    color:
                                        Colors.grey.shade600,

                                    fontSize:13,

                                  ),

                            ),


                          ],

                        ),

                      ),





                      IconButton(


                        icon:
                            Icon(

                              item.favorite

                                  ? Icons.favorite

                                  : Icons.favorite_border,


                              color:

                                  item.favorite

                                      ? Colors.red

                                      : Colors.grey,


                            ),



                        onPressed: (){


                          controller
                              .toggleFavorite(
                                item.id,
                              );


                        },


                      ),


                    ],

                  ),





                  const SizedBox(
                    height:18,
                  ),





                  Text(

                    item.previewText,

                    maxLines:3,

                    overflow:
                        TextOverflow.ellipsis,


                    style:

                        TextStyle(

                          height:
                              1.5,


                          color:
                              Colors.grey.shade700,


                        ),

                  ),





                  const SizedBox(
                    height:18,
                  ),




                  LinearProgressIndicator(

                    value:
                        item.progress,


                    minHeight:
                        7,


                    borderRadius:
                        BorderRadius.circular(20),


                  ),




                  const SizedBox(
                    height:10,
                  ),




                  Row(

                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,


                    children:[



                      Text(

                        "${(item.progress * 100).round()}% lido",

                        style:
                            const TextStyle(

                              fontSize:12,

                              fontWeight:
                                  FontWeight.w600,

                            ),

                      ),




                      Text(

                        "${item.wordCount} palavras",

                        style:
                            TextStyle(

                              fontSize:12,

                              color:
                                  Colors.grey.shade600,

                            ),

                      ),



                    ],

                  ),



                ],


              ),


            ),


          ),


    );


  }








  Widget _emptyState(){


    return Center(


      child:
          Column(

        mainAxisAlignment:
            MainAxisAlignment.center,


        children:[


          const Icon(

            Icons.library_books_outlined,

            size:80,

            color:
                Colors.grey,

          ),



          const SizedBox(
            height:20,
          ),




          const Text(

            "Sua biblioteca está vazia",

            style:
                TextStyle(

                  fontSize:22,

                  fontWeight:
                      FontWeight.bold,

                ),

          ),




          const SizedBox(
            height:8,
          ),




          Text(

            "Importe um PDF ou texto para começar",

            style:
                TextStyle(

                  color:
                      Colors.grey.shade600,

                ),

          ),



        ],


      ),


    );


  }







  Widget _error(String message){


    return Center(

      child:
          Padding(

            padding:
                const EdgeInsets.all(30),


            child:
                Text(

                  message,

                  textAlign:
                      TextAlign.center,


                ),

          ),

    );


  }



}