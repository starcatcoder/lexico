import 'package:flutter/material.dart';


class FontSelector extends StatelessWidget {

  final String currentFont;

  final Function(String) onChanged;



  const FontSelector({

    super.key,

    required this.currentFont,

    required this.onChanged,

  });



  static const List<Map<String,String>> fonts = [


    {
      'name':'Lexend',
      'description':'TDAH e leitura prolongada',
    },


    {
      'name':'OpenDyslexic',
      'description':'Dislexia',
    },


    {
      'name':'Atkinson Hyperlegible',
      'description':'Acessibilidade',
    },


    {
      'name':'Inter',
      'description':'Foco e produtividade',
    },


    {
      'name':'Roboto',
      'description':'Padrão Android',
    },


  ];





  @override
  Widget build(BuildContext context) {


    return Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,


      children:[


        const Text(

          'Fonte de leitura',

          style:

          TextStyle(

            fontWeight:
                FontWeight.bold,

            fontSize:
                16,

          ),

        ),



        const SizedBox(height:12),




        DropdownButtonFormField<String>(


          key:
              ValueKey(currentFont),



          initialValue:
              currentFont,



          isExpanded:
              true,



          decoration:

          InputDecoration(


            filled:true,


            fillColor:

            Theme.of(context)
                .colorScheme
                .surface,



            contentPadding:

            const EdgeInsets.symmetric(

              horizontal:16,

              vertical:8,

            ),



            border:

            OutlineInputBorder(

              borderRadius:

              BorderRadius.circular(14),

            ),


          ),





          items:

          fonts.map((font){


            return DropdownMenuItem<String>(


              value:
                  font['name'],



              child:

              Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,


                mainAxisSize:
                    MainAxisSize.min,



                children:[


                  Text(
                    font['name']!,
                  ),



                  Text(

                    font['description']!,

                    style:

                    const TextStyle(

                      fontSize:11,

                      color:Colors.grey,

                    ),

                  ),


                ],


              ),

            );


          }).toList(),




          onChanged:(value){


            if(value!=null){

              onChanged(value);

            }


          },


        ),


      ],


    );


  }


}