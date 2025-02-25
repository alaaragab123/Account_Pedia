// ignore_for_file: deprecated_member_use, use_super_parameters, file_names

import 'package:flutter/material.dart';
import 'package:pediaPOS/core/utils/functions/backPage.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  static const route = "AboutScreen";
  final TextEditingController controllerUserName = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();

  AboutScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Color(0xff415769),

        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,color: Colors.white,size: 21,),
          onPressed: goBack,
        ),
        title: const Text('حول شركة تقنية سيستمز',style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w500),),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SizedBox(
                height: 40,
              ),
              Container(
                height: 80.0,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: const DecorationImage(
                      image: AssetImage("assets/images/splash.png"),
                      fit: BoxFit.contain),
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: Text(
                  textAlign: TextAlign.right,


                  'شركة تقنية سيستمز لنظم المعلومات المتكاملة والحلول البرمجية',
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 15.0,
                      height: 2,
                      fontWeight: FontWeight.w500,


                  ),
                ),
              ),
              const SizedBox(
                height: 0,
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 5,top: 15),
                child: Text(
                  ": من نحن ",
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,
                  fontFamily: "alex"),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "* شركة متخصصة في صناعة البرمجيات وتكنولوجيا المعلومات بجمهورية مصر العربية وجميع أنحاء الوطن العربي",
                  style: TextStyle(
                      color: Color.fromARGB(255, 83, 82, 82),
                      fontSize: 14.0,
                      fontWeight: FontWeight.w400,height: 2),
                  textAlign: TextAlign.justify,

                  textDirection: TextDirection.rtl,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "* منذ أن تأسست الشركة عام 2008 ونحن نعمل على انتاج وتطوير وتسويق حلول إدارة وتخطيط الموارد لدى المؤسسات لكي تتناسب مع السوق العالمي",
                  style: TextStyle(
                      color: Color.fromARGB(255, 83, 82, 82),
                      fontSize: 14.0,
                      fontWeight: FontWeight.w400,height: 2),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  "* قامت الشركة بإنتاج العديد من الحلول البرمجية المناسبة لجميع الأنشطة التجارية والصناعية والأعمال الخدمية والتي تضمن تحقيق أقصى استفادة لعملائها بشكل إحترافي مما يتوافق مع المعايير العالمية",
                  style: TextStyle(
                      color: Color.fromARGB(255, 83, 82, 82),
                      fontSize: 14.0,
                      fontWeight: FontWeight.w400,height: 2),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8,bottom: 8),
                child: Text(
                  "رؤيتنا :",
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,fontFamily: "alex"),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "* أن تصبح شركة تقنية سيستمز شريك ناجح ودائم للشركات والمؤسسات في الشرق الأوسط من خلال تزويد عملائها بالحلول المتكاملة من أجل تحقيق النجاح المشترك .",
                  style: TextStyle(
                      color: Color.fromARGB(255, 83, 82, 82),
                      fontSize: 14.0,
                      fontWeight: FontWeight.w400,height: 2),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8,bottom: 8),
                child: Text(
                  "وسعيا وراء ذلك :",
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,fontFamily: "alex"),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
              ),
          const    Padding(
                padding:  EdgeInsets.only(top: 8,bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children:  [
                    Text(
                      "* تم اختيار أمهر الكوادر الوظيفية",
                      style: TextStyle(
                          color: Color.fromARGB(255, 83, 82, 82),
                          fontSize: 14.0,
                          fontWeight: FontWeight.w400,fontFamily: "alex"),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "* ولم تكتفي الشركة بذلك ولكنها تسعى دائماً إلى استخدام أحدث الأساليب البرمجية لمواكبة التطور التكنولوجي المتسارع .",
                  style: TextStyle(
                      color: Color.fromARGB(255, 83, 82, 82),
                      fontSize: 14.0,
                      height: 2,
                      fontWeight: FontWeight.w400),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "للتواصل مع الدعم الفني",
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,fontFamily: "alex"),
                  textAlign: TextAlign.end,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () async =>
                          await launch("https://wa.me/+201063554044?text="),
                      child: const Text("+201063554044",style: TextStyle(fontWeight: FontWeight.w400,fontSize: 16,fontFamily: "alex"),),
                    ),
                    TextButton(
                      onPressed: () async =>
                          await launch("https://wa.me/+201014997133?text="),
                      child: const Text("+201014997133",style: TextStyle(fontWeight: FontWeight.w400,fontSize: 16,fontFamily: "alex")),
                    ),
                    // const Text(
                    //   '0133211262',
                    //   style: TextStyle(
                    //       color: Color.fromARGB(255, 83, 82, 82),
                    //       fontSize: 18.0,
                    //       fontWeight: FontWeight.bold),
                    //   textAlign: TextAlign.end,
                    // ),
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              const Padding(
                padding: EdgeInsets.only(top: 0),
                child: Text(
                  "للتواصل مع قسم المبيعات",
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,fontFamily: "alex"),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () async =>
                          await launch("https://wa.me/+201014996229?text="),
                      child: const Text("+201014996229"),
                    ),
                    TextButton(
                      onPressed: () async =>
                          await launch("https://wa.me/+201014770069?text="),
                      child: const Text("+201014770069",style: TextStyle(fontSize: 16,fontFamily: "alex",fontWeight: FontWeight.w400),),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () async =>
                              await launch("https://takniasystems.com/en"),
                          child: const Text("https://takniasystems.com",style: TextStyle(fontSize: 16,fontFamily: "alex",fontWeight: FontWeight.w400)),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 0),
                    child: Text(
                      "لزيارة موقعنا :",
                      style: TextStyle(
                          color: Colors.red,
                          fontSize: 15.0,
                          fontWeight: FontWeight.w500,fontFamily: "alex"),
                      textDirection: TextDirection.rtl,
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
}
