import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'demo_state.dart';
import 'ui.dart';

const names={
 'farm':'Digital Farm Twin','planner':'Crop & field planner','advisory':'Crop-stage advisory','health':'Crop health & radar',
 'monitor':'Field monitoring','verify':'Compare & verify','inputs':'AgriDirect Connect','rent':'Machinery rental','sell':'AgriSell',
 'residue':'Waste-to-Wealth','profit':'Season profit','support':'AgriShield','trust':'Trust & complaints','assistant':'AgriTwin assistant',
 'partner':'Partner workspace','expert':'Agronomist console','admin':'Admin & pilot dashboard','coordinator':'Village coordinator',
 'privacy':'Consent & privacy','about':'About the demo',
};
void open(BuildContext c,DemoState s,String route)=>Navigator.of(c).push(MaterialPageRoute(builder:(_)=>FeatureScreen(state:s,route:route)));
class FeatureScreen extends StatefulWidget {
  const FeatureScreen({super.key,required this.state,required this.route});
  final DemoState state;final String route;
  @override State<FeatureScreen> createState()=>_FeatureScreenState();
}
class _FeatureScreenState extends State<FeatureScreen> {
  DemoState get s=>widget.state;
  late String plot,soil,water,chosenCrop;
  late double area,budget,priceChange,yieldChange,harvestQty,strawQty;
  int selectedOffer=0,choice=0,rainfall=0;
  bool cluster=true;
  final query=TextEditingController();
  final profile=TextEditingController();
  @override void initState(){super.initState();plot=s.plot;profile.text=s.plot;soil=s.soil;water=s.water;chosenCrop=s.crop;area=s.acres;budget=s.budget;priceChange=s.plannedPriceChange;yieldChange=s.plannedYieldChange;harvestQty=s.saleQty;strawQty=s.residueQty;}
  @override void dispose(){query.dispose();profile.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:s,builder:(context,_){
    return Scaffold(appBar:AppBar(title:Text(s.l(names[widget.route]??'AgriTwin AI')),actions:[IconButton(tooltip:s.l('Toggle demo language'),onPressed:(){s.telugu=!s.telugu;s.update();},icon:const Icon(Icons.translate)),IconButton(tooltip:s.l('Demo information'),onPressed:()=>open(context,s,'about'),icon:const Icon(Icons.info_outline))]),body:SafeArea(top:false,child:widget.route=='profit'?ProfitContent(state:s):pageList([statusStrip(s),...content(context)])));
  });
  List<Widget> content(BuildContext c){
    switch(widget.route){
      case 'farm':return farm(c);
      case 'planner':return planner(c);
      case 'advisory':return advisory(c);
      case 'health':return health(c);
      case 'monitor':return monitor(c);
      case 'verify':return verify(c);
      case 'inputs':return inputs(c);
      case 'rent':return rental(c);
      case 'sell':return sell(c);
      case 'residue':return residue(c);
      case 'trust':return trust(c);
      case 'support':return support(c);
      case 'assistant':return assistant(c);
      case 'partner':return partner(c);
      case 'expert':return expert(c);
      case 'admin':return admin(c);
      case 'coordinator':return coordinator(c);
      case 'privacy':return privacy(c);
      default:return about(c);
    }
  }
  Widget intro(String title,String desc,IconData icon,{Color tint=mint})=>panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Container(width:48,height:48,decoration:BoxDecoration(color:tint,borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:forest,size:27)),
    const SizedBox(height:12),Text(s.l(title),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800,letterSpacing:-.4)),const SizedBox(height:6),Text(s.l(desc),style:const TextStyle(color:muted)),
  ]));
  Widget picker(String label,String value,List<String> options,ValueChanged<String?> change)=>DropdownButtonFormField<String>(initialValue:value,isExpanded:true,decoration:InputDecoration(labelText:s.l(label)),items:options.map((e)=>DropdownMenuItem(value:e,child:Text(s.l(e)))).toList(),onChanged:change);
  List<Widget> farm(BuildContext c)=>[
    intro('One record for every decision','Edit the sample plot. All completed marketplace transactions appear in this twin.',Icons.grass),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      ClipRRect(borderRadius:BorderRadius.circular(13),child:const SizedBox(height:180,width:double.infinity,child:CustomPaint(painter:FieldPainter()))),
      const SizedBox(height:10),caption(s.l('Illustrative field polygon. No actual GPS or satellite integration.')),const SizedBox(height:14),
      TextField(controller:profile,decoration:InputDecoration(labelText:s.l('Plot name')),enabled:!s.seasonClosed),
      const SizedBox(height:14),Text('${s.l('Area')}: ${area.toStringAsFixed(1)} ${s.l('acres')}',style:const TextStyle(fontWeight:FontWeight.w700)),
      Slider(value:area.clamp(.5,10).toDouble(),min:.5,max:10,divisions:19,label:'${area.toStringAsFixed(1)} ac',onChanged:s.seasonClosed||s.bookingStatus>0?null:(v)=>setState(()=>area=v)),
      picker('Soil (estimated)',soil,['Clay loam','Sandy loam','Red soil','Black soil'],(v)=>setState(()=>soil=v!)),const SizedBox(height:12),
      picker('Water source',water,['Canal irrigation','Borewell','Rainfed'],(v)=>setState(()=>water=v!)),const SizedBox(height:15),
      fullButton(s.l('Save plot details'),s.seasonClosed?null:(){if(profile.text.trim().isEmpty){toast(c,s.l('Enter a plot name'));return;}s.plot=profile.text.trim();s.acres=area;s.soil=soil;s.water=water;s.update('Plot profile updated');toast(c,s.l('Farm Twin updated'));},icon:Icons.save_outlined)
    ])),
    sectionTitle(s.l('Recorded season')),panel(Column(children:[lineItem(s.l('Crop'),s.l(s.crop)),lineItem(s.l('Expenses'),rupees(s.totalExpense)),lineItem(s.l('Income'),rupees(s.totalIncome)),lineItem(s.l('Net result'),rupees(s.profit),emphasize:true)])),
    sectionTitle(s.l('Activity timeline')),timeline(s),
  ];
  List<Widget> planner(BuildContext c){
    final crop=crops.firstWhere((e)=>e.name==chosenCrop);
    final rainFactor=rainfall==-1?0.85:rainfall==1?0.90:1.0;
    final cost=crop.cost*s.acres, yield=crop.yieldPerAcre*s.acres*(1+yieldChange/100)*rainFactor, price=crop.price*(1+priceChange/100), expected=yield*price-cost;
    return [
      intro('Plan before you sow','Compare three illustrative crop options using the sample farm area, soil, water and budget.',Icons.auto_awesome_outlined),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[lineItem(s.l('Farm size'),'${s.acres.toStringAsFixed(1)} ${s.l('acres')}'),lineItem(s.l('Soil & water'),'${s.l(s.soil)} / ${s.l(s.water)}'),const Divider(),if(s.previousProfit!=null)notice(s.tr('Previous sample season: ${s.previousCrop}, net ${rupees(s.previousProfit!)}. Use the recorded result when revising this plan.','గత నమూనా సీజన్: ${s.l(s.previousCrop)}, నికర ${rupees(s.previousProfit!)}.'),Icons.history,color:mint),Text('${s.tr('Available budget','అందుబాటులో ఉన్న బడ్జెట్')}: ${rupees(budget)}',style:const TextStyle(fontWeight:FontWeight.w800)),Slider(value:budget.clamp(10000,400000).toDouble(),min:10000,max:400000,divisions:78,onChanged:(v)=>setState(()=>budget=v)),caption(s.l('Budget is a planning input, not an approved credit limit.'))])),
      sectionTitle(s.l('Sample crop options')),
      ...crops.map((e)=>InkWell(onTap:()=>setState(()=>chosenCrop=e.name),borderRadius:BorderRadius.circular(18),child:panel(Row(children:[Icon(chosenCrop==e.name?Icons.radio_button_checked:Icons.radio_button_unchecked,color:forest),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.tr(e.name,e.telugu),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),caption('${e.variety} · ${rupees(e.cost*s.acres)} ${s.tr('estimated cost','అంచనా ఖర్చు')}')]))]),color:chosenCrop==e.name?mint:Colors.white))),
      sectionTitle(s.l('Season profit simulator')),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${s.tr('Price change','ధర మార్పు')}: ${priceChange.round()}%',style:const TextStyle(fontWeight:FontWeight.w700)),Slider(min:-30,max:30,divisions:12,value:priceChange,onChanged:(v)=>setState(()=>priceChange=v)),
        Text('${s.tr('Yield change','దిగుబడి మార్పు')}: ${yieldChange.round()}%',style:const TextStyle(fontWeight:FontWeight.w700)),Slider(min:-30,max:30,divisions:12,value:yieldChange,onChanged:(v)=>setState(()=>yieldChange=v)),
        const SizedBox(height:4),Text(s.l('Rainfall scenario (illustrative impact)'),style:const TextStyle(fontWeight:FontWeight.w700,fontSize:13)),const SizedBox(height:6),
        Wrap(spacing:8,children:[
          ChoiceChip(label:Text(s.l('Deficit (-15%)')),selected:rainfall==-1,onSelected:(_)=>setState(()=>rainfall=-1)),
          ChoiceChip(label:Text(s.l('Normal')),selected:rainfall==0,onSelected:(_)=>setState(()=>rainfall=0)),
          ChoiceChip(label:Text(s.l('Excess (-10%)')),selected:rainfall==1,onSelected:(_)=>setState(()=>rainfall=1)),
        ]),
        const SizedBox(height:8),
        lineItem(s.l('Estimated yield'),'${yield.toStringAsFixed(1)} ${s.l('quintals')}'),lineItem(s.l('Sample price'),'${rupees(price)}/q'),lineItem(s.l('Cost estimate'),rupees(cost)),const Divider(),
        Row(children:[Expanded(child:metric(s.l('Low scenario'),rupees(yield*.8*price*.9-cost),Icons.trending_down)),const SizedBox(width:8),Expanded(child:metric(s.l('Expected'),rupees(expected),Icons.calculate_outlined))]),const SizedBox(height:8),metric(s.l('High scenario'),rupees(yield*1.1*price*1.1-cost),Icons.trending_up),
        const SizedBox(height:13),if(cost>budget)notice(s.l('Estimated costs exceed your sample budget.'),Icons.warning_amber),
        const SizedBox(height:9),caption(s.l('Assumptions: fictional yield, price and base cost; low = 20% less yield and 10% lower price; high = 10% more yield and price. No validated agronomic suitability or guaranteed profit.')),
      ])),
      fullButton(s.l(s.planned?'Update sample plan':'Save sample crop plan'),s.seasonClosed||s.harvestStatus>0?null:(){s.savePlan(chosenCrop,budget,yieldChange:yieldChange,priceChange:priceChange);toast(c,s.l('Plan linked to your Farm Twin'));},icon:Icons.check),
      OutlinedButton(onPressed:()=>open(c,s,'advisory'),child:Text(s.l('Open stage-wise advisory'))),
    ];
  }
  List<Widget> advisory(BuildContext c)=>[
    intro('${s.crop} season · task calendar','A sample crop-stage schedule. Check off observations and discuss decisions with an agronomist.',Icons.task_alt),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Pill(s.l('Illustrative growing stage'),Icons.grass),const SizedBox(height:12),Text(s.tr('${s.completedTasks} of ${s.tasks.length} tasks complete','${s.tasks.length} లో ${s.completedTasks} పనులు పూర్తయ్యాయి'),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18)),const SizedBox(height:10),LinearProgressIndicator(value:s.completedTasks/s.tasks.length,minHeight:9,borderRadius:BorderRadius.circular(8),backgroundColor:line,color:forest)])),
    sectionTitle(s.l('Today’s tasks')),
    ...s.tasks.entries.map((e)=>panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(e.key,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:16))),Icon(e.value==1?Icons.check_circle:e.value==2?Icons.remove_circle_outline:Icons.schedule,color:forest)]),
      const SizedBox(height:6),caption(s.l(e.value==1?'Completed':e.value==2?'Skipped':'Pending · demo advisory')),
      if(!s.seasonClosed)Row(children:[TextButton(onPressed:(){s.tasks[e.key]=e.value==1?0:1;s.update('Task updated: ${e.key}');},child:Text(s.l(e.value==1?'Undo':'Mark done'))),TextButton(onPressed:(){s.tasks[e.key]=2;s.update('Task skipped: ${e.key}');},child:Text(s.l('Skip')))]),
    ]))),
    notice(s.l('Sample alerts are not farming instructions. Treatment and dosage require an approved label and qualified expert.'),Icons.health_and_safety_outlined),
    fullButton(s.l('Open field monitoring'),()=>open(c,s,'monitor')),
  ];
  List<Widget> monitor(BuildContext c)=>[
    intro('A view of the whole field','The future satellite, drone and sensor workflow is illustrated using static sample data.',Icons.satellite_alt_outlined,tint:sky),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      ClipRRect(borderRadius:BorderRadius.circular(15),child:const SizedBox(height:195,width:double.infinity,child:CustomPaint(painter:FieldPainter()))),const SizedBox(height:10),
      const Text('Vegetation index · sample trend',style:TextStyle(fontWeight:FontWeight.w800)),caption(s.l('Illustrative data; no real Sentinel-2 images')),
      const SizedBox(height:18),Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(6,(i){final v=[.42,.48,.56,.64,.61,.68][i];return Expanded(child:Column(children:[Text(v.toStringAsFixed(2),style:const TextStyle(fontSize:11,color:muted)),Container(height:v*125,width:22,margin:const EdgeInsets.symmetric(vertical:5),decoration:BoxDecoration(color:i==4?const Color(0xFFE4AE55):forest,borderRadius:BorderRadius.circular(5))),Text('W${i+1}',style:const TextStyle(fontSize:11,color:muted))]));})),
      const SizedBox(height:13),notice(s.l('Sample stress zone: schedule an inspection. This is not a real field-specific warning.'),Icons.warning_amber),
    ])),
    Row(children:[Expanded(child:metric(s.l('Soil moisture'),'42%',Icons.water_drop_outlined,caption:s.l('Simulated sensor'))),const SizedBox(width:10),Expanded(child:metric(s.l('Temperature'),'29°C',Icons.thermostat_outlined,caption:s.l('Simulated sensor')))]),
    fullButton(s.l('Record inspection in advisory'),()=>open(c,s,'advisory')),
  ];
  List<Widget> health(BuildContext c)=>[
    intro('Crop health check','Show how a farmer submits a plant observation, receives a model result and gets expert review.',Icons.document_scanner_outlined,tint:rose),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Container(height:125,width:double.infinity,decoration:BoxDecoration(color:mint,borderRadius:BorderRadius.circular(15)),child:const Center(child:Icon(Icons.eco_outlined,size:82,color:forest))),
      const SizedBox(height:12),Text(s.l('Guided sample case: discoloured leaf'),style:const TextStyle(fontWeight:FontWeight.w800)),caption(s.l('A built-in scenario, not a real camera scan or AI inference.')),
      const SizedBox(height:12),
      if(s.scanCase==0)fullButton(s.l('Run sample crop health check'),s.seasonClosed?null:(){s.scanCase=1;s.update('Sample crop health case sent for expert review');},icon:Icons.center_focus_strong),
      if(s.scanCase>0)...[
        Pill(s.l(s.scanCase==2?'Sample expert reviewed':'Expert review pending'),s.scanCase==2?Icons.check_circle_outline:Icons.schedule,color:s.scanCase==2?mint:sand),
        const SizedBox(height:10),lineItem(s.l('Illustrative model confidence'),'58%'),lineItem(s.l('Model version'),'demo-vision-0.1'),const Divider(),
        Text(s.l('Uncertain leaf condition'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
        caption(s.l('The sample confidence is deliberately low. No disease or chemical treatment is recommended.')),
        if(s.scanCase==2)notice('Demo agronomist note: record a clearer image and arrange an in-person assessment. No diagnosis has been made.',Icons.biotech_outlined,color:mint),
        const SizedBox(height:10),fullButton(s.l('View expert workflow'),()=>open(c,s,'expert')),
      ]
    ])),
    sectionTitle(s.l('Village Outbreak Radar')),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Pill(s.l(s.scanCase==2?'1 anonymised case logged':'No verified live alerts'),Icons.radar,color:s.scanCase==2?sand:mint),
      const SizedBox(height:10),
      Text(s.scanCase==2?'Sample cluster radar updated after expert review. Plot name, farmer identity and exact GPS location are never disclosed.':'Only confirmed, anonymised cases may trigger a warning. This demo does not publish outbreak reports or farmer locations.'),
    ]))
  ];
  List<Widget> verify(BuildContext c)=>[
    intro('Check before you buy','Illustrate label matching, expiry checks and price comparison without claiming genuine product authentication.',Icons.qr_code_scanner,tint:sand),
    sectionTitle(s.l('Choose a sample label')),
    panel(Column(children:[
      RadioGroup<int>(
        groupValue: choice,
        onChanged: (v) {
          if (v != null) {
            setState(() => choice = v);
          }
        },
        child: Column(children:[
          RadioListTile<int>(contentPadding:EdgeInsets.zero,dense:true,title:Text(s.l('Matching fictional label')),value:0),
          RadioListTile<int>(contentPadding:EdgeInsets.zero,dense:true,title:Text(s.l('Mismatched / expired label')),value:1),
          RadioListTile<int>(contentPadding:EdgeInsets.zero,dense:true,title:Text(s.l('Unverifiable label')),value:2),
        ]),
      ),
      fullButton(s.l('Run simulated label scan'),(){s.verifyStatus=choice+1;s.update('Sample label check completed');},icon:Icons.qr_code_scanner),
    ])),
    if(s.verifyStatus>0)panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Pill(['','Matched sample record','Mismatch / expiry flagged','Cannot verify'][s.verifyStatus],s.verifyStatus==1?Icons.check_circle_outline:Icons.warning_amber,color:s.verifyStatus==1?mint:sand),
      const SizedBox(height:13),lineItem(s.l('Product'),'Demo fertiliser 50 kg'),lineItem(s.l('Batch'),'DEMO-B001'),lineItem(s.l('Licence reference'),'DEMO-ONLY'),lineItem(s.l('Expiry check'),s.l(s.verifyStatus==2?'Failed':s.verifyStatus==1?'Sample valid':'Unknown')),
      notice(s.l('A matching label does not prove the contents are genuine. No licence database or OCR service was accessed.'),Icons.info_outline),
      if(s.verifyStatus!=1)TextButton(onPressed:()=>open(c,s,'trust'),child:Text(s.l('Report a concern'))),
    ])),
    fullButton(s.l('Compare sample dealer prices'),()=>open(c,s,'inputs')),
  ];
  List<Widget> inputs(BuildContext c)=>[
    intro('Compare prices. Order locally.','Fictional dealer listings for the same sample 50 kg fertiliser pack. Prices are not market quotes.',Icons.storefront_outlined),
    if(s.orderStatus==0)...[
      ...List.generate(3,(i){
        final n=['Greenfield Inputs','Village Agri Shop','Harvest Supplies'][i],p=[2400,2520,2650][i];
        return panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(n,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800))),if(i==0)Pill(s.l('Lowest sample price'),Icons.savings_outlined)]),
          caption('${[2.1,3.8,5.2][i]} km · illustrative dealer · fictional stock'),
          const SizedBox(height:10),Row(children:[Expanded(child:Text(rupees(p),style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:forest))),FilledButton(onPressed:s.seasonClosed?null:()async{if(await confirmDialog(c,'Place sample order?','${rupees(p)} via simulated cash on delivery. No real delivery or payment.',state:s)==true){s.placeOrder(p);}},child:Text(s.l('Order')))])
        ]));
      }),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.l('Village group buying'),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),caption('Sample collective order: 8 of 12 participants. Not a real pooled purchase.'),const SizedBox(height:8),LinearProgressIndicator(value:s.groupBuying?9/12:8/12,color:forest,backgroundColor:line),const SizedBox(height:10),fullButton(s.l(s.groupBuying?'Joined sample group':'Join group buying'),s.groupBuying||s.seasonClosed?null:(){s.groupBuying=true;s.update('Joined fictional village bulk order');})])),
    ] else panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Order #AT-001',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),lineItem(s.l('Amount'),rupees(s.orderPrice)),lineItem(s.l('Payment'),s.l('Simulated COD')),const Divider(),progressSteps(orderLabels,s.orderStatus,state:s),
      if(s.orderStatus<5)...[const SizedBox(height:12),fullButton(s.l('Advance sample delivery'),s.seasonClosed?null:(){s.advanceOrder();}),TextButton(onPressed:()=>open(c,s,'partner'),child:Text(s.l('Open dealer workspace')))]
      else notice('Delivered · cost added once to the Farm Twin ledger.',Icons.check_circle_outline,color:mint),
    ])),
    if(s.orderStatus==5)fullButton(s.l('Review transaction or file complaint'),()=>open(c,s,'trust')),
  ];
  List<Widget> rental(BuildContext c)=>[
    intro('Equipment without ownership','Book a sample tractor service; neighbouring jobs can reduce the per-acre transport cost.',Icons.agriculture_outlined,tint:sky),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Container(width:62,height:62,decoration:BoxDecoration(color:sky,borderRadius:BorderRadius.circular(16)),child:const Icon(Icons.agriculture_outlined,size:38,color:forest)),const SizedBox(width:15),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Tractor + field service',style:TextStyle(fontWeight:FontWeight.w800,fontSize:17)),Text('Sample operator · village cluster',style:TextStyle(fontSize:12,color:muted))]))]),
      const SizedBox(height:12),lineItem(s.l('Individual rate'),'₹1,350/${s.tr('acre','ఎకరా')}'),lineItem(s.l('Clustered rate'),'₹1,000/${s.tr('acre','ఎకరా')}'),lineItem(s.l('Farm area'),'${s.acres.toStringAsFixed(1)} ${s.l('acres')}'),
      if(s.bookingStatus==0)...[
        SwitchListTile(contentPadding:EdgeInsets.zero,value:cluster,onChanged:(v)=>setState(()=>cluster=v),title:Text(s.l('Cluster with nearby jobs')),subtitle:const Text('Illustrative shared travel cost')),
        const Divider(),lineItem(s.l('Total estimate'),rupees(s.acres*(cluster?1000:1350)),emphasize:true),if(cluster)lineItem(s.l('Sample savings'),rupees(s.acres*350)),
        fullButton(s.l('Request sample equipment'),s.seasonClosed?null:()async{if(await confirmDialog(c,'Book equipment?','This creates a fictional request, not a real booking.',state:s)==true)s.book(cluster);}),
      ] else ...[
        lineItem(s.l('Booked amount'),rupees(s.rentalCost)),lineItem(s.l('Cluster booking'),s.l(s.grouped?'Yes':'No')),progressSteps(bookingLabels,s.bookingStatus,state:s),
        if(s.bookingStatus<3)fullButton(s.l('Advance booking demo'),s.seasonClosed?null:()=>s.advanceBooking()) else notice('Work completed · expense added to Farm Twin.',Icons.check_circle_outline,color:mint),
      ]
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.l('Other service concepts'),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),const SizedBox(height:8),lineItem(s.l('Drone survey'),s.l('Preview only')),lineItem(s.l('Harvester'),s.l('Preview only')),caption('Actual availability, operator credentials, scheduling and compliance must be verified before launch.')])),
  ];
  List<Widget> sell(BuildContext c)=>[
    intro('Sell the harvest directly','Compare a buyer’s net price after sample deductions, not just the advertised price.',Icons.local_shipping_outlined),
    if(s.harvestStatus==0)...[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${s.tr('Harvest quantity','పంట పరిమాణం')}: ${harvestQty.toStringAsFixed(1)} ${s.l('quintals')}',style:const TextStyle(fontWeight:FontWeight.w800)),Slider(value:harvestQty.clamp(5,100).toDouble(),min:5,max:100,divisions:190,onChanged:(v)=>setState(()=>harvestQty=v)),
        lineItem(s.l('Crop'),s.l(s.crop)),lineItem(s.l('Quality grade'),s.l('Sample Grade A')),lineItem(s.l('Market reference'),'${rupees(s.selected.price)}/q'),
      ])),
      sectionTitle(s.l('Sample buyer offers')),
      ...List.generate(2,(i){final price=s.offerPrice(i),fees=i==0?1800:4500;return InkWell(onTap:()=>setState(()=>selectedOffer=i),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Icon(selectedOffer==i?Icons.radio_button_checked:Icons.radio_button_unchecked,color:forest),const SizedBox(width:10),Expanded(child:Text(i==0?'Riverbank Produce Buyer':'South Grain Traders',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)))]),lineItem(s.l('Gross price'),'${rupees(price)}/q'),lineItem(s.l('Pickup & deductions'),rupees(fees)),lineItem(s.l('Net proceeds'),rupees(harvestQty*price-fees),emphasize:true),
      ]),color:selectedOffer==i?mint:Colors.white));}),
      fullButton(s.l('Accept selected sample offer'),s.seasonClosed?null:()async{if(await confirmDialog(c,'Accept buyer offer?','Fictional buyer and weighing workflow; no real agreement or payment.',state:s)==true)s.acceptHarvest(selectedOffer,harvestQty);},icon:Icons.handshake_outlined),
    ] else panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Harvest sale #AT-S01',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),lineItem(s.l('Quantity'),'${s.saleQty} q'),lineItem(s.l('Net proceeds'),rupees(s.saleNet)),progressSteps(saleLabels,s.harvestStatus,state:s),
      if(s.harvestStatus<3)fullButton(s.l('Advance sample sale'),s.seasonClosed?null:()=>s.advanceHarvest()) else notice('Payment recorded · gross income and deductions added to the ledger.',Icons.check_circle_outline,color:mint),
      if(s.harvestStatus>=2)TextButton(onPressed:()=>open(c,s,'residue'),child:Text(s.l('Recover value from crop residue'))),
    ])),
    notice(s.l('Fictional buyer names, prices and weights. AgriSell is a concept intended to complement existing market channels.'),Icons.info_outline,color:sky),
  ];
  List<Widget> residue(BuildContext c)=>[
    intro('Turn crop residue into income','List crop residue after a sample harvest and see collection cost before confirming the sale.',Icons.recycling_outlined,tint:sand),
    if(s.harvestStatus<2)notice('Complete the sample harvest pickup before offering residue.',Icons.info_outline),
    if(s.residueStatus==0)panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(s.l('Sample biomass buyer'),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18)),caption('Fictional buyer · sample crop residue scenario'),
      const SizedBox(height:12),Text('${s.tr('Residue quantity','వ్యర్థాల పరిమాణం')}: ${strawQty.toStringAsFixed(1)} ${s.l('tonnes')}',style:const TextStyle(fontWeight:FontWeight.w700)),Slider(value:strawQty.clamp(.2,8).toDouble(),min:.2,max:8,divisions:39,onChanged:(v)=>setState(()=>strawQty=v)),
      lineItem(s.l('Sample buyer price'),'₹2,200/t'),lineItem(s.l('Collection cost'),'₹650/t'),const Divider(),lineItem(s.l('Gross income'),rupees(strawQty*2200)),lineItem(s.l('Collection cost'),rupees(strawQty*650)),lineItem(s.l('Net additional income'),rupees(strawQty*1550),emphasize:true),
      fullButton(s.l('Match sample residue buyer'),s.harvestStatus<2||s.seasonClosed?null:()=>s.listResidue(strawQty),icon:Icons.recycling),
    ])) else panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Residue pickup #AT-R01',style:TextStyle(fontWeight:FontWeight.w800,fontSize:18)),lineItem(s.l('Quantity'),'${s.residueQty.toStringAsFixed(1)} t'),lineItem(s.l('Net recovery'),rupees(s.residueNet)),progressSteps(residueLabels,s.residueStatus,state:s),
      if(s.residueStatus<3)fullButton(s.l('Advance sample pickup'),s.seasonClosed?null:()=>s.advanceResidue()) else notice('Residue income and collection costs added to your Farm Twin.',Icons.check_circle_outline,color:mint),
    ])),
    fullButton(s.l('View season profit'),()=>open(c,s,'profit')),
    caption(s.l('No actual buyer availability, environmental impact or sale is claimed.')),
  ];
  List<Widget> trust(BuildContext c){
    final hasData=s.orderStatus==5;
    final deliveryPts=s.orderStatus==5?60:0;
    final ratingPts=s.rated?30:0;
    final disputePenalty=s.complaint?(s.complaintResolved?10:25):0;
    final score=(deliveryPts+ratingPts-disputePenalty).clamp(0,100);
    return [
      intro('Trust is earned','Ratings depend on a completed sample transaction, and complaints can be reviewed by the admin.',Icons.verified_user_outlined,tint:sky),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(s.l('Dealer trust profile'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),const SizedBox(height:8),
        Pill(hasData?s.tr('Sample score: $score / 100','నమూనా స్కోరు: $score / 100'):s.l('Not enough verified data'),hasData?Icons.verified_outlined:Icons.info_outline,color:hasData?(score>=70?mint:sand):sky),
        const SizedBox(height:12),
        lineItem(s.l('Licence validation'),s.l('Not connected')),
        lineItem(s.l('Sample completed orders'),hasData?'1 (+60 pts)':'0'),
        lineItem(s.l('Verified farmer rating'),s.rated?'+30 pts':'—'),
        lineItem(s.l('Complaint impact'),s.complaint?(s.complaintResolved?'-10 pts':'-25 pts'):'0 pts'),
        caption(s.l('Explainable formula shown for demonstration. Production scores require sufficient verified orders and allow seller appeals.')),
        const SizedBox(height:8),
        fullButton(s.l(s.rated?'Sample review submitted':'Rate completed delivery'),s.orderStatus==5&&!s.rated?()async{if(await confirmDialog(c,'Submit sample rating','Record a fictional positive review for the completed delivery?',state:s)==true){s.rated=true;s.update('Sample transaction review recorded');}}:null),
      ])),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(s.l('Complaint tracking'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),caption('Use the preset scenario to demonstrate grievance handling.'),const SizedBox(height:12),
        if(!s.complaint)fullButton(s.l('Report sample product concern'),(){s.complaint=true;s.update('Demo complaint AT-C01 opened');})
        else ...[lineItem(s.l('Ticket'),'AT-C01'),lineItem(s.l('Status'),s.complaintResolved?'Resolved in demo':'Waiting for admin'),lineItem(s.l('Issue'),'Sample packaging concern'),fullButton(s.l('Open admin workflow'),()=>open(c,s,'admin'))],
      ])),
    ];
  }
  List<Widget> support(BuildContext c)=>[
    intro('Support beyond the farm','Discover the concept of scheme guidance, a village support network and private human referrals.',Icons.shield_outlined,tint:rose),
    notice(s.l('This is a prototype, not a live support service. No real case is sent. Do not enter sensitive personal or mental-health information.'),Icons.lock_outline),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Pill(s.l('Immediate help helplines (India)'),Icons.call_outlined,color:rose),
      const SizedBox(height:10),
      Text(s.l('Tele-MANAS (Mental Health Helpline): 14416'),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),
      const SizedBox(height:4),
      Text(s.l('Emergency Services: 112'),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),
      const SizedBox(height:6),
      Text(s.l('AgriShield never diagnoses or counsels. Verify local helpline numbers before pilot launch.'),style:const TextStyle(color:muted,fontSize:12)),
    ]),color:Colors.white),
    sectionTitle(s.l('Explore support services')),
    panel(Column(children:[
      actionRow(c,s,'Scheme and insurance guidance','Ask a trained coordinator to check eligibility',Icons.assignment_outlined,'coordinator'),
      actionRow(c,s,'Crop-loss evidence','Record a fictional loss scenario in the Farm Twin',Icons.camera_alt_outlined,'profit'),
      actionRow(c,s,'Financial awareness','Understand recorded farm costs and income',Icons.account_balance_wallet_outlined,'profit'),
    ])),
    sectionTitle(s.l('Sample scheme calendar')),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      lineItem('PMFBY Crop Insurance','Illustrative · seasonal deadline'),
      lineItem('PM-KISAN Income Support','Illustrative · eligibility check'),
      lineItem('State Rythu Support','Verify via official portal'),
      caption(s.l('No live eligibility API is connected. Coordinators assist with official applications.')),
    ])),
    sectionTitle(s.l('Private human support')),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(s.l('Request a coordinator check-in'),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),caption('A preset sample referral is kept separate from the commerce ledger and timeline. It is not transmitted.'),
      SwitchListTile(contentPadding:EdgeInsets.zero,value:s.consentSupport,onChanged:(v){s.consentSupport=v;if(!v){s.support='';s.supportClosed=false;}s.update();},title:Text(s.l('Allow sample support sharing'))),
      if(s.support.isEmpty)fullButton(s.l('Create fictional check-in request'),s.consentSupport?(){s.support='Sample coordinator check-in';s.supportClosed=false;s.update();}:null)
      else ...[lineItem(s.l('Sample referral'),s.l(s.supportClosed?'Closed':'Awaiting coordinator')),fullButton(s.l('See coordinator workspace'),()=>open(c,s,'coordinator'))],
      const SizedBox(height:8),caption('In a live product, confidential storage, authorised human access, urgent escalation and verified referral contacts are required. This prototype does not diagnose or counsel.'),
    ]))
  ];
  List<Widget> assistant(BuildContext c)=>[
    intro('Ask AgriTwin','Try a preset English or Telugu question. Replies are local scripted demonstrations, not generated agricultural advice.',Icons.chat_bubble_outline),
    Wrap(spacing:8,runSpacing:8,children:['Farm profit','Next task','Sell residue','నా పొలం','లాభం'].map((q)=>ActionChip(label:Text(q),onPressed:()=>ask(q))).toList()),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      if(s.messages.isEmpty)const Text('Choose a prompt or type a question about the sample Farm Twin.',style:TextStyle(color:muted)),
      ...s.messages.map((m){final user=m.startsWith('You: ');return Align(alignment:user?Alignment.centerRight:Alignment.centerLeft,child:Container(constraints:const BoxConstraints(maxWidth:300),margin:const EdgeInsets.symmetric(vertical:5),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:user?mint:paper,borderRadius:BorderRadius.circular(13)),child:Text(m.substring(m.indexOf(': ')+2),style:const TextStyle(fontSize:13))));}),
      const SizedBox(height:8),Row(children:[Expanded(child:TextField(controller:query,decoration:InputDecoration(hintText:s.l('Ask about this sample farm')),onSubmitted:(v)=>ask(v))),const SizedBox(width:8),IconButton.filled(onPressed:()=>ask(query.text),icon:const Icon(Icons.send))]),
      const SizedBox(height:8),
      OutlinedButton.icon(onPressed:()=>open(c,s,'support'),icon:const Icon(Icons.support_agent_outlined,size:18),label:Text(s.l('Hand off to human support (AgriShield)'))),
    ])),
    notice('Voice and WhatsApp integration are future capabilities. This demonstration never makes a purchase, sends a message or recommends treatment automatically.',Icons.info_outline,color:sky),
  ];
  void ask(String q){
    q=q.trim();if(q.isEmpty)return;
    final l=q.toLowerCase();String reply;
    if (l.contains('suicide') || l.contains('self harm') || l.contains('self-harm') || l.contains('kill myself') || l.contains('end my life') || l.contains('harm myself') || l.contains('ఆత్మహత్య')) {
      reply = 'If you are in distress or thinking about harming yourself, please reach out immediately: Tele-MANAS 14416 (mental health helpline) or Emergency 112. You can also contact a trusted person or open AgriShield to request a human check-in.\n[Source: Safety escalation protocol]';
    } else if (l.contains('profit') || l.contains('లాభ')) {
      reply = '${s.tr('Recorded sample net result: ${rupees(s.profit)}. Open Profit to inspect the underlying entries.','నమూనా నికర లాభం: ${rupees(s.profit)}. లాభం పేజీలో వివరాలు చూడండి.')}\n[Source: Digital Farm Twin ledger]';
    } else if (l.contains('residue') || l.contains('straw')) {
      reply = 'Sample residue buyers appear after the harvest pickup. The Waste-to-Wealth screen shows the collection cost before confirming.\n[Source: Approved demo guide]';
    } else if (l.contains('task')) {
      reply = 'You have ${s.completedTasks} of ${s.tasks.length} sample tasks completed. Open Crop-stage advisory for the checklist.\n[Source: Crop-stage checklist]';
    } else if (l.contains('farm') || l.contains('పొలం')) {
      reply = '${s.tr('Your demo twin is ${s.plot}, ${s.acres} acres of ${s.crop}.','మీ నమూనా పొలం ${s.plot}, ${s.acres} ఎకరాలు.')}\n[Source: Digital Farm Twin profile]';
    } else {
      reply = 'I am unsure and cannot give unverified advice. I can explain the sample farm, its tasks, sales and ledger—or hand you off to a human coordinator in AgriShield.\n[Source: Safe fallback policy]';
    }
    s.messages.addAll(['You: $q','AgriTwin: $reply']);if(s.messages.length>24)s.messages.removeRange(0,s.messages.length-24);s.update();query.clear();
  }
  List<Widget> partner(BuildContext c)=>[
    intro('Sample partner operations','Illustrate dealer, equipment owner and buyer actions on the same transaction records.',Icons.store_mall_directory_outlined),
    notice('Presentation mode: these are role previews, not authenticated partner accounts or staff permissions.',Icons.info_outline,color:sky),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Dealer · inventory & delivery')),lineItem('Sample fertiliser stock',s.orderStatus==5?'19 packs':'20 packs'),lineItem(s.l('Status'),s.l(orderLabels[s.orderStatus])),
      fullButton(s.orderStatus==0?'Create sample order first':s.orderStatus==5?'Order delivered':'Advance to ${orderLabels[s.orderStatus+1]}',s.orderStatus==0?()=>open(c,s,'inputs'):s.orderStatus<5&&!s.seasonClosed?()=>s.advanceOrder():null),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Machinery operator')),lineItem('Tractor request',s.l(bookingLabels[s.bookingStatus])),fullButton(s.bookingStatus==0?'Open sample booking':s.bookingStatus==3?'Work completed':'Advance to ${bookingLabels[s.bookingStatus+1]}',s.bookingStatus==0?()=>open(c,s,'rent'):s.bookingStatus<3&&!s.seasonClosed?()=>s.advanceBooking():null),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Produce & residue buyer')),lineItem('Produce sale',s.l(saleLabels[s.harvestStatus])),lineItem('Residue listing',s.l(residueLabels[s.residueStatus])),
      fullButton(s.harvestStatus==0?'Open harvest marketplace':s.harvestStatus==3?'Harvest paid':'Advance harvest demo',s.harvestStatus==0?()=>open(c,s,'sell'):s.harvestStatus<3&&!s.seasonClosed?()=>s.advanceHarvest():null),
      const SizedBox(height:10),fullButton(s.residueStatus==0?'Open residue marketplace':s.residueStatus==3?'Residue paid':'Advance residue demo',s.residueStatus==0?()=>open(c,s,'residue'):s.residueStatus<3&&!s.seasonClosed?()=>s.advanceResidue():null),
    ])),
  ];
  List<Widget> expert(BuildContext c)=>[
    intro('Human in the loop','A sample uncertain crop-health case must be reviewed before a farmer receives a recommendation.',Icons.biotech_outlined,tint:sky),
    notice('Role preview only · no expert is connected and no real medical or agronomy diagnosis is made.',Icons.info_outline),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Review queue'),trailing:s.scanCase==1?'1 pending':'0 pending'),
      if(s.scanCase==0)...[caption('No sample cases yet.'),const SizedBox(height:9),fullButton('Run sample crop check',()=>open(c,s,'health'))],
      if(s.scanCase>0)...[
        lineItem('Case','AT-H01'),lineItem('Model confidence','58% (scripted)'),lineItem('Priority','Needs human review'),lineItem(s.l('Status'),s.scanCase==2?'Reviewed':'Pending'),
        notice('Proposed safe disposition: request clearer observation and local assessment; no diagnosis or treatment.',Icons.checklist_outlined,color:mint),
        const SizedBox(height:10),fullButton(s.l(s.scanCase==2?'Review completed':'Record sample expert review'),s.scanCase==1?(){s.scanCase=2;s.update('Sample expert review recorded');}:null),
      ]
    ])),
    OutlinedButton(onPressed:()=>open(c,s,'health'),child:Text(s.l('Return to farmer health screen'))),
  ];
  List<Widget> admin(BuildContext c)=>[
    intro('Pilot operations dashboard','Show a single simulated farm and its lifecycle metrics; these are not field research results.',Icons.admin_panel_settings_outlined),
    Row(children:[Expanded(child:metric(s.l('Demo farm'),'1',Icons.grass_outlined)),const SizedBox(width:10),Expanded(child:metric(s.l('Stages done'),'${s.steps}/5',Icons.timeline))]),
    panel(Column(children:[
      sectionTitle(s.l('Sample activity metrics')),lineItem(s.l('Expenses'),rupees(s.totalExpense)),lineItem(s.l('Income'),rupees(s.totalIncome)),lineItem('Crop review pending',s.scanCase==1?'1':'0'),lineItem('Completed order',s.orderStatus==5?'1':'0'),lineItem(s.l('Net residue recovery'),s.residueStatus==3?rupees(s.residueNet):'Pending'),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Verification queue')),caption('A fictional partner submits a licence-review request; no actual government data is queried.'),const SizedBox(height:12),Text(s.verificationRequest.isEmpty?'No sample application':s.verificationRequest),
      fullButton(s.verificationRequest.isEmpty?'Add sample dealer application':s.verificationRequest=='Pending review'?'Mark reviewed (demo)':'Sample review recorded',s.verificationRequest=='Reviewed (not licensed)'?null:(){s.verificationRequest=s.verificationRequest.isEmpty?'Pending review':'Reviewed (not licensed)';s.update('Sample partner application status changed');}),
      const Divider(),sectionTitle(s.l('Dispute queue')),lineItem('Complaint AT-C01',s.complaint?s.complaintResolved?'Resolved':'Pending':'No complaint'),
      fullButton(s.l('Resolve sample complaint'),s.complaint&&!s.complaintResolved?(){s.complaintResolved=true;s.update('Demo complaint resolved');}:null),
    ])),
    notice('Pilot evaluation is planned: compare actual cost per acre, realised sale price, net residue income, expert overrides and usability against a baseline. No pilot impact has been demonstrated.',Icons.science_outlined,color:sky),
  ];
  List<Widget> coordinator(BuildContext c)=>[
    intro('Village support workspace','A preview of assisted onboarding, scheme guidance and consented human referrals.',Icons.groups_outlined,tint:rose),
    notice('Role preview only. No real support message is sent; the demo uses a fictional referral and no sensitive notes.',Icons.lock_outline),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Assisted farmer')),lineItem(s.l('Sample user'),s.l(s.farmer)),lineItem(s.l('Digital Farm Twin'),s.l(s.plot)),fullButton(s.l('Edit farm profile'),()=>open(c,s,'farm')),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Private referral queue')),lineItem('Consent',s.consentSupport?'Granted for demo':'Not granted'),
      if(s.support.isEmpty||!s.consentSupport)caption('No consented sample referral is visible.')
      else ...[lineItem(s.l('Sample referral'),s.support),lineItem(s.l('Status'),s.supportClosed?'Closed':'Pending'),fullButton(s.l('Mark demo follow-up complete'),s.supportClosed?null:(){s.supportClosed=true;s.update();})],
      TextButton(onPressed:()=>open(c,s,'support'),child:Text(s.l('Open AgriShield'))),
    ])),
  ];
  List<Widget> privacy(BuildContext c)=>[
    intro('Your data, your choice','Consent toggles model separate sharing purposes. The demo stores sample state on the device only.',Icons.lock_outline),
    panel(Column(children:[
      SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(s.l('Marketplace sharing')),subtitle:const Text('Show future buyer and dealer consent'),value:s.consentMarket,onChanged:(v){s.consentMarket=v;s.update();}),
      const Divider(),SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(s.l('Research sharing')),subtitle:const Text('Future anonymised pilot evaluation'),value:s.consentResearch,onChanged:(v){s.consentResearch=v;s.update();}),
      const Divider(),SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(s.l('Private support sharing')),subtitle:const Text('Visible only as a sample in coordinator workflow'),value:s.consentSupport,onChanged:(v){s.consentSupport=v;if(!v){s.support='';s.supportClosed=false;}s.update();}),
    ])),
    fullButton(s.l('Copy sample farm record'),()async{await Clipboard.setData(ClipboardData(text:'AgriTwin local sample\nPlot: ${s.plot}\nCrop: ${s.crop}\nArea: ${s.acres}\nExpenses: ${rupees(s.totalExpense)}\nIncome: ${rupees(s.totalIncome)}\nNet: ${rupees(s.profit)}'));if(c.mounted)toast(c,'Sample summary copied');},icon:Icons.copy),
    OutlinedButton.icon(onPressed:()async{if(await confirmDialog(c,'Delete local sample data?','This erases the entire demo profile and recorded actions.',state:s)==true){if(c.mounted)Navigator.popUntil(c,(route)=>route.isFirst);await s.reset();}},icon:const Icon(Icons.delete_outline),label:Text(s.l('Delete demo data'))),
    notice('No personal identity verification, network sharing, encrypted production storage or role-based server security is implemented in this prototype.',Icons.info_outline,color:sky),
  ];
  List<Widget> about(BuildContext c)=>[
    intro('Plan Better. Farm Smarter. Sell Directly. Waste Nothing.','AgriTwin AI · pre-pilot Android presentation prototype',Icons.eco_outlined),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('The closed loop')),const SizedBox(height:8),
      const Text('Plan → Access services → Monitor crop → Sell & recover residue → Measure outcomes → Re-plan. A shared Digital Farm Twin records sample transactions and season results.'),
      const Divider(),sectionTitle(s.l('What is working locally')),const Text('Interactive screens, fictional onboarding, scenario controls, status transitions, consistent ledger calculations, local persistence, consent toggles, safety escalation and sample partner workflows.'),
      const Divider(),sectionTitle(s.l('Simulated or future')),const Text('OTP, identity, OCR, crop vision, satellite and weather feeds, buyer and dealer data, payments, logistics, scheme eligibility, WhatsApp/IVR, actual sync, secure backend and authenticated role portals. Regional translations are partial.'),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Business model (to validate)')),
      const SizedBox(height:6),
      lineItem(s.l('Dealer commission'),'Fee on completed input orders'),
      lineItem(s.l('Rental commission'),'Fee on completed bookings'),
      lineItem(s.l('Produce & residue'),'Buyer-side margin / service fee'),
      lineItem(s.l('FPO subscription'),'Dashboard & group-buy tools'),
      lineItem(s.l('Institutional services'),'Consented lender / insurer data'),
      caption('Core farmer advice stays free. Commission never alters advice or verification. All revenue lines are assumptions to validate in the pilot.'),
    ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Pilot roadmap')),
      const SizedBox(height:6),
      lineItem('Phase 0 · Months 0–2','Discovery, crop & FPO partners'),
      lineItem('Phase 1 · Months 3–4','Foundation: M1, M2, M15, sync'),
      lineItem('Phase 2 · Months 5–6','MVP loop: plan → profit'),
      lineItem('Phase 3 · Months 6–12','Pilot study vs baseline'),
      lineItem('Phase 4 · Post-pilot','Scale crops, Passport & finance'),
      const SizedBox(height:6),
      const Text('Pilot objective: one Andhra Pradesh cluster, one pilot crop, an FPO partner, local dealers and buyers, machinery providers and a qualified agronomist.'),
    ])),
  ];
}

class ProfitContent extends StatelessWidget {
  const ProfitContent({super.key,required this.state});
  final DemoState state;
  @override Widget build(BuildContext c)=>AnimatedBuilder(animation:state,builder:(context,_){
    final s=state, max=s.totalIncome>s.totalExpense?s.totalIncome:s.totalExpense;
    return pageList([
      statusStrip(s),
      Container(padding:const EdgeInsets.all(21),decoration:BoxDecoration(color:forest,borderRadius:BorderRadius.circular(23)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(s.tr('Recorded season result','నమోదైన సీజన్ ఫలితం'),style:const TextStyle(color:Colors.white70,fontSize:13)),const SizedBox(height:5),
        Text(rupees(s.profit),style:const TextStyle(color:Colors.white,fontSize:36,fontWeight:FontWeight.w800,letterSpacing:-1)),
        Text(s.l(s.seasonClosed?'Sample season closed':'In progress · realised entries only'),style:const TextStyle(color:Colors.white70,fontSize:12)),const SizedBox(height:19),
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.l('Income'),style:const TextStyle(color:Colors.white70,fontSize:12)),Text(rupees(s.totalIncome),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17))])),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.l('Expenses'),style:const TextStyle(color:Colors.white70,fontSize:12)),Text(rupees(s.totalExpense),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17))]))]),
      ])),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      sectionTitle(s.l('Income vs expenses')),const SizedBox(height:13),caption('${s.tr('Season income','సీజన్ ఆదాయం')} · ${rupees(s.totalIncome)}'),const SizedBox(height:7),
      LinearProgressIndicator(value:max==0?0:s.totalIncome/max,color:forest,backgroundColor:line,minHeight:13,borderRadius:BorderRadius.circular(6)),
      const SizedBox(height:16),caption('${s.tr('Season expenses','సీజన్ ఖర్చులు')} · ${rupees(s.totalExpense)}'),const SizedBox(height:7),
      LinearProgressIndicator(value:max==0?0:s.totalExpense/max,color:const Color(0xFFD7984F),backgroundColor:line,minHeight:13,borderRadius:BorderRadius.circular(6)),
      const Divider(height:29),lineItem(s.l('Profit / acre'),rupees(s.profit/s.acres)),lineItem(s.l('Net residue recovery'),s.residueStatus==3?rupees(s.residueNet):s.l('Not yet recorded')),lineItem(s.l('Expected plan profit'),s.planned?rupees(s.expectedProfit):s.l('No plan saved')),
    ])),
    sectionTitle(s.l('Farm ledger'),trailing:s.tr('${s.entries.length} entries','${s.entries.length} ఎంట్రీలు')),
    panel(Column(children:[
      Row(children:[
        Expanded(child:Pill(s.tr('${s.entries.where((e)=>e.origin=='Demo transaction').length} verified demo','${s.entries.where((e)=>e.origin=='Demo transaction').length} ధృవీకరించినవి'),Icons.verified_outlined,color:mint)),
        const SizedBox(width:8),
        Expanded(child:Pill(s.tr('${s.entries.where((e)=>e.origin!='Demo transaction').length} baseline / self','${s.entries.where((e)=>e.origin!='Demo transaction').length} ప్రాథమిక / స్వయం'),Icons.edit_note,color:sand)),
      ]),
      const SizedBox(height:8),
      if(s.entries.isEmpty)Text(s.l('No entries recorded.')),
      ...s.entries.reversed.map((e)=>ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:e.kind=='income'?mint:sand,foregroundColor:forest,child:Icon(e.kind=='income'?Icons.south_west:Icons.north_east,size:19)),title:Text(s.l(e.title),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w700)),subtitle:caption(s.l(e.origin)),trailing:Text('${e.kind=='income'?'+':'−'}${rupees(e.amount)}',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:e.kind=='income'?forest:ink)))),
      if(!s.seasonClosed)fullButton(s.l('Add sample manual entry'),()=>manualDialog(context,s),icon:Icons.add),
    ])),
    sectionTitle(s.l('Farm Passport & evidence')),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(s.l('Consent-based sample summary'),style:const TextStyle(fontWeight:FontWeight.w700)),caption(s.l('Preview a local record, not an official certificate or verified insurance document.')),
      SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(s.l('Allow sample passport preview')),subtitle:Text(s.l(s.passport?'7-day revocable share preview active':'Sharing disabled')),value:s.passport,onChanged:(v){s.passport=v;s.update();}),
      if(s.passport)fullButton(s.l('Copy Farm Passport preview'),()async{await Clipboard.setData(ClipboardData(text:'AGRI TWIN AI — SAMPLE ONLY (7-day revocable preview)\nFarm: ${s.plot}\nCrop: ${s.crop}\nArea: ${s.acres} acres\nIncome: ${rupees(s.totalIncome)}\nExpenses: ${rupees(s.totalExpense)}\nNet: ${rupees(s.profit)}'));if(context.mounted)toast(context,'Sample passport copied');},icon:Icons.copy),
      const Divider(),lineItem(s.l('Crop loss scenario'),s.l(s.lossEvidence.isEmpty?'Not recorded':'Sample evidence logged')),OutlinedButton(onPressed:s.lossEvidence.isNotEmpty?null:(){s.lossEvidence='Illustrative damage record (no image/GPS)';s.update('Sample loss evidence placeholder recorded');},child:Text(s.l('Record sample loss evidence'))),
        caption(s.l('A real evidence pack would require original photos, time, location and secure storage. No claims are submitted.')),
      ])),
      if(!s.seasonClosed)...[
        fullButton(s.l('Close sample season'),s.harvestStatus==3&&s.residueStatus==3&&(s.orderStatus==0||s.orderStatus==5)&&(s.bookingStatus==0||s.bookingStatus==3)?()async{if(await confirmDialog(context,'Close this sample season?','The current sample ledger will be locked until you start a new season.',state:s)==true)s.closeSeason();}:null,icon:Icons.flag_outlined),
        caption(s.l('Complete the harvest, residue sale and any open orders or bookings first.')),
      ] else ...[
        notice(s.l('Sample season complete. Use its recorded results to inform your next plan. No real profit or performance result is claimed.'),Icons.check_circle_outline,color:mint),
        fullButton(s.l('Start next sample season'),()async{if(await confirmDialog(context,'Start next season?','The next sample season retains the prior crop and net result for planning, but clears individual ledger entries. Copy the passport to keep a summary.',state:s)==true){s.nextSeason();if(context.mounted)open(context,s,'planner');}},icon:Icons.refresh)
      ],
    ]);
  });
}
Future<void> manualDialog(BuildContext context,DemoState s)async{
  final name=TextEditingController(),amount=TextEditingController();String type='expense';
  await showDialog<void>(context:context,builder:(c)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:Text(s.l('Add sample entry')),content:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:name,decoration:InputDecoration(labelText:s.l('Entry description'))),const SizedBox(height:12),
    TextField(controller:amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:s.l('Amount in rupees'))),
    const SizedBox(height:12),DropdownButtonFormField(initialValue:type,items:[DropdownMenuItem(value:'expense',child:Text(s.l('Expense'))),DropdownMenuItem(value:'income',child:Text(s.l('Income')))],onChanged:(v)=>set(()=>type=v.toString())),
  ]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(s.l('Cancel'))),FilledButton(onPressed:(){final value=double.tryParse(amount.text);if(name.text.trim().isEmpty||value==null||!value.isFinite||value<=0){toast(c,'Enter a description and positive amount');return;}s.manualEntry(name.text,value,type);Navigator.pop(c);},child:Text(s.l('Save')))])));
  name.dispose();amount.dispose();
}
