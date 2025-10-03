import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nightwatchadmin/res/colors/app_color.dart';
import 'package:nightwatchadmin/utils/utils.dart';

import '../../res/assets/image_assets.dart';

class AdminAddPackages extends StatefulWidget {
  const AdminAddPackages({super.key});

  @override
  State<AdminAddPackages> createState() => _AdminAddPackagesState();
}

class _AdminAddPackagesState extends State<AdminAddPackages> {

  var packageName=TextEditingController(),packagePrice=TextEditingController();
  var taxController=TextEditingController();

  var selectedMonth=0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: AppColor.whiteColor,
          systemNavigationBarColor: AppColor.whiteColor,
          systemNavigationBarDividerColor: AppColor.whiteColor,
          systemNavigationBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark),
      child: Scaffold(
          backgroundColor: AppColor.whiteColor,
          appBar: AppBar(
            backgroundColor: AppColor.whiteColor,
            foregroundColor: AppColor.whiteColor,
            centerTitle: true,
            title: const Text("Add Packages",style: TextStyle(color: AppColor.primaryColor,fontWeight: FontWeight.bold,fontSize: 18),),
            leading: IconButton(
              onPressed: (){
                Navigator.pop(context);
              },
              icon: SvgPicture.asset(ImageAssets.arrowBackIcon),
            ),
          ),

        body: Padding(
          padding: const EdgeInsets.only(left: 20,right: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 20,),


              Row(
                children: [
                  Expanded(
                      child: TextField(
                        controller: packageName,
                        decoration: InputDecoration(
                            hintText: "Package Name",
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)
                            )
                        ),
                      )
                  ),
                  const SizedBox(width: 20,),
                  Expanded(
                      child: TextField(
                        controller: packagePrice,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            hintText: "Package Price",
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)
                            )
                        ),
                      )
                  )
                ],
              ),
              const SizedBox(height: 10,),
              TextField(
                controller: taxController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    hintText: "Tax Percentage",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)
                    )
                ),
              ),
              const SizedBox(height: 10,),
               Text("Select Package Type",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:12),),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [

                  Row(
                    children: [
                      Checkbox(
                        value: selectedMonth==1,
                        onChanged: (value) {
                           setState(() {
                             selectedMonth=1;
                           });
                        },
                      ),
                       Text("1 Month",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),),
                    ],
                  ),


                  Row(
                    children: [
                      Checkbox(
                        value: selectedMonth==6,
                        onChanged: (value) {
                  setState(() {
                    selectedMonth=6;
                  });
                        },
                      ),
                       Text("6 Months",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),),

                    ],
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: selectedMonth==12,
                        onChanged: (value) {
                          setState(() {
                            selectedMonth=12;
                          });
                        },
                      ),
                       Text("1 Year",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),)

                    ],
                  ),

                ],
              ),

              const SizedBox(height: 20,),

              SizedBox(
                width: Get.width,
                child: ElevatedButton(
                    onPressed: () {

                      if(packageName.text.isEmpty||packagePrice.text.isEmpty||taxController.text.isEmpty){
                        Utils.snackBar("Message", "Please enter all field");
                        return;
                      }

                      if(selectedMonth==0){
                        Utils.snackBar("Message", "Please select package type");
                        return;
                      }
                      Map<String,dynamic> data={
                        "name":packageName.text,
                        "price":packagePrice.text,
                        "tax":taxController.text,
                        "month":selectedMonth,
                      };
                      FirebaseFirestore.instance.collection("packages").add(data).then((onValue){
                        Utils.snackBar("Message", "Package added successfully");
                        packagePrice.text="";
                        packageName.text="";
                        selectedMonth=0;
                        taxController.text="";
                        setState(() {

                        });
                      });


                    },
                    style: ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(AppColor.primaryColor)
                    ),
                    child:  Text("Upload",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),)
                ),
              ),
              const SizedBox(height: 20,),
              Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection("packages").snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return  const Center(child: CircularProgressIndicator());
                      }
                      if(snapshot.hasData&&snapshot.data!.docs.isEmpty){
                        return  Center(child: Text("No Package Available",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?18:12),));
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.black.withOpacity(0.5))
                              ),
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(

                                      children: [
                                        Text("Name: ${snapshot.data!.docs[index]['name']}",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: getDeviceType()=="ipad"?20:15),),

                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("Price: \$${snapshot.data!.docs[index]['price']} with Tax ${snapshot.data!.docs[index]['tax']}%",style:  TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize:getDeviceType()=="ipad"?20:12),),
                                            Text("Type: ${snapshot.data!.docs[index]['month']} Months",style:  TextStyle(color: Colors.black,fontSize: getDeviceType()=="ipad"?18:12),),
                                          ],
                                        ),
                                        const SizedBox(width: 20,),



                                      ],
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                    ),
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        FirebaseFirestore.instance.collection("packages").doc(snapshot.data!.docs[index].id).delete();
                                      },
                                      icon: const Icon(Icons.delete,color: Colors.red,)
                                  )
                                ],
                              ),
                            ),
                          );
                        },

                                    );
                    }
                  )




          ),



      ]))),
    );
  }

}
