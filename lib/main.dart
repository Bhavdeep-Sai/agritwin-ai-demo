import 'package:flutter/material.dart';
import 'demo_state.dart';
import 'features.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state=DemoState();
  await state.load();
  runApp(AgriTwinApp(state:state));
}
class AgriTwinApp extends StatelessWidget {
  const AgriTwinApp({super.key,required this.state});
  final DemoState state;
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:'AgriTwin AI',
    theme:ThemeData(useMaterial3:true,brightness:Brightness.light,
      scaffoldBackgroundColor:paper,
      colorScheme:ColorScheme.fromSeed(seedColor:forest,primary:forest,surface:Colors.white),
      fontFamily: 'Roboto',
      textTheme:const TextTheme(
        headlineSmall:TextStyle(fontSize:25,fontWeight:FontWeight.w800,letterSpacing:-.6,color:ink),
        titleLarge:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink),
        titleMedium:TextStyle(fontSize:16,fontWeight:FontWeight.w700,color:ink),
        bodyMedium:TextStyle(fontSize:14,height:1.4,color:ink),
      ),
      appBarTheme:const AppBarTheme(backgroundColor:paper,foregroundColor:ink,scrolledUnderElevation:0,centerTitle:false),
      inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:line)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:line))),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:forest,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:18,vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),textStyle:const TextStyle(fontWeight:FontWeight.w700,fontSize:14))),
      navigationBarTheme:NavigationBarThemeData(backgroundColor:Colors.white,indicatorColor:mint,labelTextStyle:WidgetStatePropertyAll(TextStyle(fontSize:11,fontWeight:FontWeight.w600)),height:73),
    ),
    home:AnimatedBuilder(animation:state,builder:(context,_)=>state.onboarded?Dashboard(state:state):Welcome(state:state)),
  );
}

class Welcome extends StatefulWidget {
  const Welcome({super.key,required this.state});
  final DemoState state;
  @override State<Welcome> createState()=>_WelcomeState();
}
class _WelcomeState extends State<Welcome> {
  int stage=0;
  final phone=TextEditingController(), otp=TextEditingController(), name=TextEditingController(text:'Ravi Kumar'), location=TextEditingController(text:'Nellore, Andhra Pradesh');
  bool terms=false;
  @override void dispose(){phone.dispose();otp.dispose();name.dispose();location.dispose();super.dispose();}
  @override Widget build(BuildContext context) {
    final s=widget.state;
    return Scaffold(
      body:SafeArea(child:ListView(padding:const EdgeInsets.all(24),children:[
        Row(children:[brand(),const Spacer(),TextButton(onPressed:(){s.telugu=!s.telugu;s.update();},child:Text(s.telugu?'English':'తెలుగు'))]),
        const SizedBox(height:24),
        ClipRRect(borderRadius:BorderRadius.circular(27),child:SizedBox(height:210,child:Stack(fit:StackFit.expand,children:[
          const CustomPaint(painter:FieldPainter()),
          DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:const [Color(0xE9143026),Colors.transparent],begin:Alignment.bottomLeft,end:Alignment.topRight))),
          Positioned(left:21,bottom:22,right:20,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(s.tr('Your farm.\nOne connected twin.','మీ పొలం.\nఒక డిజిటల్ రికార్డు.'),style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900,height:1.08)),
            const SizedBox(height:7),Text(s.tr('Plan • Grow • Sell • Measure','ప్రణాళిక • సాగు • అమ్మకం'),style:const TextStyle(color:Colors.white70,fontSize:13))
          ]))
        ]))),
        const SizedBox(height:25),
        Text(s.tr('Welcome to AgriTwin AI','AgriTwin AI కు స్వాగతం'),style:Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height:8),
        Text(s.tr('An interactive prototype for the Andhra Pradesh farm lifecycle. All data and transactions are simulated.','ఆంధ్రప్రదేశ్ రైతుల కోసం నమూనా యాప్. అన్ని లావాదేవీలు డెమో మాత్రమే.'),style:const TextStyle(color:muted)),
        const SizedBox(height:24),
        if(stage==0)...[
          FilledButton.icon(onPressed:()=>s.start(),icon:const Icon(Icons.play_circle_outline),label:Text(s.tr('Explore sample farm','నమూనా పొలం చూడండి'))),
          const SizedBox(height:10),
          OutlinedButton(onPressed:()=>setState(()=>stage=1),child:Text(s.tr('Try farmer onboarding','రైతు నమోదు ప్రయత్నించండి'))),
          const SizedBox(height:14),
          notice(s.l('No real OTP, bank account or payment is used.'),Icons.info_outline),
        ] else if(stage==1)...[
          sectionTitle(s.l('Demo mobile login')),
          TextField(controller:phone,keyboardType:TextInputType.phone,maxLength:10,decoration:InputDecoration(labelText:s.l('10-digit sample phone number'),prefixText:'+91 ')),
          FilledButton(onPressed:(){if(!RegExp(r'^\d{10}$').hasMatch(phone.text)){toast(context,s.l('Enter a 10-digit sample number'));return;}setState(()=>stage=2);},child:Text(s.l('Request demo OTP'))),
        ] else if(stage==2)...[
          sectionTitle(s.l('Verify sample code')),
          notice(s.l('Demo OTP: 123456. No SMS is sent.'),Icons.lock_outline),
          const SizedBox(height:12),
          TextField(controller:otp,keyboardType:TextInputType.number,maxLength:6,decoration:InputDecoration(labelText:s.l('Enter demo OTP'))),
          FilledButton(onPressed:(){if(otp.text!='123456'){toast(context,s.l('Use demo code 123456'));return;}setState(()=>stage=3);},child:Text(s.l('Verify and continue'))),
        ] else ...[
          sectionTitle(s.l('Create farmer profile')),
          TextField(controller:name,decoration:InputDecoration(labelText:s.l('Farmer name'))),
          const SizedBox(height:12),TextField(controller:location,decoration:InputDecoration(labelText:s.l('Village / district'))),
          CheckboxListTile(contentPadding:EdgeInsets.zero,value:terms,onChanged:(v)=>setState(()=>terms=v??false),title:Text(s.l('Allow local storage of this fictional demo profile.'))),
          FilledButton(onPressed:!terms?null:()=>s.start(name:name.text,location:location.text),child:Text(s.l('Create Digital Farm Twin'))),
        ],
        if(stage>0) TextButton(onPressed:()=>setState(()=>stage--),child:Text(s.l('Back'))),
      ])),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key,required this.state});
  final DemoState state;
  @override State<Dashboard> createState()=>_DashboardState();
}
class _DashboardState extends State<Dashboard> {
  int index=0;
  @override Widget build(BuildContext context){
    final s=widget.state;
    return Scaffold(
      appBar:AppBar(title:index==0?brand():Text([s.tr('Overview','అవలోకనం'),s.tr('My Farm','నా పొలం'),s.tr('Marketplace','మార్కెట్'),s.tr('Profit','లాభం'),s.tr('More','మరిన్ని')][index]),
        actions:[IconButton(tooltip:s.l('Toggle demo language'),onPressed:(){s.telugu=!s.telugu;s.update();},icon:const Icon(Icons.translate)),IconButton(tooltip:s.l('Alerts'),onPressed:()=>open(context,s,'advisory'),icon:const Icon(Icons.notifications_none_rounded)),const SizedBox(width:6)]),
      body:SafeArea(top:false,child:IndexedStack(index:index,children:[
        HomeTab(state:s), FarmTab(state:s), MarketTab(state:s), ProfitContent(state:s), MoreTab(state:s),
      ])),
      bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(i)=>setState(()=>index=i),destinations:[
        NavigationDestination(icon:const Icon(Icons.home_outlined),selectedIcon:const Icon(Icons.home_rounded),label:s.tr('Home','హోమ్')),
        NavigationDestination(icon:const Icon(Icons.grass_outlined),selectedIcon:const Icon(Icons.grass),label:s.tr('Farm','పొలం')),
        NavigationDestination(icon:const Icon(Icons.storefront_outlined),selectedIcon:const Icon(Icons.storefront),label:s.tr('Market','మార్కెట్')),
        NavigationDestination(icon:const Icon(Icons.bar_chart_outlined),selectedIcon:const Icon(Icons.bar_chart),label:s.tr('Profit','లాభం')),
        NavigationDestination(icon:const Icon(Icons.grid_view_outlined),selectedIcon:const Icon(Icons.grid_view_rounded),label:s.tr('More','మరిన్ని')),
      ]),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key,required this.state});
  final DemoState state;
  @override Widget build(BuildContext context){
    final s=state;
    return pageList([
      Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(s.tr('Namaste, ${s.farmer.split(' ').first}','నమస్తే, ${s.l(s.farmer.split(' ').first)}'),style:Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height:3),Row(children:[const Icon(Icons.location_on_outlined,size:16,color:muted),Expanded(child:Text(s.l(s.village),overflow:TextOverflow.ellipsis,style:const TextStyle(color:muted,fontSize:12)))])
      ])),CircleAvatar(backgroundColor:mint,foregroundColor:forest,radius:23,child:Text(s.farmer.isEmpty?'F':s.farmer[0].toUpperCase(),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:20)))]),
      statusStrip(s),
      InkWell(onTap:()=>open(context,s,'farm'),borderRadius:BorderRadius.circular(24),child:Container(height:205,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:forest,borderRadius:BorderRadius.circular(24)),child:Stack(fit:StackFit.expand,children:[
        const CustomPaint(painter:FieldPainter()),
        Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xF0143026),Color(0x60143026),Colors.transparent],stops:[0,.48,1],begin:Alignment.centerLeft,end:Alignment.centerRight))),
        Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(s.tr('DIGITAL FARM TWIN','డిజిటల్ ఫార్మ్ ట్విన్'),style:const TextStyle(color:Color(0xFFB6E6A0),fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1.2)),
          const SizedBox(height:8),Text(s.l(s.plot),style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w800)),Text('${s.acres.toStringAsFixed(1)} ${s.l('acres')}  •  ${s.l(s.crop)}',style:const TextStyle(color:Colors.white70)),
          const Spacer(),Row(children:[const Icon(Icons.timeline,color:Colors.white,size:19),const SizedBox(width:6),Text(s.tr('${s.steps}/5 lifecycle stages completed','${s.steps}/5 దశలు పూర్తయ్యాయి'),style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w600)),const Spacer(),const Icon(Icons.arrow_forward_rounded,color:Colors.white)])
        ]))
      ]))),
      Row(children:[Expanded(child:metric(s.tr('Season net','సీజన్ లాభం'),rupees(s.profit),Icons.account_balance_wallet_outlined,caption:s.l('Recorded sample amount'))),const SizedBox(width:10),Expanded(child:metric(s.tr('Tasks done','పనులు'),'${s.completedTasks}/${s.tasks.length}',Icons.check_circle_outline,caption:s.tr('Crop advisory','పంట సలహా')))]),
      sectionTitle(s.tr('Your farming journey','మీ సాగు ప్రయాణం'),trailing:s.tr('${s.steps} of 5','5 లో ${s.steps}')),
      panel(Column(children:[
        journeyRow(context,s,0,'Plan','Choose crop & predict income',Icons.auto_awesome_outlined,'planner',s.planned),
        journeyRow(context,s,1,'Access','Inputs and machinery',Icons.shopping_bag_outlined,'inputs',s.orderStatus==5||s.bookingStatus==3),
        journeyRow(context,s,2,'Monitor','Health checks and tasks',Icons.monitor_heart_outlined,'health',s.scanCase>0||s.completedTasks>0),
        journeyRow(context,s,3,'Sell & recover','Harvest and crop residue',Icons.local_shipping_outlined,'sell',s.harvestStatus==3&&s.residueStatus==3),
        journeyRow(context,s,4,'Measure','Close the season and re-plan',Icons.insights_outlined,'profit',s.seasonClosed),
      ])),
      sectionTitle(s.tr('Quick services','త్వరిత సేవలు')),
      featureGrid(context,s,[
        Feature('Crop scan','పంట పరీక్ష',Icons.document_scanner_outlined,'health',mint),
        Feature('Verify inputs','ఉత్పత్తి ధృవీకరణ',Icons.qr_code_scanner,'verify',sand),
        Feature('Rent equipment','యంత్రాల అద్దె',Icons.agriculture_outlined,'rent',sky),
        Feature('AgriShield','రైతు సహాయం',Icons.shield_outlined,'support',rose),
      ]),
      panel(Row(children:[const Icon(Icons.cloud_outlined,color:forest,size:32),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.tr('Sample field conditions','నమూనా వాతావరణం'),style:const TextStyle(fontWeight:FontWeight.w700)),Text(s.l('29°C • Partly cloudy • Not live weather'),style:const TextStyle(color:muted,fontSize:12))])),TextButton(onPressed:()=>open(context,s,'monitor'),child:Text(s.l('View')))])),
    ]);
  }
}

class FarmTab extends StatelessWidget {
  const FarmTab({super.key,required this.state});
  final DemoState state;
  @override Widget build(BuildContext context)=>pageList([
    sectionTitle(state.tr('Your Digital Farm Twin','మీ డిజిటల్ ఫార్మ్ ట్విన్')),
    plotCard(context,state),
    featureGrid(context,state,[
      Feature('Crop planner','పంట ప్రణాళిక',Icons.auto_awesome_outlined,'planner',mint),
      Feature('Crop advisory','పంట సలహాలు',Icons.task_alt,'advisory',sand),
      Feature('Health & radar','పంట ఆరోగ్యం',Icons.monitor_heart_outlined,'health',rose),
      Feature('Field monitoring','పొలం పరిశీలన',Icons.satellite_alt_outlined,'monitor',sky),
    ]),
    sectionTitle(state.l('Farm timeline')),
    timeline(state),
  ]);
}
class MarketTab extends StatelessWidget {
  const MarketTab({super.key,required this.state});
  final DemoState state;
  @override Widget build(BuildContext context)=>pageList([
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(state.l('From input to income'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800)),
      const SizedBox(height:5),Text(state.l('Compare local services, place sample orders and find buyers.'),style:const TextStyle(color:muted)),
      const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:[Pill(state.l('Sample marketplace'),Icons.storefront),Pill(state.l('No real payments'),Icons.lock_outline)])
    ])),
    featureGrid(context,state,[
      Feature('Input marketplace','వ్యవసాయ సామగ్రి',Icons.shopping_basket_outlined,'inputs',mint),
      Feature('Compare & verify','ధరలు పోల్చండి',Icons.qr_code_scanner,'verify',sand),
      Feature('Machinery rental','యంత్రాల అద్దె',Icons.agriculture_outlined,'rent',sky),
      Feature('AgriSell','పంట అమ్మకం',Icons.local_shipping_outlined,'sell',mint),
      Feature('Waste-to-Wealth','పంట వ్యర్థాల అమ్మకం',Icons.recycling_outlined,'residue',sand),
      Feature('Trust & complaints','ఫిర్యాదులు',Icons.verified_user_outlined,'trust',rose),
    ]),
    sectionTitle(state.l('Active sample transactions')),
    panel(Column(children:[
      actionRow(context,state,'Input delivery',orderLabels[state.orderStatus],Icons.inventory_2_outlined,'inputs'),
      actionRow(context,state,'Equipment booking',bookingLabels[state.bookingStatus],Icons.agriculture_outlined,'rent'),
      actionRow(context,state,'Harvest sale',saleLabels[state.harvestStatus],Icons.local_shipping_outlined,'sell'),
      actionRow(context,state,'Residue pickup',residueLabels[state.residueStatus],Icons.recycling,'residue'),
    ])),
  ]);
}

class MoreTab extends StatelessWidget {
  const MoreTab({super.key,required this.state});
  final DemoState state;
  @override Widget build(BuildContext context)=>pageList([
    panel(Row(children:[CircleAvatar(backgroundColor:mint,foregroundColor:forest,radius:27,child:const Icon(Icons.person_outline,size:30)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(state.l(state.farmer),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),Text(state.l(state.village),style:const TextStyle(color:muted,fontSize:12)),Text(state.l('Sample farmer profile'),style:const TextStyle(color:forest,fontSize:12,fontWeight:FontWeight.w700))]))])),
    sectionTitle(state.l('Farmer services')),
    panel(Column(children:[
      actionRow(context,state,'AgriShield','Scheme guidance and support',Icons.shield_outlined,'support'),
      actionRow(context,state,'Ask AgriTwin','Sample Telugu / English assistant',Icons.chat_bubble_outline,'assistant'),
      actionRow(context,state,'Consent & privacy','Control sharing permissions',Icons.lock_outline,'privacy'),
      actionRow(context,state,'Trust & complaints','Track sample disputes',Icons.verified_outlined,'trust'),
    ])),
    sectionTitle(state.l('Official demonstration')),
    panel(Column(children:[
      actionRow(context,state,'Partner workspace','Dealer, machinery and buyer actions',Icons.store_mall_directory_outlined,'partner'),
      actionRow(context,state,'Expert console','Crop health review queue',Icons.biotech_outlined,'expert'),
      actionRow(context,state,'Admin & pilot dashboard','Verification, disputes and sample metrics',Icons.admin_panel_settings_outlined,'admin'),
      actionRow(context,state,'Village coordinator','Assisted support workflow',Icons.groups_outlined,'coordinator'),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(state.l('Simulate offline mode')),subtitle:Text(state.tr('${state.pending} local actions awaiting demo sync','${state.pending} స్థానిక చర్యలు సింక్ కోసం వేచి ఉన్నాయి')),value:state.offline,onChanged:(v){state.offline=v;state.update();}),
      if(!state.offline&&state.pending>0) FilledButton(onPressed:(){state.pending=0;state.update();toast(context,state.l('Sample queue cleared locally'));},child:Text(state.l('Simulate sync'))),
      const Divider(),actionRow(context,state,'About this prototype','Scope, safeguards and next steps',Icons.info_outline,'about'),
      TextButton.icon(onPressed:()async{final confirm=await confirmDialog(context,'Reset the demo?','This removes all sample profile details and activity from this device.',state:state);if(confirm==true){await state.reset();}},icon:const Icon(Icons.restart_alt),label:Text(state.l('Reset demonstration'))),
    ])),
  ]);
}
