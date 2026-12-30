import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'te.dart';

String rupees(num value) {
  final rounded = value.round();
  final digits = rounded.abs().toString();
  if (digits.length <= 3) return '₹${rounded < 0 ? '-' : ''}$digits';
  final last = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final chunks = <String>[];
  while (rest.length > 2) {
    chunks.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) chunks.insert(0, rest);
  return '₹${rounded < 0 ? '-' : ''}${chunks.join(',')},$last';
}

class LedgerEntry {
  const LedgerEntry(this.id, this.title, this.amount, this.kind, this.origin);
  final String id, title, kind, origin;
  final double amount;
  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'amount': amount, 'kind': kind, 'origin': origin,
  };
  factory LedgerEntry.fromJson(Map<String, dynamic> value) => LedgerEntry(
    value['id'] as String, value['title'] as String, (value['amount'] as num).toDouble(),
    value['kind'] as String, value['origin'] as String,
  );
}

class CropOption {
  const CropOption(this.name, this.telugu, this.variety, this.cost, this.yieldPerAcre, this.price, this.fit);
  final String name, telugu, variety, fit;
  final double cost, yieldPerAcre, price;
}
const crops = [
  CropOption('Paddy','వరి','MTU 1010',26000,24,2300,'High sample fit'),
  CropOption('Maize','మొక్కజొన్న','Hybrid demo variety',20000,22,1900,'Medium sample fit'),
  CropOption('Groundnut','వేరుశనగ','K-6',23000,12,5700,'Conditional sample fit'),
];

class DemoState extends ChangeNotifier {
  DemoState({this.persistent = true});
  final bool persistent;
  SharedPreferences? _prefs;
  static const storageKey = 'agritwin_demo_v1';
  bool telugu = false, onboarded = false, offline = false;
  String farmer = 'Ravi Kumar', village = 'Nellore cluster, Andhra Pradesh';
  String plot = 'Lakshmi Farm', soil = 'Clay loam', water = 'Canal irrigation', crop = 'Paddy';
  double acres = 2, budget = 60000, plannedYieldChange=0, plannedPriceChange=0;
  bool planned = false, seasonClosed = false, consentMarket = false, consentResearch = false, consentSupport = false;
  int pending = 0, orderStatus = 0, bookingStatus = 0, harvestStatus = 0, residueStatus = 0, scanCase = 0, verifyStatus = 0;
  bool grouped = false, groupBuying = false, complaint = false, complaintResolved = false, rated = false, passport = false;
  String support = '', lossEvidence = '', verificationRequest = '', previousCrop = '';
  double? previousProfit;
  bool supportClosed = false;
  int orderPrice = 2400, saleOffer = 0;
  double saleQty = 42, residueQty = 1.8;
  final tasks = <String, int>{'Inspect crop and record observations': 0, 'Review irrigation schedule with coordinator': 0, 'Record input purchase': 0};
  final entries = <LedgerEntry>[];
  final events = <String>[];
  final messages = <String>[];
  String tr(String en, String te) => telugu ? te : en;
  String l(String en) => telugu ? (teStrings[en] ?? en) : en;
  CropOption get selected => crops.firstWhere((c) => c.name == crop, orElse: () => crops.first);
  double get totalExpense => entries.where((e) => e.kind == 'expense').fold(0.0,(sum,e)=>sum+e.amount);
  double get totalIncome => entries.where((e) => e.kind == 'income').fold(0.0,(sum,e)=>sum+e.amount);
  double get profit => totalIncome-totalExpense;
  double offerPrice(int offer) => selected.price + (offer == 0 ? 80 : 150);
  double get saleNet => saleQty * offerPrice(saleOffer) - (saleOffer == 0 ? 1800 : 4500);
  double get residueGross => residueQty * 2200;
  double get residueCost => residueQty * 650;
  double get residueNet => residueGross-residueCost;
  double get rentalCost => acres * (grouped ? 1000 : 1350);
  double get expectedProfit => selected.yieldPerAcre*acres*(1+plannedYieldChange/100)*selected.price*(1+plannedPriceChange/100)-selected.cost*acres;
  int get completedTasks => tasks.values.where((v)=>v==1).length;
  int get steps => [planned,orderStatus>=5 || bookingStatus>=3,scanCase>=1 || completedTasks>0,harvestStatus>=3 && residueStatus>=3,seasonClosed].where((e)=>e).length;
  Future<void> load() async {
    if (!persistent) return;
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs!.getString(storageKey);
    if (saved == null) return;
    try {
      final m = jsonDecode(saved) as Map<String,dynamic>;
      telugu=m['telugu']==true; onboarded=m['onboarded']==true; offline=m['offline']==true;
      farmer=m['farmer']??farmer; village=m['village']??village; plot=m['plot']??plot; soil=m['soil']??soil; water=m['water']??water; crop=m['crop']??crop;
      acres=(m['acres'] as num?)?.toDouble()??acres; budget=(m['budget'] as num?)?.toDouble()??budget;plannedYieldChange=(m['plannedYieldChange'] as num?)?.toDouble()??0;plannedPriceChange=(m['plannedPriceChange'] as num?)?.toDouble()??0;
      planned=m['planned']==true; seasonClosed=m['seasonClosed']==true;
      consentMarket=m['consentMarket']==true; consentResearch=m['consentResearch']==true; consentSupport=m['consentSupport']==true;
      pending=m['pending']??0; orderStatus=m['orderStatus']??0; bookingStatus=m['bookingStatus']??0; harvestStatus=m['harvestStatus']??0; residueStatus=m['residueStatus']??0; scanCase=m['scanCase']??0; verifyStatus=m['verifyStatus']??0;
      grouped=m['grouped']==true; groupBuying=m['groupBuying']==true; complaint=m['complaint']==true; complaintResolved=m['complaintResolved']==true; rated=m['rated']==true; passport=m['passport']==true;
      support=m['support']??''; supportClosed=m['supportClosed']==true; lossEvidence=m['lossEvidence']??''; verificationRequest=m['verificationRequest']??''; previousCrop=m['previousCrop']??''; previousProfit=(m['previousProfit'] as num?)?.toDouble();
      orderPrice=m['orderPrice']??2400; saleOffer=m['saleOffer']??0; saleQty=(m['saleQty'] as num?)?.toDouble()??42; residueQty=(m['residueQty'] as num?)?.toDouble()??1.8;
      if(m['tasks'] is Map) {tasks.clear(); tasks.addAll(Map<String,int>.from(m['tasks']));}
      entries.clear(); entries.addAll((m['entries'] as List? ?? []).map((e)=>LedgerEntry.fromJson(Map<String,dynamic>.from(e))));
      events.clear(); events.addAll(List<String>.from(m['events']??[]));
      messages.clear(); messages.addAll(List<String>.from(m['messages']??[]));
    } catch (_) { await reset(); }
  }
  Map<String,dynamic> toJson()=> {
    'telugu':telugu,'onboarded':onboarded,'offline':offline,'farmer':farmer,'village':village,'plot':plot,'soil':soil,'water':water,'crop':crop,
    'acres':acres,'budget':budget,'plannedYieldChange':plannedYieldChange,'plannedPriceChange':plannedPriceChange,'planned':planned,'seasonClosed':seasonClosed,'consentMarket':consentMarket,'consentResearch':consentResearch,'consentSupport':consentSupport,
    'pending':pending,'orderStatus':orderStatus,'bookingStatus':bookingStatus,'harvestStatus':harvestStatus,'residueStatus':residueStatus,
    'scanCase':scanCase,'verifyStatus':verifyStatus,'grouped':grouped,'groupBuying':groupBuying,'complaint':complaint,'complaintResolved':complaintResolved,'rated':rated,'passport':passport,
    'support':support,'supportClosed':supportClosed,'lossEvidence':lossEvidence,'verificationRequest':verificationRequest,'previousCrop':previousCrop,'previousProfit':previousProfit,'orderPrice':orderPrice,'saleOffer':saleOffer,'saleQty':saleQty,'residueQty':residueQty,
    'tasks':tasks,'entries':entries.map((e)=>e.toJson()).toList(),'events':events,'messages':messages,
  };
  void update([String? event]) {
    if(event!=null) {
      events.insert(0,event);
      if(offline) pending++;
    }
    notifyListeners();
    _prefs?.setString(storageKey,jsonEncode(toJson()));
  }
  void start({String? name, String? location, bool seeded = true}) {
    farmer=name?.trim().isNotEmpty==true ? name!.trim() : 'Ravi Kumar';
    village=location?.trim().isNotEmpty==true ? location!.trim() : 'Nellore cluster, Andhra Pradesh';
    onboarded=true;
    if(seeded && entries.isEmpty) {
      addEntry('seed-land','Land preparation',8000,'expense','Sample baseline');
      addEntry('seed-seed','Seed and nursery',6200,'expense','Sample baseline');
      addEntry('seed-labour','Labour and irrigation',18000,'expense','Sample baseline');
    }
    update('Farm Twin created · sample season opened');
  }
  void savePlan(String newCrop, double newBudget, {double yieldChange=0,double priceChange=0}) {
    if(seasonClosed || harvestStatus>0) return;
    crop=newCrop; budget=newBudget; plannedYieldChange=yieldChange;plannedPriceChange=priceChange;planned=true; update('Crop plan saved: $crop');
  }
  void addEntry(String id,String title,double amount,String kind,String source) {
    if(amount<=0 || !amount.isFinite || entries.any((e)=>e.id==id)) return;
    entries.add(LedgerEntry(id,title,amount,kind,source));
  }
  void manualEntry(String title,double amount,String kind) {
    if(seasonClosed || title.trim().isEmpty || amount<=0 || !amount.isFinite) return;
    addEntry('manual-${DateTime.now().microsecondsSinceEpoch}',title.trim(),amount,kind,'Self-reported demo');
    update('Manual $kind: $title');
  }
  void placeOrder(int price) {
    if(seasonClosed || orderStatus!=0) return;
    orderPrice=price; orderStatus=1; update('Input order placed · simulated COD');
  }
  void advanceOrder() {
    if(orderStatus<1 || orderStatus>=5 || seasonClosed) return;
    orderStatus++;
    if(orderStatus==5) addEntry('order-001','Fertiliser delivery',orderPrice.toDouble(),'expense','Demo transaction');
    update('Input order: ${orderLabels[orderStatus]}');
  }
  void book(bool cluster) {
    if(seasonClosed || bookingStatus!=0) return;
    grouped=cluster; bookingStatus=1; update('Machinery request sent');
  }
  void advanceBooking() {
    if(bookingStatus<1 || bookingStatus>=3 || seasonClosed) return;
    bookingStatus++;
    if(bookingStatus==3) addEntry('rental-001','Machinery rental',rentalCost,'expense','Demo transaction');
    update('Machinery: ${bookingLabels[bookingStatus]}');
  }
  void acceptHarvest(int offer,double quantity) {
    if(seasonClosed || harvestStatus!=0 || !quantity.isFinite || quantity<=0) return;
    saleOffer=offer; saleQty=quantity; harvestStatus=1; update('Harvest offer accepted');
  }
  void advanceHarvest() {
    if(harvestStatus<1 || harvestStatus>=3 || seasonClosed) return;
    harvestStatus++;
    if(harvestStatus==3) {
      final gross=saleQty*offerPrice(saleOffer);
      addEntry('harvest-sale','Harvest sale',gross,'income','Demo transaction');
      addEntry('harvest-freight','Harvest pickup and deductions',saleOffer==0?1800:4500,'expense','Demo transaction');
    }
    update('Harvest: ${saleLabels[harvestStatus]}');
  }
  void listResidue(double quantity) {
    if(seasonClosed || residueStatus!=0 || harvestStatus<2 || quantity<=0 || !quantity.isFinite) return;
    residueQty=quantity; residueStatus=1; update('Crop residue matched with sample biomass buyer');
  }
  void advanceResidue() {
    if(residueStatus<1 || residueStatus>=3 || seasonClosed) return;
    residueStatus++;
    if(residueStatus==3) {
      addEntry('residue-sale','Crop residue sale',residueGross,'income','Demo transaction');
      addEntry('residue-pickup','Residue collection',residueCost,'expense','Demo transaction');
    }
    update('Residue: ${residueLabels[residueStatus]}');
  }
  void closeSeason() {
    if(harvestStatus!=3 || residueStatus!=3 || orderStatus==1 || orderStatus==2 || orderStatus==3 || orderStatus==4 || bookingStatus==1 || bookingStatus==2) return;
    if(seasonClosed) return;
    seasonClosed=true; update('Season closed · net result ${rupees(profit)}');
  }
  void nextSeason() {
    if(!seasonClosed) return;
    previousCrop=crop; previousProfit=profit; plannedYieldChange=plannedPriceChange=0; entries.clear(); events.clear(); planned=false; seasonClosed=false;
    orderStatus=bookingStatus=harvestStatus=residueStatus=scanCase=verifyStatus=0;
    grouped=groupBuying=complaint=complaintResolved=rated=passport=false;
    tasks.updateAll((_,__)=>0); update('New sample season opened');
  }
  Future<void> reset() async {
    final fresh=DemoState(persistent:false);
    telugu=false; onboarded=false; offline=false; farmer=fresh.farmer; village=fresh.village; plot=fresh.plot; soil=fresh.soil; water=fresh.water; crop=fresh.crop;
    acres=fresh.acres; budget=fresh.budget;plannedYieldChange=plannedPriceChange=0; planned=seasonClosed=consentMarket=consentResearch=consentSupport=false;
    pending=orderStatus=bookingStatus=harvestStatus=residueStatus=scanCase=verifyStatus=0;
    grouped=groupBuying=complaint=complaintResolved=rated=passport=false; support=lossEvidence=verificationRequest=''; supportClosed=false;previousCrop='';previousProfit=null;
    orderPrice=2400;saleOffer=0;saleQty=42;residueQty=1.8;tasks.updateAll((_,__)=>0);entries.clear();events.clear();messages.clear();
    await _prefs?.remove(storageKey); notifyListeners();
  }
}
const orderLabels=['Not ordered','Placed','Accepted','Packed','Out for delivery','Delivered'];
const bookingLabels=['Not booked','Requested','Owner accepted','Work completed'];
const saleLabels=['Not listed','Offer accepted','Picked up & weighed','Payment recorded'];
const residueLabels=['Not listed','Buyer matched','Collected','Payment recorded'];
